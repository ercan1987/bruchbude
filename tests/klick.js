// Spielt die fertige Webversion in docs/ wie auf dem Handy an: erster Start mit Level 1, Karte, Bude, dann Level 9, 15, 20 und 34 über ?level=. Mit Adresse als Wert wird die Live-Seite geprüft
const {chromium}=require('playwright'),http=require('http'),fs=require('fs'),path=require('path'),dir=path.join(__dirname,'../docs'),out=process.env.BILDER||'/tmp/bruchbude';
const T={html:'text/html',js:'text/javascript',wasm:'application/wasm',png:'image/png',json:'application/json'};fs.mkdirSync(out,{recursive:true});
const s=http.createServer((q,r)=>{const f=path.join(dir,q.url.split('?')[0].replace(/\/$/,'/index.html'));if(!fs.existsSync(f)){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':T[f.split('.').pop()]||'application/octet-stream'});fs.createReadStream(f).pipe(r)}).listen(0,async()=>{
 const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']}),ort=process.argv[2]||`http://localhost:${s.address().port}/`;let bad=0,n=0;
 const auf=async(x='')=>{const c=await b.newContext({viewport:{width:390,height:844},hasTouch:true,isMobile:true}),p=await c.newPage();
  p.on('console',m=>{if(/ERROR|error/i.test(m.text())&&!/favicon/.test(m.text())){bad++;if(bad<12)console.log(m.text().slice(0,300))}});p.on('pageerror',e=>{bad++;console.log('ABSTURZ',e.message.slice(0,300))});
  const t0=Date.now();await p.goto(ort+x);await p.waitForFunction(()=>!document.getElementById('l'),null,{timeout:180000});console.log('geladen nach',((Date.now()-t0)/1000).toFixed(1),'s');await p.waitForTimeout(6000);
  p.tipp=async(x,y,w=1500)=>{await p.touchscreen.tap(x,y);await p.waitForTimeout(w)};p.bild=()=>p.screenshot({path:path.join(out,`k_${n++}.png`)});return p};
 let p=await auf();await p.bild();await p.tipp(120,330,3000);await p.bild();await p.tipp(364,72,7000);await p.bild();await p.tipp(64,803,6000);await p.bild();await p.tipp(64,29,6000);await p.context().close();
 for(const l of [9,15,20,34]){p=await auf('?level='+l);if(l==9)await p.bild();await p.tipp(254,803,3500);await p.bild();await p.keyboard.press('Enter');await p.waitForTimeout(9000);await p.keyboard.down('d');await p.waitForTimeout(1200);await p.keyboard.press('Space');await p.waitForTimeout(600);await p.keyboard.up('d');await p.bild();await p.context().close()}
 console.log(bad?'FEHLER '+bad:'OK');await b.close();process.exit(0)});
