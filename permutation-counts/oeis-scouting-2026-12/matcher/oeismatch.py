"""Local OEIS matcher. Build: python3 oeismatch.py build <stripped.gz> <outdir>
Query: import oeismatch; M=oeismatch.Matcher(dir); M.search(seq)"""
import sys, gzip, numpy as np, os
K=8
def parse(path):
    ids=[];seqs=[]
    for line in gzip.open(path,"rt"):
        if not line.startswith("A"): continue
        a,_,rest=line.partition(" ")
        t=[int(x) for x in rest.strip().strip(",").split(",") if x.strip().lstrip("-").isdigit()]
        ids.append(a);seqs.append(t)
    return ids,seqs
def build(stripped,out):
    ids,seqs=parse(stripped)
    H=[];I=[]
    for j,t in enumerate(seqs):
        for i in range(len(t)-K+1):
            H.append(hash(tuple(t[i:i+K]))&0x7fffffffffffffff); I.append(j)
    H=np.array(H,dtype=np.int64);I=np.array(I,dtype=np.int32)
    o=np.argsort(H,kind="stable");np.save(out+"/H.npy",H[o]);np.save(out+"/I.npy",I[o])
    print(len(ids),len(H))
# ---- transforms
from math import comb
def partial(s): 
    r=[];c=0
    for x in s: c+=x;r.append(c)
    return r
def diff(s): return [s[i+1]-s[i] for i in range(len(s)-1)]
def binom(s): return [sum(comb(n,k)*s[k] for k in range(n+1)) for n in range(len(s))]
def ibinom(s): return [sum((-1)**(n-k)*comb(n,k)*s[k] for k in range(n+1)) for n in range(len(s))]
def euler(a):  # a[0..]: a[0] ignored; b = Euler transform of a[1..], b[0]=1
    n=len(a); c=[0]*n; b=[1]+[0]*(n-1)
    for i in range(1,n): c[i]=sum(d*a[d] for d in range(1,i+1) if i%d==0)
    for i in range(1,n): b[i]=(c[i]+sum(c[k]*b[i-k] for k in range(1,i)))//i
    return b
def mobius(n):
    r=1;p=2
    while p*p<=n:
        if n%p==0:
            n//=p
            if n%p==0: return 0
            r=-r
        p+=1
    return -r if n>1 else r
def ieuler(b):
    n=len(b);c=[0]*n
    for i in range(1,n): c[i]=i*b[i]-sum(c[k]*b[i-k] for k in range(1,i))
    a=[0]*n
    for i in range(1,n):
        s=sum(mobius(i//d)*c[d] for d in range(1,i+1) if i%d==0)
        if s%i: return None
        a[i]=s//i
    return a
TRANSFORMS={"id":lambda s:s,"partial_sums":partial,"first_diff":diff,"binomial":binom,
 "inv_binomial":ibinom,"euler":euler,"inv_euler":ieuler,"half":lambda s:[x//2 for x in s] if all(x%2==0 for x in s) else None}
class Matcher:
    def __init__(self,d,stripped=None):
        self.H=np.load(d+"/H.npy");self.I=np.load(d+"/I.npy")
        self.ids,self.seqs=parse(stripped or d+"/stripped.gz")
        self.names={}
        p=os.path.join(d,"names.gz")
        if os.path.exists(p):
            for line in gzip.open(p,"rt"):
                a,_,n=line.partition(" ");self.names[a]=n.strip()
    def exact(self,q,minlen=8):
        """OEIS entries containing q (after dropping leading terms) as a contiguous block, all overlapping terms equal."""
        hits={}
        for st in range(0,max(1,len(q)-K+1)):
            w=q[st:st+K]
            if len(w)<K: break
            if max(abs(x) for x in w)<=3: continue  # too small to be informative
            h=hash(tuple(w))&0x7fffffffffffffff
            lo=np.searchsorted(self.H,h);hi=np.searchsorted(self.H,h,side="right")
            for j in set(self.I[lo:hi].tolist()):
                t=self.seqs[j]
                for p in range(len(t)-K+1):
                    if t[p:p+K]==w:
                        # align q[st] with t[p]; check overlap
                        off=p-st; ov=0; ok=True; vals=set()
                        for i,x in enumerate(q):
                            if 0<=i+off<len(t):
                                if t[i+off]!=x: ok=False;break
                                ov+=1; vals.add(x)
                        if ok and ov>=minlen and len(vals)>=6: hits[self.ids[j]]=max(hits.get(self.ids[j],0),ov)
            if hits: break
        return hits
    def search(self,q,minlen=8):
        res={}
        for name,f in TRANSFORMS.items():
            try: t=f(list(q))
            except Exception: t=None
            if not t or len(t)<minlen: continue
            for drop in (0,1,2,3,4):
                h=self.exact(t[drop:],minlen)
                if h: res[name if drop==0 else f"{name}[drop{drop}]"]=h; break
        return res
if __name__=="__main__":
    if sys.argv[1]=="build": build(sys.argv[2],sys.argv[3])
    else:
        M=Matcher(sys.argv[2]); q=[int(x) for x in sys.argv[3].replace(","," ").split()]
        for k,v in M.search(q).items():
            for a,ov in sorted(v.items())[:10]: print(k,a,ov,M.names.get(a,"")[:90])
