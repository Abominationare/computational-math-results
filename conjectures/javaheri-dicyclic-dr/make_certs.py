#!/usr/bin/env python3
"""Translate the construction's DR-sequences into certificate lines 'FOUND n i DR len e1 ...' with 0-based indices
into AsSSortedList(SmallGroup(n,i)), using maps.txt from export_dic.g. Usage: make_certs.py construct.py maps.txt > certs"""
import sys, importlib.util
spec = importlib.util.spec_from_file_location('c', sys.argv[1]); C = importlib.util.module_from_spec(spec); spec.loader.exec_module(C)
for line in open(sys.argv[2]):
    w = line.split(); n, i = int(w[1]), int(w[2]); idx = list(map(int, w[3:])); m = n // 4
    assert len(idx) == 4*m and sorted(idx) == list(range(n))
    g = C.dr_sequence(m)
    print('FOUND', n, i, 'DR', len(g), ' '.join(str(idx[2*j + e]) for j, e in g))
