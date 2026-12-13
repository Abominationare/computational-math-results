#!/usr/bin/env python3
"""Z_3 product (Kim 2026, Thm 2.1 with q=3; the Blankenship-Cummings-Taranchuk recurrence):
an s-colouring beta of {0..n-1} with no mono 3-AP -> an r-colouring of {0..3n-1}, r >= ceil(3s/2).
Colour c is allowed on residues Z_3 minus {c mod 3}; residue u uses the colours c with c mod 3 != u, in order.
usage: product.py infile r  -> letters on stdout"""
import sys
def read(fn):
    L = open(fn).read().split('\n')
    L = [l.strip() for l in L if l.strip()]
    if len(L) >= 2 and len(L[0].split()) > 2 and len(L[1].split()) == 1:   # Ding format
        return [int(ch, 36) for ch in L[1]]
    toks = ' '.join(L).split()
    if len(toks) > 1: return [int(x) for x in toks]                        # whitespace ints
    s = toks[0]; return [ord(ch) - 97 for ch in s]                          # letters a..
beta = read(sys.argv[1]); r = int(sys.argv[2]); s = max(beta) + 1
pal = {u: [c for c in range(r) if c % 3 != u] for u in range(3)}
assert all(len(pal[u]) >= s for u in range(3)), (r, s)
col = [pal[u][beta[t]] for t in range(len(beta)) for u in range(3)]
print(''.join(chr(97 + c) for c in col))
