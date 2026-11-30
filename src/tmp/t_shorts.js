const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200)));
  await p.goto('http://localhost:8765/ea-exam-app/?kids&utm_source=qa', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(800); }
  const click=async sel=>{await p.evaluate(sel=>{const e=document.querySelector(sel);if(!e)throw new Error('missing '+sel);kidsClick(e)},sel);await p.waitForTimeout(500)};
  console.log('home short card:', await p.evaluate(()=>{const e=document.querySelector('.kshortc');return e?e.innerText.replace(/\n+/g,' | '):'(none)'}));
  await click('[data-k="shorts"]'); console.log('list:', await p.evaluate(()=>KV.scr+' tiles='+document.querySelectorAll('.kshg').length));
  await p.screenshot({path:'tmp/k_shorts_list.png'});
  await click('.kshg'); console.log('player:', await p.evaluate(()=>KV.scr+' '+KV.id+' video='+!!document.querySelector('video#kshv')));
  await click('[data-k="shquiz"]'); console.log('quiz:', await p.evaluate(()=>document.querySelector('.kids').innerText.replace(/\n+/g,' | ').slice(0,260)));
  const right = await p.evaluate(()=>{const S=KSHORTS.find(x=>x[0]===KV.id);return kShOpts(S).indexOf(S[5])});
  const t0 = await p.evaluate(()=>KS().tix);
  await click(`[data-kshq="${right}"]`); console.log('answered:', await p.evaluate(()=>document.querySelector('.kids').innerText.replace(/\n+/g,' | ').slice(-260)), 'tix', t0, '->', await p.evaluate(()=>KS().tix));
  await p.screenshot({path:'tmp/k_short_q.png'});
  await click('[data-k="shnext"]'); console.log('next:', await p.evaluate(()=>KV.scr+' '+KV.id));
  console.log('errors', errs.length, errs.join(' ; '));
  await b.close();
})();
