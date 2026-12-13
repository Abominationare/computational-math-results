#!/bin/bash
# Rebuild everything in this folder. AI-generated (Claude); see README.
set -e
cd "$(dirname "$0")"
gcc -O3 -march=native -fopenmp -o code/runs code/runs.c
gcc -O3 -fopenmp -o code/dfs code/dfs.c
cd data
python3 ../code/batch_regular.py                       # reversed twists: proved GFs -> regular_results.json
while read k m p n; do                                   # letterwise twists, method 1 (about 50 min on 4 cores)
  ../code/runs $k $m $p $n 12 > tables/runs_${k}_${m}_${p}.txt
done < ../code/jobs_final.txt
python3 ../code/mkspec.py && python3 ../code/verify.py verify_spec.json   # method 2 + brute force, small n
../code/verify_long.sh                                   # method 2, longer overlap (about 7 min)
python3 ../code/compare_scouting.py
python3 ../code/ladder.py tables/runs_3_1_102.txt 30
cat ../code/upper_jobs.txt | xargs -P 3 -L 1 sh -c 'python3 ../code/upper.py $0 $1 $2 $3' > tables/upper.txt
# OEIS match (needs a local snapshot, see README): python3 ../code/match.py <oeis-local dir>
