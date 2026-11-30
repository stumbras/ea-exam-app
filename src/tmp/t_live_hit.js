const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const seen=[];
await p.route('**/hit',r=>{seen.push(r.request().postData());r.fulfill({status:204})});
for(const u of ['https://study.solvinglifewith.com/?study&utm_source=qa','https://solvinglifewith.com/citizenship-test?utm_source=qa']){await p.goto(u);await p.waitForTimeout(4000)}
console.log(seen.length,seen.map(x=>(x||'').slice(0,120)));console.log('slBot',await p.evaluate(()=>window.slBot));await b.close()})()
