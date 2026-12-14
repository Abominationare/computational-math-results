"""Group generating sets (one per line, optionally preceded by rho) into orbits under the 16 symmetries
that preserve reverse-complement pairs: the 8 letter permutations commuting with the complement, with or
without reversing every word. Usage: python3 -I orbits.py runs/anneal_runs_2026-12-14.txt"""
import sys, itertools
C = dict(zip('ACGT', 'TGCA'))
sets = [frozenset(w for w in l.split() if w.isalpha()) for l in open(sys.argv[1]) if l.strip()]
perms = [dict(zip('ACGT', p)) for p in itertools.permutations('ACGT')]
perms = [m for m in perms if all(m[C[a]] == C[m[a]] for a in 'ACGT')]
def images(S):
    return {frozenset(''.join(m[c] for c in (w[::-1] if r else w)) for w in S) for m in perms for r in (0, 1)}
orbits = []
for S in sets:
    if not any(S in o for o in orbits):
        orbits.append(images(S))
print(len(perms), "letter permutations;", len(sets), "sets;", len(orbits), "orbit(s); orbit sizes", [len(o) for o in orbits])
