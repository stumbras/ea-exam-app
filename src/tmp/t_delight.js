// Dec 13 2026 kids overnight fixes: chest prize screen, step-2 tile opens the step, Play next card, answer pops,
// parents button only on home, newer kids backup restored, phone + tablet fit, no script errors.
const { chromium, devices } = require('playwright');
const URL='http://localhost:8765/ea-exam-app/?kids';
let fails=0;const ok=(c,m)=>{console.log((c?'PASS ':'FAIL ')+m);if(!c)fails++};
async function newKid(c){const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e).slice(0,200)));
  await p.goto(URL,{waitUntil:'load'});await p.waitForTimeout(2500);
  for(let s=0;s<3;s++){await p.evaluate(()=>{const els=[...document.querySelectorAll('button')].filter(e=>e.offsetParent);const st=els.find(e=>/start my adventure/i.test(e.textContent));if(!st)return;const av=els.find(e=>e.textContent.trim().length<=3);if(av)av.click();const i=document.querySelector('input[type=text],input:not([type])');if(i){i.value='Sam';i.dispatchEvent(new Event('input',{bubbles:true}))}st.click()});await p.waitForTimeout(700)}
  await p.waitForTimeout(800);return {p,errs}}
(async()=>{const b=await chromium.launch();
 for(const [D,tag] of [['iPhone 13','phone'],['iPad Mini','tablet']]){
  const c=await b.newContext({...devices[D],deviceScaleFactor:1});const {p,errs}=await newKid(c);
  // Play next card on the first screen
  const hero=await p.evaluate(()=>{const h=document.querySelector('.kdlhero .kdlgo');if(!h)return null;const r=h.getBoundingClientRect();return {top:r.top+scrollY,bottom:r.bottom+scrollY,t:h.innerText.replace(/\n+/g,' | '),vh:innerHeight,w:document.documentElement.scrollWidth,vw:innerWidth}});
  ok(hero&&hero.bottom<hero.vh,`${tag}: Play next card is on the first screen (${hero&&Math.round(hero.bottom)} < ${hero&&hero.vh}): ${hero&&hero.t}`);
  ok(hero&&hero.w<=hero.vw,`${tag}: no sideways scroll (${hero&&hero.w} <= ${hero&&hero.vw})`);
  ok(await p.evaluate(()=>document.querySelectorAll('.kdlday').length===7&&document.querySelectorAll('.kdlday.now').length===1),`${tag}: streak row shows 7 days with today marked`);
  // tapping Play next opens the Mission step
  const before=await p.evaluate(()=>KV.scr||'home');await p.tap('.kdlgo');await p.waitForTimeout(1200);
  const after=await p.evaluate(()=>({scr:KV.scr,t:document.querySelector('#view').innerText.slice(0,80)}));
  ok(before==='home'&&after.scr&&after.scr!=='home',`${tag}: Play next opens the step (${after.scr}: ${after.t.replace(/\n+/g,' | ')})`);
  ok(await p.evaluate(()=>{const e=document.getElementById('cskid');return !e||getComputedStyle(e).display==='none'}),`${tag}: grown-ups save button hidden inside an activity`);
  // answer pop
  await p.evaluate(()=>{kBeep('ok');});await p.waitForTimeout(100);ok(await p.evaluate(()=>!!document.querySelector('.kdlpop.ok')),`${tag}: right answer shows a pop`);
  await p.evaluate(()=>{KDL.last=0;kBeep('ok');KDL.last=0;kBeep('ok');KDL.last=0;kBeep('ok')});await p.waitForTimeout(50);
  ok(await p.evaluate(()=>[...document.querySelectorAll('.kdlpop.combo')].some(e=>/in a row/.test(e.textContent))),`${tag}: combo pop at 3+ in a row`);
  await p.evaluate(()=>{KDL.last=0;kBeep('no')});await p.waitForTimeout(50);ok(await p.evaluate(()=>KDL.combo===0&&!!document.querySelector('.kdlpop.no')),`${tag}: a miss resets the combo with a kind nudge`);
  // back home: step-2 tile in the strip opens the step directly
  await p.evaluate(()=>{KV={scr:'home'};renderKids()});await p.waitForTimeout(500);
  ok(await p.evaluate(()=>{const e=document.getElementById('cskid');return !e||getComputedStyle(e).display!=='none'}),`${tag}: grown-ups save button still on home`);
  const t2=await p.evaluate(()=>{const e=document.querySelector('.kplan.now');if(!e)return 'no tile';const n=e.querySelector('b').textContent;e.click();return n});await p.waitForTimeout(1000);
  const s2=await p.evaluate(()=>KV.scr||'home');ok(t2!=='2'||s2!=='home',`${tag}: tapping the lit step tile (${t2}) opens it (${s2})`);
  // daily chest shows the loot screen, not the Reward Theater
  await p.evaluate(()=>{KV={scr:'home'};const k=KS();k.chest.d='';kOpenChest();k.trophyQ=[];renderKids()});await p.waitForTimeout(600);
  const ch=await p.evaluate(()=>({scr:KV.scr,t:document.querySelector('#view').innerText.slice(0,200)}));
  ok(ch.scr==='reward'&&/Daily chest/.test(ch.t)&&/coins/.test(ch.t)&&!/Reward Theater/.test(ch.t.slice(0,60)),`${tag}: daily chest shows its prize screen (${ch.t.replace(/\n+/g,' | ').slice(0,90)})`);
  // Reward Theater reel still opens
  await p.evaluate(()=>{const k=KS();k.tix=5;KV={scr:'rewards'};renderKids()});await p.waitForTimeout(400);
  await p.evaluate(()=>{const e=document.querySelector('[data-krw]');e.click()});await p.waitForTimeout(600);
  ok(await p.evaluate(()=>KV.scr==='rwreel'&&!!document.querySelector('.kshplay video')),`${tag}: a Reward Theater reel still plays`);
  ok(errs.length===0,`${tag}: no script errors ${errs.join(' ; ')}`);
  await c.close()}
 // offline-safe: main save failed (older), backup newer by a little -> backup comes back
 {const c=await b.newContext({...devices['iPhone 13']});const {p}=await newKid(c);
  await p.evaluate(()=>{persist();const k=JSON.parse(JSON.stringify(S.kids));k.xp=(k.xp||0)+5;k._sv=Date.now()+1000;localStorage.setItem('kidsBackup',JSON.stringify(k));const m=JSON.parse(localStorage.getItem(LKEY));m.kids._sv=Date.now()-5000;localStorage.setItem(LKEY,JSON.stringify(m));persist=function(){}});
  const xp0=await p.evaluate(()=>S.kids.xp||0);await p.reload({waitUntil:'load'});await p.waitForTimeout(2500);
  const xp1=await p.evaluate(()=>S.kids.xp||0);ok(xp1===xp0+5,`newer kids backup restored after a failed main save (xp ${xp0} -> ${xp1})`);
  ok(await p.evaluate(()=>typeof S.kids._sv==='number'),'save stamp present');
  // an older backup never overwrites
  await p.evaluate(()=>{persist();const k=JSON.parse(JSON.stringify(S.kids));k.xp=0;k._sv=1;localStorage.setItem('kidsBackup',JSON.stringify(k));persist=function(){}});await p.reload({waitUntil:'load'});await p.waitForTimeout(2500);
  ok((await p.evaluate(()=>S.kids.xp||0))===xp1,'an older backup does not roll progress back');
  await c.close()}
 await b.close();console.log(fails?`${fails} FAILED`:'ALL PASS');process.exit(fails?1:0)})();
