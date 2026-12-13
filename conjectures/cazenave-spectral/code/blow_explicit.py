import sys, numpy as np, networkx as nx, itertools
def build(g6,c,s):
    B=nx.from_graph6_bytes(g6.encode()); G=nx.Graph(); parts=[]
    idx=0
    for i in range(B.number_of_nodes()):
        parts.append(list(range(idx,idx+s[i]))); G.add_nodes_from(parts[-1]); idx+=s[i]
        if c[i]: G.add_edges_from(itertools.combinations(parts[-1],2))
    for i,j in B.edges(): G.add_edges_from((u,v) for u in parts[i] for v in parts[j])
    return G
def slacks(G):
    A=nx.to_numpy_array(G); D=np.diag(A.sum(1)); wa=np.linalg.eigvalsh(A); wl=np.linalg.eigvalsh(D-A)
    l2=wa[-2]; mu1,mu2=wl[-1],wl[-2]; rk=int(np.sum(abs(wa)>1e-7)); d=dict(G.degree())
    R=sum(1/np.sqrt(d[u]*d[v]) for u,v in G.edges()); rad=nx.radius(G)
    return [mu2**2-4*l2-1, mu1**2-4*l2-8, R-1.5*np.sqrt(rk)-1+1.5*np.sqrt(2), R-rad-np.sqrt(2)+1.5]
if __name__=="__main__":
    g6,c,s=sys.argv[1],[int(x) for x in sys.argv[2]],[int(x) for x in sys.argv[3].strip(',').split(',')]
    G=build(g6,c,s); print(G.number_of_nodes(), nx.to_graph6_bytes(G,header=False).decode().strip(), ["%.10g"%x for x in slacks(G)])
