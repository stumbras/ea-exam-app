// Study report: a signed-in device posts study time and Tax Preparer Path progress to the sync worker.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch({channel:'chrome'});let fails=0;const OK=(n,c)=>{if(!c)fails++;console.log((c?'PASS ':'FAIL ')+n)};
const ctx=await b.newContext({viewport:{width:390,height:844}});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));let sent=[];
const H={'access-control-allow-origin':'*','access-control-allow-headers':'authorization,content-type','access-control-allow-methods':'GET,POST,OPTIONS'};
await p.route('https://sync.solvinglifewith.com/**',async r=>{const u=r.request().url();if(r.request().method()==='OPTIONS')return r.fulfill({status:204,headers:H});
  if(u.endsWith('/api/study')){sent.push({body:JSON.parse(r.request().postData()),auth:r.request().headers()['authorization']});return r.fulfill({status:200,contentType:'application/json',headers:H,body:'{"ok":true,"kept":true}'})}
  return r.fulfill({status:200,contentType:'application/json',headers:H,body:JSON.stringify({access:'full',email:'qa.fake@example.com'})})});
await p.route('https://accounts.google.com/**',r=>r.abort());
const U='http://localhost:8765/ea-exam-app/';
await p.goto(U+'?study');await p.waitForTimeout(1200);await p.evaluate(()=>localStorage.clear());await p.goto(U+'?study');await p.waitForTimeout(1500);
await p.evaluate(()=>slStudyReport(true));await p.waitForTimeout(500);
OK('signed out: nothing is sent',sent.length===0);
await p.evaluate(()=>{localStorage.setItem('slCloud',JSON.stringify({token:'QAFAKE.token',email:'qa.fake@example.com'}));localStorage.setItem('slTime',JSON.stringify({g:{s:{t:7200,d:{},n:3},k:{t:0,d:{}}},a:{}}))});
await p.evaluate(()=>slStudyReport(true));await p.waitForTimeout(700);
OK('signed in: one report is sent',sent.length===1);
const s=sent[0]||{body:{}};
OK('report carries the sign-in token',s.auth==='Bearer QAFAKE.token');
OK('report has total time and days',s.body.time&&s.body.time.t>=7200&&s.body.time.days===3);
OK('report has course progress numbers',s.body.tp&&typeof s.body.tp.pct==='number'&&s.body.tp.total>0);
OK('report has no name or email',!/qa\.fake|example\.com/.test(JSON.stringify(s.body)));
await p.evaluate(()=>slStudyReport(false));await p.waitForTimeout(400);
OK('second report within 5 minutes is held back',sent.length===1);
OK('no page errors',errs.length===0);if(errs.length)console.log(errs.slice(0,3));
console.log(fails?'FAILED '+fails:'ALL PASS');await b.close()})();
