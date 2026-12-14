import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import roots_gf, itertools
from collections import Counter
from math import factorial
def power(p,k):
    r=tuple(range(len(p)))
    for _ in range(k): r=tuple(p[i] for i in r)
    return r
NB=int(sys.argv[1]); bad=0
H={}
for n in range(NB+1):
    P=list(itertools.permutations(range(n)))
    for a in range(1,9): H[(n,a)]=Counter(power(p,a) for p in P)
for a in range(1,9):
  for b in range(a,9):
    gf=roots_gf.N(a,b,NB)
    br=[sum(v*H[(n,b)][g] for g,v in H[(n,a)].items()) for n in range(NB+1)]
    if gf!=br: print("MISMATCH",a,b); bad+=1
print("pairs checked: 1<=a<=b<=8, n<=",NB,"mismatches",bad)
