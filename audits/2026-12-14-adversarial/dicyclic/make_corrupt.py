#!/usr/bin/env python3
"""Audit 2026-12-14: corrupted variants of the first 10 Dic_4m certificates (orders 12..84).
Writes 51 lines to stdout: per certificate one duplicated entry, one cyclic rotation (still a valid
DR-sequence, should be accepted), one shortened sequence, one identity inserted, one relabelled as DS;
plus the order-12 certificate re-labelled as SmallGroup(12,2). Expected: 10 accepted (rotations), 41 rejected."""
import random, sys
random.seed(7)
L = [l.split() for l in open(sys.argv[1])][:10]
out = []
for w in L:
    seq = w[5:]; n = int(w[1])
    s = seq[:]; i = random.randrange(len(s)); j = random.randrange(len(s))
    while s[j] == s[i]: j = random.randrange(len(s))
    s[i] = s[j]; out.append(w[:5] + s)
    if n == 12: out.append([w[0], w[1], '2'] + w[3:])
    out.append(w[:5] + seq[3:] + seq[:3])
    out.append(w[:4] + [str(len(seq) - 1)] + seq[:-1])
    s = seq[:]; s[0] = '0'; out.append(w[:5] + s)
    out.append(w[:3] + ['DS'] + w[4:])
print('\n'.join(' '.join(x) for x in out))
