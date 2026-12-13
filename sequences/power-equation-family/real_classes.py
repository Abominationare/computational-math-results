# Check (AI-generated): N(2,2,n)/|G| equals the number of real conjugacy classes of G.
# Real classes are counted here directly from cycle types, with no root counting:
#  * A_n: an even cycle type of S_n is one A_n-class unless its parts are distinct and odd,
#    in which case it splits into two A_n-classes, which are real iff (n - #parts)/2 is even
#    (classical; e.g. James & Kerber, The Representation Theory of the Symmetric Group, 2.5).
#  * Z_r wr S_n: class = multiset of (L, e); its inverse class is {(L, -e)}; real iff
#    the multiplicity of (L,e) equals that of (L,-e) for all L, e.
import sys
from classes import partitions, coloured_classes
from collections import Counter

def real_An(n):
    t = 0
    for P in partitions(n):
        if (n - len(P)) % 2: continue                      # odd permutation
        if len(set(P)) == len(P) and all(q % 2 for q in P):
            t += 2 if ((n - len(P)) // 2) % 2 == 0 else 0
        else:
            t += 1
    return t if n >= 2 else 1

def real_wreath(n, r):
    t = 0
    for cl in coloured_classes(n, r):
        c = Counter(cl)
        if all(c[(L, e)] == c[(L, (-e) % r)] for (L, e) in c): t += 1
    return t

def load(g):
    for line in open(f"data/{g}_normalized.txt"):
        if line.startswith("2 2:"): return list(map(int, line.split(":")[1].split()))

if __name__ == "__main__":
    nA = int(sys.argv[1]) if len(sys.argv) > 1 else 60
    A = load("A"); ok = all(A[n] == real_An(n) for n in range(nA + 1))
    print(f"A_n:  N(2,2)/|A_n| = number of real classes of A_n for n = 0..{nA}: {ok}")
    for g, r, nm in (("S", 1, 40), ("B", 2, 22), ("G3", 3, 14), ("G4", 4, 11)):
        T = load(g); okg = all(T[n] == real_wreath(n, r) for n in range(nm + 1))
        print(f"{g}: N(2,2)/|G| = number of real classes for n = 0..{nm}: {okg}")
        ok = ok and okg
    sys.exit(0 if ok else 1)
