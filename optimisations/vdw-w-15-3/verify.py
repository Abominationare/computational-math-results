# Independent brute-force checker: no monochromatic x, x+d, x+2d in the string.
import sys
s=open(sys.argv[1]).read().strip(); n=len(s); k=int(sys.argv[2])
assert len(set(s))<=k, set(s)
bad=0
for x in range(n):
    for d in range(1,(n-1-x)//2+1):
        if s[x]==s[x+d]==s[x+2*d]: bad+=1
print("length",n,"colours used",len(set(s)),"mono APs",bad, "APs checked", sum((n-1-x)//2 for x in range(n)))
