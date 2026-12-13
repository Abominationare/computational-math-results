#!/bin/sh
# Rebuild the frames k = 2..11 from the k = 1 frame of Javaheri's Table 1.
# Seeds as used on 2026-12-13 (seed 1 for k <= 10, seed 2 for k = 11).
set -e
gcc -O3 -march=native -o extend extend.c
mkdir -p out; echo "0 0 0 1 0 1 1 1" > out/frame_k1.txt
for k in 1 2 3 4 5 6 7 8 9; do ./extend $k out/frame_k$k.txt out/frame_k$((k+1)).txt 1 100000000; done
./extend 10 out/frame_k10.txt out/frame_k11.txt 2 100000000
for k in 1 2 3 4 5 6 7 8 9 10 11; do python3 verify_frame.py $k out/frame_k$k.txt; done
