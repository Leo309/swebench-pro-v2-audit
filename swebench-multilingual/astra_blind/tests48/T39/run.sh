cat > /tmp/t.py <<'P'
import warnings; warnings.simplefilter("ignore"); import numpy as np, pandas as pd, xarray as xr, copy
nz=5
def snap(d): 
    d=d if isinstance(d,xr.Dataset) else d.to_dataset(name="_v")
    return {str(k):(v.dims,type(v).__name__,np.asarray(v.values).tolist(),dict(v.attrs)) for k,v in d.variables.items()},sorted(map(str,d.coords)),sorted(map(str,d._indexes)),dict(d.sizes)
def R(k,n,mk,op):
    try:
        o=mk(); b=repr(snap(o)); r=op(o); c=repr(snap(r)); same=repr(snap(o))==b; op(o); print("RES",k,n,"orig unchanged",same,"| second same",repr(snap(op(o)))==c,"|",c[:700])
    except Exception as e: print("RES",k,n,"ERR",type(e).__name__,str(e)[:80])
base=lambda:xr.Dataset({"y":("z",np.arange(nz)/2.),"lev":("z",np.arange(nz)*10,{"u":"m"})})
ds2=lambda:base().swap_dims(z="lev").rename_dims(lev="z").reset_index("lev").reset_coords()
R("a","issue",ds2,lambda d:d.swap_dims(z="lev")); R("a","coord",lambda:ds2().set_coords("lev"),lambda d:d.swap_dims(z="lev"))
idx=lambda:xr.Dataset({"y":("z",np.arange(3.))},coords={"z":[1,2,3],"q":("z",[7,8,9]),"m":("z",list("abc"))})
mi=lambda:xr.Dataset({"y":("z",np.arange(4.))},coords={"p":("z",pd.MultiIndex.from_product([[1,2],["a","b"]],names=["l1","l2"]))})
for n,mk,op in [("plain",base,lambda d:d.swap_dims(z="lev")),("new dim",base,lambda d:d.swap_dims(z="u")),("has index",idx,lambda d:d.swap_dims(z="q")),("str",idx,lambda d:d.swap_dims({"z":"m"})),("round",idx,lambda d:d.swap_dims(z="q").swap_dims(q="z")),("same",idx,lambda d:d.swap_dims(z="z")),("bad",idx,lambda d:d.swap_dims(nope="z")),("bad2",lambda:base().expand_dims("w"),lambda d:d.swap_dims(w="y")),("multi",mi,lambda d:d.swap_dims(z="p")),("two",lambda:xr.Dataset({"a":(("x","y"),np.ones((2,3)))},coords={"i":("x",[3,4]),"j":("y",[5,6,7])}),lambda d:d.swap_dims(x="i",y="j")),("dataarray",lambda:idx()["y"],lambda d:d.swap_dims(z="q")),("dates",lambda:xr.Dataset({"v":("z",np.arange(3.))},coords={"t":("z",pd.date_range("2020",periods=3))}),lambda d:d.swap_dims(z="t").sel(t="2020-01-02")),("empty",lambda:xr.Dataset({"v":("z",np.zeros(0))}),lambda d:d.swap_dims(z="v")),("concat",idx,lambda d:xr.concat([d.swap_dims(z="q"),d.swap_dims(z="q")],"q"))]: R("b",n,mk,op)
d=idx().swap_dims(z="q"); print("RES b shares index",d.indexes["q"] is d.variables["q"].to_index(),d.q.encoding,d.sel(q=8).y.item())
P
python /tmp/t.py; python -m pytest -q -p no:cacheprovider xarray/tests/test_dataset.py xarray/tests/test_dataarray.py xarray/tests/test_variable.py -k "swap or index or rename or coord" 2>&1 | tail -3
