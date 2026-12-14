#!/bin/sh
# Rerun the audit's own checks (AI-generated, 2026-12-14). Needs Python 3 with NumPy (and SciPy for the
# twisted-words DFA check), gcc, and GAP 4.12 with SmallGrp for the Dic_4m verifier tests.
# About 15 minutes on 4 cores; the B_n/D_n brute force uses about 0.5 GB of memory at D_8.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); R=$HERE/../..
W=$(mktemp -d); echo "working directory $W"
# 1. Dic_4m (PR 23)
python3 -I $HERE/dicyclic/check_dic_independent.py 3 401 $R/group-sequencings/javaheri-dicyclic-dr/construct.py
sh $HERE/dicyclic/run_verifier_tests.sh
# 2. product formula, B_n/D_n, A232219 (PRs 17-20)
cd $W
for g in S A B D G3 G4; do echo $g; done | xargs -P 4 -I{} sh -c "python3 -I $HERE/power-equation/formula_reimpl.py {} 100 > my_{}.txt"
python3 -I $HERE/power-equation/compare_formula.py
gcc -O3 -o bf $HERE/power-equation/brute.c && sh $HERE/power-equation/run_brute.sh && python3 -I $HERE/power-equation/compare_brute.py
python3 -I $HERE/power-equation/check_raw.py
(for a in $(seq 2 10); do for b in $(seq $a 10); do echo "$a $b"; done; done) | xargs -P 4 -L 1 sh -c "python3 -I $HERE/power-equation/bd_difference_200.py \$0 \$1 200" > bd200.txt
python3 -I $HERE/power-equation/analyse_bd.py
python3 -I $HERE/a232219/check_terms.py
# 3. twisted-repeat words (PR 21)
python3 -I $HERE/twisted-words/transfer_matrix_gf.py
python3 -I $HERE/twisted-words/letterwise_dfs.py
T=$R/words-and-codes/twisted-repeat-words/data/tables
python3 $HERE/twisted-words/upper_dfa_counts.py 3 3 11 0,1,2 $T/runs_3_3_012.txt
python3 $HERE/twisted-words/upper_dfa_counts.py 3 3 11 1,0,2 $T/runs_3_3_102.txt
rm -rf $W
