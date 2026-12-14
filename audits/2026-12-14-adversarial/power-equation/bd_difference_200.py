# Audit 2026-12-14: Delta(n) = N_D/|D_n| - N_B/|B_n| for n <= nmax, from the audit's own formula code (B and D in one pass).
import sys, os as _os
sys.path.insert(0,_os.path.dirname(_os.path.abspath(__file__)))
from formula_reimpl import *
def both(a,b,nmax):
    r,p=2,2
    tot=[dict() for _ in range(nmax+1)]; tot[0]={(0,0,0,0):Fraction(1)}
    for m in range(1,nmax+1):
        for s in range(r):
            cmax=nmax//m
            Ra=roots_vec(a,m,s,cmax,r,p); Rb=roots_vec(b,m,s,cmax,r,p)
            fac=[dict() for _ in range(nmax+1)]
            for c in range(cmax+1):
                den=(r*m)**c*factorial(c); dd={}
                for ka,va in Ra[c].items():
                    for kb,vb in Rb[c].items():
                        key=(ka[1],kb[1]); dd[key]=dd.get(key,0)+Fraction(va*vb,den)
                fac[m*c]=dd
            new=[dict() for _ in range(nmax+1)]
            for i in range(nmax+1):
                if not tot[i]: continue
                for j in range(0,nmax+1-i,m):
                    if not fac[j]: continue
                    tgt=new[i+j]
                    for k1,v1 in tot[i].items():
                        for k2,v2 in fac[j].items():
                            key=((k1[0]+k2[0])%2,(k1[1]+k2[1])%2)
                            tgt[key]=tgt.get(key,0)+v1*v2
            tot=new
    out=[]
    for n in range(1,nmax+1):
        d=tot[n]
        B=sum(d.values()); Dn=d.get((0,0),0)*2
        out.append(Dn-B)
    return out
a,b,nmax=map(int,sys.argv[1:4])
dl=both(a,b,nmax)
print(a,b,' '.join(str(x) if x.denominator==1 else 'FRAC' for x in dl),flush=True)
