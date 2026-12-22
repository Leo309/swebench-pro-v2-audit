cat > /tmp/x.py <<'P'
from sympy import Symbol,pretty,latex
print('a',pretty(Symbol('ω0'),use_unicode=True))
for n in('x','x1','x12','abc3','x_1','x1_2','x__1','x_a1','alpha0','beta_12','1x','x1y','X10','t0'): print('b',n,pretty(Symbol(n),use_unicode=True),latex(Symbol(n)),pretty(Symbol(n),use_unicode=False))
P
PYTHONIOENCODING=utf8 PYTHONPATH=/testbed python -W ignore /tmp/x.py
