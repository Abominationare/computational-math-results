# Independent check: numpy, rule applied via neighbourhood index arrays (rotate), eventual image, min-label propagation.
import numpy as np, sys
def F(n,rule):
    x=np.arange(1<<n,dtype=np.int64)
    bits=(x[:,None]>>np.arange(n))&1          # bits[:,i]
    l=np.roll(bits,-1,axis=1); r=np.roll(bits,1,axis=1)   # l = bit i+1, r = bit i-1
    idx=(l<<2)|(bits<<1)|r
    nb=(rule>>idx)&1
    return (nb<<np.arange(n)).sum(axis=1)
def stats(n,rule):
    f=F(n,rule); N=1<<n
    img=np.zeros(N,bool); img[f]=True; goe=N-img.sum()
    S=np.ones(N,bool)
    while True:
        T=np.zeros(N,bool); T[f[S]]=True
        if T.sum()==S.sum(): break
        S=T
    P=np.nonzero(S)[0]
    # on P, f is a bijection; cycles = number of distinct min-labels after propagation with doubling
    lab=np.full(N,N,dtype=np.int64); lab[P]=P; g=f.copy()
    for _ in range(n+2):
        lab[P]=np.minimum(lab[P],lab[g[P]]); g=g[g]
    lab[P]=np.minimum(lab[P],lab[g[P]])
    return len(P), len(np.unique(lab[P])), goe
rules=[int(r) for r in open("rules88.txt").read().split()]
nmax=int(sys.argv[1]); bad=0
C={}
for line in open("all.txt"):
    r,n,p,c,g=map(int,line.split()); C[(r,n)]=(p,c,g)
for r in rules:
    for n in range(1,nmax+1):
        if stats(n,r)!=C[(r,n)]: print("MISMATCH",r,n,stats(n,r),C[(r,n)]); bad+=1
print("checked",len(rules),"rules n<=",nmax,"mismatches",bad)
