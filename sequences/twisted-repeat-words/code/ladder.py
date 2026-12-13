"""Third check for k = 3, sigma = (0 1)(2), m = 1: count self-avoiding walks of length n
on the ladder Z x {0,1} starting at (0,0) by direct walk enumeration (no words involved),
and compare with the word table. The encoding is 0 = step right, 1 = step left,
2 = step to the other row; see README for the proof that the two counts are equal."""
import sys
def saw(nmax):
    cnt = [0]*(nmax+1)
    def go(p, seen, n):
        cnt[n] += 1
        if n == nmax: return
        x, y = p
        for q in ((x+1, y), (x-1, y), (x, 1-y)):
            if q not in seen:
                seen.add(q); go(q, seen, n+1); seen.remove(q)
    go((0, 0), {(0, 0)}, 0)
    return cnt
t = list(map(int, open(sys.argv[1]).read().split()))
n = int(sys.argv[2]) if len(sys.argv) > 2 else 30
s = saw(n)
print('ladder SAW counts n <= %d:' % n, 'agree' if s == t[:n+1] else 'DIFFER')
# closed form 8F(n) - n (n even), 8F(n) - 4 (n odd), n >= 2 (Zeilberger; OEIS A038577)
F = [0, 1]
while len(F) < len(t): F.append(F[-1] + F[-2])
ok = all(t[i] == (8*F[i] - (i if i % 2 == 0 else 4)) for i in range(2, len(t)))
print('closed form on all %d table terms:' % len(t), 'agree' if ok else 'DIFFER')
