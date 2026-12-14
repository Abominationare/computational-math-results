# Audit: independent transfer-matrix counts for reversed twists, compare with the claimed rational GFs.
import json, sys, itertools, re
import numpy as np
from fractions import Fraction
import os as _os
ROOT=_os.environ.get('REPO_ROOT') or _os.path.abspath(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','..','..'))
J=json.load(open(ROOT+'/words-and-codes/twisted-repeat-words/data/regular_results.json'))
def poly(s):
    # parse polynomials like "1 - x - x^3" or "x + 1" with integer coeffs
    s=s.replace(' ','').replace('**','^')
    s=s.replace('-','+-')
    c={}
    for t in s.split('+'):
        if not t: continue
        m=re.fullmatch(r'(-?\d*)\*?(x(\^(\d+))?)?',t)
        assert m,(t,s)
        co=m.group(1); 
        if co in ('','-'): co=co+'1'
        e=0 if not m.group(2) else (int(m.group(4)) if m.group(4) else 1)
        c[e]=c.get(e,0)+int(co)
    return [c.get(i,0) for i in range(max(c)+1)]
def series(num,den,N):
    a=[]
    for n in range(N+1):
        v=(num[n] if n<len(num) else 0)-sum(den[i]*a[n-i] for i in range(1,min(n,len(den)-1)+1))
        assert v%den[0]==0; a.append(v//den[0])
    return a
def counts(k,perm,m,N,mod=None):
    W=2*m-1
    # states: tuples (suffix) of length < W (prefix phase) or == W
    forb=set()
    for x in itertools.product(range(k),repeat=m):
        y=tuple(perm[c] for c in reversed(x)); forb.add(x+y)
    full=list(itertools.product(range(k),repeat=W)); idx={s:i for i,s in enumerate(full)}
    # transitions among full states
    src=[];dst=[]
    for s in full:
        for c in range(k):
            if s+(c,) in forb: continue
            src.append(idx[s]); dst.append(idx[s[1:]+(c,)])
    src=np.array(src); dst=np.array(dst)
    # prefix phase: count words of length <= W avoiding forb (forb has length 2m = W+1, so none of length <= W)
    out=[k**n for n in range(min(W,N)+1)]
    if N<=W: return out
    if mod: v=np.ones(len(full),dtype=np.int64)
    else: v=np.ones(len(full),dtype=object)
    for n in range(W+1,N+1):
        nv=np.zeros(len(full),dtype=v.dtype)
        np.add.at(nv,dst,v[src])
        if mod: nv%=mod
        v=nv; out.append(int(v.sum()%mod) if mod else int(v.sum()))
    return out, len(full)
res=[]
for S in J:
    k,perm,m=S['k'],S['perm'],S['m']
    num,den=poly(S['num']),poly(S['den'])
    K=sum(k**i for i in range(2*m))
    N=max(K+len(den)+len(num)+5,len(S['terms'])+1)
    exact = K<=3500
    P=2147483629
    r=counts(k,perm,m,N,None if exact else P)
    c,nst=(r if isinstance(r,tuple) else (r,0))
    ser=series(num,den,N)
    if not exact: ser=[x%P for x in ser]
    ok = c==ser
    t_ok = S['terms']==c[:len(S['terms'])] if exact else all(x%P==y for x,y in zip(S['terms'],c))
    res.append((k,tuple(perm),m,ok,t_ok,N,'exact' if exact else 'mod p'))
    print(k,perm,m,'GF==transfer counts for n<=%d (%s):'%(N,'exact' if exact else 'mod p'),ok,'stored terms agree:',t_ok,flush=True)
print('ALL OK' if all(r[3] and r[4] for r in res) else 'PROBLEM')
