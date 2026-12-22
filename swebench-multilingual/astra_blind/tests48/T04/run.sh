make build > /tmp/b.log 2>&1 || tail -5 /tmp/b.log
cat > /tmp/t.js <<'P'
const b=require('/testbed/packages/babel-core'), vm=require('vm'); const pl=['/testbed/packages/babel-plugin-transform-classes','/testbed/packages/babel-plugin-transform-object-super'];
const T=(c,pp)=>b.transformSync(c,{configFile:false,babelrc:false,plugins:pp||pl}).code; const run=(c,noR)=>{ try{ const x=vm.createContext({console}); if(noR) vm.runInContext('delete globalThis.Reflect',x); return JSON.stringify(vm.runInContext(c,x)) }catch(e){ return 'ERR '+e.message.slice(0,60)} };
const body=`class P{ set bar(v){this.got=v} } class C extends P{ foo(){ super.bar=1; super.baz=2; return [this.got,this.baz,super.nope===undefined] } } var o={__proto__:P.prototype, foo(){ super.bar=7; return this.got }}; const fz=Object.freeze({m(){ "use strict"; super.q=1 }}); let th; try{ (function(){"use strict"; fz.m()})() }catch(e){ th=e.constructor.name } [new C().foo(),o.foo(),th]`;
console.log('RES a', run(T('let set; class C { foo() { super.bar = 1; return this.bar } } new C().foo()'))); console.log('RES a', run(T('const set = { foo() { super.bar = 1; return this.bar } }; set.foo()')));
for(const v of [[],['set'],['_set'],['set','_set'],['set','_set','_set2','__set'],['_superSet'],['set','_superSet','__superSet'],['superPropBase','_superPropBase','set'],['defineProperty','_defineProperty','set'],['get','_get','set']]) for(const noR of [0,1]) console.log('RES b',v.join(),noR?'noReflect':'',run(T((v.length?'let '+v.map(x=>x+'="u"').join()+';':'')+body),noR));
const h=require('/testbed/packages/babel-helpers'); console.log('RES c',h.list.length,h.getDependencies('set')); console.log('RES c es5', /_set|set/.test(T('class C{a(){super.b++}}')), run(T('class A{get b(){return 1} set b(v){this.z=v}} class C extends A{a(){super.b++; super["b"]+=5; return this.z}} new C().a()')));
P
node /tmp/t.js
