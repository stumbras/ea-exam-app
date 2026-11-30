const {chromium,devices}=require('playwright');
(async()=>{const b=await chromium.launch();
for(const url of ['cit-app.html?cit&utm_source=qa','?study&utm_source=qa','drive-app.html?drive&utm_source=qa']){
const c=await b.newContext(devices['iPhone 13']);const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto('http://localhost:8765/ea-exam-app/'+url,{waitUntil:'load'});await p.waitForTimeout(1800);
const has=await p.locator('#fqbox').count();let log=[];
if(has){for(let i=0;i<5;i++){const q=await p.locator('.fqq').innerText();await p.locator('.fqo button').first().click();await p.waitForTimeout(150);const ex=await p.locator('.fqex b').innerText();log.push(ex);await p.locator('[data-fq=next]').click();await p.waitForTimeout(150)}
 log.push(await p.locator('.fqk').innerText());await p.screenshot({path:'tmp/fq_done.png'});await p.locator('[data-fq=go]').click();await p.waitForTimeout(800);
 log.push('after: '+(await p.innerText('#view')).slice(0,80).replace(/\n/g,' | '));
 await p.reload({waitUntil:'load'});await p.waitForTimeout(1500);log.push('fq after reload: '+await p.locator('#fqbox').count());
 log.push('saved: '+await p.evaluate(()=>Object.keys(JSON.parse(localStorage.getItem('ea-drill-v1')).it).length))}
console.log(url,'fq',has,errs,log);await c.close()}
await b.close()})();
