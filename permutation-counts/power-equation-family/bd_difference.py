# B_n / D_n difference (AI-generated). For a odd (any b), the README proves
#   N_D(a,b,n)/|D_n| - N_B(a,b,n)/|B_n| = Delta(n) = (1/|B_n|) * sum_{x^a = y^b in B_n} delta(y),
# delta = product of all signs, and
#   Delta(n) = [t^n] prod_{m>=1} F_m(t) F_m^-(t),
#   F_m(t)  = sum_c A(c) P(c)  t^{mc} / ((2m)^c c!),   F_m^- : same with (-1)^{#blocks} inside P,
# where A(c) = # a-th roots (in B) of c given cycles of length m and fixed sign,
#       P(c) = sum over set partitions of the c cycles into blocks of sizes d with
#              d | b, b/d odd, gcd(dm, b) = d, of prod (d-1)! (2m)^(d-1).
# This script computes Delta(n) from that product (written separately from formula.py)
# and compares it with the tables data/B_normalized.txt and data/D_normalized.txt.
import sys
from fractions import Fraction
from math import gcd, factorial, comb

def setpart(c, sizes, wt, sign):
    f = [Fraction(1)] + [Fraction(0)] * c
    for k in range(1, c + 1):
        f[k] = sum(comb(k - 1, d - 1) * wt(d) * sign * f[k - d] for d in sizes if d <= k)
    return f

def delta_series(a, b, nmax):
    assert a % 2 == 1
    poly = [Fraction(0)] * (nmax + 1); poly[0] = Fraction(1)
    for m in range(1, nmax + 1):
        cmax = nmax // m
        wt = lambda d: factorial(d - 1) * (2 * m) ** (d - 1)
        da = [d for d in range(1, a + 1) if a % d == 0 and gcd(d * m, a) == d]          # a odd: e = s, one choice
        db = [d for d in range(1, b + 1) if b % d == 0 and (b // d) % 2 == 1 and gcd(d * m, b) == d]
        A = setpart(cmax, da, wt, 1)
        Pp = setpart(cmax, db, wt, 1)
        Pm = setpart(cmax, db, wt, -1)       # each block of a negative cycle type carries delta = -1
        for P in (Pp, Pm):                   # cycle types (m, +) and (m, -)
            fac = {m * c: A[c] * P[c] / ((2 * m) ** c * factorial(c)) for c in range(cmax + 1) if A[c] * P[c]}
            new = [Fraction(0)] * (nmax + 1)
            for i, x in enumerate(poly):
                if x:
                    for j, v in fac.items():
                        if i + j <= nmax: new[i + j] += x * v
            poly = new
    for v in poly: assert v.denominator == 1
    return [int(v) for v in poly]

def load(g):
    return {tuple(map(int, l.split(":")[0].split())): list(map(int, l.split(":")[1].split()))
            for l in open(f"data/{g}_normalized.txt") if not l.startswith("#")}

if __name__ == "__main__":
    nmax = int(sys.argv[1]) if len(sys.argv) > 1 else 100
    B, D = load("B"), load("D")
    pairs = [(a, b) for (a, b) in B if a % 2 or b % 2]
    ok = True; nz = {}
    for a, b in pairs:
        aa, bb = (a, b) if a % 2 else (b, a)          # N is symmetric in (a, b)
        dl = delta_series(aa, bb, nmax)
        k = (bb & -bb).bit_length() - 1               # v2(b) = v2(ab)
        for n in range(1, min(nmax, len(B[(a, b)]) - 1) + 1):   # n = 0: |D_0| = |B_0|, identity not valid
            if D[(a, b)][n] - B[(a, b)][n] != dl[n]: ok = False; print("MISMATCH", a, b, n)
        for n in range(1, nmax + 1):
            if dl[n] and n % 2 ** (k + 1): ok = False; print("PATTERN FAILS", a, b, n)
        nz[(a, b)] = [n for n in range(1, nmax + 1) if dl[n] == 0 and n % 2 ** (k + 1) == 0]
    print(f"{len(pairs)} pairs with a or b odd: Delta from the product = D - B in the tables (n <= {min(nmax,100)}): {ok}")
    print(f"Delta(n) = 0 whenever 2^(v2(ab)+1) does not divide n, n <= {nmax}: {ok}")
    print("pairs and n (multiples of 2^(v2(ab)+1)) where nevertheless Delta(n) = 0:")
    for k, v in nz.items():
        if v: print(" ", k, v)
    sys.exit(0 if ok else 1)
