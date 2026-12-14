# audit DFS for letterwise twists: words avoiding x.pi(x), |x|>=m
import sys,glob,os
import os as _os
ROOT=_os.environ.get('REPO_ROOT') or _os.path.abspath(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','..','..'))
def count(k,perm,m,N):
    cnt=[0]*(N+1); w=[]
    def bad():
        n=len(w)
        for L in range(m,n//2+1):
            if all(w[n-L+j]==perm[w[n-2*L+j]] for j in range(L)): return True
        return False
    def go():
        cnt[len(w)]+=1
        if len(w)==N: return
        for c in range(k):
            w.append(c)
            if not bad(): go()
            w.pop()
    go(); return cnt
T=ROOT+'/words-and-codes/twisted-repeat-words/data/tables/'
specs=[(2,(1,0),3,24),(2,(1,0),4,24),(3,(1,2,0),1,30),(3,(0,1,2),2,13),(3,(1,0,2),2,13),(3,(1,2,0),2,13),(3,(0,1,2),3,13),(3,(1,0,2),1,26)]
for k,perm,m,N in specs:
    c=count(k,list(perm),m,N)
    fs=[f for f in glob.glob(T+'runs_%d_%d_*.txt'%(k,m)) if os.path.basename(f).split('_')[3][:-4]==''.join(map(str,perm))]
    t=list(map(int,open(fs[0]).read().split())) if fs else None
    print(k,perm,m,'files',[os.path.basename(f) for f in fs],'agree n<=%d:'%N, t is not None and t[:N+1]==c, flush=True)
