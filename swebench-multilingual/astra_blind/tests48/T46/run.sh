cat > /tmp/t.py <<'P'
from sympy import *; from sympy.abc import x,y,z,t; import warnings; warnings.simplefilter("ignore"); f=Function("f"); g=Function("g"); M=MatrixSymbol("M",2,2); K=MatrixSymbol("K",2,2)
def L(e,**k):
    try: return latex(e,**k)
    except Exception as x: return "ERR %s"%type(x).__name__
S_=lambda e:Subs(e,(x,),(1,))
print("RES a",L(3*S_(-x+y))); print("RES a",L(S_(x+y)))
T={"mul":x*y,"neg":-x,"num":3*x,"sym":x,"pow":x**2,"frac":x/y,"fun":f(x),"sin":sin(x),"exp":exp(x+1),"sqrt":sqrt(x+1),"der":Derivative(f(x),x),"abs":Abs(x)}
for n,e in T.items(): print("RES b",n,L(S_(e)),"|",L(2*S_(e)),"|",L(S_(e)**2))
A={"add":x+y,"neg add":-x-1,"int":Integral(f(x),x),"sum":Sum(x**t,(t,1,3)),"lim":Limit(f(x),x,0),"piecewise":Piecewise((x,x>0),(1,True)),"rel":Eq(x,y),"lt":x<y,"mat":Matrix([[x,1],[2,y]]),"matadd":M+K,"matmul":M*K,"and":And(x>0,y>0),"tuple":Tuple(x,y),"poly":Poly(x+1,x),"mod":Mod(x,y),"add frac":x/y+1,"mul add":x*(x+y),"O":Order(x),"der add":Derivative(f(x)+g(x),x),"set":Interval(0,1),"lambda":Lambda(y,x),"cplx":x+I}
for n,e in A.items(): print("RES c",n,L(S_(e)),"| str",str(S_(e))[:60])
print("RES b two",L(Subs(x*y,(x,y),(0,1)))); print("RES b chain",L(f(x+y).diff(x).subs(y,2*x))); print("RES b f'",L(diff(f(x**2+1),x)),"|",L(diff(f(g(x)),x))); print("RES c nested",L(Subs(Subs(x+y,x,1),y,2))); print("RES b modes",L(S_(x*y),mode="inline"),L(S_(x*y),mode="equation"),L(S_(x*y),mul_symbol="dot"))
print("RES b pretty",pretty(3*S_(-x+y))); print("RES b str",3*S_(-x+y))
P
python /tmp/t.py; python bin/test sympy/printing/tests/test_latex.py sympy/printing/pretty 2>&1 | grep -E "passed|failed|Error|^_+ " | tail -5
