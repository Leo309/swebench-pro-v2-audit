"""Recompute every number in the summary document from the JSON files next to this script. No other input.
Basis: E = execution only; M = needs model judgments; M+E = both."""
import json,os,math,random
from collections import Counter,defaultdict
D=os.path.dirname(os.path.abspath(__file__))+'/'; J=lambda n:json.load(open(D+n))
run,lab,hunt,aud,typ,reg,rer=(J(n+'.json') for n in('runs','labels','defect_hunt','audits','miss_types','regrades','verified_rerun'))
OS='OVER_STRICT'; out=[]
def wil(k,n,z=1.96):
    p=k/n; d=1+z*z/n; c=(p+z*z/2/n)/d; h=z*math.sqrt(p*(1-p)/n+z*z/4/n/n)/d; return round(100*max(0,c-h)),round(100*min(1,c+h))
def ck(b,what,got,doc): out.append((b,what,got,doc,got==doc))
frac=lambda k,n:(k,n,round(100*k/n),*wil(k,n))
# frames
fr={b:[i for i,r in run[b].items() if any(not(x[0] if isinstance(x,list) else x) for x in r.values())] for b in('multilingual','verified')}
MR=run['multilingual']
ck('E','Multilingual tasks with a failing run',len(fr['multilingual']),208); ck('E','Verified tasks with a failing run',len(fr['verified']),301)
fails=[(i,s,x[1]) for i,r in MR.items() for s,x in r.items() if not x[0]]
ck('E','failing Multilingual runs',len(fails),1102); ck('E','distinct failing patches',len({(i,h) for i,s,h in fails}),1014)
ck('E','models with public Multilingual files',len({s for r in MR.values() for s in r}),12); ck('E','models on Verified',len({s for r in run['verified'].values() for s in r}),13)
ck('E','failing runs with a build tool error',len(run['mvnd_crash']),50); ck('E','crash repositories',sorted({i.split('__')[0] for s,i in run['mvnd_crash']}),['apache','google'])
# labels
pos={}
for b in('multilingual','verified'):
    L=[r for r in lab[b] if not r['empty']]; pos[b]={r['task'] for r in L if r['A']==r['B']==OS}
    n=len(L); o=sum(r['A']==r['B'] for r in L)/n; a,c=Counter(r['A'] for r in L),Counter(r['B'] for r in L); e=sum(a[k]*c[k] for k in a)/n/n
    ck('M',f'{b}: patches rated, agreement %, kappa',(n,round(100*o),round((o-e)/(1-e),2)),(375,94,.88) if b[0]=='m' else (177,88,.82))
Pm,Pv=pos['multilingual'],pos['verified']; F=fr['multilingual']; smp=aud['verified_sample']['sampled']; Av=set(aud['aba']['verified']); Am=set(aud['aba']['multilingual'])
ck('M','confirmed tasks (Multilingual, Verified sample)',(len(Pm),len(Pv)),(42,36)); ck('M','share of all Multilingual tasks %',round(100*len(Pm)/300),14)
def pr(S,fl): h=len(S&set(fl)); return frac(h,len(fl))+frac(h,len(S))
short=lambda t:(t[0],t[1],t[2],t[3],t[4],t[7],t[8],t[9])+(t[6],)
ck('M','ABA on Multilingual: precision, recall',pr(Pm,[i for i in F if i in Am]),(17,36,47,32,63,17,42,40,27,56))
fl=[i for i in smp if i in Av]; un=[i for i in smp if i not in Av]; N=aud['verified_sample']['unflagged_population']
a,u=len(Pv&set(fl)),len(Pv&set(un)); ck('M','ABA on Verified: precision',frac(a,len(fl)),(30,55,55,42,67)); ck('M','Verified, unflagged sample positives',(u,len(un),N),(6,50,246))
rng=random.Random(1); sim=sorted(u+sum(rng.random()<q for _ in range(N-len(un))) for q in[rng.betavariate(u+.5,len(un)-u+.5) for _ in range(20000)]); m=N*u/len(un); lo,hi=sim[500],sim[19500]
ck('M','Verified: missed estimate, recall %, total',(round(m),lo,hi,round(100*a/(a+m)),round(100*a/(a+hi)),round(100*a/(a+lo)),round(a+m)),(30,14,53,50,36,68,60))
sc=aud['scout']; O=set(aud['ours27'])
for nm,S,doc in(('scout >=1',[i for i in F if sc[i]>=1],(39,123,32,39,42,93)),('scout >=2',[i for i in F if sc[i]>=2],(33,57,58,33,42,79)),('our 27',[i for i in F if i in O],(18,27,67,18,42,43))):
    t=pr(Pm,S); ck('M',nm,(t[0],t[1],t[2],t[5],t[6],t[7]),doc)
ABA=Am|Av; r={t['id']:t['readable']=='yes' for t in typ}
ck('M','ABA by readable from issue+test / needs another solution',(sum(r.values()),sum(i in ABA for i in r if r[i]),sum(not x for x in r.values()),sum(i in ABA for i in r if not r[i])),(59,41,19,6))
W=N/len(un); ArM={x['task'] for x in lab['multilingual'] if x['A']==OS}; ArV={x['task'] for x in lab['verified'] if x['A']==OS and not x['empty']}
def wt(f,S,X):
    w=lambda i:1 if i in Av else W; h=sum(w(i) for i in X if f(i) and i in S); n=sum(w(i) for i in X if f(i)); p=sum(w(i) for i in X if i in S); return (h/n if n else 0,h/p if p else 0)
for nm,x,dm,dv in(('new model, direct',aud['direct'],(35,56,62,49,74,35,42,83,69,92),(47,31,65,82,61,100)),('Sonnet repeat',aud['direct_repeat'],(33,54,61,48,73,33,42,79,64,88),(51,35,69,100,100,100)),('Haiku, direct',aud['direct_haiku'],(25,48,52,38,66,25,42,60,44,73),(43,28,63,54,36,79)),('new model, solutions first',aud['solutions_first'],(39,69,57,45,68,39,42,93,81,98),(48,33,66,100,100,100))):
    ck('M',nm+', Multilingual',pr(Pm,[i for i in F if x['multilingual'][i]>=2]),dm)
    f=lambda i:x['verified'][i]>=2; e=wt(f,Pv,smp); g=random.Random(2); bs=[wt(f,Pv,g.choices(fl,k=len(fl))+g.choices(un,k=len(un))) for _ in range(3000)]
    ci=[round(100*sorted(b[j] for b in bs)[q]) for j in(0,1) for q in(75,2925)]; ck('M~',nm+', Verified weighted (bootstrap, +-2)',(round(100*e[0]),ci[0],ci[1],round(100*e[1]),ci[2],ci[3]),dv)
R,S=aud['direct'],aud['solutions_first']
ck('M','direct recall against rater A only %',(round(100*sum(R['multilingual'][i]>=2 for i in ArM)/len(ArM)),round(100*wt(lambda i:R['verified'][i]>=2,ArV,smp)[1])),(81,85))
def mc(X,b):
    s=sum(S[b][i]>=2>R[b][i] for i in X); t=sum(R[b][i]>=2>S[b][i] for i in X); n=s+t; return s,t,round(min(1,2*sum(math.comb(n,k) for k in range(min(s,t)+1))/2**n)+1e-9,2)
ck('M','solutions first vs direct: positives gained/lost/p; false flags gained/lost/p',mc(Pm,'multilingual')+mc(set(F)-Pm,'multilingual'),(4,0,.13,10,1,.01)); q=mc(Pv,'verified'); ck('M','pooled positives gained, lost',(4+q[0],q[1]),(7,0))
# hunts
for b,doc in(('multilingual',(1,42,7,42,20,21)),('verified',(4,36,7,30,15,18))):
    c=defaultdict(Counter)
    for h in hunt[b]: c[h['arm']][h['verdict']]+=1
    ck('M',b+' defect hunt: major in rejected-correct, passing, judged wrong',tuple(z for k in 'WPL' for z in(c[k]['MAJOR'],sum(c[k].values()))),doc)
bad={h['task'] for h in hunt['verified'] if h['arm']=='W' and h['verdict']=='MAJOR'}; ck('M','ABA precision on Verified without those 4 %',round(100*len((Pv-bad)&set(fl))/len(fl)),49)
# corrected tests
g=lambda t:{(r['task'],r['patch']):r['resolved'] for r in reg if r['test']==t}; C,CP,OR=g('corrected'),g('corrected_passing'),g('original')
tried={t for (t,p),v in C.items() if p not in('gold','noop')}; val={t for t in tried if C.get((t,'gold')) and C.get((t,'noop')) is False}; ck('E','corrected tests tried, valid',(len(tried),len(val)),(48,42))
H={(r['task'],r['hash']):(r['A'],r['B']) for r in lab['multilingual']}; by=defaultdict(list); sub=defaultdict(list)
for i,s,h in fails: sub[i,h].append(s)
for (t,p),v in C.items():
    if t in val and (t,p) in sub:
        x=H.get((t,p)); by['none' if x is None else 'P' if x==(OS,OS) else 'L' if x==('LEGIT','LEGIT') else 'other'].append(v)
ck('M+E','rejected, judged correct: pass corrected test',(sum(by['P']),len(by['P'])),(57,57)); ck('E','rejected, not rated: pass',(sum(by['none']),len(by['none']),round(100*sum(by['none'])/len(by['none']))),(170,266,64)); ck('M+E','rejected, judged wrong: pass',(sum(by['L']),len(by['L'])),(3,11))
cp={k:v for k,v in CP.items() if k[0] in val}; ck('E','officially passing: still pass',(sum(cp.values()),len(cp)),(84,87)); ck('E','their failures',sorted({k[0] for k,v in cp.items() if not v}),['fluent__fluentd-4030'])
cb=[v for (t,p),v in C.items() if t in val and p=='closedbook']; ck('E','Fable closed-book answers pass',(sum(cb),len(cb)),(21,23))
T=val&Pm; base={s:n for s,n in run['multilingual_reported_solved'].items() if 'glm' not in s}; new=dict(base)
for (t,p),v in C.items():
    if t in T and v:
        for s in sub.get((t,p),[]): new[s]+=1
ph=defaultdict(list)
for i,r in MR.items():
    for s,x in r.items():
        if x[0]: ph[i,x[1]].append(s)
for (t,p),v in cp.items():
    if t in T and not v:
        for s in ph[t,p]: new[s]-=1
d=[(new[s]-base[s])/3 for s in base]; ck('M+E','tasks used, score rise min and max (points)',(len(T),round(min(d),1),round(max(d),1)),(36,3.0,8.0))
sw=[(base[a]-base[b])/3 for a in base for b in base if base[a]>base[b] and new[a]<new[b]]; ck('M+E','largest original gap among pairs that swap',round(max(sw),1),2.0)
gb={k[0] for k,v in OR.items() if k[1]=='gold' and not v}; o={k:v for k,v in OR.items() if k[1] not in('gold','noop') and k in sub and k[0] not in gb}; ck('E','rejected patches regraded with the original test, now pass',(len(o),sum(map(bool,o.values()))),(957,41))
ck('E','tasks left out because the reference patch fails in our sandbox',len(gb),9); allp=set(sub)-{k for k in sub if k[1] in('gold','noop')}; print('distinct rejected patches',len(allp),'not regraded',len(allp-set(OR)),'in left-out tasks',sum(k[0] in gb for k in allp))
ck('E','Verified reruns that now pass',sorted(i for i,v in rer['inf_w1'].items() if v),['astropy__astropy-8707','astropy__astropy-8872','sphinx-doc__sphinx-9711'])
# EXEC-ONLY (addendum 21a)
seen={(l['task'],l['hash']) for l in lab['multilingual']}; X=('gold','noop','closedbook','audit_alt'); Ex=set(); Es=set()
cpt=defaultdict(list); [cpt[t].append(v) for (t,p),v in CP.items()]
for t in {t for t,p in C}:
    if C.get((t,'gold')) is True and C.get((t,'noop')) is False and all(cpt[t]):
        rej={p:v for (u,p),v in C.items() if u==t and p not in X}
        if any(v for p,v in rej.items() if (t,p) not in seen):
            Ex.add(t)
            if not all(rej.values()): Es.add(t)
ck('E','execution-supported tasks, strict version',(len(Ex),len(Es)),(37,25))
frm={l['task'] for l in lab['multilingual']}
for n,f,doc in (('ABA',set(aud['aba']['multilingual']),(18,36,18,37,13,25)),*((k,{t for t,s in aud[k]['multilingual'].items() if s>=2},d) for k,d in (('direct',(30,56,30,37,20,25)),('direct_repeat',(30,54,30,37,21,25)),('direct_haiku',(21,48,21,37,15,25)),('solutions_first',(34,69,34,37,24,25))))):
    f&=frm; ck('E',n+': flagged and supported / flagged; / supported; strict',(len(f&Ex),len(f),len(f&Ex),len(Ex),len(f&Es),len(Es)),doc)

# later upstream evidence and the 2024 human annotations (addenda 21b, 21c, 22)
up=J('upstream.json'); uc=Counter((r['group'],r['class']) for r in up)
ck('M+E','upstream: FOR_PATCH, FOR_TEST, NONE; over-strict then control',tuple(uc[g,c] for g in('over_strict','control') for c in('FOR_PATCH','FOR_TEST','NONE')),(6,3,69,0,5,34))
an=J('human_annotations_verified.json'); vt={l['task'] for l in lab['verified']}
ck('M+E','human label false_negative = 1: judged over-strict, other judged tasks',tuple(z for S in(Pv,vt-Pv) for z in(sum(an[t]['false_negative']>=1 for t in S),len(S))),(23,36,30,69))

lb={(l['task'],l['hash']):l['A'] for l in lab['multilingual'] if l['A']==l['B']}
ck('M+E','regrade by label: now pass / graded, OVER_STRICT, LEGIT, INFRA',tuple(z for x in('OVER_STRICT','LEGIT','INFRA') for z in(sum(bool(v) for k,v in o.items() if lb.get(k)==x),sum(lb.get(k)==x for k in o))),(0,66,1,216,17,23))

# Astra: blind labels on 60 patches (astra_blind/RULE.md, addendum 24) and closed book (addendum 23)
ab=J('astra_blind.json'); os_=lambda q:(sum(r['astra']==OS for r in q),len(q)); st=lambda s,b=None:[r for r in ab if r['stratum']==s and b in(None,r['bench'])]; num=lambda r:int(r['item'][1:])
ck('M','Astra confirms P: all, Multilingual, Verified',frac(*os_(st('P')))+os_(st('P','multilingual'))+os_(st('P','verified')),(20,30,67,49,81,11,15,9,15))
ck('M','Astra says too strict on L, X, D',os_(st('L'))+os_(st('X'))+os_(st('D')),(0,14,2,8,2,8)); ck('M','P not confirmed, by Astra label',sorted(Counter(r['astra'] for r in st('P') if r['astra']!=OS).items()),[('DEFAULT',1),('INFRA',2),('LEGIT',5),('UNCLEAR',2)])
ck('M','P where Astra finds no basis for the failed expectation',(sum(r['unsupported'] for r in st('P')),30),(25,30))
ck('M','P confirmed: items 1-17, 18-60',os_([r for r in st('P') if num(r)<=17])+os_([r for r in st('P') if num(r)>17]),(6,9,14,21)); ck('M','agrees with rater A on too strict: items 1-17, 18-60',tuple(z for f in(lambda r:num(r)<=17,lambda r:num(r)>17) for z in(sum((r['astra']==OS)==(r['A']==OS) for r in ab if f(r)),sum(map(f,ab)))),(13,17,32,43))
Q=st('P','multilingual'); ck('M','Multilingual P confirmed: ABA flagged, not flagged',os_([r for r in Q if r['task'] in Am])+os_([r for r in Q if r['task'] not in Am]),(5,7,6,8))
ck('M+E','Multilingual P confirmed: execution-supported tasks, others',os_([r for r in Q if r['task'] in Ex])+os_([r for r in Q if r['task'] not in Ex]),(8,11,3,4))
cl=J('closed_book.json'); ck('E','closed book: Astra flagged, control; Fable flagged, control',tuple(sum(bool(r[k]) for r in cl if r['group']==g) for k in('cloud','fable') for g in('flagged','control')),(5,25,10,25)); vv=[r for r in cl if r['valid']]; ck('E','closed book, corrected tests: Astra, Fable, of; Astra originally unresolved',(sum(bool(r['corrected']) for r in vv),sum(bool(r['fable_corrected']) for r in vv),len(vv),sum(r['cloud'] is False for r in vv)),(23,21,23,18))

# majority of three (RULE.md, 60-80% reading): labels both Claude raters share are settled; a split with one OVER_STRICT needs Astra's vote; unrated splits give a range
from itertools import combinations
AV={(r['bench'],r['task'],r['patch']):r['astra'] for r in ab}
def maj(b,P):
    sure=set(P); open_=set(); n=0
    for l in lab[b]:
        if l['empty'] or (l['A']==OS)==(l['B']==OS): continue
        n+=1; v=AV.get((b,l['task'],l['patch'])); sure|={l['task']} if v==OS else set(); open_|={l['task']} if v is None else set()
    return sure,sorted(open_-sure),n
def rng3(b,P,f):
    s,o,_=maj(b,P); r=[]
    for k in range(len(o)+1):
        for c in combinations(o,k):
            S=s|set(c)
            if b[0]=='m': h=sum(f(i) for i in S); r.append((h/sum(f(i) for i in F),h/len(S)))
            else: r.append(wt(f,S,smp))
    return tuple(round(100*g(x[j] for x in r)) for j in(0,1) for g in(min,max))
ck('M','majority of three: positives min, max, split patches; Multilingual then Verified',tuple(z for b,P in(('multilingual',Pm),('verified',Pv)) for z in(len(maj(b,P)[0]),len(maj(b,P)[0])+len(maj(b,P)[1]),maj(b,P)[2])),(42,50,17,38,43,19))
MD={'ABA':(47,58,37,46,55,62,40,46),'direct':(62,71,78,85,56,65,84,86),'direct_repeat':(61,70,73,81,60,67,99,100),'direct_haiku':(52,54,51,60,43,47,42,48)}
for n in MD:
    fm=(lambda i:i in Am) if n=='ABA' else (lambda i,n=n:aud[n]['multilingual'][i]>=2); fv=(lambda i:i in Av) if n=='ABA' else (lambda i,n=n:aud[n]['verified'][i]>=2)
    ck('M','majority of three, '+n+': precision min-max, recall min-max; Multilingual, Verified',rng3('multilingual',Pm,fm)+rng3('verified',Pv,fv),MD[n])
ck('M+E','Astra-rejected P tasks that are execution-supported',sorted(r['task'] for r in st('P','multilingual') if r['astra']!=OS and r['task'] in Ex),['prometheus__prometheus-10633','rubocop__rubocop-13393','rubocop__rubocop-13431'])

# tests of the 25 patches Astra rejected as wrong or agreed with (astra_blind/tiebreak, tiebreak20)
tq=[r for r in st('P') if r['tested']]; ck('M+E','tested P patches: any regression, one the reference does not share, tested',(sum(r['regression']!='none' for r in tq),sum(r['regression']=='own' for r in tq),len(tq)),(10,5,25))
ck('M+E','P labels Astra confirms and no test refutes: strict, fair',frac(sum(r['astra']==OS and r['regression']=='none' for r in st('P')),30)+frac(sum(r['astra']==OS and r['regression']!='own' for r in st('P')),30),(15,30,50,33,67,19,30,63,46,78))

# the other 48 labelled tasks (astra_blind/tests48), then all 73 tested
t48=J('tests48.json'); rg={(r['bench'],r['task']):r['regression'] for r in st('P')+t48}
ck('M+E','48 tests: any regression, not shared, weak, of',(sum(r['regression']!='none' for r in t48),sum(r['regression']=='own' for r in t48),sum(r['weak'] for r in t48),len(t48)),(14,7,9,48))
ck('M+E','73 tested: strict, fair wrong; Multilingual, Verified',tuple(sum(v is not None and (v!='none' if m=='s' else v=='own') and b in(None,k[0]) for k,v in rg.items()) for b in(None,'multilingual','verified') for m in 'sf')+(sum(v is not None for v in rg.values()),len(rg)),(24,12,10,3,14,9,73,78))
def left(b,m,u): return {k[1] for k,v in rg.items() if k[0]==b and ((v is None and u) or v=='none' or (v=='shared' and m=='f'))}
for m,d in(('s',((29,11,24),(32,13,27),(20,29,45,29,83),(22,33,48,31,84))),('f',((36,13,30),(39,15,33),(25,38,52,33,85),(27,42,54,35,86)))):
    ck('M+E','labels left, ABA and Sonnet hits (Multilingual), precision and recall (Verified); '+m,tuple((lambda T:(len(T),sum(i in Am for i in T),sum(aud['direct']['multilingual'][i]>=2 for i in T)))(left('multilingual',m,u)) for u in(0,1))+tuple((lambda T:(len(T),)+tuple(round(100*z) for f in(lambda i:i in Av,lambda i:aud['direct']['verified'][i]>=2) for z in wt(f,T,smp)))(left('verified',m,u)) for u in(0,1)),d)

if __name__=='__main__':
    for b,w,x,y,k in out:
        near=b=='M~' and all(abs(p-q)<=2 for p,q in zip(x,y)); print('ok ' if k else 'ok~' if near else 'DIFF',f'[{b}]',w,'|',x,'' if k else f'| document: {y}')
    print(len(out),'checks')
