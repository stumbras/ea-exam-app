const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200)));
  await p.route('**/media/shorts/*', r=>{const f=r.request().url().split('/').pop();r.fulfill({path:'/home/claude/ea-app/tmp/shorts/out/'+f})});
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  console.log('rows', await p.evaluate(()=>KSHORTS.length+' pz(profit)='+KSHORTS.find(x=>x[0]==='profit')[11]));
  await p.evaluate(()=>{const e=document.createElement('button');e.dataset.ksh='profit';document.body.appendChild(e);e.click();e.remove()}); await p.waitForTimeout(600);
  await p.evaluate(()=>{const v=document.getElementById('kshv');Object.defineProperty(v,'currentTime',{get:()=>12,configurable:true});v.dispatchEvent(new Event('timeupdate'))}); await p.waitForTimeout(300);
  console.log('pause panel:', await p.evaluate(()=>{const e=document.querySelector('.kshpz');return e?e.innerText.replace(/\n+/g,' | '):'NONE'}));
  await p.evaluate(()=>document.querySelector('.kshpz').scrollIntoView()); await p.screenshot({path:'tmp/shpz.png'});
  const right = await p.evaluate(()=>{const S=KSHORTS.find(x=>x[0]==='profit');return kShOpts(S).indexOf(S[5])});
  await p.evaluate(i=>document.querySelector(`.kshpz [data-pz="${i}"]`).click(), right); await p.waitForTimeout(200);
  console.log('locked:', await p.evaluate(()=>document.querySelector('.kshpz').innerText.replace(/\n+/g,' | ')));
  await p.evaluate(()=>document.querySelector('.kshpz [data-pz="go"]').click()); await p.waitForTimeout(200);
  await p.evaluate(()=>kShEnded()); await p.waitForTimeout(400);
  const c0 = await p.evaluate(()=>KS().coins);
  await p.evaluate(i=>document.querySelector(`[data-kshq="${i}"]`).click(), right); await p.waitForTimeout(400);
  console.log('end:', await p.evaluate(()=>document.querySelector('.kids').innerText.replace(/\n+/g,' | ').slice(-230)), 'coins', c0, '->', await p.evaluate(()=>KS().coins));
  console.log('errors', errs.length, errs.join(' ; '));
  await b.close();
})();
