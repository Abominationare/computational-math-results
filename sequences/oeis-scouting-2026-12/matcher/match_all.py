# Usage: OEIS_DIR=<dir with stripped.gz, names.gz, H.npy, I.npy> python3 match_all.py data/all_sequences.json data/match_results.json
# Match every collected sequence against the local OEIS and against each other.
import sys, json
import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import oeismatch
D=json.load(open(sys.argv[1])); M=oeismatch.Matcher(os.environ.get("OEIS_DIR","oeis-local"))
res=[]
for e in D:
    q=e["terms"]
    nontriv=[x for x in q if abs(x)>3]
    if len(set(q))<6 or len(nontriv)<8: e["status"]="trivial"; continue
    r=M.search(q)
    e["oeis"]={k:sorted(v) for k,v in r.items()}
    e["status"]="in OEIS" if any(k.startswith("id") for k in r) else ("transform only" if r else "not found")
# cross-matching: identical after dropping up to 4 leading terms, with up to 4 offset shift, for nontrivial ones
X=[e for e in D if e["status"]!="trivial"]
def tails(q):
    for d in range(5): yield d,tuple(q[d:d+10])
idx={}
for i,e in enumerate(X):
    for d,t in tails(e["terms"]):
        if len(t)==10 and len(set(t))>=6: idx.setdefault(t,set()).add(i)
pairs=set()
for t,s in idx.items():
    if len(s)>1:
        for i in s:
            for j in s:
                if i<j: pairs.add((i,j))
cross=[]
for i,j in sorted(pairs):
    a,b=X[i]["terms"],X[j]["terms"]
    # longest common agreeing stretch under best alignment
    best=0
    for sa in range(5):
        for sb in range(5):
            n=0
            while sa+n<len(a) and sb+n<len(b) and a[sa+n]==b[sb+n]: n+=1
            best=max(best,n)
    cross.append((X[i]["id"],X[j]["id"],best, len(a), len(b)))
json.dump({"seqs":D,"cross":cross},open(sys.argv[2],"w"),indent=0)
from collections import Counter
print(Counter((e["family"],e["status"]) for e in D))
for c in cross: print("CROSS",c)
