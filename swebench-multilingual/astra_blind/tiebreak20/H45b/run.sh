cat > /tmp/x.py <<'P'
import sys,django; from django.conf import settings
settings.configure(SECRET_KEY='k'); django.setup(); from django.views.debug import ExceptionReporter
def go(k):
    try:
        try: raise RuntimeError('one')
        except Exception as e:
            if k=='none': raise ValueError('two') from None
            if k=='explicit': raise ValueError('two') from KeyError('three')
            if k=='same': raise ValueError('two') from e
            if k=='implicit': raise ValueError('two')
    except Exception: r=ExceptionReporter(None,*sys.exc_info()); t=r.get_traceback_text(); return [w for w in('one','two','three') if w in t], [repr(f['exc_cause']) for f in r.get_traceback_frames()]
for k in('none','explicit','same','implicit'): print('a' if k=='none' else 'b',k,go(k))
P
PYTHONPATH=/testbed python /tmp/x.py
