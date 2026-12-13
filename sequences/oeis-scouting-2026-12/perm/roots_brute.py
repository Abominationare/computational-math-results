# brute force: histogram of x^a over S_n
import sys, itertools
from collections import Counter
def power(p,k):
    n=len(p); r=list(range(n))
    for _ in range(k): r=[p[i] for i in r]
    return tuple(r)
a,b,nmax=map(int,sys.argv[1:4])
out=[1]
for n in range(1,nmax+1):
    P=list(itertools.permutations(range(n)))
    ha=Counter(power(p,a) for p in P); hb=Counter(power(p,b) for p in P) if b!=a else ha
    out.append(sum(v*hb[g] for g,v in ha.items()))
print(" ".join(map(str,out)))
