const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
for(const n of ['enrolled-agent-exam-guide']){await p.goto('file:///home/claude/ea-app/pwa/company/'+n+'.html');await p.waitForTimeout(400);await p.screenshot({path:'tmp/hq_'+n.slice(0,4)+'.png'});
 await p.click('#hq .hqo button[data-i="2"]');await p.waitForTimeout(150);console.log(n,'|',(await p.innerText('#hqr')).slice(0,80),'| next:',await p.evaluate(()=>document.getElementById('hqn').hidden))}
console.log('errors',errs);await b.close()})()
