#!/bin/sh
# Benchmark: the 36 cases in cases.txt (orders 80-133), 60 s per case, 4 cases in parallel,
# with search_sa (the search of the earlier runs) and search_plex. Every sequence found is then
# checked with the unchanged verify_py.py. Run from this folder.
set -e
mkdir -p tables
awk '{print "ExpT("$1","$2");"}' cases.txt | sort -u > /tmp/bench_exp.g
(cat export_cases.g /tmp/bench_exp.g; echo 'QUIT;') | gap -q -o 4g
gcc -O3 -march=native -o search_sa ../search_sa.c -lm
gcc -O3 -march=native -o search_plex ../search_plex.c
./bench.py ./search_sa 60 1 search_sa_60s.tsv
./bench.py ./search_plex 60 1 search_plex_60s.tsv
python3 ../verify_py.py tables -- search_sa_60s.tsv.certs
python3 ../verify_py.py tables -- search_plex_60s.tsv.certs
