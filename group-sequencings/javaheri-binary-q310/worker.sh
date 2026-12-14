#!/bin/bash
# worker.sh listfile tag: export the Cayley tables of the groups in listfile (25 at a time), run terrace_sa
# (300 s limit, seed 1), run the unchanged Python verifier on orders <= 500, delete each table after use.
V=../javaheri-double-sequences
list=$1; tag=$2; mkdir -p work/tabs_$tag work/out
split -l 25 -d -a 4 $list work/tabs_$tag/chunk_
for ch in work/tabs_$tag/chunk_*; do
  { echo 'Read("export_one.g");'; awk -v d=work/tabs_$tag '{printf "ExportOne(%d,%d,\"%s/%d_%d.txt\");\n",$1,$2,d,$1,$2}' $ch; echo 'QUIT;'; } | gap -q -o 4g
  while read n i; do
    f=work/tabs_$tag/${n}_${i}.txt
    ./terrace_sa $f $n $i 300 1 >> work/out/certs_$tag.txt 2>> work/out/log_$tag.txt
    if [ $n -le 500 ]; then
      grep "^FOUND $n $i " work/out/certs_$tag.txt > work/tabs_$tag/c.txt
      python3 $V/verify_py.py $f -- work/tabs_$tag/c.txt >> work/out/pyver_$tag.txt 2>&1
    fi
    rm -f $f
  done < $ch
done
echo DONE >> work/out/log_$tag.txt
