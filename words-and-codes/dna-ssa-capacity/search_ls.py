import numpy as np, itertools, random, sys
C={'A':'T','T':'A','C':'G','G':'C'}
def rc(w): return ''.join(C[c] for c in reversed(w))
def setup(m):
    words=[''.join(p) for p in itertools.product('ACGT',repeat=m)]
    pairs=[];seen=set()
    for w in words:
        if w in seen: continue
        r=rc(w); seen|={w,r}
        if r!=w: pairs.append((w,r))
    verts={''.join(p):i for i,p in enumerate(itertools.product('ACGT',repeat=m-1))}
    return pairs,verts
def rho(S,verts):
    n=len(verts);A=np.zeros((n,n))
    for w in S: A[verts[w[:-1]],verts[w[1:]]]+=1
    return max(abs(np.linalg.eigvals(A)))
m=int(sys.argv[1]);pairs,verts=setup(m)
if m==2:
    best=max(rho([p[b>>i&1] for i,p in enumerate(pairs)],verts) for b in range(64))
    print(m,np.log2(best));sys.exit()
random.seed(int(sys.argv[2]))
gbest=0
for restart in range(int(sys.argv[3])):
    x=[random.randint(0,1) for _ in pairs]
    cur=rho([p[b] for p,b in zip(pairs,x)],verts)
    improved=True
    while improved:
        improved=False
        for i in random.sample(range(len(pairs)),len(pairs)):
            x[i]^=1; r=rho([p[b] for p,b in zip(pairs,x)],verts)
            if r>cur+1e-12: cur=r;improved=True
            else: x[i]^=1
    if cur>gbest:
        gbest=cur;print(restart,np.log2(cur),flush=True)
        open(f"best_m{m}.txt","w").write(" ".join(p[b] for p,b in zip(pairs,x))+"\n")
