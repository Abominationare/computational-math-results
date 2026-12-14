#!/bin/sh
# Check the stored frames and the paper's Table 1 with the independent Python checker.
for k in 1 2 3 4 5 6 7 8 9 10 11; do python3 verify_frame.py $k frames/frame_k$k.txt; done
for k in 1 2 3 4; do python3 verify_frame.py $k paper_data/paper_table1_k$k.txt; done
python3 verify_frame.py 2 paper_data/paper_seq3_k2_notframe.txt && echo "UNEXPECTED: sequence (3) passed" || echo "expected: sequence (3) of Corollary 4.6 is not a frame"
