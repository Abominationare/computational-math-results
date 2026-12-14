# #{(x,y) in B_n^2 : x^a = y^b}, B_n = signed permutations (hyperoctahedral group).
# Classes = multisets of signed cycles (L, e), e in {0 (positive), 1 (negative)}.
# x^a maps a cycle (L,e) to g=gcd(L,a) cycles (L/g, e*(a/g) mod 2).
# N = sum_C A_a(C) A_b(C) / |C|, A_a(C) = sum_{D: D^a=C} |D|.
import sys
from math import gcd, factorial
from fractions import Fraction
from collections import defaultdict
def partitions(n, maxp=None):
    if maxp is None: maxp=n
    if n==0: yield (); return
    for p in range(min(n,maxp),0,-1):
        for rest in partitions(n-p,p): yield (p,)+rest
def classes(n):
    for k in range(n+1):
        for P in partitions(k):
            for Q in partitions(n-k):
                yield tuple(sorted([(L,0) for L in P]+[(L,1) for L in Q]))
def size(n,cl):
    from collections import Counter
    d=2**n*factorial(n)
    for (L,e),c in Counter(cl).items(): d//= (factorial(c)*(2*L)**c) if True else 1
    return d
def power(cl,a):
    out=[]
    for L,e in cl:
        g=gcd(L,a); out+= [(L//g,(e*(a//g))%2)]*g
    return tuple(sorted(out))
def N(a,b,n):
    cls=list(classes(n)); sz={c:size(n,c) for c in cls}
    Aa=defaultdict(int); Ab=defaultdict(int)
    for D in cls:
        Aa[power(D,a)]+=sz[D]; Ab[power(D,b)]+=sz[D]
    tot=Fraction(0)
    for C in cls: tot+=Fraction(Aa[C]*Ab[C],sz[C])
    assert tot.denominator==1; return int(tot)
if __name__=="__main__":
    a,b,nmax=map(int,sys.argv[1:4])
    print(" ".join(str(N(a,b,n)) for n in range(nmax+1)))
