"""Match every table against the local OEIS snapshot (oeisdata, 2026-12-13), using the
project matcher (8-term windows, transforms: identity, partial sums, differences,
binomial, inverse binomial, Euler, inverse Euler, halving), on: the full table, the table
with its leading k^n terms removed (all but the last), and the table divided by the order
of the group of letter permutations that commute with sigma (and by k)."""
import sys, json, glob
import os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../permutation-counts/oeis-scouting-2026-12/matcher'))
import oeismatch
M = oeismatch.Matcher(sys.argv[1] if len(sys.argv) > 1 else 'oeis-local')
from itertools import permutations
def centraliser(k, perm):
    return sum(1 for t in permutations(range(k)) if all(t[perm[a]] == perm[t[a]] for a in range(k)))
def variants(k, perm, t):
    out = {'full': t}
    j = 0
    while j < len(t) and t[j] == k**j: j += 1
    out['strip_k^n'] = t[max(0, j-1):]
    for d in sorted({k, centraliser(k, perm)}):
        if d > 1 and all(x % d == 0 for x in t[1:]):
            out['div%d' % d] = [x // d for x in t[1:]]
    return out
res = []
tabs = []
for r in json.load(open('regular_results.json')):
    tabs.append(dict(k=r['k'], m=r['m'], rev=1, perm=r['perm'], terms=r['terms'][:45]))
for f in sorted(glob.glob('tables/runs_*.txt')):
    _, k, m, p = f[:-4].split('_')
    tabs.append(dict(k=int(k), m=int(m), rev=0, perm=list(map(int, p)), terms=list(map(int, open(f).read().split()))[:45]))
for T in tabs:
    hits = {}
    for name, q in variants(T['k'], T['perm'], T['terms']).items():
        if len(set(q)) < 6 or len(q) < 8: continue
        h = M.search(q)
        for tr, v in h.items():
            for a, ov in v.items():
                hits.setdefault(a, []).append('%s/%s/%d' % (name, tr, ov))
    T['oeis'] = hits
    print(T['k'], T['m'], 'rev' if T['rev'] else 'mor', ''.join(map(str, T['perm'])), {a: (M.names.get(a, '')[:60], v[:3]) for a, v in hits.items()} or 'not found', flush=True)
json.dump(tabs, open('match_results.json', 'w'), indent=0)
