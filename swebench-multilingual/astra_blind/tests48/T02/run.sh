make build > /tmp/b.log 2>&1 || tail -5 /tmp/b.log
cat > /tmp/t.js <<'P'
const b=require('/testbed/packages/babel-core'), g=require('/testbed/packages/babel-generator').default, p=require('/testbed/packages/babel-parser');
const iss=require('fs').readFileSync('/w/issue.txt','utf8'); const code=iss.split('```js')[2]?iss.match(/```js\n( var __def[\s\S]*?)```/)[1]:''; const mappings=iss.match(/mappings: '([^']*)'/)[1];
const R=(n,f)=>{let o; try{o=f(); o=JSON.stringify(o)}catch(e){o='ERR '+e.message.slice(0,90)} console.log('RES',n,o.slice(0,900))};
const M=(x)=>({version:3,names:[],sources:['/w/a.ts'],mappings,...x}); const T=m=>b.transformSync(code,{configFile:false,babelrc:false,filename:'/w/a.ts',sourceMaps:true,inputSourceMap:m,parserOpts:{sourceType:'module'}}).map;
R('a',()=>{const r=T(M());return [r.sources,r.sourcesContent,r.mappings.length,r.mappings.slice(0,60)]});
R('b',()=>T(M({sourcesContent:['SRC']}))); R('b',()=>T(M({sources:['x.ts','y.ts'],sourcesContent:['S1',null]}))); R('b',()=>T(M({sources:['x.ts','y.ts'],sourcesContent:['S1','S2'],sourceRoot:'r/'}))); R('b none',()=>b.transformSync('let a=1',{configFile:false,babelrc:false,filename:'/w/a.js',sourceMaps:true}).map);
for(const x of [{},{sourcesContent:['SRC']},{sources:[],mappings:''},{sources:['x.ts','y.ts']}]) R(x.sourcesContent||(x.sources&&!x.sources.length)?'b gen':'c gen',()=>{const r=g(p.parse(code,{sourceType:'module'}),{sourceMaps:true,sourceFileName:'a.ts',inputSourceMap:M(x)},code).map; return [r.sources,r.sourcesContent,r.mappings.slice(0,60)]});
P
node /tmp/t.js
