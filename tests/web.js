// Test im Browser: node tests/web.js bruch 640x360   Bilder landen in $BILDER (sonst /tmp/bruchbude)
const {chromium}=require('playwright'),{execFileSync}=require('child_process'),http=require('http'),fs=require('fs'),path=require('path');
const [name,size='640x360',...rest]=process.argv.slice(2),[w,h]=size.split('x').map(Number),out=process.env.BILDER||'/tmp/bruchbude',dir=path.join(out,'web_'+name+(process.env.NR||''));
fs.mkdirSync(out,{recursive:true});
console.log(execFileSync('python3',[path.join(__dirname,'../web/packen.py'),'--test',name,dir,...rest]).toString().trim());
const T={html:'text/html',js:'text/javascript',wasm:'application/wasm',png:'image/png',json:'application/json'};
const srv=http.createServer((q,r)=>{const f=path.join(dir,q.url.split('?')[0].replace(/\/$/,'/index.html'));if(!fs.existsSync(f)){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':T[f.split('.').pop()]||'application/octet-stream'});fs.createReadStream(f).pipe(r)}).listen(0,async()=>{
  const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']}),p=await b.newPage({viewport:{width:w,height:h},hasTouch:process.env.TOUCH==='1'});
  let done;const end=new Promise(r=>done=r);
  await p.exposeFunction('__snap',(n,d)=>fs.writeFileSync(path.join(out,n+'.png'),Buffer.from(d,'base64')));
  p.on('console',m=>{const t=m.text();if(/^ENDE/.test(t))done();if(name!=='lesen'&&/Failed to load script/.test(t))setTimeout(done,1500);if(!/GL Driver|GPU stall|OpenGL API|Godot Engine v/.test(t))console.log(t)});
  p.on('pageerror',e=>{console.log('ABSTURZ',e.message.slice(0,400));done()});
  await p.goto(`http://localhost:${srv.address().port}/`);
  await Promise.race([end,new Promise(r=>setTimeout(()=>{console.log('ZEIT ABGELAUFEN');r()},(+process.env.ZEIT||560)*1000))]);
  await b.close();srv.close();process.exit(0)});
