# Audit 2026-12-14: data/<group>_raw.txt equals data/<group>_normalized.txt times the group order
from math import factorial
import os as _os
ROOT=_os.environ.get('REPO_ROOT') or _os.path.abspath(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','..','..'))
D=ROOT+'/permutation-counts/power-equation-family/data/'
def load(f):
    out={}
    for line in open(f):
        if line.startswith('#') or not line.strip(): continue
        k,v=line.split(':'); a,b=map(int,k.split()); out[(a,b)]=list(map(int,v.split()))
    return out
order={'S':lambda n:factorial(n),'A':lambda n:factorial(n)//2 if n>=2 else 1,'B':lambda n:2**n*factorial(n),
'D':lambda n:2**(n-1)*factorial(n) if n>=1 else 1,'G3':lambda n:3**n*factorial(n),'G4':lambda n:4**n*factorial(n)}
bad=0;tot=0
for g in order:
    R=load(D+g+'_raw.txt'); N=load(D+g+'_normalized.txt')
    for k in R:
        for n,v in enumerate(R[k]):
            tot+=1
            if v!=N[k][n]*order[g](n): bad+=1; print(g,k,n)
print('raw = normalized*|H|:',tot,'values, bad',bad)
