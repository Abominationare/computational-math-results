# Method 2 (AI-generated), independent of root counting:
# r(g) = #{x : x^4 = g} is a class function with r = sum_lambda nu(lambda) chi^lambda,
# nu(lambda) = (1/n!) sum_x chi^lambda(x^4) = sum_{mu |- n} chi^lambda(mu^[4]) / z_mu,
# where mu^[4] is the cycle type of the 4th power of a permutation of type mu
# (an m-cycle gives gcd(m,4) cycles of length m/gcd(m,4)).
# S_n characters are real, so  #{(x,y): x^4 = y^4} = sum_g r(g)^2 = n! sum_lambda nu(lambda)^2,
# i.e. a(n) = sum_lambda nu(lambda)^2. Characters by the Murnaghan-Nakayama rule.
import sys
from fractions import Fraction
from functools import lru_cache
from math import gcd, factorial
from collections import Counter

def partitions(n, maxp=None):
    if maxp is None: maxp = n
    if n == 0: yield (); return
    for k in range(min(n, maxp), 0, -1):
        for rest in partitions(n - k, k): yield (k,) + rest

def z(mu):
    r = 1
    for m, c in Counter(mu).items(): r *= m ** c * factorial(c)
    return r

def power4(mu):
    out = []
    for m in mu:
        g = gcd(m, 4); out += [m // g] * g
    return tuple(sorted(out, reverse=True))

@lru_cache(maxsize=None)
def chi(lam, mu):
    # Murnaghan-Nakayama via beta-numbers: remove a rim hook of size mu[0]
    if not mu: return 1
    k, rest = mu[0], mu[1:]
    L = len(lam)
    beta = [lam[i] + (L - 1 - i) for i in range(L)]   # distinct, decreasing
    bs = set(beta); total = 0
    for b in beta:
        if b - k >= 0 and (b - k) not in bs:
            sign = (-1) ** sum(1 for c in beta if b - k < c < b)
            nb = sorted([c for c in beta if c != b] + [b - k], reverse=True)
            nl = tuple(x for x in (nb[i] - (L - 1 - i) for i in range(L)) if x > 0)
            total += sign * chi(nl, rest)
    return total

def a(n):
    mus = list(partitions(n))
    weights = [(power4(mu), Fraction(1, z(mu))) for mu in mus]
    s = 0
    for lam in mus:
        nu = sum(chi(lam, p) * w for p, w in weights)
        assert nu.denominator == 1   # generalized Frobenius-Schur count is an integer
        s += int(nu) ** 2
    return s

if __name__ == "__main__":
    nmax = int(sys.argv[1]) if len(sys.argv) > 1 else 18
    for n in range(1, nmax + 1):
        print(n, a(n), flush=True)
