cat > /tmp/x.py <<'P'
import numpy as np; from astropy.time import Time; from astropy.timeseries import TimeSeries,BinnedTimeSeries; import astropy.units as u
t=Time(np.arange(100000,100003),format='jd')
ts=TimeSeries(time=t,data={'flux':[1.,2.,3.]}); ts._required_columns=['time','flux']
try: ts.remove_column('flux')
except Exception as e: print('a',type(e).__name__,e)
def b(k,f):
    try: f(); print('b',k,'no error')
    except Exception as e: print('b',k,type(e).__name__,e)
ts=TimeSeries(time=t,data={'flux':[1.,2.,3.]}); b('first',lambda:ts.add_column([1,2,3],name='x',index=0)); b('remove time',lambda:TimeSeries(time=t,data={'flux':[1.,2.,3.]}).remove_column('time')); b('add',lambda:TimeSeries(time=t).add_column([1,2,3],name='y'))
P
cd /testbed; python -W ignore /tmp/x.py
