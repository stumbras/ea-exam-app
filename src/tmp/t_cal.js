const {chromium,devices}=require('playwright');
(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13'],acceptDownloads:true});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto('http://localhost:8765/ea-exam-app/cit-app.html?cit&utm_source=qa',{waitUntil:'load'});await p.waitForTimeout(1500);
for(let i=0;i<5;i++){await p.locator('.fqo button').first().click();await p.waitForTimeout(100);await p.locator('[data-fq=next]').click();await p.waitForTimeout(100)}
const [dl]=await Promise.all([p.waitForEvent('download'),p.locator('[data-fq=cal]').click()]);const path=await dl.path();console.log(require('fs').readFileSync(path,'utf8'));
await p.screenshot({path:'tmp/fqcal.png'});console.log(await p.locator('[data-fq=cal]').innerText(),errs);await b.close()})();
