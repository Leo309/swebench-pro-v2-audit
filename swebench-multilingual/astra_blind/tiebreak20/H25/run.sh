cat > /tmp/x.mjs <<'P'
const T=await import('/testbed/src/Three.js'); const rt=o=>new T.ObjectLoader().parse(JSON.parse(JSON.stringify(o))).up.toArray();
const c=new T.PerspectiveCamera(); c.up.set(1,0,0); console.log('a',rt(c)); console.log('b',rt(new T.PerspectiveCamera()),rt(new T.Object3D()));
const D=T.Object3D.DEFAULT_UP??T.Object3D.DefaultUp; D.set(0,0,1); console.log('c',rt(new T.PerspectiveCamera()),rt(new T.Object3D()));
P
grep -q '"type": "module"' package.json || echo "no type module"; node /tmp/x.mjs 2>&1 | tail -6
