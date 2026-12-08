const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const ctx=await b.newContext({viewport:{width:390,height:844},hasTouch:true,isMobile:true});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
const ok=(n,c)=>console.log((c?'PASS ':'FAIL ')+n);let sent=[];
const H={'access-control-allow-origin':'*','access-control-allow-headers':'authorization,content-type','access-control-allow-methods':'GET,POST,OPTIONS'};
await p.route('https://sync.solvinglifewith.com/**',async r=>{const u=r.request().url();if(r.request().method()==='OPTIONS')return r.fulfill({status:204,headers:H});if(u.endsWith('/api/tutor')){sent.push(JSON.parse(r.request().postData()));return r.fulfill({status:200,contentType:'application/json',headers:H,body:JSON.stringify({ok:true,text:'QA Fake tutor text.\nSource: Pub. 17, chapter 1',left:29})})}
  return r.fulfill({status:200,contentType:'application/json',headers:H,body:JSON.stringify({access:'full',email:'qa.fake@example.com'})})});
await p.route('https://accounts.google.com/**',r=>r.abort());
const U='http://localhost:8765/ea-exam-app/';
await p.goto(U+'?study');await p.waitForTimeout(1500);
await p.evaluate(()=>{localStorage.clear();localStorage.setItem('slCloud',JSON.stringify({token:'qa.fake.token',email:'qa.fake@example.com',name:'QA Fake',last:0,serverScore:0,serverN:0,acc:{access:'full',at:Date.now()}}))});
for(const [q,p0,exam] of [['?study',1,'ea1'],['?s65',5,'s65'],['?edpna',6,'edpna']]){
  await p.goto(U+q);await p.waitForTimeout(1800);
  await p.evaluate(pp=>{part=pp;startSession("exam")},p0);await p.waitForTimeout(400);
  // pick a wrong answer
  const res=await p.evaluate(()=>{const s=sess,cur=s.queue[s.pos],it=BYID[cur.id],V=view4(cur,it);if(V.kind==="typed")return "typed";const w=V.order.find(o=>o!==V.ans);document.querySelector(`.opt[data-opt="${w}"]`).click();return "ok"});
  await p.waitForTimeout(200);const c=await p.$('[data-conf="1"]');if(c)await c.click();await p.waitForTimeout(300);
  const hasEx=await p.$('#tuexplain'),hasAsk=await p.$('#tuopen');
  ok(`${q}: wrong answer shows "Explain my mistake" and "Ask the tutor" (${res})`,!!hasEx&&!!hasAsk);
  if(hasEx){sent=[];await hasEx.click();await p.waitForTimeout(500);const out=await p.$eval('#tuout',e=>e.innerText);
    ok(`${q}: sends exam ${sent[0]&&sent[0].exam} with picked/correct/explanation and shows the answer with its Source line`,sent[0]&&sent[0].exam===exam&&sent[0].picked&&sent[0].correct&&sent[0].picked!==sent[0].correct&&/QA Fake tutor text/.test(out)&&/Source: Pub\. 17/.test(out)&&/29 left today/.test(out));
    await p.click('#tuopen');await p.fill('#tuask','QA Fake why?');sent=[];await p.click('#tusend');await p.waitForTimeout(400);ok(`${q}: Ask the tutor sends the typed question`,sent[0]&&sent[0].ask==='QA Fake why?');
    await p.screenshot({path:`/tmp/tt/${exam}.jpg`,type:'jpeg',quality:70,fullPage:false});}
}
// next exam year -> ea_next
await p.evaluate(()=>localStorage.setItem('ea-eay','2027'));await p.goto(U+'?study');await p.waitForTimeout(1800);
await p.evaluate(()=>{part=2;startSession("exam")});await p.waitForTimeout(300);
await p.evaluate(()=>{const s=sess,cur=s.queue[s.pos],it=BYID[cur.id],V=view4(cur,it);const w=V.order.find(o=>o!==V.ans);document.querySelector(`.opt[data-opt="${w}"]`).click()});await p.waitForTimeout(200);
const c2=await p.$('[data-conf="1"]');if(c2)await c2.click();await p.waitForTimeout(300);sent=[];await p.click('#tuexplain');await p.waitForTimeout(400);
ok(`next exam window sends ea_next (${sent[0]&&sent[0].exam}, part ${sent[0]&&sent[0].part})`,sent[0]&&sent[0].exam==='ea_next'&&sent[0].part===2);
// signed out: friendly sign-in message, no request
await p.evaluate(()=>{localStorage.removeItem('ea-eay');localStorage.removeItem('slCloud')});await p.goto(U+'?study');await p.waitForTimeout(1800);
await p.evaluate(()=>{part=1;startSession("exam")});await p.waitForTimeout(300);
await p.evaluate(()=>{const s=sess,cur=s.queue[s.pos],it=BYID[cur.id],V=view4(cur,it);const w=V.order.find(o=>o!==V.ans);document.querySelector(`.opt[data-opt="${w}"]`).click()});await p.waitForTimeout(200);
const c3=await p.$('[data-conf="1"]');if(c3)await c3.click();await p.waitForTimeout(300);sent=[];await p.click('#tuexplain');await p.waitForTimeout(400);
ok('signed out: asks to sign in, sends nothing',sent.length===0&&/Sign in to use the tutor/.test(await p.$eval('#tuout',e=>e.innerText)));
ok('no page errors',errs.length===0);if(errs.length)console.log(errs.slice(0,3));
await b.close()})();
