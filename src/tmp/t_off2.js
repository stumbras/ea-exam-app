const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  await p.evaluate(()=>navigator.serviceWorker.ready); await p.reload({waitUntil:'load'}); await p.waitForTimeout(2000);
  console.log('watch (range):', await p.evaluate(async()=>{const r=await fetch(KSH_BASE+'bug.mp4',{headers:{Range:'bytes=0-1023'}});return r.status}));
  await p.waitForTimeout(6000);
  console.log('auto-saved:', await p.evaluate(async()=>!!(await (await caches.open('kids-shorts-v1')).match(KSH_BASE+'bug.mp4'))));
  await b.close();
})();
