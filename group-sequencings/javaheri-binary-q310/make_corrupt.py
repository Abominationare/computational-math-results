#!/usr/bin/env python3
"""Corrupted certificates for testing the verifiers (seed 7): 30 SEQ lines (swap two entries,
duplicate an entry, or rotate) and 20 DR lines (swap two unequal entries). AI-generated (Claude)."""
import random, sys
random.seed(7)
L = [l.split() for l in open(sys.argv[1])]
out = []
for k in range(30):
    w = list(random.choice(L)); h = w[:4]; b = w[4:]
    if k % 3 == 0:
        i, j = random.sample(range(len(b)), 2); b[i], b[j] = b[j], b[i]
    elif k % 3 == 1:
        i, j = random.sample(range(len(b)), 2); b[i] = b[j]
    else:
        b = [b[-1]] + b[:-1]
    out.append(' '.join(h + b))
open('seq_corrupt.txt', 'w').write('\n'.join(out) + '\n')
D = [l.split() for l in open(sys.argv[2])]
out = []
for k in range(20):
    w = list(random.choice(D)); h = w[:5]; g = w[5:]
    i, j = random.sample(range(len(g)), 2)
    while g[i] == g[j]: i, j = random.sample(range(len(g)), 2)
    g[i], g[j] = g[j], g[i]; out.append(' '.join(h + g))
open('dr_corrupt.txt', 'w').write('\n'.join(out) + '\n')
