cat > /tmp/t.py <<'P'
import warnings; warnings.simplefilter("ignore"); import inspect,itertools; from sympy import *; from sympy.printing.pycode import pycode,MpmathPrinter,PythonCodePrinter; from sympy.printing.fcode import fcode
x,y,w=symbols("x y w"); V={x:Rational(15,2),y:4,w:Rational(-7,3)}
def ck(k,e,mods=([],"math","mpmath","numpy",None)):
    want=e.subs(V); want=float(want) if want.is_number else None; r=[]
    for m in mods:
        try:
            f=lambdify([x,y,w],e,modules=m); src=inspect.getsource(f).strip().split("return ")[-1]; g=float(f(7.5,4.0,-7/3)); r.append("%s:%s"%(m if m else ("[]" if m==[] else "None"),"ok" if abs(g-want)<1e-9 else "WRONG %s"%src))
        except Exception as x_: r.append("%s:ERR %s"%(m,type(x_).__name__))
    print("RES",k,e,"|",pycode(e),"|"," ".join(r))
M=lambda a,b:Mod(a,b,evaluate=False)
ck("a",-Mod(x,y)); ck("a",2*Mod(x,y)); ck("a",x*Mod(x,y)); ck("a",Mod(x,y)*Mod(w,y)); ck("a",-3*Mod(x,y)/2)
args=[x,y,w,x+1,x-y,-x,2*x,x*y,x/y,1/y,x**2,sqrt(y),1/sqrt(y),sin(x),M(x,y),-M(x,y),Integer(3),Rational(3,2),Rational(1,2),y**-2,exp(-y),Abs(w),x**w if 0 else y**x,-1/y,1/(x+y)]
for A,B in itertools.product(args,args):
    if A==B: continue
    try: e=M(A,B); e.subs(V)
    except Exception: continue
    ck("b",e,([],))
for e in [Mod(x,y)+1,1-Mod(x,y),Mod(x,y)**2,2**Mod(x,y),1/Mod(x,y),x/Mod(x,y),Mod(x,y)/x,Mod(x,y)/Mod(w,y),sqrt(Mod(x,y)),sin(Mod(x,y)),Mod(x,y)-Mod(w,y),-(Mod(x,y)+1),Piecewise((Mod(x,y),x>0),(1,True)),Eq(Mod(x,y),3.5),Mod(x,y)*(x+1),(x+1)*Mod(x+1,y)]:
    if isinstance(e,Eq): print("RES b",e,pycode(e)); continue
    ck("b2",e)
from sympy.functions.elementary.integers import frac
for e in [frac(x),2*frac(x),-frac(x),frac(x)*y,frac(x)**2,frac(x)/y,1-frac(x),frac(x+y),frac(x/y),frac(-x)]: ck("b3",e,([],"math","numpy"))
for e in [x/y,-x*y,x**-y,(x+y)*w,-(x+y),x/(y*w),1/(x*y),Mul(x,Pow(y,-1),evaluate=False),floor(x)*y,-x**2,(-x)**2,Max(x,y)*2]: ck("b4",e)
print("RES b printers",str(2*Mod(x,y)),"|",str(M(x,1/y)),"|",latex(2*Mod(x,y)),"|",ccode(2*Mod(x,y)),"|",fcode(2*Mod(x,y)).strip(),"|",MpmathPrinter().doprint(2*Mod(x,y)),"|",srepr(Mod(x,y))[:40])
P
python /tmp/t.py; python bin/test sympy/printing/tests/test_pycode.py sympy/utilities/tests/test_lambdify.py sympy/printing/tests/test_ccode.py sympy/printing/tests/test_str.py 2>&1 | grep -E "passed|failed|Error|^_+ " | tail -5
