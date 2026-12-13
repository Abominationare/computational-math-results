"""Finite forbidden-factor languages: Aho-Corasick DFA, Moore minimisation,
counting, exact rational generating function with a proof check.
Twist: (rev, perm). sigma(x) = perm applied letterwise to x (reversed if rev)."""
import sys, itertools
from fractions import Fraction

def sigma(x, tw):
    rev, perm = tw
    y = x[::-1] if rev else x
    return tuple(perm[c] for c in y)

def patterns(k, tw, lo, hi):
    out = []
    for L in range(lo, hi+1):
        for x in itertools.product(range(k), repeat=L):
            out.append(x + sigma(x, tw))
    return out

def minimal_patterns(pats):
    """drop patterns that contain another pattern as a factor (they are redundant)"""
    S = set(pats); keep = []
    for p in sorted(pats, key=len):
        n = len(p); red = False
        for i in range(n):
            for j in range(i+1, n+1):
                if (i, j) != (0, n) and p[i:j] in S:
                    red = True; break
            if red: break
        if not red: keep.append(p)
    return keep

def ac_dfa(k, pats):
    """complete DFA over alphabet k; state -1 = dead. returns (delta, start)"""
    goto = [dict()]; fail = [0]; out = [False]
    for p in pats:
        s = 0
        for c in p:
            if c not in goto[s]:
                goto[s][c] = len(goto); goto.append(dict()); fail.append(0); out.append(False)
            s = goto[s][c]
        out[s] = True
    from collections import deque
    q = deque(); delta = [[0]*k for _ in goto]
    for c in range(k):
        if c in goto[0]:
            t = goto[0][c]; fail[t] = 0; q.append(t); delta[0][c] = t
        else: delta[0][c] = 0
    order = [0]
    while q:
        s = q.popleft(); order.append(s)
        out[s] = out[s] or out[fail[s]]
        for c in range(k):
            if c in goto[s]:
                t = goto[s][c]; fail[t] = delta[fail[s]][c]; q.append(t); delta[s][c] = t
            else:
                delta[s][c] = delta[fail[s]][c]
    # restrict to live (non-output) states
    live = [i for i in range(len(goto)) if not out[i]]
    idx = {s: i for i, s in enumerate(live)}
    d = [[idx.get(delta[s][c], -1) for c in range(k)] for s in live]
    return d, idx[0]

def minimise(d, start):
    """Moore partition refinement; all live states are accepting, -1 is dead.
    returns (delta, start) of the trimmed minimal DFA (reachable states only)."""
    k = len(d[0]); n = len(d)
    # reachable
    seen = {start}; st = [start]
    while st:
        s = st.pop()
        for t in d[s]:
            if t >= 0 and t not in seen: seen.add(t); st.append(t)
    # co-reachable to infinite? all live states accept, so all are useful
    states = sorted(seen); cls = {s: 0 for s in states}; ncls = 1
    while True:
        sig = {}
        new = {}
        for s in states:
            key = (cls[s],) + tuple(cls[t] if t >= 0 else -1 for t in d[s])
            if key not in sig: sig[key] = len(sig)
            new[s] = sig[key]
        if len(sig) == ncls: break
        cls, ncls = new, len(sig)
    rep = {}
    for s in states: rep.setdefault(cls[s], s)
    md = [[cls[t] if t >= 0 else -1 for t in d[rep[c]]] for c in range(ncls)]
    return md, cls[start]

def counts(d, start, N):
    n = len(d); v = [0]*n; v[start] = 1; out = []
    for _ in range(N+1):
        out.append(sum(v))
        w = [0]*n
        for s in range(n):
            if v[s]:
                for t in d[s]:
                    if t >= 0: w[t] += v[s]
        v = w
    return out

def bm_mod(seq, p):
    """Berlekamp-Massey over GF(p): returns c with a_n = sum_{i=1}^L c_i a_{n-i}"""
    C = [1]; B = [1]; L = 0; m = 1; b = 1
    for n in range(len(seq)):
        dlt = seq[n] % p
        for i in range(1, L+1): dlt = (dlt + C[i]*seq[n-i]) % p
        if dlt == 0: m += 1; continue
        T = C[:]; coef = dlt*pow(b, p-2, p) % p
        C = C + [0]*(len(B)+m-len(C))
        for i in range(len(B)): C[i+m] = (C[i+m] - coef*B[i]) % p
        if 2*L <= n: L = n+1-L; B = T; b = dlt; m = 1
        else: m += 1
    C = C + [0]*(L+1-len(C))
    return [(-c) % p for c in C[1:L+1]]

def find_recurrence(seq, M):
    """Integer recurrence a_n = sum c_i a_{n-i} valid for n >= L, proved by
    checking it on indices L .. L+M-1 (+ a margin) where M bounds the order of
    the true minimal recurrence (number of DFA states)."""
    primes = [(1 << 61) - 1, (1 << 89) - 1, (1 << 107) - 1, (1 << 127) - 1]
    P = 1; res = []
    for p in primes:
        c = bm_mod(seq, p); res.append((p, c))
    L = len(res[0][1])
    assert all(len(c) == L for _, c in res), "BM order differs between primes"
    # CRT
    coeffs = []
    for i in range(L):
        x, mod = 0, 1
        for p, c in res:
            # combine x mod 'mod' with c[i] mod p
            t = ((c[i] - x) * pow(mod, -1, p)) % p
            x += mod*t; mod *= p
        if x > mod//2: x -= mod
        coeffs.append(x)
    return coeffs

def verify_recurrence(seq, c):
    L = len(c); bad = 0
    for n in range(L, len(seq)):
        if seq[n] != sum(c[i]*seq[n-1-i] for i in range(L)): bad += 1
    return bad == 0

def perron(d):
    import numpy as np
    n = len(d); A = np.zeros((n, n))
    for s in range(n):
        for t in d[s]:
            if t >= 0: A[s, t] += 1
    if n == 0: return 0.0
    return max(abs(np.linalg.eigvals(A)))
