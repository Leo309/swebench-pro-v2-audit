# actual.py: audit precision and recall with the tested labels, one patch per task (written 2026-12-22 13:57 UTC, before T23, T33, T35-T37, T43, T45, T47, T48 were judged)
# a label is refuted when the tested patch breaks something the unpatched code does (strict), or something the reference patch does not break too (fair)
# the 5 sampled tasks for which Astra gave neither label were not tested: counted once as wrong, once as right
import json,sys,io,contextlib
D='/mnt/project-files/swebench-multilingual-audit/'; sys.path.insert(0,D+'paper_data')
with contextlib.redirect_stdout(io.StringIO()): import recompute as R
o=[r for r in json.load(open(D+'paper_data/astra_blind.json')) if r['stratum']=='P']; t48=json.load(open(sys.argv[1]))
res={(r['bench'],r['task']):r['regression'] for r in o}; res.update({(r['bench'],r['task']):r['regression'] for r in t48}); weak={(r['bench'],r['task']) for r in t48 if r.get('weak')}
assert len(res)==78
W=lambda k,n:(k,n,round(100*k/n),*R.wil(k,n))
fa={'multilingual':lambda i:i in R.Am,'verified':lambda i:i in R.Av}; fs=lambda b:(lambda i:R.aud['direct'][b][i]>=2)
for b in(None,'multilingual','verified'):
    v=[x for (c,_),x in res.items() if b in(None,c) and x is not None]; print(b,'tested',len(v),'strict wrong',W(sum(x!='none' for x in v),len(v)),'fair wrong',W(sum(x=='own' for x in v),len(v)))
    if b:
        for nm,f in(('ABA',fa[b]),('Sonnet',fs(b))):
            for g in(True,False):
                v=[x for (c,t),x in res.items() if c==b and x is not None and bool(f(t))==g]; print('  ',nm,'flagged' if g else 'not flagged','strict',sum(x!='none' for x in v),'fair',sum(x=='own' for x in v),'of',len(v))
for mode in('strict','fair','strict without weak','fair without weak'):
    bad=lambda k:res[k]!='none' and (mode[0]=='s' or res[k]=='own') and not('weak' in mode and k in weak)
    for b in('multilingual','verified'):
        for u in(0,1):
            T={t for (c,t),x in res.items() if c==b and ((x is None and u) or (x is not None and not bad((c,t))))}
            m=(lambda f:(sum(f(i) for i in T),sum(f(i) for i in R.F),len(T))) if b[0]=='m' else (lambda f:tuple(round(100*z) for z in R.wt(f,T,R.smp)))
            print(mode,b,'untested right' if u else 'untested wrong',len(T),'| ABA',m(fa[b]),'| Sonnet',m(fs(b)))
