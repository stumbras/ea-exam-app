const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13'],offline:false});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(2500);await c.setOffline(true);
await p.evaluate(()=>kBtOpen());await p.click('[data-bt="m:fast"]');await p.click('[data-bt="w:pass"]');await p.screenshot({path:'tmp/bt_menu2.png',fullPage:true});await p.click('[data-bt="new"]');
console.log('pass1:',(await p.innerText('#kbt')).replace(/\n+/g,' | ').slice(0,120));await p.click('[data-bt="lgo"]');
for(let i=0;i<10;i++){await p.evaluate(i=>{const q=KBT.qs[KBT.i];document.querySelector('[data-bt="o'+(i<7?q.a:(q.a+1)%4)+'"]').click()},i);await p.waitForTimeout(i<7?800:1800)}
console.log('pass2:',(await p.innerText('#kbt')).replace(/\n+/g,' | ').slice(0,170));await p.click('[data-bt="lgo"]');
for(let i=0;i<10;i++){await p.evaluate(()=>{const q=KBT.qs[KBT.i];document.querySelector('[data-bt="o'+q.a+'"]').click()});await p.waitForTimeout(800)}
console.log('passdone:',(await p.innerText('#kbt')).replace(/\n+/g,' | ').slice(0,200));
await p.click('[data-bt="again"]');await p.click('[data-bt="m:mix"]');await p.click('[data-bt="w:split"]');await p.click('[data-bt="new"]');await p.waitForTimeout(300);await p.screenshot({path:'tmp/bt_split.png'});
for(let i=0;i<7;i++){await p.evaluate(i=>{const q=KBT.qs[KBT.i];if(i%3===2){document.querySelector('[data-bt="s0:'+((q.a+1)%4)+'"]').click();document.querySelector('[data-bt="s1:'+q.a+'"]').click()}else document.querySelector('[data-bt="s0:'+q.a+'"]').click()},i);await p.waitForTimeout(1600)}
console.log('splitdone:',(await p.innerText('#kbt')).replace(/\n+/g,' | ').slice(0,200));console.log('errors',errs.length,errs.slice(0,3));await b.close()})()
