# Audit 2026-12-14: A232219 terms n <= 200 against the audit's own re-implementation of the cycle-type formula.
import sys, os as _os
sys.path.insert(0,_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','power-equation'))
from formula_reimpl import normalized
ROOT=_os.environ.get('REPO_ROOT') or _os.path.abspath(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','..','..'))
mine=normalized(4,4,200,1,1,False)
F=ROOT+'/permutation-counts/a232219-x4-y4/'
th={}
for line in open(F+'a232219_gf_1_200.txt'):
    if line.strip() and not line.startswith('#'): n,v=map(int,line.split()); th[n]=v
oeis=[1,2,3,11,27,93,233,978,3156,13280,44476,205611,796091]
print('b-file n range',min(th),max(th),'mismatch vs audit formula:',[n for n in range(1,201) if th.get(n)!=mine[n]])
print('audit formula vs OEIS 13 terms:',mine[1:14]==oeis)
