const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch(); const c=await b.newContext({...devices['Pixel 7']}); const p = await c.newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(String(e).slice(0,200))); p.on('console', m=>{ if(m.type()==='error') errs.push(m.text().slice(0,200)); });
  await p.goto('http://localhost:8765/ea-exam-app/?kids&utm_source=qa', { waitUntil: 'load' }); await p.waitForTimeout(2500);
  for (let s=0;s<3;s++){ await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()}); await p.waitForTimeout(800); }
  const info = await p.evaluate(()=>{const P=kPath();return {areas:kAreasAll().length, path:P.map(id=>{const I=kPathInfo(id);return id+' => '+(I?I.x[1]+' '+I.x[2]+' | '+I.x[3]+' | '+I.lv:'NULL')}), plan:kAreaPlan(8).map(o=>o.a.id+':'+o.d.toFixed(1))}});
  console.log(JSON.stringify(info,null,1));
  console.log('path panel:', (await p.evaluate(()=>{const e=document.querySelector('.kpath');return e?e.innerText.replace(/\n+/g,' | ').slice(0,400):'(no .kpath)'})));
  console.log('brain card:', (await p.evaluate(()=>{const e=document.querySelector('.kbrain');return e?e.innerText.replace(/\n+/g,' | ').slice(0,400):'(no .kbrain)'})));
  const ids=['q:flags','h:law','h:osw','h:bones','l:money','t:linux','g:win','j:body','j:cyber','k:mac','music','chess'];
  for (const id of ids){ await p.evaluate(()=>{KS().guided=false;KV={scr:'home'};render()}); await p.waitForTimeout(300);
    const before=errs.length;
    await p.evaluate(id=>{const b=document.createElement('button');b.dataset.k=id;kidsClick(b)},id); await p.waitForTimeout(900);
    const st=await p.evaluate(()=>({scr:KV.scr,cat:KV.cat,txt:document.body.innerText.replace(/\n+/g,' | ').slice(0,140)}));
    console.log(id.padEnd(9),'->',JSON.stringify(st),errs.slice(before).join(' ; ')); }
  // completion: give 5 answers to path step 1 if quiz/hero, else 1 unit
  const done = await p.evaluate(()=>{KS().guided=true;const r=kRot(),P=kPath(),id=P[0],a=kAreasAll().find(x=>x.id===id);const k=KS();
    if(a.kind==='quiz'||a.kind==='hero'){k.covr=k.covr||{};const c=k.covr[id]=k.covr[id]||{n:0,c:0};c.n+=5;c.c+=4}
    else if(a.kind==='les'){const L=kLearnState();L.done[a.tr+'0']=1}
    const mBefore=kMust(); kPath(); return {step1:id,kind:a.kind,doneNow:!!r.done[id],mustBefore:mBefore,mustAfter:kMust(),tix:k.tix}});
  console.log('completion test:',JSON.stringify(done));
  console.log('errors total', errs.length, errs.slice(0,5).join(' ; '));
  await b.close();
})();
