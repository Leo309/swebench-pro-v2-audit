export MPLBACKEND=agg; cat > /tmp/t.py <<'P'
import warnings; warnings.simplefilter("ignore"); import datetime,hashlib,pickle; import numpy as np, matplotlib.pyplot as plt; from matplotlib.offsetbox import AnnotationBbox,TextArea,OffsetImage; from matplotlib.text import OffsetFrom,Annotation
try: import pandas as pd
except Exception: pd=None
def H(f): f.canvas.draw(); return hashlib.md5(np.asarray(f.canvas.buffer_rgba()).tobytes()).hexdigest()[:8]
def R(k,n,f,setup=None):
    fig,ax=plt.subplots(); ax.set_xlim(-5,5); ax.set_ylim(-3,3)
    try:
        if setup: setup(ax)
        o=f(ax); r="img=%s"%H(fig)
        if o is not None and hasattr(o,"xy"): r+=" xy=%s"%(tuple(o.xy),)
    except Exception as e: r="ERR %s"%type(e).__name__
    print("RES",k,n,r); plt.close(fig)
A=dict(arrowstyle="<->")
def mut(after,**kw):
    def f(ax):
        p=np.array([-4.,1.]); q=np.array([-1.,1.]); o=ax.annotate("",xy=p,xytext=q,arrowprops=A,**kw)
        if after: p[1]=3; q[1]=-2
        return o
    return f
def box(after):
    def f(ax):
        p=np.array([-4.,1.]); q=np.array([-1.,1.]); o=AnnotationBbox(TextArea("t"),p,xybox=q,arrowprops=A); ax.add_artist(o)
        if after: p[1]=3; q[1]=-2
        return o
    return f
R("a","annotate not mutated",mut(0)); R("a","annotate mutated",mut(1)); R("a","annotate mutated offset",mut(1,textcoords="offset points")); R("a2","bbox not mutated",box(0)); R("a2","bbox mutated",box(1))
def boxn(after):
    def f(ax):
        p=np.array([-4.,1.]); o=AnnotationBbox(TextArea("t"),p); ax.add_artist(o)
        if after: p[1]=3
        return o
    return f
R("a2","bbox no xybox",boxn(0)); R("a2","bbox no xybox mutated",boxn(1))
V={"tuple":(1,2),"list":[1,2],"array":np.array([1,2]),"float32":np.array([1.5,2],"f4"),"np scalars":(np.float64(1),np.int64(2)),"nan":(np.nan,1),"outside":(9,9),"0d":(np.array(1),np.array(2)),"masked":np.ma.array([1,2],mask=[0,0]),"3 long":(1,2,3),"1 long":(1,),"scalar":4,"str":"ab","None":None,"gen":None}
if pd is not None: V["series"]=pd.Series([1,2]); V["series idx"]=pd.Series([1,2],index=[5,6]); V["row"]=pd.DataFrame({"x":[1],"y":[2]}).iloc[0]
for n,v in V.items():
    for kn,kw in (("",{}),("text+arrow",{"xytext":(0,0),"arrowprops":A}),("axes fraction",{"xycoords":"axes fraction"}),("offset",{"xytext":(5,5),"textcoords":"offset points"})):
        R("b",f"{n} {kn}",lambda ax:ax.annotate("t",(i for i in (1,2)) if n=="gen" else v,**kw))
    R("b",f"box {n}",lambda ax:(lambda o:(ax.add_artist(o),o)[1])(AnnotationBbox(TextArea("t"),v)))
d=datetime.datetime(2020,1,2); S=lambda ax:ax.plot([datetime.datetime(2020,1,1),datetime.datetime(2020,1,3)],[0,1]); R("b","date",lambda ax:ax.annotate("t",(d,.5),xytext=(d,.2),arrowprops=A),lambda ax:(ax.set_xlim(auto=True),S(ax))); R("b","dt64",lambda ax:ax.annotate("t",(np.datetime64("2020-01-02"),.5)),lambda ax:(ax.set_xlim(auto=True),S(ax))); R("b","category",lambda ax:ax.annotate("t",("b",1)),lambda ax:ax.bar(["a","b"],[1,2]))
def art(ax): a=ax.annotate("x",(1,1)); return ax.annotate("y",xy=(1,0),xycoords=a,xytext=(20,0),textcoords="offset points",arrowprops=A)
R("b","artist coords",art); R("b","tuple coords",lambda ax:ax.annotate("y",xy=(1,.5),xycoords=("data","axes fraction"))); R("b","callable",lambda ax:ax.annotate("y",xy=(.5,.5),xycoords=lambda r:ax.bbox)); R("b","xy None text only",lambda ax:ax.annotate("y",xy=(0,0),xytext=None))
def setxy(ax): a=ax.annotate("y",xy=(0,0),xytext=(1,1),arrowprops=A); a.xy=(2,2); a.xyann=(3,1); return a
R("b","set xy later",setxy); R("b","figure annotate",lambda ax:ax.figure.text(0,0,"q") and None); R("b","annotation figure",lambda ax:(lambda a:(ax.figure.add_artist(a),a)[1])(Annotation("z",(.5,.5),xycoords="figure fraction")))
R("b","draggable",lambda ax:(lambda a:(a.draggable(),a)[1])(ax.annotate("y",(1,1)))); R("b","image box",lambda ax:(lambda o:(ax.add_artist(o),o)[1])(AnnotationBbox(OffsetImage(np.eye(5)),(0,0),xybox=(30,30),boxcoords="offset points",arrowprops=A)))
def ofs(after):
    def f(ax):
        a=ax.annotate("x",(1,1)); c=np.array([1.,0.]); o=ax.annotate("y",xy=(0,0),xytext=(5,0),textcoords=OffsetFrom(a,c)); 
        if after: c[0]=0
        return o
    return f
R("c","OffsetFrom",ofs(0)); R("c","OffsetFrom mutated",ofs(1))
f,ax=plt.subplots(); a=ax.annotate("y",np.array([1,2])); print("RES c type",type(a.xy).__name__, pickle.loads(pickle.dumps(f)).axes[0].texts[0].xy)
P
python /tmp/t.py; python -m pytest -q -p no:cacheprovider lib/matplotlib/tests/test_text.py lib/matplotlib/tests/test_offsetbox.py -n0 2>&1 | tail -4
