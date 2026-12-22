mkdir -p /tmp/z; cat > /tmp/z/t.py <<'P'
import sys,os,subprocess,py,textwrap; from _pytest import pathlib as p
os.makedirs("/tmp/z/Real/Sub",exist_ok=True)
for a,b in (("/tmp/z/Real","/tmp/z/Lnk"),("/tmp/z/none","/tmp/z/Dead")):
    if not os.path.lexists(b): os.symlink(a,b)
for s in ["/tmp/z/Real","/tmp/z/Real/Sub","/tmp/z/Lnk/Sub","/tmp/z/Lnk/../Real","/tmp/z/Nope/X.py","/","/tmp/z/Dead","/tmp/z/Dead/a","/tmp/z/Real/\u00e9 x","/tmp//z/./Real"]:
    try: r=p.unique_path(py.path.local(s)); print("RES b unique",s,str(r),type(r).__name__)
    except Exception as e: print("RES b unique",s,"ERR",type(e).__name__)
low=r'''
import sys,_pytest.pathlib as p,os
if hasattr(p,"normcase"): p.normcase=str.lower
import pytest; sys.exit(pytest.main(sys.argv[1:]))
'''
def proj(d,files):
    for f,t in files.items(): q=os.path.join(d,f); os.makedirs(os.path.dirname(q),exist_ok=True); open(q,"w").write(textwrap.dedent(t))
def run(k,n,cwd,args,code=None):
    a=[sys.executable]+(["-c",code] if code else ["-m","pytest"])+["-q","-p","no:cacheprovider"]+args; r=subprocess.run(a,cwd=cwd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,universal_newlines=True); L=[x for x in r.stdout.strip().split("\n") if x]; print("RES",k,n,"rc",r.returncode,(L[-1] if L else "").split(" in ")[0][:100], [x for x in L if "Error" in x][:2])
F={"MyPkg/__init__.py":"","MyPkg/conftest.py":"import pytest\nimport MyPkg.helper\n@pytest.fixture\ndef fx(): return MyPkg.helper.V\n","MyPkg/helper.py":"V=5\n","MyPkg/test_a.py":"def test(fx): assert fx==5\n","MyPkg/Deep/__init__.py":"","MyPkg/Deep/conftest.py":"import pytest\n@pytest.fixture\ndef gx(fx): return fx+1\n","MyPkg/Deep/test_b.py":"def test(gx): assert gx==6\n"}
proj("/tmp/z/P1",F); proj("/tmp/z/P2",{"conftest.py":"import pytest\nN=[]\ndef pytest_configure(config): N.append(1)\n@pytest.fixture\ndef c(): return len(N)\n","src/test_x.py":"def test(c): assert c>=0\n"})
run("a","simulated lower-casing file system, package",  "/tmp/z/P1",["MyPkg"],low); run("a","simulated, sub directory","/tmp/z/P1/MyPkg",["Deep"],low); run("a","simulated, collect only","/tmp/z/P1",["--collect-only","./MyPkg"],low)
run("b","package","/tmp/z/P1",["MyPkg"]); run("b","deep","/tmp/z/P1",["MyPkg/Deep/test_b.py"]); run("b","root conftest","/tmp/z/P2",[]); run("b","confcutdir","/tmp/z/P1",["--confcutdir=MyPkg/Deep","MyPkg/Deep"])
if not os.path.lexists("/tmp/z/L1"): os.symlink("/tmp/z/P1","/tmp/z/L1")
run("b","through symlink","/tmp/z",["L1/MyPkg"]); run("b","both paths","/tmp/z",["L1/MyPkg","P1/MyPkg"]); os.makedirs("/tmp/z/B",exist_ok=True)
for f in ("conftest.py","src"):
    if not os.path.lexists("/tmp/z/B/"+f): os.symlink("/tmp/z/P2/"+f,"/tmp/z/B/"+f)
run("b","symlinked files","/tmp/z/B",["."]); run("b","symlinked files, both","/tmp/z",["B","P2"])
P
python /tmp/z/t.py; python -m pytest -q -p no:cacheprovider testing/test_conftest.py testing/test_collection.py testing/test_pathlib.py 2>&1 | grep -E "^FAILED|passed|failed" | sed 's/ in .*//' | head -5
