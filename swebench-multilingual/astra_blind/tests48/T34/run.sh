mkdir -p /tmp/p; cat > /tmp/p/t.py <<'P'
import django; from django.conf import settings
settings.configure(DATABASES={"default":{"ENGINE":"django.db.backends.sqlite3","NAME":":memory:"}},INSTALLED_APPS=[],SECRET_KEY="x",DEFAULT_AUTO_FIELD="django.db.models.AutoField"); django.setup()
from django.db import connection,models,migrations; from django.db.migrations.state import ProjectState
from django.test.utils import CaptureQueriesContext
def names():
    with connection.cursor() as c: return sorted(k for k,v in connection.introspection.get_constraints(c,"zz_pony").items() if v["index"] and not v["unique"])
def base(opts):
    s=ProjectState(); op=migrations.CreateModel("Pony",[("id",models.AutoField(primary_key=True)),("pink",models.IntegerField(default=1)),("weight",models.FloatField(default=1))],options=opts); n=s.clone(); op.state_forwards("zz",n)
    with connection.schema_editor() as e: op.database_forwards("zz",e,s,n)
    return n
def drop(s):
    with connection.schema_editor() as e: e.delete_model(s.apps.get_model("zz","Pony"))
def run(tag,opts,op,steps):
    st=base(opts); new=st.clone(); print("RES",tag,"start",names())
    try:
        op.state_forwards("zz",new)
        for d in steps:
            with CaptureQueriesContext(connection) as q:
                with connection.schema_editor() as e: (op.database_forwards("zz",e,st,new) if d=="f" else op.database_backwards("zz",e,new,st))
            print("RES",tag,d,names(),[x["sql"][:70] for x in q.captured_queries if "INDEX" in x["sql"]])
    except Exception as e: print("RES",tag,"ERR",type(e).__name__,str(e)[:80])
    drop(st)
I=lambda n:{"indexes":[models.Index(fields=["pink"],name=n)]}; R=migrations.RenameIndex
run("a unnamed",{"index_together":[("weight","pink")]},R("Pony",new_name="new_pony",old_fields=("weight","pink")),"fbfbf")
run("b named",I("old_idx"),R("Pony",new_name="new_idx",old_name="old_idx"),"fbfb"); run("b case only",I("Old_Idx"),R("Pony",new_name="old_idx",old_name="Old_Idx"),"fbf"); run("b same name",I("s_idx"),R("Pony",new_name="s_idx",old_name="s_idx"),"fb"); run("b prefix",I("ab"),R("Pony",new_name="ab_c",old_name="ab"),"fb")
run("b two",{"indexes":[models.Index(fields=["pink"],name="one"),models.Index(fields=["weight"],name="two")]},R("Pony",new_name="three",old_name="two"),"fbf"); run("b missing name",I("x"),R("Pony",new_name="y",old_name="nope"),"f"); run("b no unnamed",{},R("Pony",new_name="y",old_fields=("weight","pink")),"f"); run("c unnamed fresh",{"index_together":[("weight","pink")]},R("Pony",new_name="n1",old_fields=("weight","pink")),"f")
P
PYTHONPATH=/testbed python -W ignore /tmp/p/t.py; cd tests; python runtests.py migrations 2>&1 | tail -4
