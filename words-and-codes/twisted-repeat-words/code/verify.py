"""Second method for every table: dfs.c (direct letter-by-letter comparison of every new
suffix x.sigma(x); shares no code with runs.c or the automata) and, for small n, a Python
brute force over all k^n words checking every factor. Prints agreement ranges."""
import subprocess, sys, json, itertools, os
DFS = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'dfs')
def dfs(k, m, rev, perm, n):
    out = subprocess.run([DFS, str(k), str(m), str(rev), perm, str(n), '8'], capture_output=True, text=True, check=True).stdout
    return list(map(int, out.split()))
def brute(k, m, rev, perm, n):
    P = list(map(int, perm)); res = []
    for N in range(n+1):
        c = 0
        for w in itertools.product(range(k), repeat=N):
            ok = True
            for i in range(N):
                for L in range(m, (N-i)//2+1):
                    x = w[i:i+L]; y = x[::-1] if rev else x
                    if tuple(P[a] for a in y) == w[i+L:i+2*L]: ok = False; break
                if not ok: break
            c += ok
        res.append(c)
    return res
if __name__ == '__main__':
    spec = json.load(open(sys.argv[1]))   # list of {k,m,rev,perm,terms,dfs_n,brute_n}
    allok = True
    for s in spec:
        t = s['terms']; d = dfs(s['k'], s['m'], s['rev'], s['perm'], s['dfs_n']); b = brute(s['k'], s['m'], s['rev'], s['perm'], s['brute_n'])
        ok = t[:len(d)] == d[:len(t)] and t[:len(b)] == b[:len(t)]
        allok &= ok
        print(s['k'], s['m'], 'rev' if s['rev'] else 'mor', s['perm'], 'dfs n<=%d' % min(len(d)-1, len(t)-1), 'brute n<=%d' % (len(b)-1), 'OK' if ok else 'MISMATCH', flush=True)
    print('ALL OK' if allok else 'SOME MISMATCH')
