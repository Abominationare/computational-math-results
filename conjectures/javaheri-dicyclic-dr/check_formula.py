#!/usr/bin/env python3
"""Table-free check: Dic_{4m} arithmetic written out again here; checks the DR condition of Def. 1.1 (ii)."""
import sys, importlib.util
from collections import Counter
spec = importlib.util.spec_from_file_location('c', sys.argv[1]); C = importlib.util.module_from_spec(spec); spec.loader.exec_module(C)
def ok(m):
    M = 2*m
    def mul(x, y):
        # a^i b^e a^j b^f = a^(i + (-1)^e j) b^(e+f), and b^2 = a^m
        i, e = x; j, f = y
        k = i + (j if e == 0 else -j); s = e + f
        if s == 2: k += m; s = 0
        return (k % M, s)
    els = [(i, e) for i in range(M) for e in (0, 1)]
    one = (0, 0)
    inv = {x: next(y for y in els if mul(x, y) == one) for x in els} if m < 60 else \
          {(i, e): ((-i) % M, 0) if e == 0 else ((i + m) % M, 1) for i, e in els}
    if m >= 60: assert all(mul(x, inv[x]) == one for x in els)
    g = C.dr_sequence(m); L = len(g)
    q = [mul(inv[g[t-1]], g[t]) for t in range(L)]
    want = Counter({x: 2 for x in els if x != one})
    return L == 2*(4*m-1) and Counter(g) == want and Counter(q) == want
lo, hi = int(sys.argv[2]), int(sys.argv[3])
bad = [m for m in range(lo, hi+1, 2) if not ok(m)]
print(f'odd m in [{lo},{hi}]: {len(range(lo,hi+1,2))} checked, failures: {bad}')
