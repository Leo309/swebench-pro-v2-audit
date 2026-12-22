make build > /tmp/b.log 2>&1 || tail -5 /tmp/b.log
cat > /tmp/t.js <<'P'
const tr=require('/testbed/packages/babel-traverse').default, g=require('/testbed/packages/babel-generator').default, p=require('/testbed/packages/babel-parser');
const go=(n,code,inner)=>{ let o; try{ const ast=p.parse(code,{sourceType:'module'}); let d=0; tr(ast,{enter(path){ if(!d&&path.scope.hasOwnBinding('a')&&(!inner||path.isFunction())){d=1; path.scope.rename('a','zzz');} }}); const f=[]; tr(ast,{ObjectProperty({node}){f.push((node.key.name||'?')+':'+(node.value.name||node.value.type)+' sh='+node.shorthand+' ex='+(node.extra&&node.extra.shorthand)+((node.shorthand&&node.key.name!==(node.value.name||(node.value.left&&node.value.left.name)))?' INVALID':''))}}); o=g(ast).code.replace(/\n/g,' ')+' || '+f.join(', ') }catch(e){o='ERR '+e.message} console.log('RES',n,o) };
go('a','const {a} = b; const {c: d} = b; console.log(a);'); go('a','let a = 1; const o = {a}; f({a, b: a});');
go('b','const {a = 5, ...r} = b; a;'); go('b','let a; ({a} = c); ({a = 2} = c); [a] = c;'); go('b','export const {a} = b;'); go('b','const {x: {a}} = b; a;');
go('c','let a = 1; function f(a) { const o = {a}; return o } g({a})'); go('c','let a = 1; { let a = 2; h({a}) } g({a})'); go('c','let a = 1; const {b} = {b: 1}; k({b, a: 3, "a": a, [a]: a})'); go('c','let a=1; const q=({a})=>a; m({a})'); go('d','function f({a}, z = {a}) { return {a} }',true); go('d','for (const {a} of xs) use({a});');go('c','let a=1; class K { [a]() { return {a} } a() {} }');
P
node /tmp/t.js
