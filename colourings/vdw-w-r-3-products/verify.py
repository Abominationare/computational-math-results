#!/usr/bin/env python3
"""Independent check (NumPy): for every difference d, compare c[x], c[x+d], c[x+2d] over all x.
Accepts a line of letters a-z (colour = letter - 'a'). usage: verify_np.py file [r]"""
import sys, numpy as np
s = ''.join(ch for ch in open(sys.argv[1]).read() if 'a' <= ch <= 'z')
c = np.frombuffer(s.encode(), dtype=np.uint8); n = len(c)
k = len(set(s))
if len(sys.argv) > 2: assert k <= int(sys.argv[2]), (k, sys.argv[2])
bad = 0; checked = 0
for d in range(1, (n - 1) // 2 + 1):
    a, b, e = c[:n - 2 * d], c[d:n - d], c[2 * d:]
    bad += int(np.count_nonzero((a == b) & (b == e))); checked += n - 2 * d
print(f"length {n} colours {k} progressions checked {checked} monochromatic {bad}")
sys.exit(1 if bad else 0)
