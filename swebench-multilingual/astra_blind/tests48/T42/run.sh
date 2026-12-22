mkdir -p /tmp/w; cat > /tmp/t.py <<'P'
import subprocess,sys,os,re
from pylint.config.argument import _regexp_csv_transfomer as T
def P(s):
    try: return [x.pattern for x in T(s)]
    except BaseException as e: return "ERR "+type(e).__name__
for s in ["(foo{1,3})","foo{1,3}","foo{1,3},bar","bar,foo{2,}","a{,3},b"]: print("RES a",repr(s),P(s))
for s in ["foo","foo,bar"," foo , bar ","foo,","foo, ","","  ","foo,\n    bar,\n","(foo|bar),baz","[a-z]+,[0-9]","\\d+,\\w","^\\.#","^\\.#,^x$","[(],foo","[{],foo","\\(,foo","\\{,foo","[]a],foo","[^]],foo","[[],foo","(?i)foo,bar","foo$,^bar","\\[a,b","\\\\,foo","a|b,c","(?:x),(?P<n>y)","foo.*,bar?","[\\]],b","a}},b","a),b"]: print("RES b",repr(s),P(s))
for s in ["foo,,bar",",foo","foo,,","foo, ,bar",",","foo,\n,bar"]: print("RES b2",repr(s),P(s))
for s in ["(a,b)","[a,b]","[a,b],c","foo{,bar","(a,b),c","x{1,2}y{3,4}"]: print("RES c",repr(s),P(s))
open("/tmp/w/m.py","w").write('"""D."""\nfoo = 1\nfoooo = 2\nok_name = 3\n\n\ndef fun(bar):\n    """D."""\n    return bar\n'); open("/tmp/w/ign.py","w").write("import os\n")
def L(k,n,args,cfg=None):
    a=[sys.executable,"-m","pylint","--rcfile="+(cfg or os.devnull),"--score=n","--disable=all","--enable=disallowed-name,unused-import"]+args; r=subprocess.run(a,capture_output=True,text=True,cwd="/tmp/w"); print("RES",k,n,"rc",r.returncode,re.findall(r"^(\w+\.py:\d+).*?: (.*?\(\S+\))$",r.stdout,re.M)[:8],r.stderr.strip().split("\n")[-1][:120])
def C(t,suf=".toml"): p="/tmp/w/c"+suf; open(p,"w").write(t); return p
L("a","issue toml",["m.py"],C('[tool.pylint.basic]\nbad-names-rgxs = "(fo{1,3})"\n')); L("a","cli",["--bad-names-rgxs=^fo{1,3}$,^bar$","m.py"])
L("b","toml list",["m.py"],C('[tool.pylint.basic]\nbad-names-rgxs = ["^foo$","^bar$"]\n')); L("b","ini multi",["m.py"],C("[MAIN]\nbad-names-rgxs=^foo$,\n    ^bar$,\n",".ini")); L("b","none",["m.py"]); L("b","ignore",["--ignore-patterns=ign.*","m.py","ign.py"]); L("b","ignore two",["--ignore-patterns=zzz,ign.*","m.py","ign.py"]); L("b","good",["--bad-names-rgxs=foo.*","--good-names-rgxs=foooo,zz","m.py"]); L("b","bad regex",["--bad-names-rgxs=(foo","m.py"])
L("b2","double comma bad names",["--bad-names-rgxs=^foo$,,^bar$","m.py"]); L("b2","double comma ignore",["--ignore-patterns=zzz,,yyy","m.py","ign.py"]); L("b2","ini comma twice",["m.py"],C("[MAIN]\nbad-names-rgxs=^foo$,\n    ,\n    ^bar$\n",".ini"))
P
python /tmp/t.py; python -m pytest -q -p no:cacheprovider tests/config 2>&1 | grep -E "^FAILED|passed|failed" | head -6
