const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200)));
  await p.goto('http://localhost:8765/ea-exam-app/?kids&utm_source=qa', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(800); }
  const fake=async ds=>{await p.evaluate(ds=>{const e=document.createElement('button');Object.assign(e.dataset,ds);document.body.appendChild(e);e.click();e.remove()},ds);await p.waitForTimeout(700)};
  // 1) fresh kid: every game is blocked until learning
  for (const g of ['orbit','hover','tworld','mine','base','drive','city']){ await p.evaluate(()=>{KV={scr:'home'};render()}); await fake({k:g}); console.log('fresh', g, '->', await p.evaluate(()=>KV.scr+' overlay='+(document.querySelector('.kpassov')?document.querySelector('.kpassov').innerText.split('\n').slice(0,2).join(' / '):'none'))); await p.evaluate(()=>document.querySelectorAll('.kpassov').forEach(x=>x.remove())); }
  // 2) access check now on the new games (warm-up and path out of the way)
  await p.evaluate(()=>{window.kWarmNeeded=()=>false;window.kMust=()=>null;KS().tix=5;persist()});
  for (const g of ['orbit','hover','tworld','mine','base']){ await p.evaluate(()=>{KV={scr:'home'};render()}); await fake({k:g}); console.log('access', g, '->', await p.evaluate(()=>(document.querySelector('.klogh')||{}).innerText||'no check, scr='+KV.scr)); await p.evaluate(()=>document.querySelectorAll('.kpassov').forEach(x=>x.remove())); }
  // 3) in-game boost in Orbit
  await p.evaluate(()=>{const k=KS();k.logged=k.logged||{};const sid=(k.warm&&k.warm.start)||kToday();for(const x of ['orbit','hover','tworld','mine','base','drive','city','fly','col','chessbot'])k.logged[x]=sid;persist()});
  await p.evaluate(()=>{KV={scr:'home'};render()}); await fake({k:'orbit'}); console.log('in game:', await p.evaluate(()=>KV.scr));
  const go = await p.evaluate(()=>{const b=[...document.querySelectorAll('button')].find(x=>x.dataset.korb==='go'||/launch|start/i.test(x.textContent));if(b){b.click();return b.textContent.trim().slice(0,40)}return 'no start button'}); await p.waitForTimeout(1500); console.log('started:', go);
  const coins0 = await p.evaluate(()=>KS().coins);
  await p.evaluate(()=>{kBst().t=115}); await p.waitForTimeout(6000);
  console.log('boost:', await p.evaluate(()=>{const o=document.querySelector('.kbstov');return o?o.innerText.replace(/\n+/g,' | ').slice(0,300):'NONE'}), 'paused=', await p.evaluate(()=>window.kBoostOn));
  await p.screenshot({path:'tmp/k_boost.png'});
  // frames held? count rAF calls reaching the game in 1 s
  const held = await p.evaluate(()=>new Promise(r=>{let n=0;const t0=performance.now();const f=()=>{n++;if(performance.now()-t0<1000)requestAnimationFrame(f)};requestAnimationFrame(f);setTimeout(()=>r(n),1000)}));
  console.log('frames during boost (should be 0):', held);
  const wrong = await p.evaluate(()=>{const Q=KV.bstQ.Q;return (Q.a+1)%Q.o.length});
  await p.evaluate(i=>document.querySelector(`.kbstov [data-kbst="${i}"]`).click(), wrong); await p.waitForTimeout(400);
  console.log('after wrong:', await p.evaluate(()=>document.querySelector('.kbstov').innerText.replace(/\n+/g,' | ').slice(-200)), 'scr', await p.evaluate(()=>KV.scr));
  await p.evaluate(()=>document.querySelector('.kbstov [data-kbst="next"]').click()); await p.waitForTimeout(400);
  const right = await p.evaluate(()=>KV.bstQ.Q.a); await p.evaluate(i=>document.querySelector(`.kbstov [data-kbst="${i}"]`).click(), right); await p.waitForTimeout(400);
  console.log('after right:', await p.evaluate(()=>document.querySelector('.kbstov').innerText.replace(/\n+/g,' | ').slice(-160)), 'coins', coins0, '->', await p.evaluate(()=>KS().coins));
  await p.evaluate(()=>document.querySelector('.kbstov [data-kbst="back"]').click()); await p.waitForTimeout(600);
  const after = await p.evaluate(()=>new Promise(r=>{let n=0;const t0=performance.now();const f=()=>{n++;if(performance.now()-t0<1000)requestAnimationFrame(f)};requestAnimationFrame(f);setTimeout(()=>r(n),1000)}));
  console.log('resumed:', await p.evaluate(()=>KV.scr+' boostOn='+window.kBoostOn), 'frames/s', after, 'cov', await p.evaluate(()=>JSON.stringify(KS().bst)));
  // 4) streak ticket: 3 right in a row
  const t0 = await p.evaluate(()=>KS().tix);
  for (let i=0;i<3;i++){ await p.evaluate(()=>{kBst().t=0;kBstOpen()}); await p.waitForTimeout(200); await p.evaluate(()=>document.querySelector(`.kbstov [data-kbst="${KV.bstQ.Q.a}"]`).click()); await p.waitForTimeout(200); await p.evaluate(()=>kBstClose(true)); }
  console.log('tickets', t0, '->', await p.evaluate(()=>KS().tix));
  // 5) leave during boost
  await p.evaluate(()=>kBstOpen()); await p.waitForTimeout(200); await p.evaluate(()=>document.querySelector('.kbstov [data-kbst="leave"]').click()); await p.waitForTimeout(500);
  console.log('left:', await p.evaluate(()=>KV.scr+' boostOn='+window.kBoostOn+' overlay='+!!document.querySelector('.kbstov')));
  console.log('errors', errs.length, errs.join(' ; '));
  await b.close();
})();
