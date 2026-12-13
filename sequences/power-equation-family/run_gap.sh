#!/bin/sh
# GAP character tables: S, A n<=10; B, D n<=8; G3, G4 n<=6; all 1<=a<=b<=10
mkdir -p check
cat > check/gaprun.g <<'G'
Read("gapcheck.g");
RunAll(1,1,false,10,10); RunAll(1,1,true,10,10);
RunAll(2,1,false,8,10); RunAll(2,2,false,8,10);
RunAll(3,1,false,6,10); RunAll(4,1,false,6,10);
QUIT;
G
gap -q -o 8g check/gaprun.g > check/gap.txt
