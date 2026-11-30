const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const res=[];const errs=[];
p.on('requestfailed',r=>{if(/hit/.test(r.url()))res.push('FAILED '+r.failure().errorText)});p.on('response',r=>{if(/\/hit/.test(r.url()))res.push('resp '+r.status())});p.on('console',m=>{if(m.type()==='error')errs.push(m.text().slice(0,160))});
await p.goto('https://study.solvinglifewith.com/?study&utm_source=qa');await p.waitForTimeout(5000);
await p.goto('https://solvinglifewith.com/citizenship-test?utm_source=qa');await p.waitForTimeout(5000);
console.log(res,errs.slice(0,5));await b.close()})()
