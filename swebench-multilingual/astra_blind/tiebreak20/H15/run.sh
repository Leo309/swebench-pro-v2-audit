cat > packages/compiler-sfc/__tests__/zz.spec.ts <<'P'
import { compileStyle } from '../src/compileStyle'
import { test } from 'vitest'
const c=(s:string)=>compileStyle({source:s,filename:'t.css',id:'data-v-t',scoped:true}).code
test('zz',()=>{
 const a=c('.foo { background: red; @media (max-width: 800px) { background: green; } .bar {} }')
 console.log('RES a',/@media[^{]*\{\s*&\[data-v-t\]\s*\{\s*background: green/.test(a))
 const b=c('.foo { .bar {} @media screen { @supports (display: grid) { color: blue; } color: green; } }')
 console.log('RES b green after blue:',b.indexOf('green')>b.indexOf('blue'),JSON.stringify(b))
 console.log('RES c',JSON.stringify(c('.foo { color: red; @media screen { color: green; } } .x > .y:hover { top: 0 }')))
})
P
npx vitest run packages/compiler-sfc/__tests__/zz.spec.ts 2>&1 | grep -E "RES|rror|passed|failed" | head; rm packages/compiler-sfc/__tests__/zz.spec.ts
