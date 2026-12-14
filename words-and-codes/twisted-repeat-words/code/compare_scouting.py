"""Check that the new tables agree with the scouting tables (../../permutation-counts/oeis-scouting-2026-12/words/all_words.txt,
produced by a different program, words.c) on their common range. Run from this folder's data/."""
import json
old = {}
for l in open('../../../permutation-counts/oeis-scouting-2026-12/words/all_words.txt'):
    a, b = l.split(':'); k, m, s = map(int, a.split()); old[(k, m, s)] = list(map(int, b.split()))
new = {}
for r in json.load(open('regular_results.json')):
    k = r['k']; p = tuple(r['perm'])
    if k > 3: continue
    if p == tuple(range(k)): new[(k, r['m'], 1)] = r['terms']
    if p == tuple((i+1) % k for i in range(k)): new[(k, r['m'], 3)] = r['terms']
P = {'10': 2, '012': 0, '120': 2}
for k, m, p in [(2,3,'10'),(2,4,'10'),(3,1,'120'),(3,2,'012'),(3,3,'012'),(3,4,'012'),(3,2,'120'),(3,3,'120'),(3,4,'120')]:
    new[(k, m, P[p])] = list(map(int, open('tables/runs_%d_%d_%s.txt' % (k, m, p)).read().split()))
bad = 0; cnt = 0
for key, t in new.items():
    if key in old:
        o = old[key]; n = min(len(o), len(t)); cnt += 1
        if o[:n] != t[:n]: bad += 1; print('MISMATCH', key)
print('compared with scouting tables:', cnt, 'settings, mismatches:', bad)
