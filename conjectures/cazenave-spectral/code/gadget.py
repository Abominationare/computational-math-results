import sys, numpy as np, networkx as nx
L=int(sys.argv[1]); best=[]
for line in sys.stdin:
    g=line.strip()
    if not g: continue
    G=nx.from_graph6_bytes(g.encode()); k=G.number_of_nodes()
    if max(d for _,d in G.degree())<3: continue
    seen=set()
    for v in G:
        if G.degree(v)>2: continue
        H=G.copy(); prev=v
        for i in range(L): H.add_edge(prev,k+i); prev=k+i
        A=nx.to_numpy_array(H); D=np.diag(A.sum(1))
        la=np.linalg.eigvalsh(A)[-1]; mu=np.linalg.eigvalsh(D-A)[-1]
        f=mu*mu-4*la-8
        best.append((f,g,v,la,mu))
best.sort()
for b in best[:8]: print("%.6f %s v=%d lam=%.6f mu=%.6f"%b)
