"""Independent re-check (networkx + mpmath, no LAPACK/C code shared with sweep.c).
1) Recompute all four slacks for every connected graph n<=8 and compare minima with sweep.c output.
2) Re-evaluate the near-tight graphs reported by the C sweeps with 50-digit arithmetic and exact rank."""
import sys, subprocess, networkx as nx, mpmath as mp, sympy as sp
mp.mp.dps=50
def slacks(G):
    n=G.number_of_nodes(); A=mp.matrix(nx.to_numpy_array(G).tolist())
    L=mp.matrix(n,n)
    for i in range(n):
        for j in range(n): L[i,j]=(G.degree(i) if i==j else 0)-A[i,j]
    ea=sorted(mp.eigsy(A,eigvals_only=True),reverse=True); el=sorted(mp.eigsy(L,eigvals_only=True),reverse=True)
    rk=sp.Matrix(nx.to_numpy_array(G).astype(int).tolist()).rank()
    d=dict(G.degree()); R=mp.fsum(1/mp.sqrt(d[u]*d[v]) for u,v in G.edges()); rad=nx.radius(G)
    l2=ea[1]
    return [el[1]**2-4*l2-1, el[0]**2-4*l2-8, R-mp.mpf(3)/2*mp.sqrt(rk)-1+3*mp.sqrt(2)/2, R-rad-mp.sqrt(2)+mp.mpf(3)/2]
if sys.argv[1]=="all":
    for n in range(2,int(sys.argv[2])+1):
        gs=subprocess.run(["nauty-geng","-cq",str(n)],capture_output=True,text=True).stdout.split()
        mins=[min(x) for x in zip(*(slacks(nx.from_graph6_bytes(g.encode())) for g in gs))]
        print(n,len(gs),[mp.nstr(m,12) for m in mins])
else:
    for g in sys.argv[2:]:
        print(g,[mp.nstr(x,20) for x in slacks(nx.from_graph6_bytes(g.encode()))])
