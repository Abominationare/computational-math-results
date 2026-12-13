# Method 2 (AI-generated, written separately from formula.py): sum over conjugacy classes.
# G = G(r,1,n); classes = multisets of coloured cycles (L,e). |C| = r^n n! / prod (rL)^c c!.
# H = {colour sum = 0 mod p, and underlying permutation even if 'even'} is a union of
# G-classes and normal in G, so r^H_a(g) = #{x in H : x^a = g} is constant on G-classes:
#   A_a(C) = sum over classes D in H with D^a = C of |D|,  N_H = sum_C A_a(C) A_b(C) / |C|.
# No root counting is used, only class sizes and the power map on classes.
import sys
from math import gcd, factorial
from fractions import Fraction
from collections import Counter, defaultdict

def partitions(n, maxp=None):
    if maxp is None: maxp = n
    if n == 0: yield (); return
    for q in range(min(n, maxp), 0, -1):
        for rest in partitions(n - q, q): yield (q,) + rest

def coloured_classes(n, r):
    # distribute n among r colours, a partition for each colour
    def rec(col, left):
        if col == r - 1:
            for P in partitions(left): yield [(L, col) for L in P]
            return
        for k in range(left + 1):
            for P in partitions(k):
                for rest in rec(col + 1, left - k): yield [(L, col) for L in P] + rest
    for cl in rec(0, n): yield tuple(sorted(cl))

def class_size(n, r, cl):
    s = r ** n * factorial(n)
    for (L, e), c in Counter(cl).items(): s //= (r * L) ** c * factorial(c)
    return s

def power(cl, a, r):
    out = []
    for L, e in cl:
        g = gcd(L, a); out += [(L // g, (e * (a // g)) % r)] * g
    return tuple(sorted(out))

def in_H(cl, p, even):
    if sum(e for _, e in cl) % p: return False
    if even and sum(L - 1 for L, _ in cl) % 2: return False
    return True

def N(a, b, n, r=1, p=1, even=False):
    cls = list(coloured_classes(n, r)); sz = {c: class_size(n, r, c) for c in cls}
    assert sum(sz.values()) == r ** n * factorial(n)
    A = defaultdict(int); B = defaultdict(int)
    for D in cls:
        if in_H(D, p, even):
            A[power(D, a, r)] += sz[D]; B[power(D, b, r)] += sz[D]
    t = sum(Fraction(A[C] * B[C], sz[C]) for C in A if C in B)
    assert t.denominator == 1; return int(t)

if __name__ == "__main__":
    a, b, nmax = map(int, sys.argv[1:4])
    r = int(sys.argv[4]) if len(sys.argv) > 4 else 1
    p = int(sys.argv[5]) if len(sys.argv) > 5 else 1
    even = len(sys.argv) > 6 and sys.argv[6] == "even"
    print(" ".join(str(N(a, b, n, r, p, even)) for n in range(nmax + 1)))
