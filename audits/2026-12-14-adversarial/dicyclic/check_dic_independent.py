# Independent audit check for the Dic_4m construction. Written from the README text only.
# Group arithmetic: faithful monomial 2x2 representation a=diag(w,w^-1), b=[[0,-1],[1,0]], w = exp(pi i/m).
# An element is (s, e0, e1): s=0 identity perm / 1 swap; row r has entry w^{e_r} in column r^s.
import sys, subprocess
from collections import Counter
def mk(m):
    M2=2*m
    def mul(A,B):
        s,a0,a1=A; t,b0,b1=B
        ea=(a0,a1); eb=(b0,b1)
        c=[None,None]
        for r in (0,1):
            col=r^s
            c[r]=(ea[r]+eb[col])%M2
        return (s^t,c[0],c[1])
    I=(0,0,0); a=(0,1,M2-1); b=(1,m,0)
    def pw(x,k):
        r=I
        for _ in range(k): r=mul(r,x)
        return r
    apow=[I]
    for _ in range(M2-1): apow.append(mul(apow[-1],a))
    def el(i,e): return mul(apow[i%M2], b) if e else apow[i%M2]
    def inv(x):
        # brute: x^{-1} = x^{ord-1}
        y=x; p=x
        while True:
            q=mul(p,x)
            if q==I: return p
            p=q
    return mul,I,el,inv,a,b
def check_seq(m, g, mul, I, inv):
    els=set(g)
    G=4*m
    want=Counter()
    L=len(g)
    q=[mul(inv(g[t-1]),g[t]) for t in range(L)]
    cg=Counter(g); cq=Counter(q)
    ok = L==2*(G-1) and I not in cg and I not in cq and len(cg)==G-1 and all(v==2 for v in cg.values()) and len(cq)==G-1 and all(v==2 for v in cq.values())
    return ok
def my_construction(m, mul, I, el, inv):
    k=(m-1)//2
    t=[(0,0)]
    for p in range(1,k+1):
        t+= [((-2*(p-1))%m,1),((2*p)%m,1),(p%m,0),((-p)%m,0)]
    t.append(((-2*k)%m,1))
    assert len(t)==2*m and len(set(t))==2*m
    # D_2m quotient by table in README
    def quot(u,v):
        (x,eu),(y,ev)=u,v
        if eu==0: return ((y-x)%m, ev)
        return ((x-y)%m, 1-ev)
    hat=lambda x: x if x%2==0 else x+m
    chk=lambda x: x if x%2==1 else x+m
    c=[]
    for j in range(1,2*m):
        x,e=quot(t[j-1],t[j])
        if e==1: c.append(el(hat(x),1))
        elif t[j][1]==0: assert t[j-1][1]==0; c.append(el(hat(x),0))
        else: assert t[j-1][1]==1; c.append(el(chk(x),0))
    z=el(m,0)
    # terrace check in D_2m
    qs=[quot(t[j-1],t[j]) for j in range(1,2*m)]
    for x in range(m): assert qs.count((x,1))==1
    for x in range(1,m): assert qs.count((x,0))+qs.count(((-x)%m,0))==2
    full=c+[z]+[inv(x) for x in reversed(c)]
    assert len(set(full))==4*m-1 and I not in full
    b=[I]
    for x in full: b.append(mul(b[-1],x))
    assert len(set(b))==4*m and b[-1]==z and b[1]==el(0,1)
    chi=lambda x: x[0]  # s component: swap <=> coset <a>b
    phi=lambda x: mul(x,z) if chi(x) else x
    return b[1:]+[phi(x) for x in b[1:]]
lo,hi=int(sys.argv[1]),int(sys.argv[2])
cons=sys.argv[3] if len(sys.argv)>3 else None
fails=[]; agree=0
for m in range(lo,hi+1,2):
    mul,I,el,inv,a,b=mk(m)
    # sanity: relations and faithfulness
    z=el(m,0)
    assert len({el(i,e) for i in range(2*m) for e in (0,1)})==4*m
    assert mul(b,b)==z and mul(mul(inv(b),a),b)==inv(a)
    mine=my_construction(m,mul,I,el,inv)
    if not check_seq(m,mine,mul,I,inv): fails.append(('mine',m))
    if cons:
        out=subprocess.run([sys.executable,'-I',cons,str(m)],capture_output=True,text=True).stdout.split()[1:]
        theirs=[el(int(s.rstrip('*')), 1 if s.endswith('*') else 0) for s in out]
        if not check_seq(m,theirs,mul,I,inv): fails.append(('construct.py',m))
        if theirs==mine: agree+=1
print(f'odd m {lo}..{hi}: failures {fails}; construct.py output identical to README-derived sequence for {agree} m')
