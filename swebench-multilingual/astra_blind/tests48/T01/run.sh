cat > /tmp/t.mjs <<'P'
import axios from '/testbed/index.js'; import http from 'http'; import bfp from '/testbed/lib/core/buildFullPath.js';
const s=http.createServer((q,r)=>r.end('hit '+q.url)); await new Promise(r=>s.listen(0,'127.0.0.1',r)); const P=s.address().port, B=`http://127.0.0.1:${P}`;
const go=async(n,c)=>{ let o; try{ const r=await axios.request({timeout:3000,...c}); o='OK '+String(r.data)+' '+r.config.url }catch(e){ o='ERR '+(e.isAxiosError?'axios ':'')+e.code+' '+e.message } console.log('RES',n,o.replaceAll(P,'PORT')) };
await go('a',{baseURL:B,url:'//google.com'}); await go('a',{baseURL:B,url:'//google.com/x?y'}); await go('b',{url:`//127.0.0.1:${P}/x`});
for (const c of [{baseURL:B,url:'x'},{baseURL:B,url:'/x'},{baseURL:B,url:'x//y'},{baseURL:B,url:'/x?u=//z'},{baseURL:B+'/api/',url:'/x'},{baseURL:B,url:'///x'.slice(2)},{baseURL:'http://other.invalid',url:B+'/abs'},{baseURL:B,url:''},{url:B+'//dbl'},{url:'HTTP://127.0.0.1:'+P+'/up'},{url:'data:text/plain,hi',responseType:'text'},{baseURL:B,url:'/a',params:{q:'//w'}},{url:'/rel'},{url:'ftp://h/x'},{baseURL:B+'/',url:'https:x'}]) await go('c',c);
for (const [b,u] of [['http://a','//b/x'],['http://a','/b'],['','//b'],['http://a/','http://b']]) console.log('RES d',b,u,'->',bfp(b,u)); s.close(); process.exit(0)
P
node /tmp/t.mjs
