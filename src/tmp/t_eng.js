// Local test: automated browsers send nothing unless utm_source=qa; "engaged" fires after 15 s visible + interaction.
const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();
const run=async(url,act)=>{const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const got=[];const errs=[];p.on('pageerror',e=>errs.push(String(e)));
await c.route(/workers\.dev\/hit/,r=>{try{const j=JSON.parse(r.request().postData()||'{}');got.push((j.e||'view')+(j.l?':'+j.l:''))}catch(_){got.push('?')}r.fulfill({status:204})});
await p.goto(url,{waitUntil:'load'});await p.waitForTimeout(2000);if(act){await p.mouse.wheel(0,400);await p.touchscreen.tap(30,600).catch(()=>{})}await p.waitForTimeout(act?16000:3000);await c.close();return {url:url.replace(/^.*ea-exam-app/,''),got,errs}};
const base='http://localhost:8765/ea-exam-app/';
console.log(JSON.stringify(await run(base+'company/citizenship-test.html',true)));
console.log(JSON.stringify(await run(base+'company/citizenship-test.html?utm_source=qa',true)));
console.log(JSON.stringify(await run(base+'company/citizenship-test.html?utm_source=qa',false)));
console.log(JSON.stringify(await run(base+'cit-app.html?cit&utm_source=qa',true)));
console.log(JSON.stringify(await run(base+'cit-app.html?cit',true)));
await b.close()})()
