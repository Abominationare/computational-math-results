#!/bin/sh
# Rebuild and check everything (GAP 4.12.1 with SmallGrp 1.5.3 incl. the extra data; Python 3 with NumPy).
# Verifiers are the unchanged ones from ../javaheri-double-sequences.
set -e
V=../javaheri-double-sequences
python3 check_formula.py construct.py 3 3001                 # table-free check of the construction
echo 'MAXM:=499;; Read("export_dic.g");' | gap -q              # maps.txt: SmallGroup id of Dic_4m and positions of a^j b^e
python3 make_certs.py construct.py maps.txt > certs.txt
echo "Read(\"$V/verify.g\"); VerifyFile(\"certs.txt\"); QUIT;" | gap -q
echo 'MAXN:=700;; Read("export_tables.g");' | gap -q           # Cayley tables for orders <= 700
awk '$2<=700' certs.txt > certs_le700.txt
python3 $V/verify_py.py tables -- certs_le700.txt
