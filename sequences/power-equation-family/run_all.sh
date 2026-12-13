#!/bin/sh
# Rerun everything in this folder (AI-generated). Needs gcc, Python 3 and GAP.
set -e
cd "$(dirname "$0")"
python3 tables.py 100        # method 1: data/*.txt and data/all_sequences.json
./run_brute.sh               # method 3: check/brute.txt
./run_gap.sh                 # method 4: check/gap.txt
python3 compare.py           # methods 1-4 against each other (method 2 runs inside)
python3 real_classes.py 60   # N(2,2)/|H| = number of real classes
python3 bd_difference.py 200 # B_n / D_n difference (Result 3)
python3 bd_extra.py 200      # both-even case and the small extra zeros
