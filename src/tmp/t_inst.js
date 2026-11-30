const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch();
  for (const dev of ['iPhone 13','Pixel 7']) {
  const c=await b.newContext({...devices[dev]}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200)));
  await p.route('**/lb**', r=>r.fulfill({contentType:'application/json',headers:{'access-control-allow-origin':'*'},body:JSON.stringify(global.LB||{n:0,top:[],nick:'Rocket Panda 42'})}));
  await p.goto('http://localhost:8765/ea-exam-app/?kids&utm_source=qa', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  await p.evaluate(()=>{KV={scr:'home'};render()}); await p.waitForTimeout(1500);
  console.log(dev,'install:', await p.evaluate(()=>(document.getElementById('kinst')||{innerText:'NONE'}).innerText.replace(/\n+/g,' | ')));
  console.log(dev,'lb:', await p.evaluate(()=>(document.getElementById('klb')||{innerText:'NONE'}).innerText.replace(/\n+/g,' | ')));
  if(dev==='Pixel 7'){ await p.screenshot({path:'tmp/inst.png'});
    global.LB={n:6,rank:6,nick:'Rocket Panda 42',top:[{nick:'Turbo Fox 77',av:'🦊',xp:2400,g:6},{nick:'Mega Owl 12',av:'🦉',xp:1800,g:5},{nick:'Rocket Panda 42',av:'🦸',xp:900,g:4,me:true},{nick:'Laser Yeti 31',av:'🚀',xp:500,g:0},{nick:'Epic Wolf 55',av:'🐺',xp:100,g:3}]};
    await p.evaluate(()=>{kLbAt=0;kLbSync(true)}); await p.waitForTimeout(1200);
    console.log('lb full:', await p.evaluate(()=>document.getElementById('klb').innerText.replace(/\n+/g,' | ')));
    await p.evaluate(()=>document.getElementById('klb').scrollIntoView()); await p.screenshot({path:'tmp/lb.png'});
    await p.evaluate(()=>kInLater()); await p.evaluate(()=>{KV={scr:'home'};render()}); await p.waitForTimeout(500);
    console.log('after Later:', await p.evaluate(()=>!!document.getElementById('kinst'))); }
  console.log('errors', errs.length, errs.join(' ; ')); await c.close(); }
  await b.close();
})();
