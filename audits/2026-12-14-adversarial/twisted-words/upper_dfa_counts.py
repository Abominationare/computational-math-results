# Audit: count words accepted by the DFA that upper.py bounds, for n <= 2M+1, and compare with the tables
import sys, numpy as np
import os as _os
ROOT=_os.environ.get('REPO_ROOT') or _os.path.abspath(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','..','..'))
sys.path.insert(0, ROOT+'/words-and-codes/twisted-repeat-words/code')
from autom import patterns, minimal_patterns, ac_dfa, minimise
k, m, M = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]); perm = tuple(map(int, sys.argv[4].split(',')))
pats = minimal_patterns(patterns(k, (False, perm), m, M)) if M <= 7 else None
if pats is None:
    pats = []
    for p in patterns(k, (False, perm), m, M):
        n = len(p); red = False
        for i in range(n):
            for L in range(m, (n - i)//2 + 1):
                if (i, L) == (0, n//2): continue
                if all(p[i+L+j] == perm[p[i+j]] for j in range(L)): red = True; break
            if red: break
        if not red: pats.append(p)
d, s = ac_dfa(k, pats); md, ms = minimise(d, s)
n = len(md)
src=[];dst=[]
for a in range(n):
    for b in md[a]:
        if b >= 0: src.append(a); dst.append(b)
src=np.array(src); dst=np.array(dst)
v=np.zeros(n,dtype=np.int64); v[ms]=1; out=[1]
for t in range(2*M+1):
    nv=np.zeros(n,dtype=np.int64); np.add.at(nv,dst,v[src]); v=nv; out.append(int(v.sum()))
tab=list(map(int,open(sys.argv[5]).read().split()))
L=min(len(tab),len(out))
print(sys.argv[1:5],'DFA counts == table for n <=',L-1,':',out[:L]==tab[:L])
