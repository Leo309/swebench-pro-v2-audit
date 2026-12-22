cat > /tmp/t.py <<'P'
from __future__ import print_function; import warnings; warnings.simplefilter("ignore")
from sympy import *; import mpmath
z,x,s=symbols("z x s"); k=symbols("k",integer=True,positive=True); a=symbols("a",positive=True)
def E(f):
    try: return f()
    except Exception as e: return "ERR %s %s"%(type(e).__name__,str(e)[:60])
print("RES a",E(lambda:expand_func(polylog(2,S.Half)))); print("RES a",E(lambda:expand_func(polylog(1,z)))); print("RES a",E(lambda:simplify(expand_func(diff(polylog(1,z)-expand_func(polylog(1,z)),z))))); print("RES a",E(lambda:polylog(2,Rational(1,2)).expand(func=True)))
def num(e): 
    try: return complex(N(e,20))
    except Exception as x: return None
for S_ in (1,2,3,0,-1,-2,S.Half,-S.Half):
    for Z in (S.Half,-S.Half,Rational(1,3),-2,2,3,-1,1,0,I,1+I,2-I,Rational(9,10),pi,-pi/4,sqrt(2)/2):
        p=E(lambda:polylog(S_,Z)); e=E(lambda:expand_func(p))
        try: w=complex(mpmath.polylog(mpmath.mpmathify(N(S_)),mpmath.mpmathify(N(Z,20))))
        except Exception as ex: w=None
        g=num(e) if not isinstance(e,str) else None; ok="?" if (g is None or w is None or g!=g) else abs(g-w)<1e-9*(1+abs(w)); print("RES b",S_,Z,"->",e,"| right",ok)
for n,f in [("sum x^k/k",lambda:summation(z**k/k,(k,1,oo))),("sum x^k/k^2",lambda:summation(z**k/k**2,(k,1,oo))),("sum 1/2",lambda:summation(S.Half**k/k,(k,1,oo))),("sum 1/2 sq",lambda:summation(S.Half**k/k**2,(k,1,oo))),("int log(1-x)/x",lambda:integrate(log(1-x)/x,x)),("int def",lambda:integrate(log(1-x)/x,(x,0,S.Half))),("int x/(exp(x)-1)",lambda:integrate(x*exp(-x)/(1-exp(-x)),x)),("hyper",lambda:hyperexpand(z*hyper([1,1],[2],z))),("hyper2",lambda:hyperexpand(z*hyper([1,1,1],[2,2],z))),("lerch",lambda:expand_func(lerchphi(z,1,1))),("lerch2",lambda:expand_func(lerchphi(z,2,1))),("lerch -1",lambda:expand_func(lerchphi(-1,1,1))),("lerch 1/2",lambda:expand_func(lerchphi(S.Half,1,1))),("lerch a3",lambda:expand_func(lerchphi(z,1,3))),("polar",lambda:expand_func(polylog(1,exp_polar(I*pi)*z))),("polar2",lambda:expand_func(polylog(1,exp_polar(2*I*pi)*z))),("diff",lambda:diff(polylog(s,z),z)),("diff2",lambda:expand_func(diff(polylog(2,z),z))),("series",lambda:series(expand_func(polylog(1,z)),z,0,4)),("meijer",lambda:hyperexpand(meijerg([[1,1],[]],[[1],[0]],z))),("exp int",lambda:integrate(1/(1+exp(x)),(x,0,oo))),("log int",lambda:integrate(log(1+a*x),(x,0,1))),("noexpand",lambda:polylog(1,z)),("eval",lambda:N(polylog(2,S.Half))),("rew",lambda:polylog(s,z).rewrite(lerchphi)),("float",lambda:expand_func(polylog(2,0.5))),("float1",lambda:expand_func(polylog(1,0.5)))]: print("RES b",n,E(f))
P
python /tmp/t.py; python bin/test sympy/functions/special/tests/test_zeta_functions.py sympy/simplify/tests/test_hyperexpand.py sympy/concrete 2>&1 | grep -E "^sympy|passed|failed|Error|^_+ " | tail -12
