cat > /tmp/t.py <<'P'
import django,re; from django.conf import settings
settings.configure(TEMPLATES=[{"BACKEND":"django.template.backends.django.DjangoTemplates"}]); django.setup()
from django import forms; from django.template import Template,Context
C=[("j","John"),("p","Paul"),("g",[("x","X")])]; C2=C[:2]
W={"checkbox":forms.CheckboxSelectMultiple,"radio":forms.RadioSelect,"select":forms.Select,"selectm":forms.SelectMultiple}
def F(w,attrs=None,auto="id_%s",field_attrs=None,prefix=None,choices=C2):
    class X(forms.Form): name=forms.ChoiceField(choices=choices,widget=w(attrs=attrs))
    return X(auto_id=auto,prefix=prefix)
def S(k,n,f):
    try:
        r=[]
        for b in f["name"]:
            h=re.search(r'id="([^"]*)"',str(b)); r.append((b.id_for_label,h and h.group(1),b.choice_label))
    except Exception as e: r="ERR %r"%e
    print("RES",k,n,r)
for n,w in W.items():
    k="a" if n in("checkbox","radio") else "b"
    S(k,n+" custom auto_id",F(w,auto="my_%s")); S(k,n+" attrs id",F(w,{"id":"foo"})); S("b",n+" default",F(w)); S("b",n+" prefix",F(w,prefix="pp")); S("c",n+" auto_id False",F(w,auto=False)); S("b",n+" groups",F(w,choices=C)); S("b",n+" attrs class",F(w,{"class":"z"})); S("c",n+" auto_id True",F(w,auto=True))
    t=Template("{% for s in f.name %}<label for=\"{{ s.id_for_label }}\">{{ s.tag }}</label>{% endfor %}|{{ f.name.id_for_label }}|{{ f }}"); print("RES b tpl",n,repr(t.render(Context({"f":F(w)}))))
class T(forms.Form): t=forms.CharField(); d=forms.SplitDateTimeField(widget=forms.SplitDateTimeWidget); c=forms.BooleanField()
f=T()
for x in "tdc":
    for b in f[x].subwidgets:
        try: r=b.id_for_label
        except Exception as e: r="ERR %r"%e
        print("RES c single",x,r)
class NoId(forms.CheckboxSelectMultiple):
    def create_option(self,*a,**k): o=super().create_option(*a,**k); o["attrs"]=dict(o["attrs"]); o["attrs"].pop("id",None); return o
S("c","option without id",F(NoId)); print("RES b slice",[b.id_for_label for b in F(W["radio"])["name"][0:1]])
P
python /tmp/t.py; cd tests; python runtests.py forms_tests admin_widgets 2>&1 | tail -4
