#!/usr/bin/env python3
"""Explicit DR-sequencing of the dicyclic group Dic_{4m}, m odd >= 3 (Javaheri, arXiv:2511.19285 v2, Question 3.10).
Elements a^i b^e are pairs (i, e), i mod 2m, e in {0,1}; Dic_{4m} = <a,b | a^{2m}=1, b^2=a^m, b^-1 a b = a^-1>.
Steps: (1) a terrace of D_{2m} whose first quotient is a reflection; (2) lift it to a symmetric sequencing of Dic_{4m}
with b_1 in the coset <a>b and b_{N-1} = a^m; (3) the doubling of Lemma 3.8 / Cor. 3.9 of the paper."""
import sys

def mul(x, y, m):
    (i, e), (j, f) = x, y
    if e == 0: return ((i + j) % (2*m), f)
    if f == 0: return ((i - j) % (2*m), 1)
    return ((i - j + m) % (2*m), 0)

def inv(x, m):
    i, e = x
    return ((-i) % (2*m), 0) if e == 0 else ((i + m) % (2*m), 1)

def terrace(m):
    """D_{2m} elements (x, eps): rotation r^x (eps=0) or reflection (eps=1); (x,1)(y,d)=(x-y,1+d).
    R(0), F(X_1), F(Y_1), R(x_1), R(y_1), ..., F(X_k), F(Y_k), R(x_k), R(y_k), F(X_{k+1})
    with k=(m-1)/2, x_p = p, y_p = -p, X_q = -2(q-1), Y_p = 2p."""
    k = (m - 1) // 2
    t = [(0, 0)]
    for p in range(1, k + 1):
        t += [((-2*(p-1)) % m, 1), ((2*p) % m, 1), (p % m, 0), ((-p) % m, 0)]
    t.append(((-2*k) % m, 1))
    return t

def dmul(x, y, m):
    (i, e), (j, f) = x, y
    return ((i + j) % m, f) if e == 0 else ((i - j) % m, 1 - f)

def dinv(x, m):
    return ((-x[0]) % m, 0) if x[1] == 0 else x

def crt(x, parity, m):
    """the exponent in Z_{2m} congruent to x mod m with the given parity"""
    return x if x % 2 == parity else x + m

def dr_sequence(m):
    t = terrace(m)
    n = 2 * m
    assert len(t) == n
    # quotients in D_{2m}, with the type of step (RR stay, FF stay, or type change)
    c = []
    for s in range(1, n):
        q = dmul(dinv(t[s-1], m), t[s], m)
        if q[1] == 1:   c.append((crt(q[0], 0, m), 1))            # reflection quotient: even exponent
        elif t[s][1] == 0: c.append((crt(q[0], 0, m), 0))         # R -> R stay: even exponent
        else:           c.append((crt(q[0], 1, m), 0))            # F -> F stay: odd exponent
    z = (m, 0)
    full = c + [z] + [inv(x, m) for x in reversed(c)]             # symmetric sequencing, N-1 = 4m-1 quotients
    b = [(0, 0)]
    for x in full: b.append(mul(b[-1], x, m))
    N = 4 * m
    assert len(b) == N and b[-1] == z and b[1][1] == 1
    phi = lambda x: mul(x, z, m) if x[1] == 1 else x
    return b[1:] + [phi(x) for x in b[1:]]

if __name__ == '__main__':
    for m in map(int, sys.argv[1:]):
        g = dr_sequence(m)
        print(m, ' '.join(f'{i}{"*" if e else ""}' for i, e in g))
