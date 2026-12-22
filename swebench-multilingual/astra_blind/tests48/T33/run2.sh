mkdir -p /tmp/p; cat > /tmp/p/t.py <<'P'
import sqlite3,io,sys,re,traceback; import django; from django.conf import settings
S={"a issue":"create table foo (id integer primary key autoincrement, other_id int unique); create table bar (id integer primary key autoincrement, other_id int, constraint c foreign key(other_id) references foo(other_id))",
"a self":"create table n (id integer primary key, code int unique, up int references n(code))","a renamed":"create table foo (id integer primary key, \"My Code\" int unique, \"class\" int unique); create table bar (id integer primary key, x int references foo(\"My Code\"), y int references foo(\"class\"))",
"a2 one to one":"create table foo (id integer primary key, k int unique); create table bar (id integer primary key, x int unique references foo(k))","a2 fk as pk":"create table foo (id integer primary key, k int unique); create table bar (x int primary key references foo(k), y int)","a2 target is fk":"create table z (id integer primary key); create table foo (id integer primary key, z_id int unique references z(id)); create table bar (id integer primary key, x int references foo(z_id))",
"b pk":"create table foo (id integer primary key, t varchar(10)); create table bar (id integer primary key, foo_id int not null references foo(id), o int unique references foo(id))","b implicit pk":"create table foo (id integer primary key); create table bar (id integer primary key, foo_id int references foo)","b char pk":"create table foo (code varchar(5) primary key); create table bar (id integer primary key, foo_id varchar(5) references foo(code))","b self pk":"create table n (id integer primary key, up int references n(id))","b fk pk chain":"create table a (id integer primary key); create table b (a_id integer primary key references a(id)); create table c (id integer primary key, b_id int references b(a_id))","b order":"create table bar (id integer primary key, zed_id int references zed(id)); create table zed (id integer primary key)","b dangling":"create table bar (id integer primary key, zed_id int references zed(id), q int)","b unique together":"create table t (id integer primary key, a int, b int, unique(a,b))","b names":"create table \"My T\" (id integer primary key, \"a b\" int, \"a-b\" int, \"1x\" int, \"for\" int); create table u (id integer primary key, m int references \"My T\"(id))","b no pk":"create table t (a int); create table u (id integer primary key, a int references t(a))","b view":"create table t (id integer primary key, a int); create view v as select * from t"}
import tempfile,os,subprocess
if len(sys.argv)<2:
    for k in S: print(subprocess.run([sys.executable,__file__,k],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,universal_newlines=True).stdout,end="")
else:
    k=sys.argv[1]; d=tempfile.mkdtemp(); db=d+"/x.db"; c=sqlite3.connect(db); c.executescript(S[k] if k!='a issue' else 'CREATE TABLE foo (id integer PRIMARY KEY, other_id integer UNIQUE); CREATE TABLE bar (id integer PRIMARY KEY, other_id integer REFERENCES foo (other_id));'); c.commit(); c.close(); sys.path.insert(0,d)
    settings.configure(DATABASES={"default":{"ENGINE":"django.db.backends.sqlite3","NAME":db}},INSTALLED_APPS=["zapp"],SECRET_KEY="x"); os.mkdir(d+"/zapp"); open(d+"/zapp/__init__.py","w"); 
    django.setup(); from django.core.management import call_command; o=io.StringIO()
    try: call_command("inspectdb",include_views=True,stdout=o); r="ok"
    except Exception as e: r="CRASH %s %s"%(type(e).__name__,e)
    t=[l.strip() for l in o.getvalue().split("\n") if re.search(r"^class| = models|Unable|error was",l)]; print("RES",k,r," ; ".join(t))
    try:
        ns={"__name__":"zapp.models"}; exec(o.getvalue(),ns); from django.core import checks; e=checks.run_checks(); print("RES",k,"loads",[x.id for x in e])
        for n,m in ns.items():
            if isinstance(m,type) and m.__module__=="zapp.models" and hasattr(m,"objects"): list(m.objects.select_related())
        print("RES",k,"queries ok")
    except Exception as e: print("RES",k,"load ERR %s %.90s"%(type(e).__name__,e))
P
PYTHONPATH=/testbed python /tmp/p/t.py; cd tests; python runtests.py inspectdb introspection 2>&1 | grep -E '^OK|^FAILED|^Ran|^FAIL|^ERROR'
