unset MPLBACKEND DISPLAY; mkdir -p /tmp/q; cat > /tmp/q/t.py <<'P'
import subprocess,sys,os
PRE="import warnings; warnings.simplefilter('ignore')\nimport matplotlib as mpl, matplotlib.pyplot as plt\nfrom matplotlib import get_backend, rc_context, rcParams, rcsetup\nG=plt._pylab_helpers.Gcf\nn=lambda: sorted(G.figs)\n"
S={
"a issue":"with rc_context():\n f=plt.figure()\nb=n(); r=get_backend(); print(b,n(),r); plt.close(f); print(n())",
"a rcParams read":"with rc_context():\n f=plt.figure()\nprint(n(), rcParams['backend'], n())",
"a rc dict":"with rc_context({'lines.linewidth':3}):\n f=plt.figure()\nprint(get_backend(), n(), plt.figure().number, n())",
"a twice":"with rc_context():\n plt.figure()\nwith rc_context():\n plt.figure()\nprint(get_backend(),n())",
"b plain":"plt.figure(); print(get_backend(), n())","b no figure":"print(get_backend(), n())","b switch":"plt.figure(); plt.switch_backend('svg'); print(get_backend(), n(), plt.get_backend())","b switch same":"plt.figure(); plt.switch_backend('agg'); print(get_backend(), n())",
"b use":"plt.figure(); mpl.use('pdf'); print(get_backend(), n())","b use same":"plt.figure(); mpl.use('agg'); print(get_backend(), n())","b use before":"mpl.use('svg'); plt.figure(); print(get_backend(), n(), type(plt.gcf().canvas).__name__)","b use bad":"try:\n mpl.use('nope')\nexcept Exception as e: print(type(e).__name__)\nprint(get_backend())",
"b rcParams set":"rcParams['backend']='svg'; print(get_backend()); plt.figure(); print(type(plt.gcf().canvas).__name__, n())","b rcdefaults":"plt.figure(); plt.rcdefaults(); print(get_backend(), n())","b rc_file_defaults":"plt.figure(); mpl.rc_file_defaults(); print(get_backend(), n())",
"b ctx backend":"with rc_context({'backend':'svg'}):\n print(get_backend()); plt.figure(); print(type(plt.gcf().canvas).__name__)\nprint(n()); print(get_backend())","b ctx after fig":"plt.figure()\nwith rc_context():\n plt.figure(); print(get_backend(), n())\nprint(get_backend(), n())","b ctx after get":"get_backend()\nwith rc_context():\n plt.figure()\nprint(get_backend(), n())",
"b switch in ctx":"plt.figure()\nwith rc_context():\n plt.switch_backend('svg'); plt.figure()\nprint(n(), get_backend(), n())","b raw":"print(dict.__getitem__(rcParams,'backend') is rcsetup._auto_backend_sentinel, 'backend' in repr(rcParams.keys()), rcParams._get_backend_or_none()); plt.figure(); print(rcParams._get_backend_or_none())",
"b copy":"c=rcParams.copy(); plt.figure(); c2=rcParams.copy(); print(c2['backend'], n())","b save":"import io\nplt.plot([1,2]); b=io.BytesIO(); plt.savefig(b,format='png'); print(len(b.getvalue())>1000, get_backend(), n())","b pickle":"import pickle\nf=plt.figure(); s=pickle.dumps(f); plt.close('all'); pickle.loads(s); print(n(), get_backend())","b style":"plt.figure()\nwith plt.style.context('ggplot'):\n plt.figure()\nprint(get_backend(), n())",
"c use after ctx":"with rc_context():\n plt.figure()\nmpl.use(get_backend()); print(n())","c switch auto":"plt.figure(); plt.switch_backend(rcsetup._auto_backend_sentinel); print(n(), get_backend())","c ctx after switch":"with rc_context():\n plt.switch_backend('svg'); plt.figure()\nprint(n(), get_backend(), type(plt.gcf().canvas).__name__)",
"b import only":"import sys; print(get_backend(), 'matplotlib.backends.backend_agg' in sys.modules)"}
for env in ({},{"MPLBACKEND":"svg"}):
    for k,s in S.items():
        p=subprocess.run([sys.executable,"-c",PRE+s],capture_output=True,text=True,env={**os.environ,**env},timeout=60); print("RES",k,env.get("MPLBACKEND","auto"),"|",p.stdout.strip().replace("\n"," / "),"|",(p.stderr.strip().split("\n")[-1])[:120])
P
python /tmp/q/t.py; python -m pytest -q -p no:cacheprovider lib/matplotlib/tests/test_rcparams.py lib/matplotlib/tests/test_pyplot.py lib/matplotlib/tests/test_style.py -n0 2>&1 | tail -4
