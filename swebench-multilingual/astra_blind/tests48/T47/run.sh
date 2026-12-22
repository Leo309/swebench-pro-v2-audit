cat > /tmp/t.py <<'P'
import warnings; warnings.simplefilter("ignore"); import re; import sympy as sp; from sympy import latex,Symbol,symbols,Dummy,Rational; from sympy.physics.secondquant import *
z=Symbol("0"); i,j=symbols("i j",below_fermi=True); a,b=symbols("a b",above_fermi=True); p,q=symbols("p q")
def dbl(s):
    d=0;out=False;stack=[{}]; n=0
    while n<len(s):
        c=s[n]
        if c=="{": stack.append({})
        elif c=="}":
            stack.pop()
        elif c in "^_":
            if stack[-1].get(c): out=True
            stack[-1][c]=1; n+=1
            while n<len(s) and s[n]==" ": n+=1
            if n<len(s) and s[n]=="{":
                k=1
                n+=1
                while k: k+={"{":1,"}":-1}.get(s[n],0); n+=1
            elif n<len(s) and s[n]=="\\":
                n+=1
                while n<len(s) and s[n].isalpha(): n+=1
            else: n+=1
            if n<len(s) and s[n] not in "^_": stack[-1]={}
            continue
        else: stack[-1]={}
        n+=1
    return out
def R(k,n,f):
    try: s=latex(f()); print("RES",k,n,s,"| double script",dbl(s),"| balanced",s.count("{")==s.count("}"))
    except Exception as e: print("RES",k,n,"ERR",type(e).__name__,str(e)[:60])
R("a","issue",lambda:Commutator(Bd(z)**2,B(z))); R("a","Bd^2",lambda:Bd(z)**2); R("a","Fd^2 unevaluated",lambda:sp.Pow(Fd(p),2,evaluate=False)); R("a","Bd^n",lambda:Bd(p)**symbols("n"))
for n,f in {"Bd":lambda:Bd(p),"B":lambda:B(p),"Fd":lambda:Fd(p),"F":lambda:F(p),"B2":lambda:B(z)**2,"prod":lambda:Bd(p)*B(q),"NO":lambda:NO(Fd(a)*F(i)),"NO2":lambda:NO(Fd(a)*Fd(b)*F(j)*F(i)),"comm":lambda:Commutator(Bd(p),B(q)),"commF":lambda:Commutator(Fd(p)*F(q),Fd(a)),"ket":lambda:FockStateBosonKet([1,2]),"bra":lambda:FockStateBosonBra([1]),"fket":lambda:FKet([1,2]),"delta":lambda:sp.KroneckerDelta(p,q),"inner":lambda:InnerProduct(FockStateBosonBra([1]),FockStateBosonKet([1])),"sum":lambda:Bd(p)+B(p),"half":lambda:Rational(1,2)*Fd(p)*F(q),"dagger":lambda:Dagger(B(p)),"tensor":lambda:AntiSymmetricTensor("v",(a,b),(i,j)),"tensor prod":lambda:AntiSymmetricTensor("v",(a,),(i,))*NO(Fd(a)*F(i)),"num name":lambda:Bd(Symbol("alpha")),"mat":lambda:sp.Matrix([Bd(p)]),"B int":lambda:latex(Bd(0))}.items(): R("b",n,f)
R("c","tensor^2",lambda:AntiSymmetricTensor("v",(a,b),(i,j))**2); R("c","dummy",lambda:Bd(Dummy("p")))
print("RES b str",str(Bd(p)),repr(Bd(p)),sp.srepr(Bd(p)) if 0 else "")
P
python /tmp/t.py; python bin/test sympy/physics/tests/test_secondquant.py 2>&1 | grep -E "passed|failed|Error|^_+ |assert" | tail -8
