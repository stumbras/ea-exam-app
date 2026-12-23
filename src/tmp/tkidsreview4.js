// Kids weekly review Dec 23 2026: youngest coding/English tiers grew, small-tile bonus badge is one line, 🔥 in-a-row meter on quiz questions.
const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.route(/^https?:\/\/(?!localhost)/,r=>r.abort());await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(1500);
await p.fill('#kname','QA Fake');await p.click('[data-k=saveSetup]');await p.waitForTimeout(800);
const ok=(n,c)=>console.log((c?'PASS ':'FAIL ')+n);
const n=await p.evaluate(()=>{const t=(c,l)=>KB[c].filter(q=>q[0]===l).length;return{c1:t('code',1),c2:t('code',2),e1:t('eng',1),bad:Object.values(KB).flat().filter(q=>q.length<6||new Set(q.slice(2,6)).size<4).length}});console.log(JSON.stringify(n));
ok('code t1>=18, t2>=18, eng t1>=20, no bad rows',n.c1>=18&&n.c2>=18&&n.e1>=20&&n.bad===0);
await p.evaluate(()=>{const k=KS();k.guided=false;k.passUntil=Date.now()+36e5;if(k.warm)k.warm.done=1;persist();KV={scr:"learnhub"};renderKids()});await p.waitForTimeout(300);
const bz=await p.evaluate(()=>{const b=document.querySelector('.kgymb.kneg');return b?getComputedStyle(b,'::after').content:'none'});ok('small-tile bonus badge is the short one-line label',bz==='none'||/^"\+1 /.test(bz)&&!/bonus/.test(bz));
await p.evaluate(()=>{const e=document.querySelector('[data-kcat=code]')||document.querySelector('[data-kcat]');e.click()});await p.waitForTimeout(700);
await p.evaluate(()=>{KS().combo=6;renderKids()});await p.waitForTimeout(300);
const m=await p.evaluate(()=>{const e=document.querySelector('.kw3m');return e&&{t:e.textContent,r:e.getBoundingClientRect().right}});ok('quiz shows 🔥 6/10 meter inside the screen',m&&/6\/10/.test(m.t)&&m.r<=390);console.log(JSON.stringify(m));
ok('no page errors',errs.length===0);if(errs.length)console.log(errs);await b.close()})();
