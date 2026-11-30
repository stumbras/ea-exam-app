const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
for(const [n,f] of [['cit','citizenship-test.html'],['drv','drivers-license-practice-test.html'],['moto','motorcycle-permit-practice-test.html'],['ca','california-permit-practice-test.html']]){await p.goto('file:///home/claude/ea-app/pwa/company/'+f);await p.waitForTimeout(500);await p.screenshot({path:'tmp/hq_'+n+'.png'});
 await p.click('#hq .hqo button[data-i="0"]');await p.waitForTimeout(200);const r=await p.innerText('#hqr');await p.click('#hqn');await p.waitForTimeout(800);
 const after=await p.evaluate(()=>{const c=document.getElementById('card')||document.getElementById('quiz');return c?c.innerText.slice(0,90).replace(/\n+/g,' | '):'none'});console.log(n,'|',r.slice(0,60),'| after:',after)}
await p.goto('file:///home/claude/ea-app/pwa/company/citizenship-test.html');await p.click('#hq .hqo button[data-i="1"]');await p.waitForTimeout(200);await p.screenshot({path:'tmp/hq_cit2.png'});
console.log('errors',errs);await b.close()})()
