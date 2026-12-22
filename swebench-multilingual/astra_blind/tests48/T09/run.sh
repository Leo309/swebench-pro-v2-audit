mkdir -p packages/docusaurus-theme-classic/src/__tests__; cat > packages/docusaurus-theme-classic/src/__tests__/zz.test.tsx <<'P'
import React from 'react'; import renderer from 'react-test-renderer'; import fs from 'fs';
let cfg: any={prism:{magicComments:[],additionalLanguages:[]}}; const out: string[]=[];
jest.mock('@docusaurus/theme-common',()=>({...jest.requireActual('../../../docusaurus-theme-common/src/utils/codeBlockUtils'),useThemeConfig:()=>cfg,usePrismTheme:()=>({plain:{},styles:[]})}),{virtual:true});
jest.mock('@docusaurus/theme-common/internal',()=>({...jest.requireActual('../../../docusaurus-theme-common/src/utils/codeBlockUtils'),useCodeWordWrap:()=>({codeBlockRef:null,isEnabled:false,isCodeScrollable:false})}),{virtual:true});
for (const m of ['CopyButton','WordWrapButton']) {}
jest.mock('@theme/CodeBlock/CopyButton',()=>()=>null,{virtual:true}); jest.mock('@theme/CodeBlock/WordWrapButton',()=>()=>null,{virtual:true});
jest.mock('@theme/CodeBlock/Container',()=>({className,children}: any)=>{ (globalThis as any).cls=className; return children },{virtual:true}); jest.mock('@theme/CodeBlock/Line',()=>({line}: any)=>line.map((t: any,i: number)=>t.types.filter((x: string)=>x!=='plain').length?'T':'.').join(''),{virtual:true});
import Str from '../theme/CodeBlock/Content/String'; import {Prism} from 'prism-react-renderer'; 
test('zz',()=>{ (globalThis as any).Prism=Prism; const real=require('prismjs'); require('prismjs/components/')(); 
 const names=Object.keys(real.languages).filter((k)=>typeof real.languages[k]==='object'); for(const k of names) if(!(Prism as any).languages[k]) (Prism as any).languages[k]=real.languages[k]; (Prism as any).languages.myLang={kw:/foo/}; 
 const R=(cn: string|undefined,code='foo function 1 "a" if',extra: any={})=>{ let s=''; try{ s=JSON.stringify(renderer.create(<Str className={cn} {...extra}>{code}</Str>).toJSON()); }catch(e){ return 'ERR '+(e as Error).message.slice(0,80)} const m=s.match(/"children":\["([T.]*)"/)||s.match(/([T.]{2,}|T)/); return (m?m[1]:'?')+' cls='+(globalThis as any).cls };
 for(const l of ['js','JS','php','PHP','Php']) out.push(`RES a ${l} `+R('language-'+l,'const a = 1; echo "x"; function f'));
 out.push('RES b none '+R(undefined)); out.push('RES b prop '+R(undefined,'const a=1',{language:'js'})); cfg={prism:{magicComments:[],defaultLanguage:'js'}}; out.push('RES b default '+R(undefined,'const a=1')); cfg={prism:{magicComments:[],defaultLanguage:'JS'}}; out.push('RES a default JS '+R(undefined,'const a=1')); cfg={prism:{magicComments:[]}};
 out.push('RES c myLang '+R('language-myLang','foo bar')); const up=names.filter((k)=>/[A-Z]/.test(k)); out.push('RES c prism names with capitals '+up.join()); for(const k of up) out.push(`RES c ${k} `+R('language-'+k,'IF x "a" 1 # THEN ENDIF MODEL FIX'));
 fs.writeFileSync('/tmp/o.txt',out.join('\n')+'\n'); });
P
yarn -s jest packages/docusaurus-theme-classic/src/__tests__/zz.test.tsx > /tmp/l 2>&1 || tail -40 /tmp/l; cat /tmp/o.txt; cat > /tmp/w.js <<'P'
const s=require('fs').readFileSync('packages/docusaurus-theme-classic/src/theme/prism-include-languages.ts','utf8'), o=require('fs').readFileSync('packages/docusaurus-theme-classic/src/options.ts','utf8'), i=require('fs').readFileSync('packages/docusaurus-theme-classic/src/index.ts','utf8');
const e=s.match(/prismjs\/components\/prism-\$\{([^}]*)\}/)[1], w=i.match(/`prism-\$\{([^}]*)\}`/)[1]; const norm=/PrismLanguage/.test(o); for(let lang of ['PHP','php']){ if(norm) lang=lang.toLowerCase(); console.log('RES a config',eval(e),eval(w),require('fs').existsSync('node_modules/prismjs/components/prism-'+eval(e)+'.js')) }
P
node /tmp/w.js; rm packages/docusaurus-theme-classic/src/__tests__/zz.test.tsx
