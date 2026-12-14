#!/usr/bin/env python3
"""Chunked, resumable driver for large orders (used for orders 256 to 511, 2026-12-14).

driver.py exports all groups of an order with one GAP process and keeps every table on disk,
which does not scale to order 256 (56,092 groups, about 15 GB of tables). This driver splits
each order into chunks of group ids and gives each chunk to one worker, which:

  1. exports the Cayley tables of its groups with GAP (same format and element numbering as
     driver.py and export.g: element k is AsSSortedList(SmallGroup(n,i))[k+1]);
  2. runs search_plex on every (group, property), with up to --tries attempts (new seed each);
  3. checks the chunk's sequences with the unchanged verifiers: verify_py.py on the exported
     tables, and verify.g (GAP, which rebuilds each group itself and ignores the tables);
  4. if every sequence was found and both verifiers accept all of them, writes the chunk's
     certificate file and a done marker, then deletes the tables.

Resuming: a chunk with a done marker is skipped; inside an unfinished chunk, tables already
written and sequences already found (work/part/<chunk>.txt, flushed per line) are reused. So
stopping the run (Ctrl-C, reboot) loses at most the searches that were running.

Usage: driver_chunks.py --orders 257-511 --exclude 384,512 --workers 26 [--chunk 200]
Output: work/certs/<n>_<a>_<b>.txt (sequences), work/done/<n>_<a>_<b> (verifier output),
        work/attempts/<n>_<a>_<b>.tsv (n, i, prop, try, seconds, FOUND/NONE).
"""
import argparse, os, re, shutil, subprocess, sys, time
from concurrent.futures import ProcessPoolExecutor, as_completed

PROPS = ["DS", "DR", "DH", "DSH"]
HERE = os.path.dirname(os.path.abspath(__file__))

EXPORT_G = r'''
dir := "{dir}";;
for i in [{a}..{b}] do
  f := Concatenation(dir, "/", String({n}), "_", String(i), ".txt");;
  if not IsExistingFile(f) then
    G := SmallGroup({n},i);; L := AsSSortedList(G);;
    S := SylowSubgroup(G,2);; hp := Size(S)=1 or not IsCyclic(S);;
    out := OutputTextFile(Concatenation(f, ".tmp"), false);;
    SetPrintFormattingStatus(out, false);;
    AppendTo(out, "G ", {n}, " ", i, " ", Position(L,One(G))-1, " ",
      Number([1..{n}], k -> L[k]^-1 = L[k]), " ", IsAbelian(G), " ", hp, " ", {n}, "_", i, "\n");;
    for a in L do
      AppendTo(out, JoinStringsWithSeparator(List(L, b -> String(Position(L,a*b)-1)), " "), "\n");;
    od;;
    CloseStream(out);;
    Exec(Concatenation("mv ", f, ".tmp ", f));;
  fi;
od;;
QUIT;
'''

def parse_orders(spec, exclude):
    out = []
    for part in spec.split(","):
        if "-" in part:
            lo, hi = map(int, part.split("-")); out += range(lo, hi + 1)
        elif part:
            out.append(int(part))
    return [n for n in out if n not in exclude]

def nr_groups(orders):
    script = "for n in [%s] do Print(n, \" \", NrSmallGroups(n), \"\\n\"); od; QUIT;\n" % ",".join(map(str, orders))
    out = subprocess.run(["gap", "-q"], input=script, capture_output=True, text=True, check=True).stdout
    return {int(a): int(b) for a, b in (l.split() for l in out.split("\n") if l.strip())}

def run_chunk(n, a, b, work, limit, tries, seed):
    os.nice(19)
    name = f"{n}_{a}_{b}"
    done = f"{work}/done/{name}"
    if os.path.exists(done):
        return name, "skip", 0.0
    t0 = time.time()
    tab = f"{work}/tab/{name}"; os.makedirs(tab, exist_ok=True)
    # 1. export
    r = subprocess.run(["gap", "-q", "-o", "2g"], input=EXPORT_G.format(n=n, a=a, b=b, dir=tab),
                       capture_output=True, text=True)
    missing = [i for i in range(a, b + 1) if not os.path.exists(f"{tab}/{n}_{i}.txt")]
    if missing:
        return name, f"export failed for {len(missing)} groups: {r.stderr[-300:]}", time.time() - t0
    # 2. search
    part = f"{work}/part/{name}.txt"
    have = set()
    if os.path.exists(part):
        good = []
        for line in open(part):
            w = line.split()
            if len(w) > 5 and w[0] == "FOUND" and line.endswith("\n"):
                have.add((int(w[2]), w[3])); good.append(line)
        with open(part, "w") as f: f.writelines(good)   # drop a half-written last line
    pf = open(part, "a")
    att = open(f"{work}/attempts/{name}.tsv", "a")
    for i in range(a, b + 1):
        for p in PROPS:
            if (i, p) in have: continue
            for k in range(tries):
                s = time.time()
                out = subprocess.run(["./search_plex", f"{tab}/{n}_{i}.txt", str(n), str(i), p, str(limit),
                                      str(seed + 1000 * k)], capture_output=True, text=True,
                                     cwd=work, timeout=limit + 60).stdout
                ok = out.startswith("FOUND")
                att.write(f"{n}\t{i}\t{p}\t{k}\t{time.time()-s:.2f}\t{'FOUND' if ok else 'NONE'}\n"); att.flush()
                if ok:
                    pf.write(out if out.endswith("\n") else out + "\n"); pf.flush()
                    have.add((i, p)); break
    pf.close(); att.close()
    unsolved = [(i, p) for i in range(a, b + 1) for p in PROPS if (i, p) not in have]
    if unsolved:
        return name, f"unsolved {len(unsolved)}: {unsolved[:5]}", time.time() - t0
    # 3. verify with both verifiers
    v1 = subprocess.run([sys.executable, "verify_py.py", tab, "--", part], capture_output=True, text=True, cwd=work)
    v1out = v1.stdout.strip().splitlines()[-1] if v1.stdout.strip() else v1.stderr[-300:]
    v2 = subprocess.run(["gap", "-q", "-o", "2g"], capture_output=True, text=True, cwd=work,
                        input=f'Read("verify.g"); VerifyFile("{part}"); QUIT;\n')
    v2out = v2.stdout.strip().splitlines()[-1] if v2.stdout.strip() else v2.stderr[-300:]
    want = 4 * (b - a + 1)
    ok1 = v1.returncode == 0 and re.match(rf"{want} ok, 0 failed, {b-a+1} group tables", v1out)
    ok2 = re.search(rf": {want} ok, 0 failed$", v2out)
    if not (ok1 and ok2):
        return name, f"VERIFY PROBLEM: py [{v1out}] gap [{v2out}]", time.time() - t0
    # 4. keep the certificates, mark done, drop the tables
    lines = sorted(open(part).readlines(), key=lambda l: (int(l.split()[2]), l.split()[3]))
    with open(f"{work}/certs/{name}.txt", "w") as f: f.writelines(lines)
    with open(done + ".tmp", "w") as f:
        f.write(f"verify_py.py: {v1out}\nverify.g: {v2out}\nseconds: {time.time()-t0:.1f}\n")
    os.replace(done + ".tmp", done)
    os.remove(part)
    shutil.rmtree(tab)
    return name, "ok", time.time() - t0

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--orders", required=True, help="e.g. 257-511 or 256")
    ap.add_argument("--exclude", default="512")
    ap.add_argument("--ids", default=None, help="only these group ids, as lo-hi (for timing samples)")
    ap.add_argument("--chunk", type=int, default=200)
    ap.add_argument("--workers", type=int, default=26)
    ap.add_argument("--limit", type=float, default=60)
    ap.add_argument("--tries", type=int, default=3)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--work", default="work")
    args = ap.parse_args()
    work = os.path.abspath(args.work)
    for d in ("tab", "part", "certs", "done", "attempts"): os.makedirs(f"{work}/{d}", exist_ok=True)
    for f in ("verify_py.py", "verify.g"): shutil.copy(f"{HERE}/{f}", work)
    subprocess.run(["gcc", "-O3", "-march=native", "-o", f"{work}/search_plex", f"{HERE}/search_plex.c"], check=True)
    orders = parse_orders(args.orders, {int(x) for x in args.exclude.split(",") if x})
    nr = nr_groups(orders)
    tasks = []
    for n in orders:
        lo, hi = (map(int, args.ids.split("-")) if args.ids else (1, nr[n]))
        for a in range(lo, min(hi, nr[n]) + 1, args.chunk):
            tasks.append((n, a, min(a + args.chunk - 1, hi, nr[n])))
    log = lambda m: print(time.strftime("%Y-%m-%d %H:%M:%S"), m, flush=True)
    log(f"start: {len(orders)} orders, {sum(b-a+1 for _, a, b in tasks)} groups, {len(tasks)} chunks, "
        f"{sum(os.path.exists(f'{work}/done/{n}_{a}_{b}') for n, a, b in tasks)} chunks already done")
    t0 = time.time(); nok = nbad = 0
    with ProcessPoolExecutor(args.workers) as ex:
        futs = {ex.submit(run_chunk, n, a, b, work, args.limit, args.tries, args.seed): (n, a, b) for n, a, b in tasks}
        for k, fu in enumerate(as_completed(futs), 1):
            try:
                name, st, sec = fu.result()
            except Exception as e:
                name, st, sec = "%d_%d_%d" % futs[fu], f"ERROR {e!r}", 0
            if st in ("ok", "skip"): nok += 1
            else: nbad += 1
            log(f"[{k}/{len(tasks)}] {name}: {st} ({sec:.0f} s); elapsed {(time.time()-t0)/60:.1f} min")
    log(f"finished: {nok} chunks done, {nbad} with problems")

if __name__ == "__main__":
    main()
