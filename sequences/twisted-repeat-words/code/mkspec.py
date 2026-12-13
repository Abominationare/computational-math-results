import json, glob
spec = []
R = json.load(open('regular_results.json'))
for r in R:
    k = r['k']
    spec.append(dict(k=k, m=r['m'], rev=1, perm=''.join(map(str, r['perm'])), terms=r['terms'],
                     dfs_n={2: 30, 3: 17, 4: 13, 5: 10, 6: 9}[k], brute_n={2: 14, 3: 9, 4: 7, 5: 6, 6: 5}[k]))
for f in sorted(glob.glob('tables/runs_*.txt')):
    _, k, m, p = f[:-4].split('_'); k = int(k); m = int(m)
    t = list(map(int, open(f).read().split()))
    if not t: continue
    spec.append(dict(k=k, m=m, rev=0, perm=p, terms=t, dfs_n={2: 31, 3: 17}[k], brute_n={2: 14, 3: 9}[k]))
json.dump(spec, open('verify_spec.json', 'w'))
print(len(spec))
