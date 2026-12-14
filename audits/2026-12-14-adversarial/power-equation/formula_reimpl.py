# Audit 2026-12-14 (AI-generated): an independent re-implementation of the product formula, written from the README statement.
# Audit re-implementation (written from the audited README statement, not from formula.py).
# N_H(a,b)/|H| for H <= G(r,1,n) given by: colour sum = 0 mod p, and (optionally) even underlying permutation.
# Group-ring state per element: (sign bit, colour mod p) for x, and the same for y -> index into (2p)^2.
import sys
from fractions import Fraction
from math import gcd, comb, factorial
def roots_vec(a, m, s, cmax, r, p):
    """R[c] = dict {(sgn, col): count} of a-th roots of c disjoint cycles of type (m,s)."""
    R=[{(0,0):1}]
    for k in range(1,cmax+1):
        acc={}
        for d in range(1,k+1):
            if a % d or gcd(d*m,a)!=d: continue
            w=comb(k-1,d-1)*factorial(d-1)*(r*m)**(d-1)
            sg=(d*m-1)%2
            for e in range(r):
                if (e*(a//d)-s)%r: continue
                for (g0,c0),v in R[k-d].items():
                    key=((g0+sg)%2,(c0+e)%p)
                    acc[key]=acc.get(key,0)+w*v
        R.append(acc)
    return R
def normalized(a,b,nmax,r,p,even):
    # series: list over degree of dict {(sx,cx,sy,cy): Fraction}
    tot=[dict() for _ in range(nmax+1)]; tot[0]={(0,0,0,0):Fraction(1)}
    for m in range(1,nmax+1):
        for s in range(r):
            cmax=nmax//m
            Ra=roots_vec(a,m,s,cmax,r,p); Rb=roots_vec(b,m,s,cmax,r,p)
            fac=[dict() for _ in range(nmax+1)]
            for c in range(cmax+1):
                den=(r*m)**c*factorial(c)
                dd={}
                for ka,va in Ra[c].items():
                    for kb,vb in Rb[c].items():
                        key=ka+kb; dd[key]=dd.get(key,0)+Fraction(va*vb,den)
                fac[m*c]=dd
            new=[dict() for _ in range(nmax+1)]
            for i in range(nmax+1):
                if not tot[i]: continue
                for j in range(0,nmax+1-i,m):
                    if not fac[j]: continue
                    tgt=new[i+j]
                    for k1,v1 in tot[i].items():
                        for k2,v2 in fac[j].items():
                            key=((k1[0]+k2[0])%2,(k1[1]+k2[1])%p,(k1[2]+k2[2])%2,(k1[3]+k2[3])%p)
                            tgt[key]=tgt.get(key,0)+v1*v2
            tot=new
    out=[]
    for n in range(nmax+1):
        d=tot[n]
        if even: v=d.get((0,0,0,0),0)
        else: v=d.get((0,0,0,0),0)+d.get((1,0,0,0),0)+d.get((0,0,1,0),0)+d.get((1,0,1,0),0)
        idx=(2 if (even and n>=2) else 1)*(p if n>=1 else 1)
        val=v*idx
        assert val.denominator==1,(a,b,n,val)
        out.append(int(val))
    return out
if __name__=='__main__':
    grp,nmax=sys.argv[1],int(sys.argv[2])
    r,p,even={'S':(1,1,False),'A':(1,1,True),'B':(2,1,False),'D':(2,2,False),'G3':(3,1,False),'G4':(4,1,False)}[grp]
    for a in range(2,11):
        for b in range(a,11):
            print(f'{a} {b}:',' '.join(map(str,normalized(a,b,nmax,r,p,even))),flush=True)
