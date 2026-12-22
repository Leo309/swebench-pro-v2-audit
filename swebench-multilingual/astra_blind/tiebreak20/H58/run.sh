cat > /tmp/x.py <<'P'
from sympy.ntheory.residue_ntheory import nthroot_mod; from sympy import primerange
print('a',nthroot_mod(17*17,5,17),nthroot_mod(17*17,5,17,True))
for p in primerange(2,32):
    for n in range(1,9):
        for a in range(0,2*p+1):
            R=[x for x in range(p) if (x**n-a)%p==0]
            try: o=nthroot_mod(a,n,p); ok1=(o is None and not R) or (o is not None and not isinstance(o,list) and o in R)
            except Exception as e: ok1=False
            try: q=nthroot_mod(a,n,p,True); ok2=sorted(q or [])==R
            except Exception as e: ok2=False
            print('b',p,n,a,'right' if ok1 else 'wrong','right' if ok2 else 'wrong')
P
PYTHONPATH=/testbed python -W ignore /tmp/x.py
