#!/usr/bin/env python3
"""Search for periodic r-colourings of Z_P, P = m*p (p prime, gcd(m,p)=1), of the form
     c(x) = pi[x mod m][chi(x mod p)],   chi(0)=0, chi(g^e)=1+(e mod s),
with the translation symmetry pi[a+t][j] = sigma(pi[a][j]), sigma = k disjoint o-cycles (o = m/gcd(m,t)).
A table with no monochromatic 3-AP mod P gives a valid colouring of {1..2P}, so W(r,3) > 2P.
This is the cell framework of Lodha (Zenodo 10.5281/zenodo.25082920), re-implemented here.
usage: cellsat.py r m p s t ncyc [conflict_budget]   -> prints SAT/UNSAT/UNKNOWN and writes the colouring"""
import sys, json, time
from math import gcd
from pysat.solvers import Cadical153

def prim_root(p):
    fs, n, q = [], p - 1, 2
    while q * q <= n:
        if n % q == 0:
            fs.append(q)
            while n % q == 0: n //= q
        q += 1
    if n > 1: fs.append(n)
    for g in range(2, p):
        if all(pow(g, (p - 1) // f, p) != 1 for f in fs): return g

def chi_table(p, s, g):
    chi = [0] * p
    x = 1
    for e in range(p - 1):
        chi[x] = 1 + (e % s); x = x * g % p
    return chi

def patterns(p, s, chi, g):
    T = set((j, j, j) for j in range(s + 1))          # d2 = 0
    for k in range(s):                                   # d2 = g^k, k < s covers all cosets
        d = pow(g, k, p)
        for b in range(p):
            T.add((chi[b], chi[(b + d) % p], chi[(b + 2 * d) % p]))
    return T

def build(r, m, p, s, t, ncyc):
    g0 = gcd(m, t); o = m // g0
    assert ncyc * o <= r
    R = ncyc * o                                         # colours actually usable (Lemma: only full o-cycles)
    sig = lambda c, e: (c // o) * o + (c % o + e) % o    # sigma^e on colour c
    rep = {}
    for a0 in range(g0):
        for e in range(o): rep[(a0 + e * t) % m] = (a0, e)
    J = s + 1
    var = lambda a0, j, k: (a0 * J + j) * R + k + 1
    g = prim_root(p); chi = chi_table(p, s, g); T = patterns(p, s, chi, g)
    cells_sets = set()
    for (j1, j2, j3) in T:
        same = (j1 == j2 == j3)
        for a in range(m):
            for d1 in range(m):
                if same and d1 == 0 and (j1, j2, j3) in [(j, j, j) for j in range(J)]:
                    # d1 = 0 and pattern constant: arises only from d2 != 0 if present in T via d2 != 0;
                    # handled below by checking whether it came from d2 != 0
                    continue
                cells_sets.add(frozenset(((a, j1), ((a + d1) % m, j2), ((a + 2 * d1) % m, j3))))
    # constant patterns with d1 = 0 are fatal only if they occur with d2 != 0
    for k in range(s):
        d = pow(g, k, p)
        for b in range(p):
            if chi[b] == chi[(b + d) % p] == chi[(b + 2 * d) % p]:
                return None, None, None   # single cell repeated: unsatisfiable
    clauses = []
    for j in range(J):
        for a0 in range(g0):
            clauses.append([var(a0, j, k) for k in range(R)])
            for k in range(R):
                for k2 in range(k + 1, R): clauses.append([-var(a0, j, k), -var(a0, j, k2)])
    def lit(a, j, k):
        a0, e = rep[a]; return var(a0, j, sig(k, -e))
    seen = set()
    for cs in cells_sets:
        for k in range(R):
            cl = tuple(sorted(set(-lit(a, j, k) for (a, j) in cs)))
            if cl not in seen: seen.add(cl); clauses.append(list(cl))
    clauses.append([var(0, 0, 0)])
    meta = dict(r=r, m=m, p=p, s=s, t=t, ncyc=ncyc, o=o, g=g, R=R)
    def decode(model):
        M = set(l for l in model if l > 0)
        free = {(a0, j): next(k for k in range(R) if var(a0, j, k) in M) for a0 in range(g0) for j in range(J)}
        table = [[sig(free[(rep[a][0], j)], rep[a][1]) for j in range(J)] for a in range(m)]
        P = m * p
        line = [table[x % m][chi[x % p]] for x in range(1, 2 * P + 1)]
        return table, line
    return clauses, decode, meta

def run(r, m, p, s, t, ncyc, budget=10**6):
    clauses, decode, meta = build(r, m, p, s, t, ncyc)
    if clauses is None: return "TRIV", None, None
    S = Cadical153(bootstrap_with=clauses)
    S.conf_budget(budget)
    res = S.solve_limited()
    if res is True:
        table, line = decode(S.get_model()); return "SAT", (table, line), meta
    return ("UNSAT" if res is False else "UNKNOWN"), None, meta

if __name__ == "__main__":
    a = list(map(int, sys.argv[1:7])); budget = int(sys.argv[7]) if len(sys.argv) > 7 else 10**6
    t0 = time.time(); st, sol, meta = run(*a, budget=budget)
    print(st, a, f"{time.time()-t0:.1f}s", flush=True)
    if sol:
        table, line = sol
        fn = f"sol_r{a[0]}_N{len(line)}_m{a[1]}_p{a[2]}_s{a[3]}_t{a[4]}.json"
        json.dump(dict(meta, table=table, N=len(line), colouring=''.join(chr(97 + c) if c < 26 else chr(65 + c - 26) for c in line)), open(fn, "w"))
        print("wrote", fn)
