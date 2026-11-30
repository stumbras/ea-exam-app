const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
await p.addInitScript(()=>{const mm=window.matchMedia.bind(window);window.matchMedia=q=>/standalone/.test(q)?{matches:true,addEventListener(){},addListener(){}}:mm(q)});
await p.goto('http://localhost:8765/ea-exam-app/?study');await p.waitForTimeout(2500);await p.click('#kidsbtn');await p.click('#kgtry');await p.waitForTimeout(1000);
console.log('in kids:',await p.evaluate(()=>view+' lock='+localStorage.getItem('kidsLock')+' url='+location.search),(await p.innerText('.kids')).replace(/\n+/g,' | ').slice(0,160));
await p.evaluate(()=>{const k=KS();k.name='Dad';k.setup=true;persist();KV={scr:'setup'};render()});await p.selectOption('#kby','adult');await p.click('[data-k="saveSetup"]');await p.waitForTimeout(600);
console.log('grown:',await p.evaluate(()=>JSON.stringify({g:KS().grown,bday:KS().bday,lv:KS().lv})));
await p.evaluate(()=>{KV={scr:'home'};render()});await p.waitForTimeout(800);console.log('card:',await p.evaluate(()=>(document.getElementById('kinst')||{innerText:'none'}).innerText.slice(0,60)));
await p.click('[data-k="exit"]').catch(()=>{});await p.waitForTimeout(800);console.log('back:',await p.evaluate(()=>view));
console.log('errors',errs.length,errs.slice(0,3));await b.close()})()
