// EA coach: card on the EA home, plan from an exam date, daily steps, topic readiness, AI coach through the tutor endpoint.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch({channel:'chrome'});const ok=(n,c)=>console.log((c?'PASS ':'FAIL ')+n);let fails=0;const OK=(n,c)=>{if(!c)fails++;ok(n,c)};
for(const [w,h,mob] of [[390,844,true],[1280,800,false]]){
const ctx=await b.newContext({viewport:{width:w,height:h},hasTouch:mob,isMobile:mob});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));let sent=[];
const H={'access-control-allow-origin':'*','access-control-allow-headers':'authorization,content-type','access-control-allow-methods':'GET,POST,OPTIONS'};
await p.route('https://sync.solvinglifewith.com/**',async r=>{const u=r.request().url();if(r.request().method()==='OPTIONS')return r.fulfill({status:204,headers:H});
  if(u.endsWith('/api/tutor')){sent.push(JSON.parse(r.request().postData()));return r.fulfill({status:200,contentType:'application/json',headers:H,body:JSON.stringify({ok:true,text:'QA Fake coach text\nSource: none',left:29})})}
  return r.fulfill({status:200,contentType:'application/json',headers:H,body:JSON.stringify({access:'full',email:'qa.fake@example.com'})})});
await p.route('https://accounts.google.com/**',r=>r.abort());
const nomodal=()=>p.evaluate(()=>{const m=document.getElementById('csmodal');if(m)m.remove()});p.setDefaultTimeout(8000);
const U='http://localhost:8765/ea-exam-app/';const T=`${w}px: `;
await p.goto(U+'?study');await p.waitForTimeout(1500);await p.evaluate(()=>localStorage.clear());await p.goto(U+'?study');await p.waitForTimeout(1800);
// seed some answers so the engine has a number: 40 exam questions of part 1, 70% right, some due and missed
await p.evaluate(()=>{part=1;view="home";const t=today();let k=0;for(const i of BANK){if(i.p==1&&xaExam(i)&&k<60){const right=k%10<7;S.it[i.id]=[right?2:0,right?t+3:t,1,right?1:0,right?1:0,0,right?0:1,Date.now()];k++}}S.days=S.days||{};S.days[t]=[12,9];S.days[t-1]=[30,22];S.days[t-2]=[20,15];XAC.v=null;S.set.xp=S.set.xp||{};S.set.xp.nodx1=1;persist();render()});
await p.waitForTimeout(500);
OK(T+'coach card shows on the EA Part 1 home',!!(await p.$('#cocard')));
OK(T+'closed card shows today progress',/Today: 12 of \d+ answers/.test(await p.$eval('#cocard',e=>e.innerText)));
await nomodal();await p.click('[data-co="toggle"]');await p.waitForTimeout(300);
let txt=await p.$eval('#cocard',e=>e.innerText);
OK(T+'open card has plan, topics and no-date message',/Today's plan/i.test(txt)&&/Readiness by topic/i.test(txt)&&/Pick an exam date/.test(txt));
OK(T+'six topics listed with exam weights',(txt.match(/% of exam/g)||[]).length===6);
const d=await p.evaluate(()=>{const x=new Date(Date.now()+30*864e5);return x.toISOString().slice(0,10)});
await p.fill('#codate',d);await p.dispatchEvent('#codate','change');await p.waitForTimeout(400);
txt=await p.$eval('#cocard',e=>e.innerText);
OK(T+'exam date gives days left, a daily target and a study plan',/(29|30|31) days to the exam/.test(txt)&&/answers a day/.test(txt)&&/Study plan/i.test(txt)&&/Exam day/.test(txt));
OK(T+'date is saved per part',await p.evaluate(dd=>JSON.parse(localStorage.getItem("ea-drill-v1")).set.coach.d1===dd,d));
const per=await p.evaluate(()=>coStats().per),left=await p.evaluate(()=>coStats().left);
OK(T+`daily target is sane (${per} a day for ${left} left)`,per>=10&&per<=left);
OK(T+'steps: at least 2, first one is a button',await p.$$eval('.costeps [data-co="run"]',l=>l.length)>=2);
// no sideways scroll
OK(T+'no sideways scroll',await p.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth+1));
await p.screenshot({path:`/tmp/tt/coach-${w}.jpg`,type:'jpeg',quality:60,fullPage:true});
// AI coach signed out
sent=[];await nomodal();await p.click('[data-co="ai"]');await p.waitForTimeout(400);
OK(T+'signed out: asks to sign in, sends nothing',sent.length===0&&/Sign in to ask the AI coach/.test(await p.$eval('#coaiout',e=>e.innerText)));
await p.evaluate(()=>localStorage.setItem('slCloud',JSON.stringify({token:'qa.fake.token',email:'qa.fake@example.com',name:'QA Fake',last:0,serverScore:0,serverN:0,acc:{access:'full',at:Date.now()}})));
await p.evaluate(()=>{const m=document.getElementById('csmodal');if(m)m.remove();const b=document.querySelector('[data-co="ai"]');b.disabled=false;b.click()});await p.waitForTimeout(500);
const o=await p.$eval('#coaiout',e=>e.innerText);
OK(T+'signed in: sends figures only to the tutor endpoint and shows the answer',sent.length===1&&sent[0].exam==='ea1'&&/Readiness \d+%/.test(sent[0].ask)&&sent[0].ask.length<=500&&!/qa\.fake|@/.test(sent[0].ask)&&/QA Fake coach text/.test(o));
// a step starts a session
await p.evaluate(()=>{const m=document.getElementById('csmodal');if(m)m.remove();document.querySelector('.costeps [data-co="run"]').click()});await p.waitForTimeout(500);
OK(T+'first step starts a study session',await p.evaluate(()=>!!(sess&&sess.queue&&sess.queue.length)));
// other parts: card shows for part 2, not for Series 65
await p.goto(U+'?study');await p.waitForTimeout(1500);
OK(T+'card also on Part 2',await p.evaluate(()=>{part=2;view="home";render();return !!document.getElementById("cocard")||coOn()}));
OK(T+'no card on Series 65',await p.evaluate(()=>{part=5;return coachHtml()===""}));
OK(T+'no page errors',errs.length===0);if(errs.length)console.log(errs.slice(0,3));await ctx.close()}
await b.close();console.log(fails?`FAILED ${fails}`:'ALL PASS')})();
