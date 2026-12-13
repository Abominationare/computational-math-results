# Method 1 (AI-generated): N_H(a,b,n) = #{(x,y) in H^2 : x^a = y^b} via a product formula
# over cycle types.
#
# Groups: G = G(r,1,n) = Z_r wr S_n (r=1: S_n, r=2: B_n signed permutations), and the normal
# subgroups H = {x in G : colour sum of x = 0 mod p (p | r), and, if even=True, the
# underlying permutation of x is even}.  Examples: A_n = (r=1, even), D_n = (r=2, p=2),
# G(r,p,n) = (r, p).
#
# Conjugacy classes of G are multisets of coloured cycles (L, e), L >= 1, e in Z_r.
# (L,e)^a = gcd(L,a) cycles (L/g, e*a/g mod r) with g = gcd(L,a).
# So a block of d cycles of type (m,s) in g = x^a comes from ONE cycle (dm, e) of x iff
# gcd(dm,a) = d and e*(a/d) = s mod r, and for each such e there are (d-1)! (rm)^(d-1)
# such cycles on the given d*m points (ratio of class sizes, see README).
# Hence #{x : x^a = g} factorises over cycle types (m,s) of g; summing r_a(g) r_b(g) over g
# with class sizes |G| / prod (rm)^c c! gives a product formula.  For H, we keep track of
# the sign and colour sum of x and y in the group ring of (Z2 x Zp)^2 and read off the
# component (0,0,0,0) at the end.
import sys
from fractions import Fraction
from math import gcd, factorial, comb
from functools import lru_cache

def block_weights(m, s, a, r, p, track_sign):
    """weights[d] = dict {(sign_parity, colour mod p): count} for merging d cycles of type (m,s)."""
    out = {}
    d = 1
    for d in range(1, 10**9):
        if d > a: break           # gcd(dm,a)=d needs d | a
        if a % d or gcd(d * m, a) != d: continue
        base = factorial(d - 1) * (r * m) ** (d - 1)
        w = {}
        for e in range(r):
            if (e * (a // d) - s) % r == 0:
                key = (((d * m - 1) % 2) if track_sign else 0, e % p)
                w[key] = w.get(key, 0) + base
        if w: out[d] = w
    return out

def conv(u, v, p):  # group ring of Z2 x Zp, dict-based
    o = {}
    for (s1, c1), x in u.items():
        for (s2, c2), y in v.items():
            k = ((s1 + s2) % 2, (c1 + c2) % p)
            o[k] = o.get(k, 0) + x * y
    return o

def roots_vec(c, m, s, a, r, p, track_sign):
    """distribution over (sign, colour) of the a-th roots of c disjoint (m,s)-cycles."""
    W = block_weights(m, s, a, r, p, track_sign)
    f = [{(0, 0): 1}] + [None] * c
    for k in range(1, c + 1):
        acc = {}
        for d, w in W.items():
            if d <= k:
                t = conv(w, f[k - d], p)
                mult = comb(k - 1, d - 1)
                for key, v in t.items(): acc[key] = acc.get(key, 0) + mult * v
        f[k] = acc
    return f[c]

def counts(a, b, nmax, r=1, p=1, even=False):
    """list N_H(a,b,n) for n = 0..nmax."""
    track = even
    simple = (p == 1 and not even)
    # polynomial in t with coefficients in the group ring of (Z2 x Zp)^2 (keys 4-tuples)
    poly = [dict() for _ in range(nmax + 1)]; poly[0] = {(0, 0, 0, 0): Fraction(1)}
    for m in range(1, nmax + 1):
        for s in range(r):
            fac = {}
            for c in range(1, nmax // m + 1):
                ra = roots_vec(c, m, s, a, r, p, track)
                if not ra: continue
                rb = roots_vec(c, m, s, b, r, p, track)
                if not rb: continue
                z = (r * m) ** c * factorial(c)
                v = {}
                for (s1, c1), x in ra.items():
                    for (s2, c2), y in rb.items():
                        v[(s1, c1, s2, c2)] = Fraction(x * y, z)
                fac[m * c] = v
            if not fac: continue
            new = [dict(q) for q in poly]
            for i in range(nmax + 1):
                if not poly[i]: continue
                for j, v in fac.items():
                    if i + j > nmax: break
                    tgt = new[i + j]
                    for k1, x in poly[i].items():
                        for k2, y in v.items():
                            k = ((k1[0] + k2[0]) % 2, (k1[1] + k2[1]) % p,
                                 (k1[2] + k2[2]) % 2, (k1[3] + k2[3]) % p)
                            tgt[k] = tgt.get(k, 0) + x * y
            poly = new
    out = []
    for n in range(nmax + 1):
        v = poly[n].get((0, 0, 0, 0), 0) * r ** n * factorial(n)
        assert v.denominator == 1, (a, b, n, v)
        out.append(int(v))
    return out

def order(nmax, r=1, p=1, even=False):
    return counts(1, 1, nmax, r, p, even)   # x = y  ->  |H|

if __name__ == "__main__":
    a, b, nmax = map(int, sys.argv[1:4])
    r = int(sys.argv[4]) if len(sys.argv) > 4 else 1
    p = int(sys.argv[5]) if len(sys.argv) > 5 else 1
    even = len(sys.argv) > 6 and sys.argv[6] == "even"
    print(" ".join(map(str, counts(a, b, nmax, r, p, even))))
