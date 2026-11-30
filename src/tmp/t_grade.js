const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200)));
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  // fake history: math level 13 (6th), science 8 answers; lawyer area 10 answered 90%; money lessons 2 done; one job round
  await p.evaluate(()=>{const k=KS();k.lv.math=13;k.st.math.n=20;k.st.math.c=16;k.lv.sci=7;k.st.sci.n=9;k.st.sci.c=7;k.covr=k.covr||{};k.covr["h:law"]={n:10,c:9};k.covr["h:bones"]={n:8,c:5};k.adultUntil=Date.now()+3600e3;if(k.warm)k.warm.done=1;persist();KV={scr:'home'};render()});
  await p.waitForTimeout(500);
  console.log('report card:', await p.evaluate(()=>{const e=document.querySelector('.krepcard');return e?e.innerText.replace(/\n+/g,' | '):'NONE'}));
  const click=async ds=>{await p.evaluate(ds=>{const e=document.createElement('button');Object.assign(e.dataset,ds);document.body.appendChild(e);e.click();e.remove()},ds);await p.waitForTimeout(500)};
  await click({k:'brain'}); console.log('brain scan:', await p.evaluate(()=>(document.querySelector('.kids')||{}).innerText.slice(0,260).replace(/\n+/g,' | ')));
  await p.screenshot({path:'tmp/grade_brain.png'});
  await click({k:'learnhub'}); console.log('chips:', await p.evaluate(()=>[...document.querySelectorAll('.kcov')].filter(e=>e.querySelector('.kcg')).slice(0,8).map(e=>e.textContent.replace(/\s+/g,' ')).join(' / ')));
  console.log('estimates:', await p.evaluate(()=>[...document.querySelectorAll('.kcg:not(.dim)')].map(e=>e.closest('.kcov').textContent.replace(/\s+/g,' ')).join(' / ')));
  const g2=(await p.$$('.kcovg'))[1]; if(g2) await g2.screenshot({path:'tmp/grade_map.png'});
  await click({k:'shorts'}); console.log('shorts grid:', await p.evaluate(()=>[...document.querySelectorAll('.kshg i')].slice(0,4).map(e=>e.innerText).join(' / ')));
  await p.screenshot({path:'tmp/grade_shorts.png'});
  await click({ksh:'law'}); console.log('short view:', await p.evaluate(()=>(document.querySelector('.kshgr')||{}).innerText));
  await p.evaluate(()=>{KV.stage='q';render()}); await p.waitForTimeout(300);
  await p.evaluate(()=>{const S=KSHORTS.find(x=>x[0]==='law'),o=kShOpts(S);kShAnswer(o.indexOf(S[5]));render()}); await p.waitForTimeout(300);
  console.log('after right:', await p.evaluate(()=>(document.querySelector('.kshgr')||{}).innerText));
  await p.screenshot({path:'tmp/grade_short.png'});
  console.log('errors', errs.length, errs.join(' ; '));
  await b.close();
})();
