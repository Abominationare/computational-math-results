#!/bin/sh
# brute force: S n<=10, A n<=10, B,D n<=8, G3 n<=6, G4 n<=6, all 1<=a<=b<=10
set -e
gcc -O3 -o brute brute.c
mkdir -p check
: > check/brute.txt
for n in 1 2 3 4 5 6 7 8 9 10; do ./brute 1 1 0 $n 10 >> check/brute.txt 2>/dev/null; ./brute 1 1 1 $n 10 >> check/brute.txt 2>/dev/null; done
for n in 1 2 3 4 5 6 7 8; do ./brute 2 1 0 $n 10 >> check/brute.txt 2>/dev/null; ./brute 2 2 0 $n 10 >> check/brute.txt 2>/dev/null; done
for n in 1 2 3 4 5 6; do ./brute 3 1 0 $n 10 >> check/brute.txt 2>/dev/null; ./brute 4 1 0 $n 10 >> check/brute.txt 2>/dev/null; done
