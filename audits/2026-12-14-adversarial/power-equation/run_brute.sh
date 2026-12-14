# Audit 2026-12-14: brute force for all groups and small n (./bf compiled from brute.c in the cwd)
for spec in "S 1 1 0 9" "A 1 1 1 10" "B 2 1 0 7" "D 2 2 0 8" "G3 3 1 0 6" "G4 4 1 0 6"; do
 set -- $spec; g=$1; for n in $(seq 1 $5); do ./bf $2 $3 $4 $n | sed "s/^/$g $n /"; done
done > bf_all.txt 2>&1
