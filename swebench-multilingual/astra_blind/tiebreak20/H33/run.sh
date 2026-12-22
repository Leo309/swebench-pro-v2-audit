cat > /tmp/x.py <<'P'
import django; from django.conf import settings
settings.configure(); django.setup(); from django import forms
class F(forms.Form): d=forms.DateField(widget=forms.SelectDateWidget())
def f(y,m,d):
    q={'d_year':y,'d_month':m,'d_day':d}
    try: x=F(q); return x.is_valid(),forms.SelectDateWidget().value_from_datadict(q,{},'d')
    except Exception as e: return type(e).__name__
H='1234567821345678'*2
for t in((H,'1','1'),('2000',H,'1'),('2000','1',H)): print('a',f(*t))
V=['','0','1','2','12','13','31','2000','9999','-1']
for y in V:
    for m in V:
        for d in V: print('b',y,m,d,f(y,m,d))
P
PYTHONPATH=/testbed python /tmp/x.py
