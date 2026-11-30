const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage();
  await p.goto('http://localhost:8765/ea-exam-app/', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  console.log(await p.evaluate(()=>{const c={};for(const q of BANK){if(q.t!=='q')continue;c[q.p]=(c[q.p]||0)+1}return JSON.stringify(c)}));
  await b.close();
})();
