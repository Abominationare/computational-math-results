#!/bin/bash
# Longer overlap: dfs.c (method 2) against runs.c tables (method 1) for the non-regular settings.
cd "$(dirname "$0")"
for spec in "2 3 10 36" "2 4 10 34" "3 1 120 50" "3 1 102 36" "3 2 012 20" "3 2 102 20" "3 2 120 20" "3 3 012 20" "3 3 102 20" "3 3 120 20" "3 4 012 20" "3 4 102 20" "3 4 120 20"; do
  set -- $spec
  a=$(./dfs $1 $2 0 $3 $4 10)
  b=$(head -c 100000 ../data/tables/runs_$1_$2_$3.txt | tr ' ' '\n' | head -n $(( $4 + 1 )) | xargs)
  [ "$a" = "$b" ] && echo "$1 $2 $3 agree n<=$4" || echo "$1 $2 $3 MISMATCH"
done
