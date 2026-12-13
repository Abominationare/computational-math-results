# brute force over B_n (signed permutations) vs class formula, all 1<=a<=b<=8, n<=NB
import sys, itertools, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bn_classes
from collections import Counter
NB=int(sys.argv[1]); bad=0
H={}
for n in range(NB+1):
    G=[]
    for p in itertools.permutations(range(n)):
        for s in itertools.product((0,1),repeat=n):
            f=[0]*(2*n)
            for i in range(n): f[2*i]=2*p[i]+s[i]; f[2*i+1]=2*p[i]+(1-s[i])
            G.append(tuple(f))
    for a in range(1,9):
        c=Counter()
        for f in G:
            r=tuple(range(2*n))
            for _ in range(a): r=tuple(f[i] for i in r)
            c[r]+=1
        H[(n,a)]=c
for a in range(1,9):
  for b in range(a,9):
    br=[sum(v*H[(n,b)][g] for g,v in H[(n,a)].items()) for n in range(NB+1)]
    cl=[bn_classes.N(a,b,n) for n in range(NB+1)]
    if br!=cl: print("MISMATCH",a,b,br,cl); bad+=1
print("B_n pairs 1<=a<=b<=8, n<=",NB,"mismatches",bad)
