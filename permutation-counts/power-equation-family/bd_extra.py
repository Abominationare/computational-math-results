# Follow-up checks for Result 3 (AI-generated).
# (1) a, b both even: Delta(n) = N_D/|D_n| - N_B/|B_n| for n = 1..NMAX, from formula.py; is it ever 0?
#     Where does its sign change?
# (2) a or b odd: the zeros of Delta(n) at multiples of 2^(v2(ab)+1) (bd_difference.py) versus the
#     rule proved in the README: Delta(n) = 0 if n < p(a') for an odd exponent a', where p = least prime factor.
import sys
from math import factorial
from groups import EMAX
import formula
from bd_difference import delta_series

NMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 200
def lpf(x):
    p = 2
    while x % p: p += 1
    return p
ok = True
print(f"(1) a, b both even, n = 1..{NMAX}")
for a in range(2, EMAX + 1, 2):
    for b in range(a, EMAX + 1, 2):
        NB = formula.counts(a, b, NMAX, 2, 1); ND = formula.counts(a, b, NMAX, 2, 2)
        d = [None] + [ND[n] * 2 // (2 ** n * factorial(n)) - NB[n] // (2 ** n * factorial(n)) for n in range(1, NMAX + 1)]
        zeros = [n for n in range(1, NMAX + 1) if d[n] == 0]
        pos = [n for n in range(1, NMAX + 1) if d[n] > 0]
        print(f"  ({a},{b}): zeros {zeros or 'none'}; Delta > 0 at {pos if pos else 'no n'} (Delta < 0 elsewhere)")
        ok = ok and not zeros
print(f"(2) a or b odd: zeros of Delta at multiples of 2^(v2(ab)+1), n = 1..{NMAX}, versus the rule")
for a in range(2, EMAX + 1):
    for b in range(a, EMAX + 1):
        if a % 2 == 0 and b % 2 == 0: continue
        aa, bb = (a, b) if a % 2 else (b, a)
        k = (bb & -bb).bit_length() - 1
        dl = delta_series(aa, bb, NMAX)
        obs = [n for n in range(1, NMAX + 1) if n % 2 ** (k + 1) == 0 and dl[n] == 0]
        T = max(lpf(a) if a % 2 else 0, lpf(b) if b % 2 else 0)
        pred = [n for n in range(1, NMAX + 1) if n % 2 ** (k + 1) == 0 and n < T]
        if obs != pred: ok = False
        if obs or pred: print(f"  ({a},{b}): observed {obs}, rule {pred}")
print("all as stated:", ok)
sys.exit(0 if ok else 1)
