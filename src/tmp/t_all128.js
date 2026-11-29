const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
await p.goto('http://localhost:8765/ea-exam-app/company/citizenship-test.html');await p.waitForTimeout(500);
await p.click('text=Study all 128');const seen=[];
for(let i=0;i<12;i++){await p.click('#card button.main >> text=Show answer');await p.click('text=I got it right');const has=await p.locator('#card a[href*="utm_medium=all128"]').count();seen.push(has)}
console.log('link shown after each answer:',seen.join(''),'errs',errs);await b.close()})()
