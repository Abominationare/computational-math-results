# Compare the four methods (AI-generated). Usage: python3 compare.py [class-limits scale]
# Method 1 formula.py (all n), method 2 classes.py (n up to CL[g]),
# method 3 brute.c (check/brute.txt), method 4 GAP (check/gap.txt).
import sys, os
from fractions import Fraction
from collections import defaultdict
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from groups import GROUPS, EMAX
import formula, classes
CL = {"S": 45, "A": 45, "B": 22, "D": 22, "G3": 14, "G4": 11}
NF = max(CL.values())

def class_all(n, r, p, even):
    cls = list(classes.coloured_classes(n, r)); sz = {c: classes.class_size(n, r, c) for c in cls}
    A = {a: defaultdict(int) for a in range(1, EMAX + 1)}
    for D in cls:
        if classes.in_H(D, p, even):
            for a in range(1, EMAX + 1): A[a][classes.power(D, a, r)] += sz[D]
    out = {}
    for a in range(1, EMAX + 1):
        for b in range(a, EMAX + 1):
            t = sum(Fraction(v * A[b][C], sz[C]) for C, v in A[a].items() if C in A[b])
            assert t.denominator == 1; out[(a, b)] = int(t)
    return out

def readfile(path):
    d = {}
    key = {v: k for k, v in GROUPS.items()}
    for line in open(path):
        r, p, ev, n, a, b, N = line.split()
        ev = ev in ("1", "true")
        d[(key[(int(r), int(p), ev)], int(n), int(a), int(b))] = int(N)
    return d

F = {}
for g, (r, p, ev) in GROUPS.items():
    for a in range(1, EMAX + 1):
        for b in range(a, EMAX + 1):
            for n, v in enumerate(formula.counts(a, b, NF, r, p, ev)): F[(g, n, a, b)] = v
bad = 0
for name, D in (("brute force", readfile("check/brute.txt")), ("GAP characters", readfile("check/gap.txt"))):
    mism = [k for k, v in D.items() if F[k] != v]
    rng = defaultdict(int)
    for (g, n, a, b) in D: rng[g] = max(rng[g], n)
    print(f"formula vs {name}: {len(D)} values, n <= " + ", ".join(f"{g} {rng[g]}" for g in GROUPS) + f"; mismatches: {len(mism)}")
    bad += len(mism)
cnt = 0; mism = 0
for g, (r, p, ev) in GROUPS.items():
    for n in range(1, CL[g] + 1):
        for (a, b), v in class_all(n, r, p, ev).items():
            cnt += 1
            if F[(g, n, a, b)] != v: mism += 1
print(f"formula vs class sums: {cnt} values, n <= " + ", ".join(f"{g} {CL[g]}" for g in GROUPS) + f"; mismatches: {mism}")
bad += mism
# |H| from formula (a=b=1) against the known orders
from math import factorial
for g, (r, p, ev) in GROUPS.items():
    for n in range(2, NF + 1):
        assert F[(g, n, 1, 1)] == r ** n * factorial(n) // (p * (2 if ev else 1)), (g, n)
print("orders |H| = N(1,1): ok for n = 2..%d" % NF)
sys.exit(1 if bad else 0)
