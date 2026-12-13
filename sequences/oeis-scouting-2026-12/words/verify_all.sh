#!/bin/bash
# compare the C backtracker with brute force for every (k,m,s); binary to n=14, ternary to n=9
cd "$(dirname "$0")"; bad=0
for k in 2 3; do for m in 1 2 3 4; do for s in 0 1 2 3; do
  n=$([ $k = 2 ] && echo 14 || echo 9)
  a=$(./words $k $m $s $n | xargs); b=$(python3 -I words_brute.py $k $m $s $n | xargs)
  [ "$a" = "$b" ] || { echo "MISMATCH $k $m $s"; bad=$((bad+1)); }
done; done; done; echo "words configs checked: 32, mismatches $bad"
