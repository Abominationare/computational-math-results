# brute force over signed permutations as permutations of {+-1..+-n} encoded 0..2n-1 (i, i^1 = negation)
import sys, itertools
from collections import Counter
a,b,nmax=map(int,sys.argv[1:4]); out=[]
for n in range(nmax+1):
    G=[]
    for p in itertools.permutations(range(n)):
        for s in itertools.product((0,1),repeat=n):
            f=[0]*(2*n)
            for i in range(n):
                f[2*i]=2*p[i]+s[i]; f[2*i+1]=2*p[i]+(1-s[i])
            G.append(tuple(f))
    def pw(f,k):
        r=tuple(range(2*n))
        for _ in range(k): r=tuple(f[i] for i in r)
        return r
    ha=Counter(pw(f,a) for f in G); hb=Counter(pw(f,b) for f in G)
    out.append(sum(v*hb[g] for g,v in ha.items()))
print(" ".join(map(str,out)))
