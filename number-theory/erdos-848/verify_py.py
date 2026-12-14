# Third, pure-Python/NumPy check (no shared code with solve.c/verify.c).
# Squarefree test by numpy sieve; certificate = root colourings only (all certs so far are depth-1).
import sys, numpy as np
fn=sys.argv[1]; data=np.fromfile(fn,dtype='<i4'); M,n=int(data[0]),int(data[1]); L=M*M+2
nsf=np.zeros(L,dtype=bool)
r=int(L**0.5)+1; isp=np.ones(r+1,bool); isp[:2]=False
for p in range(2,int(r**0.5)+1):
    if isp[p]: isp[p*p::p]=False
for p in np.nonzero(isp)[0]: nsf[int(p)*int(p)::int(p)*int(p)]=True
a=np.arange(1,M+1,dtype=np.int64); val=a[nsf[a*a+1]]; assert len(val)==n
pos=2; checked=0
for i in range(n):
    v,ln=int(data[pos]),int(data[pos+1]); pos+=2; assert v==val[i]
    seg=data[pos:pos+ln]; pos+=ln
    need=0 if v<7 else (v-7)//25+1
    P=set(np.nonzero(nsf[val[:i]*v+1])[0].tolist())
    k=int(seg[0]); q=1; assert 0<=k<=need-1, (v,k,need)
    cov=[]
    for _ in range(k):
        s=int(seg[q]); cls=val[seg[q+1:q+1+s]]; q+=1+s
        prod=np.outer(cls,cls)+1; np.fill_diagonal(prod,1)
        assert not nsf[prod].any(), ("class not independent",v)
        cov+=seg[q-s:q].tolist()
    assert int(seg[q])==0, "branching node: python checker handles depth-1 certs only"; q+=1
    assert q==ln and len(cov)==len(set(cov)) and set(cov)==P, ("cover",v)
    checked+=1
c=val[val%25==7]; prod=np.outer(c,c)+1; assert nsf[prod].all()
print(f"PY-VERIFIED M={M}: {checked} vertices certified; 7 mod 25 class ({len(c)}) valid")
