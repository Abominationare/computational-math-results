#!/usr/bin/env python3
"""bench.py PROG LIMIT SEED OUT [cases-file] : run PROG on each case, 4 in parallel, log time and result."""
import sys, subprocess, time, concurrent.futures as cf
prog, lim, seed, out = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
cases = [l.split() for l in open(sys.argv[5] if len(sys.argv) > 5 else 'cases.txt') if l.strip()]
def run(c):
    n, i, p = c
    t = time.time()
    r = subprocess.run([prog, f'tables/{n}_{i}.txt', n, i, p, lim, seed], capture_output=True, text=True)
    return c, time.time() - t, r.stdout.strip()
with cf.ThreadPoolExecutor(int(__import__('os').environ.get('PAR', '4'))) as ex, open(out, 'w') as f, open(out + '.certs', 'w') as g:
    for c, dt, so in ex.map(run, cases):
        ok = so.startswith('FOUND')
        f.write(f"{' '.join(c)}\t{dt:.2f}\t{'FOUND' if ok else 'NONE'}\n"); f.flush()
        if ok: g.write(so + '\n'); g.flush()
