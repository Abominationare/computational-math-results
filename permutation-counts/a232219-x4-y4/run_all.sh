#!/bin/sh
# Reruns every computation in this folder (about 8 minutes, almost all in chars.py).
set -e
cd "$(dirname "$0")"
python3 gf.py 200 > a232219_gf_1_200.txt          # < 1 s
gcc -O3 -o brute brute.c && ./brute 11 > brute_1_11.txt   # about 10 s
python3 chars.py 32 > chars_1_32.txt              # about 7 min
python3 compare.py
