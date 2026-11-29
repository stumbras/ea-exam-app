// Live: automated browser without qa sends nothing; with qa sends view + engaged (rows deleted afterwards).
const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();
const run=async(url,act)=>{const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const sent=[];
p.on('request',r=>{if(r.url().includes('solvinglife-seo')&&r.method()==='POST'){try{const j=JSON.parse(r.postData());sent.push((j.e||'view'))}catch(_){sent.push('?')}}});
await p.goto(url,{waitUntil:'load',timeout:60000});await p.waitForTimeout(2500);if(act){await p.mouse.wheel(0,500);await p.touchscreen.tap(30,700).catch(()=>{})}await p.waitForTimeout(act?17000:2000);
const faq=await p.evaluate(()=>{const q=document.getElementById('fq0');return q?q.textContent.slice(0,40):null});await c.close();return {u:url.split('.com')[1],sent,faq}};
console.log(JSON.stringify(await run('https://solvinglifewith.com/cdl-permit-test-prep-app',true)));
console.log(JSON.stringify(await run('https://solvinglifewith.com/cdl-permit-test-prep-app?utm_source=qa',true)));
console.log(JSON.stringify(await run('https://study.solvinglifewith.com/cit-app?cit&utm_source=qa',true)));
await b.close()})()
