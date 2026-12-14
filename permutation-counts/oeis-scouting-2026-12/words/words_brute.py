import sys, itertools
k,m,s,nmax=map(int,sys.argv[1:5])
def sig(x):
    if s in (1,3): x=x[::-1]
    if s>=2: x=tuple((c+1)%k for c in x)
    return tuple(x)
def ok(w):
    n=len(w)
    for i in range(n):
        for L in range(m,(n-i)//2+1):
            if tuple(w[i+L:i+2*L])==sig(w[i:i+L]): return False
    return True
print(" ".join(str(sum(1 for w in itertools.product(range(k),repeat=n) if ok(w))) for n in range(nmax+1)))
