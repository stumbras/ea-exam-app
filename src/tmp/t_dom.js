const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  await p.addInitScript(()=>{try{sessionStorage.setItem('ea-part','3')}catch(e){}});
  await p.goto('http://localhost:8765/ea-exam-app/?utm_source=qa', { waitUntil: 'load' }); await p.waitForTimeout(3500);
  await p.evaluate(()=>{view='home';render()}); await p.waitForTimeout(500);
  console.log(await p.evaluate(()=>{const v=document.getElementById('view');return [...v.querySelectorAll(':scope > *, :scope > * > *')].slice(0,40).map(e=>e.tagName+'.'+(e.className||'').toString().slice(0,30)+'#'+e.id+(e.offsetParent?'':' [hidden]')+' '+(e.innerText||'').replace(/\s+/g,' ').slice(0,40)).join('\n')}));
  console.log('filters parents:', await p.evaluate(()=>{let e=document.getElementById('filters'),o=[];while(e&&e.id!=='view'){o.push(e.tagName+'.'+e.className+(e.tagName==='DETAILS'?(e.open?'[open]':'[closed]'):''));e=e.parentElement}return o.join(' < ')}));
  await b.close();
})();
