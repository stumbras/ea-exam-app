const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const errs=[];
  const mk=async(dev,url,setup)=>{const c=await b.newContext({...devices[dev]});const p=await c.newPage();p.on('pageerror',e=>errs.push(dev+': '+String(e).slice(0,200)));
    await p.goto(url,{waitUntil:'load'});await p.waitForTimeout(2500);
    if(setup)for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
    return p};
  const kid=await mk('Pixel 7','http://localhost:8765/ea-exam-app/?kids',true);
  await kid.evaluate(()=>{KV={scr:'home'};render()});await kid.waitForTimeout(600);
  console.log('card:',await kid.evaluate(()=>(document.querySelector('.kbtcard')||{innerText:'NONE'}).innerText.replace(/\n+/g,' | ')));
  await kid.evaluate(()=>kBtOpen());await kid.waitForTimeout(300);await kid.click('[data-bt=new]');await kid.waitForTimeout(3000);
  const code=await kid.evaluate(()=>KBT.code);console.log('code',code,'qs',await kid.evaluate(()=>KBT.qs.length+' '+KBT.qs.map(q=>q.q.slice(0,22)+(q.e?'['+q.e+']':'')).join(' / ')));
  await kid.screenshot({path:'tmp/bt_wait.png'});
  // parent joins by link, no profile
  const dad=await mk('iPhone 13','http://localhost:8765/ea-exam-app/?kids&battle='+code,false);await dad.waitForTimeout(3500);
  console.log('dad state',await dad.evaluate(()=>KBT&&KBT.st+' me='+KBT.me+' qs='+KBT.qs.length));
  await kid.waitForTimeout(6500);console.log('kid state',await kid.evaluate(()=>KBT.st),'dad',await dad.evaluate(()=>KBT.st));
  await kid.screenshot({path:'tmp/bt_play.png'});
  const play=async(p,right)=>{for(let i=0;i<7;i++){await p.waitForSelector('.kbto button:not(.ok):not(.bad):not(.dim)',{timeout:8000});const a=await p.evaluate(()=>KBT.qs[KBT.i].a);const pick=right(i)?a:(a+1)%4;await p.click(`[data-bt=o${pick}]`);await p.waitForTimeout(right(i)?900:1900)}};
  await Promise.all([play(kid,i=>true),play(dad,i=>i<5)]);
  await kid.waitForTimeout(4000);
  console.log('kid result:',await kid.evaluate(()=>document.querySelector('.kbtc').innerText.replace(/\n+/g,' | ')));
  console.log('dad result:',await dad.evaluate(()=>document.querySelector('.kbtc').innerText.replace(/\n+/g,' | ')));
  await kid.screenshot({path:'tmp/bt_done.png'});
  console.log('kid rewards:',await kid.evaluate(()=>JSON.stringify({xp:KS().xp,coins:KS().coins,bt:KS().bt})));
  // bad code
  await dad.click('[data-bt=again]');await dad.waitForTimeout(300);await dad.fill('#kbtcode','ZZZZ');await dad.click('[data-bt=join]');await dad.waitForTimeout(2500);
  console.log('bad code:',await dad.evaluate(()=>(document.querySelector('.kbterr')||{}).innerText));
  console.log('errors',errs.length,errs.join(' ; '));await b.close();
})();
