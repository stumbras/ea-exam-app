const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200))); p.on('console', m=>{ if(m.type()==='error') errs.push(m.text().slice(0,200)); });
  await p.goto('http://localhost:8765/ea-exam-app/?kids&utm_source=qa', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(800); }
  // play a fast, partly wrong flags round
  const r = await p.evaluate(()=>{KS().guided=false;kShowStart('flags');const g=KV;for(let i=0;i<5;i++){g.Q.t0=Date.now()-1500;kShowAnswer(i===0);g.i++;if(g.i<g.n)kShowQ()}kShowEnd();return {lines:KV.lines,rev:KS().rev.length,pace:(KS().pace||[]).length}});
  console.log('round end:',JSON.stringify(r));
  await p.evaluate(()=>{KV={scr:'home'};render()}); await p.waitForTimeout(500);
  console.log('coach card:', await p.evaluate(()=>{const e=document.querySelector('.kcoach');return e?e.innerText.replace(/\n+/g,' | '):'(none)'}));
  console.log('path:', await p.evaluate(()=>{const e=document.querySelector('.kpath');return e?e.innerText.replace(/\n+/g,' | ').slice(0,300):'(none)'}));
  const ai = await p.evaluate(()=>{const a=kAreasAll().find(x=>x.id==='l:ai');kAreaOpen('l:ai');return {inAreas:!!a,n:kAreasAll().length}}); await p.waitForTimeout(600);
  console.log('AI track:', JSON.stringify(ai), await p.evaluate(()=>KV.scr+' | '+document.body.innerText.replace(/\n+/g,' | ').slice(0,160)));
  await p.screenshot({path:'tmp/k_coach.png'});
  console.log('errors', errs.length, errs.slice(0,4).join(' ; '));
  await b.close();
})();
