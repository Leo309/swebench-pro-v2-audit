cd /testbed && cat > /tmp/x.py <<'P'
import django; from django.conf import settings
settings.configure(INSTALLED_APPS=[],DATABASES={'default':{'ENGINE':'django.db.backends.sqlite3','NAME':':memory:'}}); django.setup()
from django.db import models
class Parent(models.Model):
    field1=models.CharField(max_length=5); field2=models.CharField(max_length=5)
    class Meta: app_label='x'
def mk(n,o):
    M=type(n,(models.Model,),{'__module__':'x','test':models.IntegerField(),'parent':models.ForeignKey(Parent,models.CASCADE),'Meta':type('Meta',(),{'app_label':'x','ordering':(o,)})})
    try: str(M.objects.all().query); q='query ok'
    except Exception as e: q='query raises '+type(e).__name__
    return [e.id for e in M._check_ordering()],q
for k,n,o,w in(('a','Aa','parent__pk',[]),('b','Bb','test__pk',['models.E015']),('c','Cc','parent__field1__field2',['models.E015'])):
    r=mk(n,o); print(k,'PASS' if r[0]==w else 'FAIL',r)
P
PYTHONPATH=/testbed python /tmp/x.py
