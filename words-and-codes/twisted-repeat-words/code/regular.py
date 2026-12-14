"""Exact counts and proved recurrences for words avoiding x.sigma(x), |x|>=m,
sigma an antimorphism (reversal composed with a letter permutation).
Nesting: if x.sigma(x) is a factor with |x|=L>m, its central factor of length 2(L-1)
is x'.sigma(x') with x' = x minus its first letter; so avoiding |x|>=m is the same
as avoiding |x|=m exactly: a finite set of forbidden factors."""
import sys, json, sympy
from autom import *

def run(k, perm, m, extra=40):
    tw = (True, tuple(perm))
    pats = minimal_patterns(patterns(k, tw, m, m))
    d, s = ac_dfa(k, pats)
    md, ms = minimise(d, s)
    M = len(md)
    # enough terms: BM needs 2M, proof check needs L+M; L <= M+? (nilpotent part) -> use 2M+extra+...
    N = 2*M + 2*m + extra
    seq = counts(md, ms, N)
    c = find_recurrence(seq, M)
    assert verify_recurrence(seq, c), "recurrence fails"
    L = len(c)
    assert N + 1 >= L + M, "not enough terms for proof"
    x = sympy.symbols('x')
    Q = 1 - sum(ci*x**(i+1) for i, ci in enumerate(c))
    P = sympy.expand(sum(seq[n]*x**n for n in range(L+1)) * Q)
    P = sympy.Poly(P, x).truncate if False else sympy.Poly(sum(sympy.Poly(P,x).coeff_monomial(x**j)*x**j for j in range(L)), x)
    g = sympy.gcd(sympy.Poly(Q, x), P)
    Pn = sympy.Poly(sympy.quo(P, g), x); Qn = sympy.Poly(sympy.quo(sympy.Poly(Q,x), g), x)
    # growth: largest root of reversed denominator
    import numpy as np
    rho = perron(md)
    return dict(k=k, perm=list(perm), m=m, dfa_states=M, recurrence_order=L, coeffs=c,
                num=str(Pn.as_expr()), den=str(Qn.as_expr()), growth=rho,
                terms=seq[:61], nterms_checked=N+1)

if __name__ == '__main__':
    k, m = int(sys.argv[1]), int(sys.argv[2]); perm = tuple(map(int, sys.argv[3].split(',')))
    r = run(k, perm, m)
    print(json.dumps(r))
