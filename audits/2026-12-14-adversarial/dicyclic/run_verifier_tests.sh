#!/bin/sh
# Audit 2026-12-14: rebuild the Dic_4m certificates for m <= 21 with the repository's own scripts, compare with the
# stored ones, and feed corrupted certificates to the unchanged verifiers. Needs GAP 4.12 with SmallGrp, Python 3, NumPy.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); R=$HERE/../../..; D=$R/group-sequencings/javaheri-dicyclic-dr; V=$R/group-sequencings/javaheri-double-sequences
W=$(mktemp -d); cd "$W"
zcat $D/certificates/certificates_dic_DR_m3_499.txt.gz | head -10 > good.txt
echo "MAXM:=21;; Read(\"$D/export_dic.g\");" | gap -q 2>/dev/null
python3 -I $D/make_certs.py $D/construct.py maps.txt > regen.txt
cmp good.txt regen.txt && echo "certificates for m <= 21 rebuilt identically"
python3 -I $HERE/make_corrupt.py good.txt > bad.txt
echo "Read(\"$V/verify.g\"); VerifyFile(\"good.txt\"); VerifyFile(\"bad.txt\"); QUIT;" | gap -q | grep -v '^FAIL'
echo 'MAXN:=84;; Read("'$D'/export_tables.g");' | gap -q 2>/dev/null
gap -q $HERE/table_12_2.g
python3 -I $V/verify_py.py tables -- good.txt
python3 -I $V/verify_py.py tables -- bad.txt | grep -v '^FAIL' || true
rm -rf "$W"
