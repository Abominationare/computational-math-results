# Write the tables (AI-generated): data/<group>_normalized.txt  (N/|H|, n = 0..NMAX_NORM)
# and data/<group>_raw.txt (N, n = 0..30), one line "a b: t0 t1 ..." per exponent pair,
# plus data/all_sequences.json for the OEIS matcher (terms from n = 1).
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from groups import GROUPS, EMAX
import formula
NMAX_NORM = int(sys.argv[1]) if len(sys.argv) > 1 else 100
os.makedirs("data", exist_ok=True)
seqs = []
for g, (r, p, ev) in GROUPS.items():
    order = formula.order(NMAX_NORM, r, p, ev)
    fn = open(f"data/{g}_normalized.txt", "w"); fr = open(f"data/{g}_raw.txt", "w")
    fn.write(f"# group {g} (r={r}, p={p}, even={ev}); N(a,b,n)/|H_n| for n = 0..{NMAX_NORM}. AI-generated (formula.py).\n")
    fr.write(f"# group {g} (r={r}, p={p}, even={ev}); N(a,b,n) for n = 0..30. AI-generated (formula.py).\n")
    for a in range(2, EMAX + 1):
        for b in range(a, EMAX + 1):
            N = formula.counts(a, b, NMAX_NORM, r, p, ev)
            norm = []
            for v, o in zip(N, order):
                assert v % o == 0, (g, a, b); norm.append(v // o)
            fn.write(f"{a} {b}: " + " ".join(map(str, norm)) + "\n")
            fr.write(f"{a} {b}: " + " ".join(map(str, N[:31])) + "\n")
            seqs.append({"id": f"{g}:x^{a}=y^{b}:raw", "family": g + "-raw", "offset": 1, "terms": N[1:31]})
            seqs.append({"id": f"{g}:x^{a}=y^{b}:norm", "family": g + "-norm", "offset": 1, "terms": norm[1:31]})
json.dump(seqs, open("data/all_sequences.json", "w"))
print(len(seqs), "sequences")
