cat > /tmp/x.py <<'P'
from sympy import *; from sympy.simplify.radsimp import split_surds
try: r=sqrtdenest((3-sqrt(2)*sqrt(4+3*I)+3*I)/2); print('a ok',r, abs(N(r-(3-sqrt(2)*sqrt(4+3*I)+3*I)/2))<1e-9)
except Exception as e: print('a raises',type(e).__name__)
x=symbols('x')
e=3-sqrt(2)*sqrt(4+I)+3*I
try: print('c',sqrtdenest(e)==e)
except Exception as ex: print('c raises',type(ex).__name__)
for e in(sqrt(5+2*sqrt(6)),sqrt(3+2*sqrt(2)),sqrt(1+sqrt(3)),sqrt(16-2*sqrt(29)+2*sqrt(55-10*sqrt(29))),sqrt(2)+x,sqrt(4+2*sqrt(3))/2): print('b',sqrtdenest(e))
for e in(1/(1+sqrt(2)),1/(sqrt(2)+sqrt(3)+sqrt(5)),1/(x+sqrt(3))): print('b',radsimp(e))
for e in(2*sqrt(6)+3*sqrt(5)+1,sqrt(2)+sqrt(3),3*sqrt(3)+sqrt(5)/7+sqrt(6)+sqrt(10)+sqrt(15)): print('b',split_surds(e))
P
PYTHONPATH=/testbed python -W ignore /tmp/x.py
