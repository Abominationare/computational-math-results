#!/usr/bin/env python3
"""Second verifier (Python, no GAP). Reads the exported Cayley tables, checks that each
table used is a group (identity, inverses, associativity), then checks every certificate
against Javaheri's Definition 1.1 (arXiv:2511.19285 v2). Usage: verify_py.py tables... -- certs..."""
import sys
from collections import Counter
args = sys.argv[1:]; k = args.index('--'); tabfiles, certfiles = args[:k], args[k+1:]
need = set()
certs = []
for cf in certfiles:
    for line in open(cf):
        w = line.split()
        if not w: continue
        if w[0] != 'FOUND': sys.exit('not a certificate: ' + line)
        certs.append((int(w[1]), int(w[2]), w[3], int(w[4]), list(map(int, w[5:]))))
        need.add((int(w[1]), int(w[2])))
tables = {}
import os, glob
expanded = []
for tf in tabfiles:   # a table file, or a directory tree of per-group files <n>_<i>.txt
    if os.path.isdir(tf):
        for path in sorted(glob.glob(os.path.join(tf, '**', '*_*.txt'), recursive=True)):
            b = os.path.basename(path)[:-4].split('_')
            if len(b) == 2 and b[0].isdigit() and b[1].isdigit() and (int(b[0]), int(b[1])) in need:
                expanded.append(path)
    else: expanded.append(tf)
for tf in expanded:
    with open(tf) as f:
        while True:
            h = f.readline().split()
            if not h: break
            n, i = int(h[1]), int(h[2])
            rows = [list(map(int, f.readline().split())) for _ in range(n)]
            if (n, i) in need: tables[(n, i)] = rows
def check_group(T):
    n = len(T); e = [a for a in range(n) if all(T[a][x] == x == T[x][a] for x in range(n))]
    assert len(e) == 1, 'identity'; e = e[0]
    assert all(sorted(r) == list(range(n)) for r in T), 'latin rows'
    assert all(sorted(T[a][b] for a in range(n)) == list(range(n)) for b in range(n)), 'latin cols'
    try:
        import numpy as np
        M = np.array(T, dtype=np.int32)
        # (ab)c = M[M[a,b], c] and a(bc) = M[a, M[b,c]], all triples at once
        assert np.array_equal(M[M, :], M[:, M]), 'assoc'
    except ImportError:
        assert all(T[T[a][b]][c] == T[a][T[b][c]] for a in range(n) for b in range(n) for c in range(n)), 'assoc'
    inv = [next(b for b in range(n) if T[a][b] == e) for a in range(n)]
    return e, inv
ok = bad = 0
grp = {}
for (n, i), T in tables.items(): grp[(n, i)] = check_group(T)
for n, i, p, L, g in certs:
    T = tables[(n, i)]; e, inv = grp[(n, i)]
    A = set(range(n)) if p in ('DS', 'DH') else set(range(n)) - {e}
    m = len(g)
    if p == 'DS':
        d = [g[0]] + [T[inv[g[t-1]]][g[t]] for t in range(1, m)]
        good = g[0] == e
    elif p == 'DR':
        d = [T[inv[g[t-1]]][g[t]] for t in range(m)]   # t-1 = -1 wraps to g[m-1]
        good = True
    elif p in ('DH', 'DSH'):
        d = [T[g[t-1]][g[t]] for t in range(m)]
        good = True
    else: good = False; d = []
    want = Counter({a: 2 for a in A})
    good = good and L == m == 2 * len(A) and Counter(g) == want and Counter(d) == want
    if good: ok += 1
    else: bad += 1; print('FAIL', n, i, p)
print(f'{ok} ok, {bad} failed, {len(tables)} group tables checked for group axioms')
sys.exit(1 if bad else 0)
