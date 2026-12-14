# N(a,b,n) = #{(x,y) in S_n^2 : x^a = y^b}, via cycle-type generating function.
import sys
from fractions import Fraction
from math import gcd, factorial
def rcount(c,m,a):
    # number of a-th roots of a product of c disjoint m-cycles (on those points)
    # EGF exp(sum_{d: gcd(m d,a)=d} m^(d-1) x^d / d), coefficient * c!
    ds=[d for d in range(1,c+1) if gcd(m*d,a)==d]
    # set partitions DP: f[k] = number for k cycles
    f=[0]*(c+1); f[0]=1
    for k in range(1,c+1):
        # choose block containing element k: size d, choose d-1 others among k-1
        s=0
        for d in ds:
            if d<=k:
                from math import comb
                s+=comb(k-1,d-1)*factorial(d-1)*m**(d-1)*f[k-d]
        f[k]=s
    return f[c]
def N(a,b,nmax):
    poly=[Fraction(0)]*(nmax+1); poly[0]=Fraction(1)
    for m in range(1,nmax+1):
        fac=[Fraction(0)]*(nmax+1)
        for c in range(0,nmax//m+1):
            fac[m*c]=Fraction(rcount(c,m,a)*rcount(c,m,b), m**c*factorial(c))
        new=[Fraction(0)]*(nmax+1)
        for i,p in enumerate(poly):
            if p:
                for j in range(0,nmax+1-i,m):
                    if fac[j]: new[i+j]+=p*fac[j]
        poly=new
    out=[]
    for n in range(nmax+1):
        v=poly[n]*factorial(n); assert v.denominator==1; out.append(int(v))
    return out
if __name__=="__main__":
    a,b,nmax=map(int,sys.argv[1:4])
    print(" ".join(map(str,N(a,b,nmax))))
