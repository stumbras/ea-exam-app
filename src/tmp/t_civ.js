const {chromium,devices}=require('playwright');
(async()=>{const b=await chromium.launch();const c=await b.newContext(devices['iPhone 13']);const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto('http://localhost:8765/ea-exam-app/cit-app.html?cit&utm_source=qa',{waitUntil:'load'});await p.waitForTimeout(1800);
console.log('card',await p.locator('#citvid').count(),'buttons',await p.locator('#citvid [data-cv]').count());
await p.locator('#citvid [data-cv="1"]').click();await p.waitForTimeout(1500);
console.log(await p.evaluate(()=>{const v=document.querySelector('.cvmodal video');return v?[v.src.split('/').slice(-2).join('/'),v.readyState,Math.round(v.duration)]:null}));
await p.screenshot({path:'tmp/civ.png'});console.log(errs);await b.close()})();
