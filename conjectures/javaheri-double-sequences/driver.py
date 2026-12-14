#!/usr/bin/env python3
"""Parallel, checkpointed driver for the searches.

Every case goes to search_plex (2-plex local search plus Euler circuit) on even passes and to
search_sa (annealing) on odd passes. --sa-only restores the earlier assignment (DS to search_sa
on even passes and to search on odd passes; DR, DH and DSH always to search_sa).

Works through groups in order of size (ORDERS below). For each order it first writes the
Cayley tables with GAP (tables/<n>/<n>_<i>.txt, one file per group, export running a few
orders ahead), then runs search_sa for every (group, property) not yet solved.

Checkpointing: every certificate is appended to certs.txt and flushed at once, and every
attempt is logged in attempts.tsv. On restart the driver reads certs.txt and skips what is
solved, so stopping it (Ctrl-C, reboot, deadline) loses at most the jobs that were running.

Passes: each unsolved job first gets PASSES[0] seconds; jobs still unsolved after every
job of the order range has had that pass get PASSES[1], and so on. The whole run stops
launching jobs at the deadline and kills running ones then.

Usage: driver.py --hours 4 --workers 28
"""
import argparse, os, subprocess, sys, time, signal
from collections import deque

PROPS = ["DS", "DR", "DH", "DSH"]
EXPORT_G = r'''
LO := {lo};; HI := {lo};;
n := {lo};; dir := "{dir}";;
for i in [1..NrSmallGroups(n)] do
  G := SmallGroup(n,i);; L := AsSSortedList(G);;
  S := SylowSubgroup(G,2);; hp := Size(S)=1 or not IsCyclic(S);;
  out := OutputTextFile(Concatenation(dir, "/", String(n), "_", String(i), ".tmp"), false);;
  SetPrintFormattingStatus(out, false);;
  AppendTo(out, "G ", n, " ", i, " ", Position(L,One(G))-1, " ",
    Number([1..n], k -> L[k]^-1 = L[k]), " ", IsAbelian(G), " ", hp, " ", n, "_", i, "\n");;
  for a in L do
    AppendTo(out, JoinStringsWithSeparator(List(L, b -> String(Position(L,a*b)-1)), " "), "\n");;
  od;;
  CloseStream(out);;
  Exec(Concatenation("mv ", dir, "/", String(n), "_", String(i), ".tmp ", dir, "/", String(n), "_", String(i), ".txt"));;
od;;
PrintTo(Concatenation(dir, "/DONE"), NrSmallGroups(n), "\n");;
QUIT;
'''

def nr_groups(orders):
    script = "for n in [%s] do Print(n, \" \", NrSmallGroups(n), \"\\n\"); od; QUIT;\n" % ",".join(map(str, orders))
    out = subprocess.run(["gap", "-q"], input=script, capture_output=True, text=True, check=True).stdout
    return {int(a): int(b) for a, b in (l.split() for l in out.split("\n") if l.strip())}

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--hours", type=float, default=4.0)
    ap.add_argument("--workers", type=int, default=28)
    ap.add_argument("--exporters", type=int, default=3)
    ap.add_argument("--lo", type=int, default=65)
    ap.add_argument("--hi", type=int, default=255)
    ap.add_argument("--last", default="192,128", help="orders moved to the end, in this order")
    ap.add_argument("--passes", default="60,600,3600,100000")
    ap.add_argument("--seed", type=int, default=None, help="base seed; default: from the clock, so a resumed run tries new random choices")
    ap.add_argument("--retry-first", action="store_true",
                    help="first retry, in random order, every case that an earlier run tried and did not solve")
    ap.add_argument("--ds-search", default="./search", help="program for DS on odd passes with --sa-only (the older DFS, search.c)")
    ap.add_argument("--sa-only", action="store_true", help="do not use search_plex (the assignment of the earlier runs)")
    ap.add_argument("--no-verify", action="store_true", help="skip running verify_py.py on certs.txt at the end")
    ap.add_argument("--last-after-retries", action="store_true",
                    help="queue the --last orders only after every other case has had all its passes")
    ap.add_argument("--drop-after-last-pass", action="store_true",
                    help="give up on a case after the last pass instead of repeating the last pass")
    args = ap.parse_args()
    deadline = time.time() + args.hours * 3600
    last = [int(x) for x in args.last.split(",") if x]
    orders = [n for n in range(args.lo, args.hi + 1) if n not in last] + [n for n in last if args.lo <= n <= args.hi]
    passes = [float(x) for x in args.passes.split(",")]
    nr = nr_groups(orders)
    base_seed = args.seed if args.seed is not None else int(time.time()) % 1000000
    os.makedirs("tables", exist_ok=True)

    solved = set()
    if os.path.exists("certs.txt"):
        for line in open("certs.txt"):
            w = line.split()
            if len(w) > 4 and w[0] == "FOUND":
                solved.add((int(w[1]), int(w[2]), w[3]))
    certs = open("certs.txt", "a")
    attempts = open("attempts.tsv", "a")
    status = lambda msg: print(time.strftime("%H:%M:%S"), msg, flush=True)
    status(f"start: {len(orders)} orders, {sum(nr.values())} groups, {len(solved)} already solved, "
           f"deadline {time.strftime('%Y-%m-%d %H:%M', time.localtime(deadline))}")

    exporting = {}           # n -> Popen
    export_queue = deque(n for n in orders if not os.path.exists(f"tables/{n}/DONE"))
    def pump_exports():
        for n, p in list(exporting.items()):
            if p.poll() is not None:
                del exporting[n]
                if not os.path.exists(f"tables/{n}/DONE"):
                    status(f"export of order {n} failed (rc {p.returncode})")
        while export_queue and len(exporting) < args.exporters and time.time() < deadline:
            n = export_queue.popleft()
            d = f"tables/{n}"; os.makedirs(d, exist_ok=True)
            p = subprocess.Popen(["gap", "-q", "-o", "4g"], stdin=subprocess.PIPE, stdout=subprocess.DEVNULL,
                                 stderr=open(f"{d}/export.log", "w"), text=True)
            p.stdin.write(EXPORT_G.format(lo=n, dir=d)); p.stdin.close()
            exporting[n] = p

    running = {}              # Popen -> (n, i, prop, pass, t0, limit)
    def launch(job, pidx):
        n, i, prop = job
        limit = min(passes[pidx], deadline - time.time())
        if limit < 5: return False
        seed = base_seed + 1000 * pidx + 1
        if args.sa_only:
            # DS: the annealing search on even passes, the DFS on odd passes; others: annealing
            prog = args.ds_search if (prop == "DS" and pidx % 2 == 1) else "./search_sa"
        else:
            prog = "./search_plex" if pidx % 2 == 0 else "./search_sa"
        p = subprocess.Popen([prog, f"tables/{n}/{n}_{i}.txt", str(n), str(i), prop, str(limit), str(seed)],
                             stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        running[p] = (n, i, prop, pidx, time.time(), limit)
        return True

    def reap(block=False):
        done_any = False
        for p in list(running):
            if p.poll() is None:
                n, i, prop, pidx, t0, limit = running[p]
                if time.time() > t0 + limit + 30 or time.time() > deadline + 10:
                    p.kill(); p.wait()
                else:
                    continue
            n, i, prop, pidx, t0, limit = running.pop(p)
            out = p.stdout.read(); p.stdout.close()
            ok = out.startswith("FOUND")
            if ok:
                certs.write(out if out.endswith("\n") else out + "\n"); certs.flush(); os.fsync(certs.fileno())
                solved.add((n, i, prop))
            else:
                if pidx + 1 < len(passes): pending[pidx + 1].append((n, i, prop))
                elif not args.drop_after_last_pass: pending[pidx].append((n, i, prop))
            attempts.write(f"{n}\t{i}\t{prop}\t{pidx}\t{time.time()-t0:.1f}\t{'FOUND' if ok else 'NONE'}\n"); attempts.flush()
            done_any = True
        return done_any

    pending = [deque() for _ in passes]   # pending[k]: jobs waiting for pass k
    queued = set()
    if args.retry_first and os.path.exists("attempts.tsv"):
        import random
        tried = set()
        for line in open("attempts.tsv"):
            w = line.split("\t")
            if len(w) >= 6: tried.add((int(w[0]), int(w[1]), w[2]))
        retry = sorted(j for j in tried if j not in solved and j[0] in nr)
        random.Random(base_seed).shuffle(retry)
        pending[0].extend(retry); queued.update(retry)
        status(f"retrying {len(retry)} earlier unsolved cases first, in random order")
    next_order = 0
    last_report = 0
    try:
        while time.time() < deadline:
            pump_exports()
            reap()
            # feed jobs of orders whose tables are ready (in order; a later order waits for earlier exports)
            while next_order < len(orders) and os.path.exists(f"tables/{orders[next_order]}/DONE") and len(pending[0]) < 4 * args.workers \
                    and not (args.last_after_retries and orders[next_order] in last and (any(pending) or running)):
                n = orders[next_order]
                for i in range(1, nr[n] + 1):
                    for prop in PROPS:
                        if (n, i, prop) not in solved and (n, i, prop) not in queued: pending[0].append((n, i, prop))
                next_order += 1
            while len(running) < args.workers:
                k = next((k for k in range(len(passes)) if pending[k]), None)
                # longer passes start only when nothing earlier is waiting or still to come
                if k is None: break
                if k > 0 and pending[0]: break
                job = pending[k].popleft()
                if job in solved: continue
                if not launch(job, k): break
            if not running and not any(pending) and next_order >= len(orders):
                status("all jobs finished"); break
            if time.time() - last_report > 300:
                last_report = time.time()
                cur = orders[min(next_order, len(orders) - 1)]
                status(f"solved {len(solved)}, running {len(running)}, waiting {[len(q) for q in pending]}, "
                       f"queued up to order {cur}, exporting {sorted(exporting)}")
            time.sleep(0.02)
    except KeyboardInterrupt:
        status("interrupted")
    for p in running: p.kill()
    for p in exporting.values(): p.kill()
    time.sleep(1); reap()
    # summary: orders fully solved
    complete = [n for n in orders if all((n, i, pr) in solved for i in range(1, nr[n] + 1) for pr in PROPS)]
    status(f"stop: {len(solved)} certificates; orders with all groups and all four properties: "
           f"{','.join(map(str, sorted(complete)))}")
    unsolved = [(n, i, pr) for n in orders[:next_order] for i in range(1, nr[n] + 1) for pr in PROPS if (n, i, pr) not in solved]
    with open("unsolved_attempted.txt", "w") as f:
        for u in unsolved: f.write("%d %d %s\n" % u)
    if not args.no_verify:
        # Every certificate is checked by the separate verifier; the run's own output is only a candidate.
        r = subprocess.run([sys.executable, "verify_py.py", "tables", "--", "certs.txt"], capture_output=True, text=True)
        status("verify_py.py on certs.txt: " + (r.stdout.strip().splitlines() or ["no output"])[-1] + f" (exit {r.returncode})")

if __name__ == "__main__":
    main()
