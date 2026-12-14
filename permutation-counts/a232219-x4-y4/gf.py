# Method 1 (AI-generated): a(n) = #{(x,y) in S_n^2 : x^4 = y^4} / n!
#   = sum over cycle types p of n of r(p)^2 / z_p,
# where r(p) = number of 4th roots of a permutation of type p and z_p = |centralizer|.
# r factorises over cycle lengths m: an L-cycle of a root x becomes, in x^4,
# gcd(L,4) cycles of length L/gcd(L,4). So c cycles of length m in g are grouped
# into blocks of size d with gcd(d*m,4) = d (d in {1,2,4} for odd m, d = 4 for even m),
# and a block of d m-cycles can be merged into one dm-cycle in m^(d-1) (d-1)! ways.
# Hence a(n) = [t^n] prod_m sum_c R_m(c)^2 t^(mc) / (m^c c!), with exact rationals.
import sys
from fractions import Fraction
from math import factorial, comb

def roots_of_m_cycles(c, m):
    ds = [1, 2, 4] if m % 2 else [4]
    f = [1] + [0] * c
    for k in range(1, c + 1):   # block containing the k-th cycle has size d
        f[k] = sum(comb(k - 1, d - 1) * factorial(d - 1) * m ** (d - 1) * f[k - d]
                   for d in ds if d <= k)
    return f[c]

def terms(nmax):
    poly = [Fraction(0)] * (nmax + 1); poly[0] = Fraction(1)
    for m in range(1, nmax + 1):
        fac = {m * c: Fraction(roots_of_m_cycles(c, m) ** 2, m ** c * factorial(c))
               for c in range(nmax // m + 1)}
        new = [Fraction(0)] * (nmax + 1)
        for i, p in enumerate(poly):
            if p:
                for j, v in fac.items():
                    if i + j <= nmax and v: new[i + j] += p * v
        poly = new
    out = []
    for v in poly:
        assert v.denominator == 1, v
        out.append(int(v))
    return out

if __name__ == "__main__":
    nmax = int(sys.argv[1]) if len(sys.argv) > 1 else 100
    for n, v in enumerate(terms(nmax)):
        if n >= 1: print(n, v)
