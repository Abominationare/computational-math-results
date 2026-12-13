#!/bin/sh
# Rerun everything: export tables, search all 583 groups of order 4..64 x 4 properties, verify.
set -e
gap -q export.g                       # writes tables.txt (about 4.5 MB, not kept in git)
gcc -O3 -o search search.c
grep ^G tables.txt | awk '{print $2, $3}' | while read n i; do
  for p in DS DR DH DSH; do echo "$n $i $p"; done
done | xargs -P4 -L1 sh -c './search tables.txt $0 $1 $2 120 7 2>/dev/null' | sort -k2,2n -k3,3n -k4,4 > new_certificates.txt
python3 verify_py.py tables.txt -- new_certificates.txt
echo 'Read("verify.g"); VerifyFile("new_certificates.txt"); CheckCoverage("new_certificates.txt",4,64); QUIT;' | gap -q
