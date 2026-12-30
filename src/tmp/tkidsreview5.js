// Kids weekly review Dec 30 2026: thin middle tiers grew, science tier 2 duplicates gone, "right in a row" record shown and celebrated.
const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.route(/^https?:\/\/(?!localhost)/,r=>r.abort());await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(1500);
await p.fill('#kname','QA Fake');await p.click('[data-k=saveSetup]');await p.waitForTimeout(800);
const ok=(n,c)=>console.log((c?'PASS ':'FAIL ')+n);
const n=await p.evaluate(()=>{const t=(c,l)=>KB[c].filter(q=>q[0]===l).length;return{c5:t('code',5),e2:t('eng',2),e5:t('eng',5),s2:t('sci',2),dupSci:KB.sci.filter(q=>q[1]==="Which planet is the largest in our solar system?"||q[1]==="What do magnets attract?").length,bad:Object.values(KB).flat().filter(q=>q.length<6||new Set(q.slice(2,6)).size<4).length}});console.log(JSON.stringify(n));
ok('code t5>=19, eng t2>=19, eng t5>=19, sci t2>=18, no bad rows',n.c5>=19&&n.e2>=19&&n.e5>=19&&n.s2>=18&&n.bad===0);ok('science tier 2 repeats removed',n.dupSci===0);
await p.evaluate(()=>{const k=KS();k.guided=false;k.passUntil=Date.now()+36e5;if(k.warm)k.warm.done=1;persist();KV={scr:"learnhub"};renderKids()});await p.waitForTimeout(300);
await p.evaluate(()=>{const e=document.querySelector('[data-kcat=code]')||document.querySelector('[data-kcat]');e.click()});await p.waitForTimeout(700);
await p.evaluate(()=>{const k=KS();k.combo=3;k.bestCombo=12;renderKids()});await p.waitForTimeout(300);
let m=await p.evaluate(()=>{const e=document.querySelector('.kw3m');return e&&{t:e.textContent,r:e.getBoundingClientRect().right}});ok('meter shows the record (🏅 12) inside the screen',m&&/3\/10/.test(m.t)&&/🏅 12/.test(m.t)&&m.r<=390);console.log(JSON.stringify(m));
await p.evaluate(()=>{const k=KS();k.combo=14;k.bestCombo=14;k.comboTix={d:kToday(),n:2};renderKids()});await p.waitForTimeout(300);
m=await p.evaluate(()=>{const e=document.querySelector('.kw3m');return e&&{t:e.textContent,r:e.getBoundingClientRect().right}});ok('after both tickets, meter still shows the run and "record!"',m&&/14 in a row/.test(m.t)&&/record!/.test(m.t)&&m.r<=390);console.log(JSON.stringify(m));
await p.evaluate(()=>{const k=KS();k.combo=2;k.bestCombo=3;k.comboTix={d:kToday(),n:2};renderKids()});await p.waitForTimeout(300);
ok('no meter when tickets are used and the record is under 5',await p.evaluate(()=>!document.querySelector('.kw3m')));
// record toast: best 6, a run of 7 breaks it once
const r=await p.evaluate(()=>{const k=KS();k.bestCombo=6;k.combo=0;kToast="";const seen=[];for(let i=0;i<9;i++){kAnswer("geo",true,{s:"geo",q:"x"});if(/New record/.test(kToast))seen.push(k.combo);kToast=""}return{seen,best:k.bestCombo}});
ok('breaking the record (6) pops "New record" once, at 7',JSON.stringify(r.seen)==='[7]'&&r.best===9);console.log(JSON.stringify(r));
ok('no page errors',errs.length===0);if(errs.length)console.log(errs);await b.close()})();
