const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const errs=[];const p=await (await b.newContext({viewport:{width:390,height:844},isMobile:true,serviceWorkers:'block'})).newPage();p.on('pageerror',e=>errs.push(e.message.slice(0,200)));
await p.goto('http://localhost:8765/ea-exam-app/?txadj',{waitUntil:'load'});await p.waitForTimeout(1800);
console.log(await p.evaluate(()=>({part,view,title:document.title,n:BANK.filter(i=>i.p==16).length,q:BANK.filter(i=>i.p==16&&i.t!=="f").length,doms:Object.keys(PARTS[16].doms).map(d=>BANK.filter(i=>i.p==16&&i.d==d).length)})));
await p.screenshot({path:'tmp/mlo_home.png'});
const btns=await p.$$eval('#view button',x=>x.map(b=>b.textContent.trim().slice(0,30)).slice(0,14));console.log(JSON.stringify(btns));
await p.goto('http://localhost:8765/ea-exam-app/?study',{waitUntil:'load'});await p.waitForTimeout(1200);await p.evaluate(()=>{view="start";render()});await p.waitForTimeout(500);
console.log('tile',await p.$$eval('.startcard.x16',x=>x.length));
console.log('errs',JSON.stringify(errs));await b.close()})()
