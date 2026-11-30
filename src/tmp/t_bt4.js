const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const U='http://localhost:8765/ea-exam-app/?kids';
const c1=await b.newContext({...devices['iPhone 13']}),c2=await b.newContext({...devices['iPhone 13']});const k=await c1.newPage(),d=await c2.newPage();const errs=[];for(const p of [k,d])p.on('pageerror',e=>errs.push(String(e)));
await k.goto(U);await d.goto(U);await k.waitForTimeout(2500);
await k.evaluate(()=>kBtOpen());await k.click('[data-bt="m:fast"]');await k.click('[data-bt="new"]');await k.waitForSelector('.kbtcode');const code=(await k.textContent('.kbtcode')).trim();console.log('code',code);
// creator re-render (app switch) must not kick out
await k.evaluate(()=>render());await k.waitForTimeout(900);console.log('after render overlay:',await k.evaluate(()=>!!document.getElementById('kbt')&&KBT.st));
// creator full reload -> auto resume
await k.reload();await k.waitForTimeout(3500);console.log('after reload:',await k.evaluate(()=>KBT&&KBT.st+' '+KBT.code+' me'+KBT.me));
await d.evaluate(c=>kBtOpen(c),code);await d.waitForTimeout(7500);
console.log('states',await k.evaluate(()=>KBT.st+' n='+KBT.qs.length),await d.evaluate(()=>KBT.st));
for(let i=0;i<4;i++){await k.evaluate(()=>document.querySelector('[data-bt="o'+KBT.qs[KBT.i].a+'"]').click());await k.waitForTimeout(900)}
await k.reload();await k.waitForTimeout(3500);console.log('mid-battle reload:',await k.evaluate(()=>KBT&&KBT.st+' i='+KBT.i+' c='+KBT.c));
for(let i=0;i<6;i++){await k.evaluate(()=>{const q=KBT.qs[KBT.i];if(q)document.querySelector('[data-bt="o'+q.a+'"]').click()});await k.waitForTimeout(900)}
for(let i=0;i<10;i++){await d.evaluate(()=>{const q=KBT.qs[KBT.i];if(q)document.querySelector('[data-bt="o'+q.a+'"]').click()});await d.waitForTimeout(900)}
await k.waitForTimeout(3000);console.log('kid:',(await k.innerText('#kbt')).replace(/\n+/g,' | ').slice(0,200));console.log('dad:',(await d.innerText('#kbt')).replace(/\n+/g,' | ').slice(0,160));
console.log('live cleared:',await k.evaluate(()=>localStorage.getItem('kidsBtLive')));
await k.evaluate(()=>kBtClose());await k.waitForTimeout(500);console.log('home first card:',await k.evaluate(()=>{const c=document.querySelector('.kids .kcard');return c?c.innerText.slice(0,40):''}));
console.log('errors',errs.length,errs.slice(0,3));await b.close()})()
