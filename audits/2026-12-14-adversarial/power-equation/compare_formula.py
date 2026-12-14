# Audit 2026-12-14: compare the audit's formula re-implementation (my_<group>.txt in the cwd) with data/<group>_normalized.txt
import sys
import os as _os
ROOT=_os.environ.get('REPO_ROOT') or _os.path.abspath(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','..','..'))
D=ROOT+'/permutation-counts/power-equation-family/data/'
def load(f):
    out={}
    for line in open(f):
        if line.startswith('#') or not line.strip(): continue
        k,v=line.split(':'); a,b=map(int,k.split()); out[(a,b)]=list(map(int,v.split()))
    return out
tot=mis=0
for g in ['S','A','B','D','G3','G4']:
    theirs=load(D+g+'_normalized.txt'); mine=load('my_'+g+'.txt')
    assert set(theirs)==set(mine)
    for k in theirs:
        t,m=theirs[k],mine[k]
        assert len(t)==len(m)==101,(g,k,len(t),len(m))
        for n in range(101):
            tot+=1
            if t[n]!=m[n]: mis+=1; print('MISMATCH',g,k,n,t[n],m[n])
print('normalized formula re-implementation vs data:',tot,'values, mismatches',mis)
