mkdir -p /tmp/p; cat > /tmp/p/zu.py <<'P'
from django.conf.urls.i18n import i18n_patterns; from django.urls import path,re_path,include,register_converter; from django.http import HttpResponse; from django.utils.translation import gettext_lazy as _
v=lambda r,*a,**k: HttpResponse(repr((a,k)))
class C:
    regex="[0-9]+|none"
    def to_python(self,s): return None if s=="none" else int(s)
    def to_url(self,v): return "none" if v is None else str(v)
register_converter(C,"oint")
sub=([re_path(r'^in/(?P<a>[\w]+)(?:/(?P<b>\d+))?/$',v,name="in"),path("s/<slug:x>/",v,name="s")],"app")
urlpatterns=[path("plain/<int:n>/",v,name="plain"),re_path(r"^popt/(?P<a>\w+)(?:/(?P<b>\d+))?/$",v,name="popt")]+i18n_patterns(re_path(r"^opt/(?P<arg1>[\w]+)(?:/(?P<arg2>\d+))?/$",v,name="opt"),path("users/<slug:u>/",v,name="u"),path("d/",v,{"extra":None},name="d"),path("d2/<int:i>/",v,{"extra":5},name="d2"),path("n/<oint:i>/",v,name="n"),re_path(r"^un/(\w+)/(?:(\d+)/)?$",v,name="un"),re_path(r"^two/(?:(?P<x>\d+)/)?(?:(?P<y>[a-z]+)/)?$",v,name="two"),re_path(r"^k/(?P<x>\d+)/$",v,name="multi"),re_path(r"^k/$",v,{"x":None},name="multi"),path("ns/",include(sub,namespace="ns")),re_path(r"^bl/(?P<z>x*)/$",v,name="bl"))
P
cat > /tmp/p/t.py <<'P'
import django; from django.conf import settings
settings.configure(ROOT_URLCONF="zu",USE_I18N=True,LANGUAGE_CODE="en",LANGUAGES=[("en","E"),("nl","N"),("fr","F")],SECRET_KEY="x",MIDDLEWARE=["django.middleware.locale.LocaleMiddleware"],ALLOWED_HOSTS=["*"]); django.setup()
from django.urls import translate_url,reverse,resolve; from django.utils.translation import override; from django.test import Client
def T(k,u,l="nl"):
    with override("en"):
        try: r=translate_url(u,l)
        except Exception as e: r="ERR "+repr(e)
    print("RES",k,u,l,r)
for u in ["/en/opt/xx/","/en/opt/xx/?q=1#f","http://h/en/opt/xx/","/en/ns/in/q/"]: T("a",u)
for u in ["/en/opt/xx/5/","/en/users/me/","/en/d/","/en/d2/4/","/en/n/3/","/en/n/none/","/en/un/a/5/","/en/two/1/a/","/en/two/","/en/two/1/","/en/k/3/","/en/k/","/en/ns/in/q/5/","/en/ns/s/a-b/","/en/bl//","/en/bl/x/","/plain/4/","/popt/a/3/","/nope/","/en/nope/","/nl/opt/x/2/","http://h:80/en/users/me/?a=b"]: T("b",u); T("b",u,"fr")
T("c","/en/un/a/"); T("c","/popt/a/")
for u in ["/en/opt/xx/","/en/two/1/","/popt/a/"]: m=resolve(u); print("RES b resolve",u,m.args,m.kwargs,Client().get(u).content)
P
cd /tmp/p && PYTHONPATH=/testbed:/tmp/p python t.py; cd /testbed/tests; python runtests.py i18n urlpatterns urlpatterns_reverse view_tests 2>&1 | tail -3
