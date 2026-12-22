export MPLBACKEND=agg; cat > /tmp/t.py <<'P'
import warnings,io,hashlib; import numpy as np, matplotlib.pyplot as plt, matplotlib as mpl; from matplotlib.colors import LogNorm; from matplotlib import ticker
ii,jj=np.ogrid[:30,:30]; B=(ii+jj)%20<10; F=np.sin(ii/5)*np.cos(jj/7); I=(ii*jj)%7; x=np.arange(30.); X,Y=np.meshgrid(x,x*2)
def R(k,n,f):
    fig,ax=plt.subplots()
    with warnings.catch_warnings(record=True) as w:
        warnings.simplefilter("always")
        try: c=f(ax); fig.canvas.draw(); h=hashlib.md5(np.asarray(fig.canvas.buffer_rgba()).tobytes()).hexdigest()[:8]; r="levels=%s zmin=%s zmax=%s img=%s"%(np.round(np.asarray(c.levels,float),3).tolist()[:9],getattr(c,"zmin",None),getattr(c,"zmax",None),h)
        except Exception as e: r="ERR %s %s"%(type(e).__name__,str(e)[:70])
    print("RES",k,n,r,sorted({str(z.message)[:60] for z in w})); plt.close(fig)
for m in ("contour","contourf"):
    M=lambda ax,*a,**k:getattr(ax,m)(*a,**k)
    R("a",m+" bool",lambda ax:M(ax,B)); R("a",m+" xy bool",lambda ax:M(ax,x,x,B)); R("a",m+" XY bool",lambda ax:M(ax,X,Y,B)); R("a",m+" list bool",lambda ax:M(ax,B.tolist())); R("a",m+" masked bool",lambda ax:M(ax,np.ma.array(B,mask=ii>25*np.ones((1,30))))); R("a",m+" plt",lambda ax:getattr(plt,m)(B))
    for n,Z in (("bool",B),("float",F),("int",I),("nan",np.where(F>.9,np.nan,F)),("masked",np.ma.masked_greater(F,.8)),("f32",F.astype("f4")),("uint8",I.astype("u1")),("list",F.tolist())):
        for ln,a,k in (("levels kw list",(),{"levels":[.25,.75]}),("levels kw int",(),{"levels":4}),("pos int",(3,),{}),("pos list",([.1,.6],),{}),("levels .5",(),{"levels":[.5]}),("levels 0",(),{"levels":0})): R("b",f"{m} {n} {ln}",lambda ax:M(ax,Z,*a,**k)); R("b",f"{m} XY {n} {ln}",lambda ax:M(ax,X,Y,Z,*a,**k))
        if n!="bool":
            R("b",f"{m} {n}",lambda ax:M(ax,Z)); R("b",f"{m} XY {n}",lambda ax:M(ax,X,Y,Z)); R("b",f"{m} {n} log",lambda ax:M(ax,np.abs(np.ma.asarray(Z,float))+1,norm=LogNorm())); R("b",f"{m} {n} loc",lambda ax:M(ax,Z,locator=ticker.MaxNLocator(3)))
    R("b",m+" 1d",lambda ax:M(ax,x)); R("b",m+" bad shape",lambda ax:M(ax,x[:5],x,F)); R("b",m+" 5 args",lambda ax:M(ax,1,2,3,4,5)); R("b",m+" 0 args",lambda ax:M(ax)); R("b",m+" str",lambda ax:M(ax,np.array([["a","b"],["c","d"]]))); R("b",m+" 2x1",lambda ax:M(ax,B[:1])); R("b",m+" complex",lambda ax:M(ax,F.astype(complex)))
    R("b",m+" dates",lambda ax:M(ax,np.arange("2020-01-01","2020-01-31",dtype="M8[D]"),x,F)); R("b",m+" bool dates kw",lambda ax:M(ax,np.arange("2020-01-01","2020-01-31",dtype="M8[D]"),x,B,levels=[.5]))
    R("c",m+" bool colors",lambda ax:M(ax,B,colors="r")); R("c",m+" bool locator",lambda ax:M(ax,B,locator=ticker.MaxNLocator(3))); R("c",m+" object bool",lambda ax:M(ax,B.astype(object))); R("c",m+" all true",lambda ax:M(ax,np.ones((5,5),bool)))
R("b","second set",lambda ax:ax.contour(ax.contourf(F),levels=[0.])); R("b","clabel",lambda ax:(lambda c:(ax.clabel(c),c)[1])(ax.contour(F)))
R("c","tri bool",lambda ax:ax.tricontour(X.ravel(),Y.ravel(),B.ravel())); R("b","tri",lambda ax:ax.tricontourf(X.ravel(),Y.ravel(),F.ravel()))
P
python /tmp/t.py; python -m pytest -q -p no:cacheprovider lib/matplotlib/tests/test_contour.py lib/matplotlib/tests/test_triangulation.py -n0 2>&1 | tail -4
