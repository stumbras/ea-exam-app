const { chromium, devices } = require('playwright');
(async () => { const b = await chromium.launch(); const p = await (await b.newContext({...devices['Pixel 7']})).newPage(); const bad=new Set();
  p.on('response', r=>{ if(r.status()>=400) bad.add(r.status()+' '+r.url().slice(0,110)); });
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(800); }
  await p.waitForTimeout(1500); console.log([...bad].join('\n')); await b.close(); })();
