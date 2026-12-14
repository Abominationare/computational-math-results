"""Exact check of the m-SSA capacity lower bound for a generating set S of m-mers.

1. S contains exactly one word from every pair {w, rc(w)} with w != rc(w), and no word with w == rc(w).
   Then every walk in the de Bruijn subgraph G_S spells an m-SSA word, so capacity >= log2 rho(G_S).
2. Collatz-Wielandt certificate in exact rational arithmetic: a vector x >= 0, x != 0, with
   A x >= lam * x componentwise proves rho(A) >= lam.
Uses only the Python standard library (fractions); independent of the NumPy search.
"""
import sys
from fractions import Fraction as F
from itertools import product
from math import log2
S = open(sys.argv[1]).read().split()
lam = F(sys.argv[2])
C = dict(zip('ACGT', 'TGCA'))
rc = lambda w: ''.join(C[c] for c in w[::-1])
m = len(S[0])
words = [''.join(p) for p in product('ACGT', repeat=m)]
Sset = set(S)
assert len(Sset) == len(S) and all(len(w) == m for w in S)
for w in words:
    r = rc(w)
    if r == w:
        assert w not in Sset, w
    else:
        assert (w in Sset) != (r in Sset), (w, r)
V = [''.join(p) for p in product('ACGT', repeat=m - 1)]
succ = {v: [w[1:] for w in S if w[:-1] == v] for v in V}
# power iteration in floats only to get a candidate vector; the check below is exact
x = {v: 1.0 for v in V}
for _ in range(5000):
    y = {v: sum(x[u] for u in succ[v]) for v in V}
    s = max(y.values()); x = {v: y[v] / s for v in V}
xq = {v: F(round(x[v] * 10**12), 10**12) for v in V}
assert any(xq.values())
bad = [v for v in V if sum(xq[u] for u in succ[v]) < lam * xq[v]]
print("m =", m, "|S| =", len(S), "set valid: True")
print("certificate A x >= lam x holds:", not bad, "for lam =", lam, "=", float(lam))
print("capacity lower bound log2(lam) =", log2(lam))
sys.exit(1 if bad else 0)
