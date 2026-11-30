const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  await p.goto('http://localhost:8765/ea-exam-app/?kids', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(700); }
  await p.evaluate(()=>{const k=KS();k.adultUntil=Date.now()+3600e3;if(k.warm)k.warm.done=1;persist();KV={scr:'home'};render()});
  await p.evaluate(()=>{const e=document.createElement('button');e.dataset.k='learnhub';document.body.appendChild(e);e.click();e.remove()}); await p.waitForTimeout(500);
  console.log(await p.evaluate(()=>{const e=document.querySelector('.kcovg');if(!e)return 'no kcovg';let x=e,out=[];while(x&&x!==document.body){const cs=getComputedStyle(x);if(cs.display==='none'||cs.visibility==='hidden')out.push(x.tagName+'.'+x.className+' '+cs.display);x=x.parentElement}return out.join(' > ')||'visible'}));
  await p.evaluate(()=>{const k=KS();k.covr={'h:law':{n:10,c:9},'h:bones':{n:8,c:5}};persist();render()});await p.waitForTimeout(400);
  await p.evaluate(()=>{document.querySelectorAll('details.kfold').forEach(d=>d.open=true)});await p.waitForTimeout(300);await (await p.$$('.kcovg'))[1].screenshot({path:'tmp/grade_map.png'});console.log('fold:',await p.evaluate(()=>[...document.querySelectorAll('details.kfold summary')].map(s=>s.textContent.trim().slice(0,60)).join(' | ')));await p.waitForTimeout(300);console.log(await p.evaluate(()=>{const e=[...document.querySelectorAll('.kcovg')][1];const r=e.getBoundingClientRect();let x=e,o=[];while(x){const cs=getComputedStyle(x);if(cs.overflow!=='visible'||cs.height==='0px'||cs.contentVisibility==='hidden'||cs.opacity==='0')o.push((x.tagName||'')+'.'+(x.className||'')+' ov='+cs.overflow+' h='+cs.height+' op='+cs.opacity);x=x.parentElement}return JSON.stringify([r.x,r.y,r.width,r.height])+' '+o.join(' > ')}));
  await b.close();
})();
