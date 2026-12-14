#!/bin/bash
# Rerun everything (about 15 min on 4 cores, plus about 10 min for the GAP verifiers).
# Needs GAP 4.12.1 with SmallGrp 1.5.3, gcc, Python 3 with NumPy. AI-generated (Claude).
set -e
V=../javaheri-double-sequences
echo 'Read("enum_construct.g"); Print(EnumA(1000, "work_A.txt"), "\n"); QUIT;' | gap -q -o 8g
echo 'Read("enum_library.g"); Print(ScanLibrary(1000, "work_B.txt"), "\n"); QUIT;' | gap -q -o 8g
sort -k1,1n -k2,2n work_A.txt | diff - groups_le_1000.txt && echo "method A list = groups_le_1000.txt"
comm -3 <(sort work_A.txt) <(sort work_B.txt)     # expected: only 256 1, 512 1, 768 1, 768 56093 (orders the scan skips)
gcc -O3 -march=native -o terrace_sa terrace_sa.c -lm
rm -rf work; mkdir -p work
for k in 0 1 2 3; do awk -v k=$k 'NR%4==k' groups_le_1000.txt > work/l$k; done
for k in 0 1 2 3; do ./worker.sh work/l$k $k & done; wait
cat work/out/certs_*.txt | sort -k1,1 -k2,2n -k3,3n > work/certs.txt
grep ^SEQ work/certs.txt > work/seq.txt; grep ^FOUND work/certs.txt > work/dr.txt
grep -h "ok," work/out/pyver_*.txt | awk '{s+=$1; f+=$3} END {print "verify_py.py: " s " ok, " f " failed"}'
python3 make_corrupt.py work/seq.txt work/dr.txt && mv seq_corrupt.txt dr_corrupt.txt work/
gap -q -o 8g <<'GAP'
Read("verify_seq.g"); VerifySeqFile("work/seq.txt"); VerifySeqFile("work/seq_corrupt.txt");
Read("../javaheri-double-sequences/verify.g"); VerifyFile("work/dr.txt"); VerifyFile("work/dr_corrupt.txt");
Print("orders 256, 512: SmallGroup(.,1) cyclic: ", IsCyclic(SmallGroup(256,1)), " ", IsCyclic(SmallGroup(512,1)), "\n");
QUIT;
GAP
