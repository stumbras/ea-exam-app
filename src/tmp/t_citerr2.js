const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();
const c=await b.newContext({viewport:{width:1280,height:800}});const p=await c.newPage();const errs=[];
p.on('pageerror',e=>errs.push(e.message+' | '+(e.stack||'').split('\n').slice(1,4).join(' / ')));
await p.goto('http://localhost:8765/ea-exam-app/cit-app.html?cit&utm_source=qa',{waitUntil:'load'});await p.waitForTimeout(1500);
const btns=await p.$$eval('button',bs=>bs.map(b=>b.innerText.trim()).filter(Boolean).slice(0,25));console.log(btns);
for(const label of ['Test']){const l=p.locator('button',{hasText:label}).first();if(await l.count()){await l.click().catch(()=>{});await p.waitForTimeout(1200);console.log('clicked',label);break}}
const t=(await p.innerText('body')).slice(0,150).replace(/\n/g,' | ');console.log(t);
for(let i=0;i<2;i++){await p.reload({waitUntil:'load'});await p.waitForTimeout(2000);console.log('reload',i,errs)}
await b.close()})();
