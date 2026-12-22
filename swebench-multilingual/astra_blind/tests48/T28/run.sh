cat > /tmp/t.py <<'P'
import itertools, warnings, sys; warnings.simplefilter("ignore")
from astropy import units as u; from astropy.units.format.cds import CDS; import astropy.units.cds as c
def P(s):
    try: return u.Unit(s, format="cds")
    except Exception as e: return "ERR "+type(e).__name__
def show(x): return x if isinstance(x,str) else x.to_string()+" ["+repr(x.scale)+"]"
for s in ["10+3J/m/s/kpc2","10-7J/s/kpc2","erg/AA/s/kpc2","J/m/s/kpc2","10-18W/m2/um","mJy/beam/s"]: print("RES a",s,show(P(s)))
from astropy.io import ascii
t="""Title:\nAuthors:\nTable:\n%s\nByte-by-byte Description of file: tab.txt\n%s\n   Bytes Format Units          Label      Explanations\n%s\n   1- 10 A10    ---            ID         ID\n  12- 21 F10.5  10+3J/m/s/kpc2 SBCONT     Cont\n  23- 32 F10.5  10-7J/s/kpc2   SBLINE     Line\n%s\nID0001     70.99200   38.51040  \n""" % ("="*80,"-"*80,"-"*80,"-"*80)
r=ascii.read(t,format="cds"); print("RES a table",r["SBCONT"].unit,"|",r["SBLINE"].unit)
U=["km","s","Mpc-1","A"]; good=bad=err=0; O={"km":u.km,"s":u.s,"Mpc-1":u.Mpc**-1,"A":u.A}
for n in range(1,5):
    for us in itertools.permutations(U,n):
        for ops in itertools.product("./",repeat=n-1):
            for lead in ("","/","10+3"):
                s=lead+us[0]+"".join(o+x for o,x in zip(ops,us[1:])); w=O[us[0]]**(-1 if lead=="/" else 1)
                for o,x in zip(ops,us[1:]): w=w*O[x] if o=="." else w/O[x]
                if lead=="10+3": w=1000*w
                g=P(s); st="ERR" if isinstance(g,str) else ("left" if g==w else "other")
                print("RES e",s,st)
for s in ["km/s","km.s-1","km/(s.Mpc)","km/(s/Mpc)","(km/s).Mpc","m2","10+21","2x10-9","1.5x10+11m","---","-","[-]","[cm/s2]","[m]","mW/m2","kg.m/s2","0.1nm","%","solMass","sqrt(m)","m**2","km  s-1","(km)","((km/s))/Mpc","Jy.km/s","km/s/Mpc","/s","/s/m","/(s.m)","kW.h","um","degC","mag/arcsec2","pct","10-3kg/(m.s)","","a_0","h","µas"]: print("RES b",repr(s),show(P(s)))
import astropy.units.format as f
for x in [u.km/u.s,u.J/u.m/u.s/u.kpc**2,u.kg*u.m/u.s**2,1/u.s,u.Unit("mag"),u.dimensionless_unscaled,1000*u.m]:
    try: s=x.to_string("cds")
    except Exception as e: s="ERR "+str(e)[:50]
    print("RES b rt",x.to_string(),s,show(P(s)))
P
python /tmp/t.py; python -m pytest -q astropy/units/tests/test_format.py astropy/io/ascii/tests/test_cds.py astropy/io/ascii/tests/test_cds_header_from_readme.py -x -q 2>&1 | tail -3
