# Audit 2026-12-14: compare the audit brute force (bf_all.txt in the cwd) with data/<group>_normalized.txt
import os as _os
ROOT=_os.environ.get('REPO_ROOT') or _os.path.abspath(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','..','..'))
D=ROOT+'/permutation-counts/power-equation-family/data/'
def load(f):
    out={}
    for line in open(f):
        if line.startswith('#') or not line.strip(): continue
        k,v=line.split(':'); a,b=map(int,k.split()); out[(a,b)]=list(map(int,v.split()))
    return out
T={g:load(D+g+'_normalized.txt') for g in ['S','A','B','D','G3','G4']}
tot=mis=0; rng={}
for line in open('bf_all.txt'):
    w=line.split()
    if 'NONINT' in line: print(line); continue
    g,n,a,b,v=w[0],int(w[1]),int(w[2]),int(w[3]),int(w[4])
    tot+=1; rng[g]=max(rng.get(g,0),n)
    if T[g][(a,b)][n]!=v: mis+=1; print('MISMATCH',g,n,a,b,v,T[g][(a,b)][n])
print('audit brute force vs data:',tot,'values, ranges',rng,'mismatches',mis)
