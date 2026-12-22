mkdir -p /tmp/p; cat > /tmp/p/m.py <<'P'
from typing import Optional,List,Union
class Node: pass
class A:
    def __init__(self, a: str = None):
        self.a = a
class B:
    def __init__(self, b: str):
        b = int(b) if False else 5
        self.b = b
class C:
    def __init__(self, c: "Node" = None):
        self.c = c
class D:
    def __init__(self, d: Optional[str] = None, e: List[int] = None, f: Union[int, str] = None):
        self.d = d; self.e = e; self.f = f
P
cd /tmp/p; PYTHONPATH=/testbed python -c "
import sys; from pylint.pyreverse.main import Run
A=['-o','dot','-f','ALL','m.py']; sys.argv=['pyreverse']+A
try: Run(A)
except SystemExit as e: print('exit',e.code)
except Exception as e: print('CRASH',type(e).__name__,e)" 2>&1 | tail -3; grep label= classes.dot | sed 's/.*label="//;s/", shape.*//'
