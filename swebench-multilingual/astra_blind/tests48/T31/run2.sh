mkdir -p tests/zz; touch tests/zz/__init__.py; cat > tests/zz/models.py <<'P'
from django.db import models
class Toy(models.Model):
    name=models.CharField(max_length=16); material=models.CharField(max_length=16); price=models.PositiveIntegerField(); day=models.DateField(null=True)
P
cat > tests/zz/tests.py <<'P'
import pickle,datetime
from django.db.models import Sum,F,Q,Count,Subquery,OuterRef; from django.test import TestCase; from .models import Toy
class T(TestCase):
    def test(self):
        for n,p,m in [("foo",10,"wood"),("bar",20,"plastic"),("baz",100,"wood")]: Toy.objects.create(name=n,price=p,material=m,day=datetime.date(2020,p%12+1,1))
        A=Toy.objects.all()
        def out(q):
            try: r=list(q); return repr(r[0].__class__.__name__ if r else None)+" "+repr([x if isinstance(x,(dict,tuple,str,int,datetime.date)) else (x.pk,sorted(k for k in x.__dict__ if k!="_state")) for x in r])[:260]
            except Exception as e: return "ERR %s %.60s"%(type(e).__name__,e)
        Q_={"values_annotate":lambda:A.values("material").annotate(t=Sum("price")).order_by("material"),"values":lambda:A.values("name","price"),"values_expr":lambda:A.values(p=F("price")+1),"annotate_values":lambda:A.annotate(t=Count("id")).values("t")}
        L={"values_list":lambda:A.values_list("name","price"),"flat":lambda:A.values_list("name",flat=True),"named":lambda:A.values_list("name",named=True),"vl_annotate":lambda:A.values_list("material").annotate(t=Sum("price")).order_by("material")}
        O={"all":lambda:A,"filter":lambda:A.filter(price__gt=15),"only":lambda:A.only("name"),"defer":lambda:A.defer("name"),"annotate":lambda:A.annotate(t=F("price")*2),"sliced":lambda:A.order_by("id")[1:],"distinct":lambda:A.distinct(),"extra":lambda:A.extra(select={"z":"1"}),"none":lambda:A.none()}
        U={"union":lambda:A.values("name").union(A.values("material")),"dates":lambda:A.dates("day","month"),"values_none":lambda:A.values("name").none(),"values_no_fields":lambda:A.values(),"values_filter":lambda:A.values("name").filter(price=10),"sub":lambda:A.values("name").annotate(m=Subquery(Toy.objects.filter(pk=OuterRef("pk")).values("price"))),"in":lambda:A.filter(pk__in=A.values("pk")[:2]),"vl_after_values":lambda:A.values("name").values_list("price",flat=True),"values_dates":lambda:A.values("name").dates("day","month"),"or":lambda:A.values("name").filter(price=10)|A.values("name").filter(price=20)}
        def ass(target,q,pk=True): t=target; t.query=pickle.loads(pickle.dumps(q.query)) if pk else q.query; return t
        for k,f in Q_.items(): print("RES a",k,out(ass(Toy.objects.all(),f())), "| direct",out(f()))
        for k,f in L.items(): print("RES a2",k,out(ass(Toy.objects.all(),f())), "| direct",out(f()))
        for d in (Q_,L,O,U):
            for k,f in d.items(): 
                try: wp=out(pickle.loads(pickle.dumps(f())))
                except Exception as e: wp="ERR "+type(e).__name__
                print("RES b direct",k,out(f()),"| whole pickle",wp,"| count",f().count(),"| exists",f().exists())
        for k,f in O.items(): print("RES b onto all",k,out(ass(Toy.objects.all(),f())),"|",out(ass(Toy.objects.all(),f(),False)))
        for k in ("values_list","vl_annotate"): print("RES b same shape target",k,out(ass(Toy.objects.values_list("name"),L[k]())))
        print("RES b same shape flat",out(ass(Toy.objects.values_list("name",flat=True),L["flat"]()))); print("RES b same shape values",out(ass(Toy.objects.values("name"),Q_["values_annotate"]())))
        print("RES c values target, list query",out(ass(Toy.objects.values("name"),L["values_list"]()))); print("RES c list target, values query",out(ass(Toy.objects.values_list("name"),Q_["values"]()))); print("RES c values target, plain query",out(ass(Toy.objects.values("name"),A)))
        q=ass(Toy.objects.all(),A.values("name")); print("RES c continue",out(q.filter(price=10)),out(q.order_by("-name")),out(q.values_list("price",flat=True)),out(q.annotate(z=F("price"))),q.count())
        print("RES b sql",str(A.values("material").annotate(t=Sum("price")).query)); print("RES b update/delete",A.values("name").filter(price=10).update(price=11),A.filter(price=11).delete()[0]); print("RES b in_bulk/first/get",A.values("name").first(),A.values_list("name",flat=True).last(),A.values("name").get(price=20),list(A.values("name").iterator()))
P
cd tests; python runtests.py zz 2>&1 | grep -E "RES|Error|^OK"; python runtests.py queries queryset_pickle aggregation aggregation_regress lookup custom_managers expressions 2>&1 | grep -E '^OK|^FAILED|^Ran|^FAIL|^ERROR'
