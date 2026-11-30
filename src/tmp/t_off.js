const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200)));
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(3000);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  await p.evaluate(()=>navigator.serviceWorker.ready); console.log('sw controlled:', await p.evaluate(()=>!!navigator.serviceWorker.controller));
  await p.reload({waitUntil:'load'}); await p.waitForTimeout(2500); console.log('sw controlled after reload:', await p.evaluate(()=>!!navigator.serviceWorker.controller));
  await p.evaluate(()=>{const k=KS();k.adultUntil=Date.now()+3600e3;if(k.warm)k.warm.done=1;persist();KV={scr:'shorts'};render()}); await p.waitForTimeout(1500);
  console.log('card:', await p.evaluate(()=>document.getElementById('koff').innerText.replace(/\n+/g,' | ')));
  // save only 2 shorts for the test
  await p.evaluate(()=>{kOffUrls=()=>[[KSH_BASE+'venus.mp4',KSH_BASE+'venus.jpg','s'],[KSH_BASE+'lightning.mp4',KSH_BASE+'lightning.jpg','s']]});
  await p.evaluate(()=>kOffSave()); await p.waitForTimeout(500);
  console.log('after save:', await p.evaluate(()=>document.getElementById('koff').innerText.replace(/\n+/g,' | ')));
  console.log('cache keys:', await p.evaluate(async()=>(await (await caches.open('kids-shorts-v1')).keys()).map(r=>r.url.split('/').pop()).join(',')));
  await p.evaluate(()=>{KV={scr:'shorts'};render()}); await p.waitForTimeout(1200);
  console.log('marks:', await p.evaluate(()=>[...document.querySelectorAll('.koffm')].map(e=>e.closest('.kshg').dataset.ksh).join(',')));
  // offline: range request served by the service worker
  await c.setOffline(true);
  console.log('offline range:', await p.evaluate(async()=>{try{const r=await fetch(KSH_BASE+'venus.mp4',{headers:{Range:'bytes=0-99'}});return r.status+' '+r.headers.get('content-range')+' len='+(await r.arrayBuffer()).byteLength}catch(e){return 'ERR '+e}}));
  console.log('offline open range:', await p.evaluate(async()=>{try{const r=await fetch(KSH_BASE+'venus.mp4',{headers:{Range:'bytes=1000-'}});return r.status+' '+r.headers.get('content-range')}catch(e){return 'ERR '+e}}));
  console.log('offline unsaved:', await p.evaluate(async()=>{try{const r=await fetch(KSH_BASE+'googol.mp4',{headers:{Range:'bytes=0-99'}});return r.status}catch(e){return 'ERR '+e}}));
  await p.reload({waitUntil:'load'}).catch(e=>console.log('reload err',String(e).slice(0,80))); await p.waitForTimeout(2500);
  console.log('offline app loads:', await p.evaluate(()=>document.body.innerText.slice(0,80).replace(/\n+/g,' | ')));
  await p.evaluate(()=>{KV={scr:'short',id:'googol',stage:null};render()}); await p.waitForTimeout(2500);
  console.log('offline unsaved note:', await p.evaluate(()=>(document.querySelector('.koffn')||{}).innerText||'none'));
  console.log('errors', errs.length, errs.join(' ; '));
  await b.close();
})();
