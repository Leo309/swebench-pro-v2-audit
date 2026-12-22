cat > /tmp/t.py <<'P'
from django.utils.dateparse import parse_duration as p
import itertools
def P(s):
    try: return repr(p(s))
    except Exception as e: return "ERR "+type(e).__name__
for s in ["-1:-15:-30","1:-15:-30","-1:-15:30","1:-15:30","-0:-1:-2"]: print("RES a",s,P(s))
n=["0","1","-1","15","-15","-0","59","100"]; L=set()
for d in ["","4 ","-4 ","4 days, ","-4 days, ","1 day "]:
    for k in (1,2,3):
        for x in itertools.product(n,repeat=k):
            for m in ["",".1",".123456",".1234567"]: L.add(d+":".join(x)+m)
L|={"","a","1:","1:2:","::1","1:2:3:4","--1:2:3","1:--2:3"," 1","1 ","PT1H","-PT1H","P-1DT2H","P4DT0.1S","-P4DT0.1S","4 days","-4 days 15:00:30","1 days -1:15:30","15:30.1","-15:30","-1:15:30","-30.1","0 days 1:2:3","1:2:3,5"}
for s in sorted(L): print("RES b",repr(s),P(s))
P
python /tmp/t.py; cd tests; python runtests.py utils_tests.test_dateparse forms_tests.field_tests model_fields.test_durationfield 2>&1 | tail -3
