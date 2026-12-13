import json, sys
from regular import run
cases = []
for m in range(1, 6): 
    for perm in [(0,1),(1,0)]: cases.append((2, perm, m))
for m in range(1, 5):
    for perm in [(0,1,2),(1,0,2),(1,2,0)]: cases.append((3, perm, m))
for m in range(1, 4):
    for perm in [(0,1,2,3),(1,0,2,3),(1,0,3,2),(1,2,0,3),(1,2,3,0)]: cases.append((4, perm, m))
for k in (5, 6):
    for m in (2, 3): cases.append((k, tuple(range(k)), m))
res = []
for k, perm, m in cases:
    r = run(k, perm, m); res.append(r)
    print(k, perm, m, r['dfa_states'], r['recurrence_order'], '%.9f' % r['growth'], r['terms'][:14], file=sys.stderr, flush=True)
json.dump(res, open('regular_results.json', 'w'))
