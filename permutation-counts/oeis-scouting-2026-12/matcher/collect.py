# Collect every computed sequence into one JSON file.
import sys, json
from math import factorial
import os; R=os.path.join(os.path.dirname(os.path.abspath(__file__)),".."); sys.path.insert(0,R+"/perm"); sys.path.insert(0,R+"/signed")
import roots_gf, bn_classes
out=[]
C={}
for line in open(R+"/eca/all.txt"):
    r,n,p,c,g=map(int,line.split()); C.setdefault(r,{})[n]=(p,c,g)
for r in sorted(C):
    for k,nm in enumerate(["periodic configurations","cycles","Garden-of-Eden configurations"]):
        out.append({"family":"ECA","id":f"ECA rule {r}: {nm} on cycle C_n","offset":1,"terms":[C[r][n][k] for n in sorted(C[r])]})
for a in range(2,9):
    for b in range(a,9):
        q=roots_gf.N(a,b,30)
        out.append({"family":"S_n","id":f"#(x,y) in S_n^2 with x^{a}=y^{b}","offset":0,"terms":q})
        out.append({"family":"S_n","id":f"#(x,y) in S_n^2 with x^{a}=y^{b}, divided by n!","offset":0,"terms":[x//factorial(n) for n,x in enumerate(q)]})
        q=[bn_classes.N(a,b,n) for n in range(19)]
        out.append({"family":"B_n","id":f"#(x,y) in B_n^2 with x^{a}=y^{b}","offset":0,"terms":q})
        out.append({"family":"B_n","id":f"#(x,y) in B_n^2 with x^{a}=y^{b}, divided by 2^n n!","offset":0,"terms":[x//(2**n*factorial(n)) for n,x in enumerate(q)]})
S=["xx (squares)","x rev(x)","x shift(x)","x shift(rev(x))"]
for line in open(R+"/words/all_words.txt"):
    a,_,b=line.partition(":"); k,m,s=map(int,a.split()); q=[int(x) for x in b.split()]
    out.append({"family":"words","id":f"{k}-ary words avoiding {S[s]} with |x|>={m}","offset":0,"terms":q})
json.dump(out,open(R+"/data/all_sequences.json","w"))
print(len(out))
