# Audit 2026-12-14: read bd200.txt (Delta(n), n = 1..200, all 45 pairs) and test the Result 3 claims
def v2(x):
    k=0
    while x%2==0: x//=2; k+=1
    return k
def lp(x):
    d=2
    while x%d: d+=1
    return d
bad=[]; extra={}; evensign={}
for line in open('bd200.txt'):
    w=line.split(); a,b=int(w[0]),int(w[1]); vals=w[2:]
    assert len(vals)==200 and 'FRAC' not in vals
    dl=[int(x) for x in vals]
    if a%2 or b%2:
        M=2**(v2(a*b)+1)
        for n in range(1,201):
            if n%M and dl[n-1]!=0: bad.append((a,b,n))
        zeros=[n for n in range(1,201) if n%M==0 and dl[n-1]==0]
        # predicted rule
        pred=[]
        for n in range(1,201):
            if n%M: continue
            z=False
            if a%2 and n<lp(a): z=True
            if b%2 and n<lp(b): z=True
            if z: pred.append(n)
        if zeros or pred: extra[(a,b)]=(zeros,pred)
    else:
        pos=[n for n in range(1,201) if dl[n-1]>0]; zer=[n for n in range(1,201) if dl[n-1]==0]
        evensign[(a,b)]=(pos,zer)
print('odd-exponent theorem violations n<=200:',bad)
for k,(z,p) in sorted(extra.items()): print(k,'zeros',z,'predicted',p,'OK' if z==p else 'DIFF')
for k,(pos,zer) in sorted(evensign.items()):
    if pos or zer: print('even',k,'positive at',pos,'zero at',zer)
print('even pairs:',len(evensign))
