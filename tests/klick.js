// Klickt die fertige Webversion in docs/ durch: Karte wählen, losspielen, zurück zur Auswahl
const {chromium}=require('playwright'),http=require('http'),fs=require('fs'),path=require('path'),dir=path.join(__dirname,'../docs'),out=process.env.BILDER||'/tmp/bruchbude';
const T={html:'text/html',js:'text/javascript',wasm:'application/wasm',png:'image/png',json:'application/json'};fs.mkdirSync(out,{recursive:true});
const s=http.createServer((q,r)=>{const f=path.join(dir,q.url.split('?')[0].replace(/\/$/,'/index.html'));if(!fs.existsSync(f)){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':T[f.split('.').pop()]||'application/octet-stream'});fs.createReadStream(f).pipe(r)}).listen(0,async()=>{
 const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']}),p=await b.newPage({viewport:{width:844,height:390}});let bad=0;
 p.on('console',m=>{if(/ERROR|error/.test(m.text())&&!/favicon/.test(m.text())){bad++;console.log(m.text().slice(0,300))}});p.on('pageerror',e=>{bad++;console.log('ABSTURZ',e.message.slice(0,300))});
 await p.goto(`http://localhost:${s.address().port}/`);await p.waitForFunction(()=>!document.getElementById('l'),null,{timeout:90000});await p.waitForTimeout(9000);let n=0;const pic=()=>p.screenshot({path:path.join(out,`k_${n++}.png`)});await pic();
 for(const x of [260,747,585,422,98]){await p.mouse.click(x,300);await p.waitForTimeout(14000);await pic();await p.mouse.click(774,28);await p.waitForTimeout(12000)}
 await pic();console.log(bad?'FEHLER '+bad:'OK');await b.close();process.exit(0)});
