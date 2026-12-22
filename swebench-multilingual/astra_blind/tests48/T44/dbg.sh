rm -rf /tmp/s; mkdir -p /tmp/s/my_package/deep /tmp/pk; cat > /tmp/pk/pkg.py <<'P'
class A: pass
class B(A): pass
class C(B, dict): pass
P
cat > /tmp/s/conf.py <<'P'
import sys; sys.path.insert(0,"/tmp/pk"); extensions=["sphinx.ext.autodoc","sphinx.ext.graphviz","sphinx.ext.inheritance_diagram","sphinx.ext.intersphinx"]; exclude_patterns=[]
P
D=$(printf '.. inheritance-diagram:: pkg.C\n   :top-classes: pkg.A\n'); G='.. graphviz::\n\n   digraph { a [URL="%s"]; b [URL="http://e.org/x"]; c [URL="#sec"]; a->b->c }\n'
printf "Root\n====\n\n.. toctree::\n\n   aa\n   my_package/index\n   my_package/bb\n   my_package/deep/cc\n\n$D\n\n" > /tmp/s/index.rst; printf "$G" "aa.html" >> /tmp/s/index.rst
printf "aa\n==\n\n.. autoclass:: pkg.A\n\n$D\n" > /tmp/s/aa.rst
printf "Pkg\n===\n\n$D\n\n" > /tmp/s/my_package/index.rst; printf "$G" "../aa.html" >> /tmp/s/my_package/index.rst
printf "bb\n==\n\n.. autoclass:: pkg.B\n\n$D\n\n" > /tmp/s/my_package/bb.rst; printf "$G" "bb.html" | sed 's/\\n/\n/g' >> /tmp/s/my_package/bb.rst
printf "cc\n==\n\n.. autoclass:: pkg.C\n\n$D\n" > /tmp/s/my_package/deep/cc.rst
cat > /tmp/chk.py <<'P'
import sys,os,re,html; o,tag=sys.argv[1:]
for r,_,fs in sorted(os.walk(o)):
    for f in sorted(fs):
        if not f.endswith(".html") or "/_" in r: continue
        p=os.path.join(r,f); t=open(p).read(); rel=os.path.relpath(p,o); out=[]
        for s in re.findall(r'<object data="([^"]+\.svg)"',t):
            sp=os.path.normpath(os.path.join(r,s)); kind="inh" if "inheritance" in s else "gv"
            if not os.path.exists(sp): out.append(kind+" SVG MISSING"); continue
            for h in re.findall(r'xlink:href="([^"]+)"',open(sp).read()): out.append(kind+" "+judge(h,os.path.dirname(sp),sp)) if False else out.append((kind,h,os.path.dirname(sp)))
        for m in re.findall(r'<area[^>]*href="([^"]+)"',t): out.append(("map",m,r))
        z=[]
        for x in out:
            if isinstance(x,str): z.append(x); continue
            k,h,d=x; h=html.unescape(h)
            if h.startswith("http"): z.append(f"{k} ext ok" if h.startswith(("http://e.org","https://docs")) else f"{k} {h}"); continue
            u,_,fr=h.partition("#"); q=os.path.normpath(os.path.join(d,u)) if u else (p if k=="map" else None)
            if q is None: z.append(f"{k} {h} NOFILE"); continue
            if os.path.isdir(q): q=q+"/index.html"
            ok=os.path.isfile(q) and (not fr or ('id="%s"'%fr) in open(q,errors="replace").read()); z.append(f"{k} {'OK' if ok else 'BROKEN '+h}")
        if z: print("RES",tag,rel,z)
P

python -m sphinx -b html -D graphviz_output_format=svg /tmp/s /tmp/o 2>&1 | tail -15; ls /tmp/o/_images; grep -o '<object[^>]*>' /tmp/o/aa.html; grep -o 'href="[^"]*"' /tmp/o/_images/*.svg | head -5; python -m sphinx -b html /tmp/s /tmp/o2 2>&1 | tail -3
