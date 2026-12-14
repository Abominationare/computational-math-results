#!/bin/bash
SW=${SW:-sweep}
# usage: run.sh tag "geng args"   -> splits 4 ways, prints combined summary
tag=$1; shift; args="$*"; mkdir -p out
s=$(date +%s.%N)
for r in 0 1 2 3; do (nauty-geng -q $args $r/4 | ./$SW > out/${tag}_$r.txt) & done; wait
e=$(date +%s.%N)
tot=$(cat out/${tag}_*.txt | awk -F= '/^graphs=/{s+=$2} END{print s}')
printf "[%s] geng %s : graphs=%s time=%.1fs viol_lines=%s\n" "$tag" "$args" "$tot" $(echo "$e-$s"|bc) $(grep -c VIOL out/${tag}_*.txt | awk -F: '{s+=$2}END{print s}')
for c in "MIN 6ii" "MIN 6iii" "MIN 6ivb" "MIN 7 " "MINX 6ii" "MINX 6iii" "MINX 6ivb" "MINX 7 "; do grep -h "$c" out/${tag}_*.txt | sort -k4 -g | head -1; done
