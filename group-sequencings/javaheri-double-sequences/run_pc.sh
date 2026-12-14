#!/bin/sh
# Start (or resume) the order-65+ run in tmux session "jds", working dir /root/jds.
# Usage: run_pc.sh HOURS WORKERS [extra driver.py options]   e.g. run_pc.sh 4 28
# Rerunning resumes: solved jobs are read back from certs.txt.
set -e
mkdir -p /root/jds && cd /root/jds
SRC=/mnt/c/math-runs/computational-math-results/group-sequencings/javaheri-double-sequences
cp $SRC/search_plex.c $SRC/search_sa.c $SRC/search.c $SRC/driver.py $SRC/verify.g $SRC/verify_py.py .
gcc -O3 -march=native -o search_sa search_sa.c -lm
gcc -O3 -march=native -o search search.c
gcc -O3 -march=native -o search_plex search_plex.c
tmux new-session -d -s jds "python3 driver.py --hours ${1:-4} --workers ${2:-28} ${3:-} 2>&1 | tee -a driver.log; echo RUN FINISHED; sleep infinity"
echo started; tmux ls
