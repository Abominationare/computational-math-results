# independent check: (1) set validity, (2) spectral radius by power iteration (pure python, no numpy),
# (3) random long walks satisfy the 4-SSA definition checked directly from the definition.
import sys, random
from itertools import product
S=open(sys.argv[1]).read().split()
C=dict(zip('ACGT','TGCA'))
rc=lambda w:''.join(C[c] for c in w[::-1])
m=len(S[0]); assert all(len(w)==m for w in S) and len(set(S))==len(S)
assert all(rc(w)!=w for w in S), "self-RC word"
assert all(rc(w) not in S for w in S), "RC pair both present"
assert len(S)==(4**m-(4**(m//2) if m%2==0 else 0))//2
out={}
for w in S: out.setdefault(w[:-1],[]).append(w[1:])
V=[''.join(p) for p in product('ACGT',repeat=m-1)]
x={v:1.0 for v in V}
for it in range(3000):
    y={v:sum(x[u] for u in out.get(v,[])) for v in V}
    s=max(y.values()); x={v:y[v]/s for v in V}
import math; print("rho ~",s,"log2",math.log2(s))
random.seed(1)
def ssa_ok(s,m):
    pos={}
    for i in range(len(s)-m+1): pos.setdefault(s[i:i+m],[]).append(i)
    for w,P in pos.items():
        Q=pos.get(rc(w),[])
        for i in P:
            for j in Q:
                if abs(i-j)>=m: return False
    return True
ok=0
for t in range(200):
    v=random.choice([u for u in V if u in out]); s=v
    while len(s)<300:
        nx=out.get(s[-(m-1):]);
        if not nx: break
        s+=random.choice(nx)[-1]
    ok+=ssa_ok(s,m)
print("random walks passing direct SSA check:",ok,"/200")
