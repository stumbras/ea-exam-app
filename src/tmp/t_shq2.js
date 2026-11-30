const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  await p.evaluate(()=>{KV={scr:'short',id:'venus',stage:'q'};render()}); await p.waitForTimeout(600);
  await p.evaluate(()=>{const e=document.querySelector('.kq');e&&e.scrollIntoView({block:'start'})}); await p.waitForTimeout(300);
  await p.screenshot({path:'tmp/shq_before.png'});
  console.log(await p.evaluate(()=>[...document.querySelectorAll('[data-kshq]')].map(b=>{const s=getComputedStyle(b);return s.color+' on '+s.backgroundColor+' / '+s.backgroundImage.slice(0,40)}).join('\n')));
  await b.close();
})();
