"""Upper bound on the growth rate of words avoiding x.sigma(x), |x|>=m (sigma letterwise
permutation, no reversal): the language is contained in the regular language that only
forbids m <= |x| <= M. Its growth rate is the spectral radius of the trimmed minimal DFA
matrix A. Certified upper bound by Collatz-Wielandt: for v > 0, rho(A) <= max_i (Av)_i/v_i,
evaluated in exact rational arithmetic."""
import sys, numpy as np, scipy.sparse as sp, scipy.sparse.linalg as sla
from fractions import Fraction
from autom import patterns, minimal_patterns, ac_dfa, minimise
k, m, M = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]); perm = tuple(map(int, sys.argv[4].split(',')))
pats = minimal_patterns(patterns(k, (False, perm), m, M)) if M <= 7 else None
if pats is None:
    # cheaper redundancy removal: keep x.sigma(x) only if x.sigma(x) has no shorter twisted
    # repeat inside it (checked directly)
    pats = []
    for p in patterns(k, (False, perm), m, M):
        n = len(p); red = False
        for i in range(n):
            for L in range(m, (n - i)//2 + 1):
                if (i, L) == (0, n//2): continue
                if all(p[i+L+j] == perm[p[i+j]] for j in range(L)): red = True; break
            if red: break
        if not red: pats.append(p)
d, s = ac_dfa(k, pats)
md, ms = minimise(d, s)
n = len(md)
rows, cols = [], []
for a in range(n):
    for b in md[a]:
        if b >= 0: rows.append(a); cols.append(b)
A = sp.csr_matrix((np.ones(len(rows)), (rows, cols)), shape=(n, n))
# Spectral radius = max over strongly connected components. For each nontrivial SCC
# take a numerical Perron vector v > 0 and evaluate max_i (A v)_i / v_i exactly
# (Collatz-Wielandt), which is a certified upper bound for that component.
from scipy.sparse.csgraph import connected_components
nc, lab = connected_components(A, directed=True, connection='strong')
best = Fraction(0)
import collections
members = collections.defaultdict(list)
for i, c in enumerate(lab): members[c].append(i)
for c, idx in members.items():
    if len(idx) == 1:
        a = idx[0]
        if any(b == a for b in md[a]): best = max(best, Fraction(sum(1 for b in md[a] if b == a)))
        continue
    pos = {a: j for j, a in enumerate(idx)}
    sub = A[idx][:, idx]
    if len(idx) < 400:
        w, V = np.linalg.eig(sub.toarray()); j = np.argmax(w.real); v = np.abs(V[:, j].real)
    else:
        w, V = sla.eigs(sub.astype(float), k=1, which='LR', tol=1e-14, maxiter=100000); v = np.abs(V[:, 0].real)
    v = v / v.max()
    if v.min() <= 0: v = np.maximum(v, 1e-300)
    F = [Fraction(float(x)) for x in v]
    for a in idx:
        tot = sum((F[pos[b]] for b in md[a] if b >= 0 and b in pos), Fraction(0))
        r = tot / F[pos[a]]
        if r > best: best = r
print(k, m, M, ''.join(map(str, perm)), 'patterns', len(pats), 'states', n, 'sccs', sum(1 for i in members.values() if len(i) > 1), 'upper', '%d/10^9' % -(-best.numerator*10**9 // best.denominator), flush=True)
