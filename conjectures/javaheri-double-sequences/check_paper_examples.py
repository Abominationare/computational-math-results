"""Sanity check of our reading of Def. 1.1: apply the same tests to the D6 and D10 rows of
Table 2 in arXiv:2511.19285 v2 (dihedral groups written as rho^i, rho^i sigma)."""
from collections import Counter
def D(r):
    els=[(a,s) for s in (0,1) for a in range(r)]
    mul=lambda x,y: ((x[0]+(-1)**x[1]*y[0])%r,(x[1]+y[1])%2)
    inv=lambda x: ((-x[0])%r,0) if x[1]==0 else x
    return els,mul,inv
def parse(s):
    return [(int(t.rstrip('*')),1 if t.endswith('*') else 0) for t in s.replace(' ','').split(',')]
rows={6:{'DS':'0,0,1,0*,1,1*,2*,1*,2*,2,0*,2','DR':'1,0*,2,1,0*,2,2*,1*,2*,1*',
         'DH':'0,1*,1*,2,1,1,0*,2*,2,0,0*,2*','DSH':'1,0*,1,2*,1*,2,2,2*,0*,1*'},
      10:{'DR':'1,3*,3,1,4*,2,3,2*,2,1*,0*,1*,3*,4*,2*,4,0*,4',
          'DH':'0,2*,4*,2*,0,4,4*,4,3,3*,2,3,2,1*,1,3*,0*,1*,0*,1',
          'DSH':'1,3*,3,3,4*,1,4*,2*,3*,0*,1*,2,1*,4,2*,0*,4,2'}}
for n,R in rows.items():
    els,mul,inv=D(n//2); e=(0,0)
    for p,s in R.items():
        g=parse(s); m=len(g)
        A=set(els) if p in('DS','DH') else set(els)-{e}
        if p=='DS': d=[g[0]]+[mul(inv(g[t-1]),g[t]) for t in range(1,m)]
        elif p=='DR': d=[mul(inv(g[t-1]),g[t]) for t in range(m)]
        else: d=[mul(g[t-1],g[t]) for t in range(m)]
        w=Counter({a:2 for a in A})
        print(f'D{n} {p}:', 'passes' if Counter(g)==w and Counter(d)==w and (p!='DS' or g[0]==e) else 'FAILS')
