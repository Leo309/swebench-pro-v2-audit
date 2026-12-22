export MPLBACKEND=agg; cat > /tmp/t.py <<'P'
import warnings; warnings.simplefilter("ignore"); import matplotlib as mpl, matplotlib.pyplot as plt, numpy as np; from matplotlib import cm; from matplotlib.colors import LinearSegmentedColormap,ListedColormap
D=[[1.5e-3,4.7e-4,1.4e-2],[2.3e-3,1.3e-3,1.8e-2],[3.3e-3,2.3e-3,2.4e-2]]; my=LinearSegmentedColormap.from_list("some_cmap_name",D); mpl.colormaps.register(name="my_cmap_name",cmap=my); mpl.colormaps.register(ListedColormap(["r","g"],name="same"))
v=mpl.colormaps["viridis"].copy(); v.set_bad("r"); mpl.colormaps.register(v,name="vbad")
def R(k,n,c,img=False):
    plt.close("all"); mpl.rcdefaults(); mpl.use("agg")
    try:
        im0=plt.imshow([[1,2],[3,4]]) if img else None; plt.set_cmap(c() if callable(c) and not isinstance(c,mpl.colors.Colormap) else c); r="rc=%r"%(mpl.rcParams["image.cmap"],)
        if img: r+=" im0=%s"%im0.get_cmap().name
        i=plt.imshow([[1,1],[2,2]]); s=plt.scatter([1,2],[1,2],c=[1,2]); p=plt.pcolormesh([[1,2],[3,4]]); plt.gcf().canvas.draw(); r+=" ok %s %s %s rgba=%s"%(i.get_cmap().name,s.get_cmap().name,p.get_cmap().name,np.round(i.get_cmap()(0.5),3).tolist())
    except Exception as e: r="ERR %s %s"%(type(e).__name__,str(e)[:60])
    print("RES",k,n,"img" if img else "",r,"| rc after",mpl.rcParams["image.cmap"])
for img in (False,True):
    R("a","registered other name","my_cmap_name",img); R("a","vbad","vbad",img)
    for n in ("viridis","viridis_r","gray","grey","jet","same","Blues","nope","Viridis",""): R("b",n,n,img)
    for n in ("viridis","same","magma_r"): R("b","object "+n,lambda:mpl.colormaps[n],img)
    R("b","None",None,img); R("b","int",3,img); R("b","np.str",np.str_("magma"),img); R("c","object other name",lambda:mpl.colormaps["my_cmap_name"],img); R("c","unregistered object",lambda:LinearSegmentedColormap.from_list("zz",D),img)
for f in ("jet","gray","viridis","hot"): plt.close("all"); mpl.rcdefaults(); getattr(plt,f)(); print("RES b fn",f,mpl.rcParams["image.cmap"])
print("RES c direct",plt.imshow([[1]],cmap="my_cmap_name").get_cmap().name, mpl.colormaps["my_cmap_name"].name, cm.get_cmap("my_cmap_name").name)
P
python /tmp/t.py; python -m pytest -q -p no:cacheprovider lib/matplotlib/tests/test_colors.py lib/matplotlib/tests/test_pyplot.py lib/matplotlib/tests/test_colormap.py -n0 2>&1 | tail -4
