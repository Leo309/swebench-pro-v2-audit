cat > /tmp/t.py <<'P'
import warnings; warnings.simplefilter("ignore"); import numpy as np, pandas as pd, xarray as xr
def D(d):
    try: rp=str(len(repr(d))>0)
    except Exception as e: rp="ERR "+type(e).__name__
    if isinstance(d,xr.DataArray): return "coords=%s len=%d dims=%s idx=%s repr=%s"%(sorted(map(str,d.coords)),len(d.coords),d.dims,sorted(map(str,d.xindexes)),rp)
    try: ln=len(d.data_vars)
    except Exception as e: ln="ERR "+type(e).__name__
    return "vars=%s coords=%s data=%s len=%s/%d idx=%s repr=%s"%(sorted(map(str,d.variables)),sorted(map(str,d.coords)),sorted(map(str,d.data_vars)),ln,len(d.coords),sorted(map(str,d.xindexes)),rp)
def R(k,n,f):
    try: r=D(f())
    except Exception as e: r="ERR %s %s"%(type(e).__name__,str(e)[:70])
    print("RES",k,n,r)
ab=lambda:xr.Dataset(coords={"a":("x",[1,2,3]),"b":("x",list("abc"))})
m3=lambda da=False:(lambda d:d["v"] if da else d)(xr.Dataset({"v":("z",np.arange(4.))},coords={"z":pd.MultiIndex.from_arrays([[1,1,2,2],[3,4,3,4],[5,6,7,8]],names=["a","b","c"]),"o":("z",list("pqrs"))}))
m2=lambda da=False:(lambda d:d["v"] if da else d)(xr.Dataset({"v":("z",np.arange(4.))},coords={"z":pd.MultiIndex.from_product([[1,2],[3,4]],names=["a","b"])}))
s1=lambda da=False:(lambda d:d["v"] if da else d)(xr.Dataset({"v":(("x","y"),np.ones((2,3))),"w":("y",[1,2,3])},coords={"x":[1,2],"y":[3,4,5],"s":0}))
R("a","issue",lambda:ab().set_index(z=["a","b"]).reset_index("z",drop=True)); R("a","issue dim x",lambda:ab().set_index(x=["a","b"]).reset_index("x",drop=True))
for da in (False,True):
    t="da " if da else ""
    for nm,mk,ks in (("m2",m2,["z","a","b",["a","b"],["z","a"],["z","a","b"]]),("m3",m3,["z","a","b",["a","b"],["z","a"],["z","c"],["a","b","c"],["z","a","b"],["z","a","b","c"]]),("s1",s1,["x","y",["x","y"]])):
        for k in ks:
            for dr in (False,True): R("b",f"{t}{nm} reset {k} drop={dr}",lambda:mk(da).reset_index(k,drop=dr))
    R("b",t+"bad",lambda:s1(da).reset_index("nope")); R("b",t+"nonindex",lambda:s1(da).reset_index("s"))
R("b","set",lambda:ab().set_index(x="a")); R("b","set multi",lambda:ab().set_index(x=["a","b"])); R("b","set append",lambda:ab().set_index(x="a").set_index(x="b",append=True)); R("b","set over",lambda:m2().assign_coords(q=("z",[1,2,3,4])).set_index(z="q")); R("b","stack",lambda:s1().stack(z=("x","y"))); R("b","unstack",lambda:m2().unstack("z")); R("b","reorder",lambda:m2().reorder_levels(z=["b","a"])); R("b","empty",xr.Dataset); R("b","drop",lambda:s1().drop_vars("x")); R("b","reset_coords",lambda:s1().reset_coords()); R("b","reset_coords drop",lambda:s1().reset_coords("s",drop=True)); R("b","rename",lambda:m2().rename(a="q")); R("b","swap",lambda:s1().swap_dims(y="w")); R("b","sel",lambda:m2().sel(a=1)); R("b","to_array",lambda:s1().to_array()); R("b","merge",lambda:xr.merge([s1(),m2().rename(v="k")]))
P
python /tmp/t.py; python -m pytest -q -p no:cacheprovider xarray/tests/test_dataset.py xarray/tests/test_dataarray.py xarray/tests/test_formatting.py xarray/tests/test_coordinates.py -k "index or coord or repr or stack or len" 2>&1 | tail -3
