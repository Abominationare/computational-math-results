#!/usr/bin/env python3
"""Independent checker for Javaheri k-frames (arXiv:2208.14334 v5, Definition 4.8).
A k-frame is a circular sequence z_0..z_{2N-1}, N = 2^(k+1), of elements of (Z2)^k
(encoded as integers 0..2^k-1, addition = XOR) such that
 (F1) every element occurs exactly twice among z_i, i = 0,3 (mod 4);
 (F2) every element occurs exactly twice among z_i, i = 1,2 (mod 4);
 (F3) s_q = z_{2q}+z_{2q+1} pairwise distinct over even q, and over odd q (0<=q<N);
 (F4) every element occurs exactly twice among z_{2q-1}+z_{2q}, q in Z_N (indices mod 2N).
Usage: verify_frame.py k file   (file: whitespace-separated integers)"""
import sys
from collections import Counter

def check(k, z):
    E = 2 ** k
    N = 2 ** (k + 1)
    errs = []
    if len(z) != 2 * N:
        return ["length %d, expected %d" % (len(z), 2 * N)]
    if any(not (0 <= x < E) for x in z):
        return ["entry out of range"]
    every_twice = Counter({v: 2 for v in range(E)})
    every_once = Counter({v: 1 for v in range(E)})
    if Counter(z[i] for i in range(2 * N) if i % 4 in (0, 3)) != every_twice:
        errs.append("F1")
    if Counter(z[i] for i in range(2 * N) if i % 4 in (1, 2)) != every_twice:
        errs.append("F2")
    s = [z[2 * q] ^ z[2 * q + 1] for q in range(N)]
    if Counter(s[0::2]) != every_once or Counter(s[1::2]) != every_once:
        errs.append("F3")
    junction = [z[(2 * q - 1) % (2 * N)] ^ z[2 * q] for q in range(N)]
    if Counter(junction) != every_twice:
        errs.append("F4")
    return errs

if __name__ == "__main__":
    k = int(sys.argv[1])
    z = [int(t) for t in open(sys.argv[2]).read().split()]
    e = check(k, z)
    print("k=%d len=%d: %s" % (k, len(z), "OK, satisfies F1-F4" if not e else "FAILS " + ",".join(e)))
    sys.exit(1 if e else 0)
