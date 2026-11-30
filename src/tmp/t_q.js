const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  console.log(await p.evaluate(()=>{const out=[];for(const [s,sc] of [['math',''],['sci',''],['eng','words'],['code',''],['geo','flags'],['sci','space'],['geo','maps'],['eng','bee']]){for(let i=0;i<3;i++){try{const Q=kQ(s,sc);out.push(s+'/'+sc+' '+JSON.stringify(Q).slice(0,330))}catch(e){out.push(s+' ERR '+e)}}}return out.join('\n')}));
  console.log(await p.evaluate(()=>{try{const Q=kHeroQ('law');return 'hero '+JSON.stringify(Q).slice(0,400)}catch(e){return 'hero ERR '+e}}));
  await b.close();
})();
