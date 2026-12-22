cat > packages/docusaurus-mdx-loader/src/__tests__/zz.test.ts <<'P'
import pre from '../preprocessor';
const A='# T {#id}\n\n````mdx-code-block\n<Tabs>\n<TabItem value="a">\n\n```js\nx\n```\n\n</TabItem>\n</Tabs>\n````\n\n```mdx-code-block\nimport T from "x";\n```\n\n:::note my title\n\nhi  \nbr\n\n:::\n\n~~~\nraw\n~~~\n'; const C=A.replace(/\n/g,'\r\n');
const o=(m: any={},p?: any)=>({markdownConfig:{format:'mdx',mermaid:false,mdx1Compat:{comments:true,admonitions:true,headingIds:true,...m},preprocessor:p},admonitions:true as any,filePath:'/x.mdx'} as any);
test('zz',()=>{ const n=(s: string)=>s.replace(/\r\n/g,'\n'); const l=pre({fileContent:A,...o()}); const c=pre({fileContent:C,...o()}); const r=['RES a crlf same as lf '+(n(c)===l)+' leftover '+/mdx-code-block/.test(c),'RES b lf '+JSON.stringify(l)];
 r.push('RES b compat off '+(n(pre({fileContent:C,...o({admonitions:false,headingIds:false})}))===pre({fileContent:A,...o({admonitions:false,headingIds:false})}))); r.push('RES b plain crlf '+JSON.stringify(n(pre({fileContent:'a\r\n\r\nb  \r\nc',...o()})))); 
 r.push('RES b preproc lf '+JSON.stringify(pre({fileContent:'a\nb',...o({},({fileContent}: any)=>fileContent+'!')}))); r.push('RES c preproc returns crlf, leftover '+/mdx-code-block/.test(pre({fileContent:A,...o({},()=>C)}))); r.push('RES c lone cr '+JSON.stringify(pre({fileContent:'a\rb',...o()}))); require('fs').writeFileSync('/tmp/o.txt',r.join('\n')+'\n') });
P
yarn -s jest packages/docusaurus-mdx-loader/src/__tests__/zz.test.ts > /tmp/l 2>&1 || tail -30 /tmp/l; cat /tmp/o.txt; rm packages/docusaurus-mdx-loader/src/__tests__/zz.test.ts
