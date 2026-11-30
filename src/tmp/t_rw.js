const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200)));
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  await p.evaluate(()=>{if(!KREWARDS.length)KREWARDS.push(["r_botdance","🕺","Bolt learns to dance",["mochi","bolt"]],["r_rap","🎤","Zuri's fact rap",["zuri","bolt"]],["r_jokes","😂","Bolt tells jokes",["bolt","nova"]]);KV={scr:'home'};render()});
  await p.waitForTimeout(400);
  console.log('card:', await p.evaluate(()=>{const e=document.querySelector('.krwcard');return e?e.innerText.replace(/\n+/g,' | '):'NONE'}));
  const click=async ds=>{await p.evaluate(ds=>{const e=document.createElement('button');Object.assign(e.dataset,ds);document.body.appendChild(e);e.click();e.remove()},ds);await p.waitForTimeout(400)};
  await click({k:'rewards'}); console.log('theater:', await p.evaluate(()=>[...document.querySelectorAll('.krw')].map(e=>e.innerText.replace(/\n+/g,' ')).join(' / ')));
  await p.evaluate(()=>{KS().tix=1;persist()}); await click({krw:'r_rap'}); console.log('1 ticket:', await p.evaluate(()=>KV.scr+' tix='+KS().tix+' toast='+(document.querySelector('.ktoast')||{}).innerText));
  await p.evaluate(()=>{KS().tix=3;persist()}); await click({krw:'r_rap'}); console.log('3 tickets:', await p.evaluate(()=>KV.scr+' '+KV.id+' tix='+KS().tix));
  await click({k:'rewards'}); await click({krw:'r_rap'}); console.log('rewatch:', await p.evaluate(()=>KV.scr+' tix='+KS().tix));
  await p.evaluate(()=>{kRot().pathBon=1;persist()}); await click({k:'rewards'}); console.log('path done:', await p.evaluate(()=>document.querySelector('.kcard').innerText.slice(0,90)));
  await click({krw:'r_jokes'}); console.log('free unlock:', await p.evaluate(()=>KV.scr+' '+KV.id+' tix='+KS().tix+' free='+kRwK().free));
  await click({k:'rewards'}); await click({krw:'r_botdance'}); console.log('second same day:', await p.evaluate(()=>KV.scr+' tix='+KS().tix));
  await p.screenshot({path:'tmp/rw.png'});
  console.log('errors', errs.length, errs.join(' ; '));
  await b.close();
})();
