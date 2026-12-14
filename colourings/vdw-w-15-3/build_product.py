# W(15,3) colouring of length 3*938 from Baur's 10-colouring via the Z_3 blow-up.
import sys
beta=[ord(ch)-97 for ch in open(sys.argv[1]).read().strip()]
assert len(beta)==938 and set(beta)<=set(range(10))
pal={0:[0,1,2,3,4,10,11,12,13,14], 1:list(range(10)), 2:list(range(5,15))}
col=[pal[u][beta[t]] for t in range(938) for u in range(3)]
alpha='abcdefghijklmnopqrstuvwxyz'
print(''.join(alpha[c] for c in col))
