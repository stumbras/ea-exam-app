const {chromium,devices}=require('playwright');
(async()=>{const b=await chromium.launch();const c=await b.newContext(devices['iPhone 13']);const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.route('**/workers.dev/**',r=>r.fulfill({status:200,contentType:'application/json',headers:{'access-control-allow-origin':'*'},body:'{}'}));
await p.addInitScript(()=>{localStorage.setItem('ea-drill-v1',JSON.stringify({upd:1,kids:{setup:1,name:"Ana",avatar:3,xp:10,bday:{y:2014,m:1,d:1}}}))});
await p.goto('http://localhost:8765/ea-exam-app/?kids&utm_source=qa',{waitUntil:'load'});await p.waitForTimeout(2500);
const r=await p.evaluate(()=>({has:KLT.some(t=>t[0]==="tech"),n:KLESS.tech.length,q:KLESS.tech.reduce((a,l)=>a+l[2].length,0),bad:KLESS.tech.filter(l=>l[2].some(q=>q[1].length!==3||new Set(q[1]).size!==3)).length}));console.log(JSON.stringify(r));
await p.evaluate(()=>{try{KV={scr:"learn"};render()}catch(e){}});await p.waitForTimeout(500);
const t=await p.locator('text=Terminals, Servers & AI').count();console.log('track visible',t);
if(t){await p.locator('text=Terminals, Servers & AI').first().click();await p.waitForTimeout(600);await p.screenshot({path:'tmp/tech1.png'})}
console.log(errs);await b.close()})();
