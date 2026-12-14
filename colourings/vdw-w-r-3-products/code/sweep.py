#!/usr/bin/env python3
"""Sweep cellsat configurations for one r over a window of periods P.
usage: sweep.py r Pmin Pmax [mmax smin smax budget minR]"""
import sys, json, time, os
from math import gcd
from multiprocessing import Pool
from cellsat import run, prim_root, chi_table

def isp(n): return n > 1 and all(n % q for q in range(2, int(n ** .5) + 1))

def fatal(p, s):
    g = prim_root(p); chi = chi_table(p, s, g)
    for k in range(s):
        d = pow(g, k, p)
        for b in range(1, p):
            if chi[b] == chi[(b + d) % p] == chi[(b + 2 * d) % p]: return True
    return False

def task(c):
    r, m, p, s, t, ncyc, budget = c
    t0 = time.time()
    try: st, sol, meta = run(r, m, p, s, t, ncyc, budget)
    except Exception as e: st, sol = "ERR " + repr(e), None
    out = None
    if sol:
        table, line = sol
        out = f"sol_r{r}_N{len(line)}_R{ncyc*(m//t)}_m{m}_p{p}_s{s}_t{t}.json"
        json.dump(dict(meta, table=table, N=len(line), colouring=line), open(os.path.join("sols", out), "w"))
    return c, st, time.time() - t0, out

if __name__ == "__main__":
    r, Pmin, Pmax = map(int, sys.argv[1:4])
    mmax = int(sys.argv[4]) if len(sys.argv) > 4 else 24
    smin = int(sys.argv[5]) if len(sys.argv) > 5 else 6
    smax = int(sys.argv[6]) if len(sys.argv) > 6 else 30
    budget = int(sys.argv[7]) if len(sys.argv) > 7 else 300000
    minR = int(sys.argv[8]) if len(sys.argv) > 8 else r
    os.makedirs("sols", exist_ok=True)
    fat = {}
    cfgs = []
    for m in range(2, mmax + 1):
        for p in range(5, Pmax // m + 1):
            P = m * p
            if P < Pmin or not isp(p) or m % p == 0: continue
            for s in range(smin, smax + 1):
                if (p - 1) % s: continue
                if (p, s) not in fat: fat[(p, s)] = fatal(p, s)
                if fat[(p, s)]: continue
                for t in range(1, m):
                    if m % t: continue
                    o = m // t
                    if o < 2: continue
                    ncyc = r // o
                    if ncyc * o < minR: continue
                    if (s + 1) ** 3 * m * m * ncyc * o > 6e7: continue
                    cfgs.append((P, (r, m, p, s, t, ncyc, budget)))
    cfgs.sort()
    print(f"r={r} {len(cfgs)} configs", flush=True)
    with Pool(4) as pool:
        for c, st, dt, out in pool.imap_unordered(task, [c for _, c in cfgs]):
            r_, m, p, s, t, ncyc, _ = c
            print(f"P={m*p} N={2*m*p} m={m} p={p} s={s} t={t} ncyc={ncyc}: {st} {dt:.1f}s {out or ''}", flush=True)
