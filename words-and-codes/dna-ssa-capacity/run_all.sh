#!/bin/sh
# Rerun everything for words-and-codes/dna-ssa-capacity (about 3 minutes on 4 cores).
set -e
cd "$(dirname "$0")"
gcc -O3 -o search_sa search_sa.c -lm
gcc -O2 -o verify_direct verify_direct.c
gcc -O3 -o scope_bb scope_bb.c -lm
gcc -O3 -o scope_window scope_window.c -lm
# 1. certificates (unchanged checkers from the first PR, plus the separate C checker)
python3 -I verify_exact.py generating_set_m4_anneal.txt 3.036861
python3 -I verify_exact.py generating_set_m4_anneal.txt 3.036862 || echo "(expected failure at 3.036862)"
python3 -I check_walks.py generating_set_m4_anneal.txt
./verify_direct generating_set_m4_anneal.txt 14
python3 -I verify_exact.py generating_set_m4.txt 3.0338
# 2. the search: 6 short runs and 32 longer runs (seeds as in runs/anneal_runs_2026-12-14.txt)
for s in 11 12 13 14 15 16; do ./search_sa 300000 $s 0.02 0.0005; done > runs/rerun_short.txt
for s in $(seq 100 131); do
  T0=$(python3 -c "import random;random.seed($s);print(random.choice([0.03,0.06,0.1,0.2]))")
  echo "./search_sa 3000000 $s $T0 0.0003 2>/dev/null"
done | xargs -P4 -I{} sh -c "{}" > runs/rerun_long.txt
cut -c1-12 runs/rerun_short.txt runs/rerun_long.txt | sort | uniq -c
python3 -I orbits.py runs/anneal_runs_2026-12-14.txt
# 3. upper-bound scoping (estimates only, not bounds on c4 except scope_window)
for D in 4 5 6 7; do ./scope_window $D; done
./scope_bb 0 3.0368616899 1000 2
