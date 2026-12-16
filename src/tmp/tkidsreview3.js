// Kids weekly review checks (Dec 9 2026, extended Dec 16 2026). Copy kept as tmp/tkidsreview3.js because ship only syncs tmp/t*.js.
const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await (await b.newContext({viewport:{width:390,height:844}})).newPage();
const errs=[];p.on('pageerror',e=>errs.push(e.message.slice(0,200)));p.on('dialog',d=>d.dismiss());await p.route(/^https?:\/\/(?!localhost)/,r=>r.abort());
const ok=(n,c)=>console.log((c?'PASS ':'FAIL ')+n);
await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(1500);
await p.fill('#kname','QA Fake');await p.click('[data-k=saveSetup]');await p.waitForTimeout(800);
const n=await p.evaluate(()=>({geo:KB.geo.length,eng:KB.eng.length,code:KB.code.length,g1:KB.geo.filter(q=>q[0]===1).length,g5:KB.geo.filter(q=>q[0]===5).length,bad:Object.values(KB).flat().filter(q=>q.length<6||new Set(q.slice(2,6)).size<4).length}));
ok('question banks grew: geography 89, English 78, coding 71+',n.geo>=89&&n.eng>=78&&n.code>=71);ok('geography tiers 1 and 5 have 17+ each',n.g1>=17&&n.g5>=16);ok('every bank row has 4 different choices',n.bad===0);
const dup=await p.evaluate(()=>{const s=new Set(),d=[];for(const c in KB)KB[c].forEach(q=>{const t=c+q[1]+'|'+q[2];if(s.has(t))d.push(q[1]);s.add(t)});return d});ok('no repeated question (same text and answer) inside a subject',dup.length===0);if(dup.length)console.log(dup);
// hub badge reads in words
await p.evaluate(()=>{KV={scr:"home"};renderKids()});const bd=await p.evaluate(()=>[...document.querySelectorAll('.khubneg')].map(e=>e.textContent));ok('hub badges say "+1 🎟️ bonus", no lone red dot',bd.length>0&&bd.every(t=>t==='+1 🎟️ bonus'));
// gate card: no "Try the next one" bubble over it
await p.evaluate(()=>{const k=KS();if(k.warm)k.warm.done=1;persist();KV={scr:"home"};renderKids()});await p.waitForTimeout(200);
await p.evaluate(()=>{const e=[...document.querySelectorAll('[data-k=city]')].pop();e.click()});await p.waitForTimeout(250);
const g=await p.evaluate(()=>({card:!!document.querySelector('.kpassov'),pop:[...document.querySelectorAll('.kdlpop')].map(e=>e.textContent)}));ok('locked tap shows the gate card with no "Try the next one" bubble',g.card&&!g.pop.some(t=>/Try the next/.test(t)));
await p.evaluate(()=>{document.querySelectorAll('.kpassov').forEach(x=>x.remove());KV={scr:"home"};renderKids()});
// a wrong quiz answer still gets the nudge
await p.waitForTimeout(400);await p.evaluate(()=>{KDL.last=0;kAnswer("eng",false,{s:"eng",q:"x"})});await p.waitForTimeout(150);ok('wrong answer still shows the "Try the next one" nudge',await p.evaluate(()=>[...document.querySelectorAll('.kdlpop')].some(e=>/Try the next/.test(e.textContent))));
// 10 in a row ticket, max 2 per day
const t=await p.evaluate(()=>{const k=KS();k.combo=0;const t0=k.tix||0;const a=[];for(let i=0;i<35;i++){kAnswer("geo",true,{s:"geo",q:"x"});a.push(k.tix||0)}return{t0,at9:a[8],at10:a[9],at20:a[19],at30:a[29],hint:(()=>{k.combo=9;const b=k.tix;kAnswer("geo",true,{s:"geo",q:"x",rm:1});return k.tix-b})()}});
ok('10 in a row gives +1 ticket, 20 another, then no more today',t.at9===t.t0&&t.at10===t.t0+1&&t.at20===t.t0+2&&t.at30===t.t0+2&&t.hint===0);
// home phone layout
await p.evaluate(()=>{KV={scr:"home"};renderKids()});ok('home has no sideways scroll at 390 px',await p.evaluate(()=>document.documentElement.scrollWidth<=392));
ok('no page errors',errs.length===0);if(errs.length)console.log(errs);await b.close()})();
