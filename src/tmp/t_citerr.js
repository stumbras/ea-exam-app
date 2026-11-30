const {chromium,devices}=require('playwright');
(async()=>{const b=await chromium.launch();
for(const dev of [null,'iPhone 13']){
const c=await b.newContext(dev?devices[dev]:{viewport:{width:1280,height:800}});const p=await c.newPage();const errs=[];
p.on('pageerror',e=>errs.push(e.message+' | '+(e.stack||'').split('\n')[1]));
await p.goto('http://localhost:8765/ea-exam-app/cit-app.html?cit&utm_source=qa',{waitUntil:'load'});await p.waitForTimeout(2500);
console.log(dev||'desktop',errs.length,errs);
const t=(await p.innerText('body')).slice(0,200).replace(/\n/g,' | ');console.log(t);await c.close();}
await b.close()})();
