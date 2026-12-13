# Compare the three independent computations and the 13 published terms (AI-generated).
import sys
def load(f):
    d = {}
    for line in open(f):
        if line.strip() and not line.startswith('#'):
            n, v = line.split(); d[int(n)] = int(v)
    return d
gf, ch, br, pa = (load(f) for f in ("a232219_gf_1_200.txt", "chars_1_32.txt", "brute_1_11.txt", "paper_terms.txt"))
for name, other in (("characters", ch), ("brute force", br), ("paper/OEIS", pa)):
    bad = [n for n in other if other[n] != gf[n]]
    print(f"cycle-type formula vs {name}: n = {min(other)}..{max(other)}, mismatches: {bad or 'none'}")
    if bad: sys.exit(1)
