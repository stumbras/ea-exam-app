const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200)));
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  await p.evaluate(()=>{window.kWarmNeeded=()=>false;window.kMust=()=>null});
  const card=async()=>p.evaluate(()=>{const e=document.querySelector('.kshctx');return KV.scr+' → '+(e?e.innerText.replace(/\n+/g,' | '):'(no card)')});
  await p.evaluate(()=>{KV={scr:'learn',ltr:'money'};render()}); await p.waitForTimeout(400); console.log('learn money:', await card());
  await p.screenshot({path:'tmp/shctx_learn.png'});
  await p.evaluate(()=>{KV={scr:'learn',ltr:'ai'};render()}); await p.waitForTimeout(400); console.log('learn ai:', await card());
  await p.evaluate(()=>document.querySelector('.kshctx').click()); await p.waitForTimeout(500);
  console.log('opened:', await p.evaluate(()=>KV.scr+' '+KV.id+' ret='+(KV.ret&&KV.ret.scr+':'+KV.ret.ltr)));
  await p.evaluate(()=>{const b=document.querySelector('[data-k="shret"]');b.click()}); await p.waitForTimeout(500);
  console.log('back:', await p.evaluate(()=>KV.scr+' '+KV.ltr));
  await p.evaluate(()=>{const e=document.createElement('button');e.dataset.k='term';document.body.appendChild(e);e.click();e.remove()}); await p.waitForTimeout(600); console.log('term:', await card());
  await p.evaluate(()=>{const e=document.createElement('button');e.dataset.k='circ';document.body.appendChild(e);e.click();e.remove()}); await p.waitForTimeout(600); console.log('circ:', await card());
  await p.evaluate(()=>{KV={scr:'shorts'};render()}); await p.waitForTimeout(300);
  await p.evaluate(()=>document.querySelector('[data-kshf="h"]').click()); await p.waitForTimeout(300);
  console.log('gallery h:', await p.evaluate(()=>document.querySelectorAll('.kshg').length+' of '+KSHORTS.length));
  console.log('errors', errs.length, errs.join(' ; '));
  await b.close();
})();
