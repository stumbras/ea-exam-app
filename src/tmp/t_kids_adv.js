const {chromium}=require('playwright');
const http=require('http');
const fs=require('fs');
const path=require('path');
const ROOT=process.env.KIDS_ROOT||'/agent/repos/ea-exam-app';
const PORT=+(process.env.KIDS_PORT||8777);

function serve(){
  return new Promise(res=>{
    const s=http.createServer((req,rep)=>{
      let u=decodeURIComponent((req.url||'/').split('?')[0]);
      if(u==='/'||u==='') u='/index.html';
      const f=path.join(ROOT,u);
      if(!f.startsWith(ROOT)||!fs.existsSync(f)||fs.statSync(f).isDirectory()){rep.writeHead(404);rep.end('no');return}
      const ext=path.extname(f);
      const types={'.html':'text/html','.js':'text/javascript','.json':'application/json','.png':'image/png','.webmanifest':'application/manifest+json','.svg':'image/svg+xml'};
      rep.writeHead(200,{'content-type':types[ext]||'application/octet-stream'});
      fs.createReadStream(f).pipe(rep);
    });
    s.listen(PORT,'127.0.0.1',()=>res(s));
  });
}

(async()=>{
  const server=await serve();
  const b=await chromium.launch({channel:'chrome',args:['--autoplay-policy=no-user-gesture-required']});
  const fails=[];
  const ok=(c,m)=>{if(!c){fails.push(m);console.log('FAIL',m)}else console.log('OK',m)};
  async function pageAt(w,h){
    const ctx=await b.newContext({viewport:{width:w,height:h},serviceWorkers:'block'});
    const p=await ctx.newPage();
    const errs=[];
    p.on('pageerror',e=>errs.push('PE '+e.message.slice(0,180)));
    p.on('console',m=>{if(m.type()==='error')errs.push('CE '+m.text().slice(0,180))});
    await p.goto(`http://127.0.0.1:${PORT}/?kids`,{waitUntil:'load'});
    await p.waitForTimeout(800);
    await p.evaluate(()=>{
      const k=KS();
      k.setup=1;k.name='Tomas';k.sound=false;k.voice='off';k.guided=false;k.adultUntil=Date.now()+9e6;k.passUntil=Date.now()+9e6;
      k.lv={math:26,eng:20,sci:20,code:19,geo:16};
      k.jobs={body:{n:22,pts:80,best:3},cyber:{n:10,pts:40,best:8},court:{n:5,pts:30,best:7,cases:{0:1,1:1,2:1,3:1,4:1}},biz:{n:8,pts:40,best:8},circ:{n:12,pts:50,best:10,lv:6,all:1}};
      k.read={done:{mars:{paid:1,star:1,best:5},ev:{paid:1,star:1,best:5},linux:{paid:1,star:1,best:5},chess:{paid:1,star:1,best:5},colo:{paid:1,star:1,best:5},sea:{paid:1,star:1,best:5},solar:{paid:1,star:1,best:5},bug:{paid:1,star:1,best:5},pyr:{paid:1,star:1,best:5},fly:{paid:1,star:1,best:5},wx:{paid:1,star:1,best:5},lib:{paid:1,star:1,best:5}},stars:12,n:12};
      k.warm={day:kToday(),done:1,n:12,sec:400,les:1};
      persist();KV={scr:'home'};render();
    });
    return {ctx,p,errs};
  }

  // content / logic checks in page
  {
    const {ctx,p,errs}=await pageAt(390,844);
    const info=await p.evaluate(()=>{
      const tiers={sci:{},eng:{},code:{},geo:{}};
      for(const s of ['sci','eng','code','geo']) for(const r of KB[s]) tiers[s][r[0]]=(tiers[s][r[0]]||0)+1;
      const prompts=new Set(); let dups=0;
      for(const s of ['sci','eng','code','geo']) for(const r of KB[s]){const k=s+'|'+r[1]; if(prompts.has(k)) dups++; prompts.add(k)}
      const mathOk=[];
      for(let L=26;L<=40;L++){for(let i=0;i<8;i++){const Q=kMath(L); mathOk.push(!!(Q&&Q.o&&Q.o.length===4&&Q.a>=0&&new Set(Q.o).size===4))}}
      // anti-repeat across simulated reload
      kRecent.length=0; const k=KS(); k.qseen={math:[],eng:[],sci:[],code:[],geo:[]};
      const first=[]; for(let i=0;i<12;i++) first.push(kQ('sci').q);
      const seen=JSON.parse(JSON.stringify(k.qseen.sci));
      kRecent.length=0; // reload
      const second=[]; for(let i=0;i<12;i++) second.push(kQ('sci').q);
      const overlap=second.filter(q=>first.includes(q)).length;
      return {KMAXLV, tiers, dups, mathOk:mathOk.every(Boolean), KCY:KCY.length, KPWQ:KPWQ.length, KCASE:KCASE.length, KER:KER.length, KSURG:KSURG.length, KCIR:KCIR.length, KREAD:KREAD.length, KJOBS2:KJOBS2.length,
        jobs:KS().jobs, circAll:KS().jobs.circ.all, readStars:kReadStars(), overlap, seenN:seen.length, tier20:kTierOf(20), tier21:kTierOf(21), tier36:kTierOf(36)};
    });
    ok(info.KMAXLV.math===40 && info.KMAXLV.eng===36,'level caps raised');
    ok(info.tier20===5 && info.tier21===6 && info.tier36===9,'tier formula');
    for(const s of ['sci','eng','code','geo']) for(const t of [6,7,8,9]) ok((info.tiers[s][t]||0)>=15, `${s} tier ${t} has ${info.tiers[s][t]}`);
    ok(info.dups===0,'no duplicate prompts');
    ok(info.mathOk,'math 26-40 questions well formed');
    ok(info.KCY>=43,'cyber messages '+info.KCY);
    ok(info.KPWQ>=10,'password questions '+info.KPWQ);
    ok(info.KCASE>=15,'court cases '+info.KCASE);
    ok(await p.evaluate(()=>KCY.every(m=>m.length>=6 && (m[3]===0||m[3]===1))),'cyber rows have scam flag and reasons');
    ok(info.KER>=30,'ER cases '+info.KER);
    ok(info.KSURG>=8,'surgeries '+info.KSURG);
    ok(info.KCIR>=10,'circuit boards '+info.KCIR);
    ok(info.KREAD===24,'24 stories');
    ok(info.KJOBS2===12,'12 advanced labs');
    ok(info.circAll===1 && info.jobs.court.cases[4]===1 && info.readStars===12,'legacy Tomas progress preserved');
    ok(info.overlap<12,'anti-repeat after reload overlap '+info.overlap);
    ok(errs.filter(e=>!/CORS|sync\.solvinglifewith\.com|Failed to load resource/.test(e)).length===0,'home 390 no errors '+errs.join(' | '));
    await p.screenshot({path:'/opt/cursor/artifacts/kids_home_390.png',fullPage:true});
    await ctx.close();
  }

  for (const w of [390,1000,1280]){
    const {ctx,p,errs}=await pageAt(w, w===390?844:800);
    const click=async sel=>{await p.evaluate(sel=>{const e=document.querySelector(sel); if(!e) throw new Error('missing '+sel); kidsClick(e)},sel); await p.waitForTimeout(250)};
    await click('[data-k="learnhub"]');
    await click('[data-k="jobs"]');
    ok(await p.evaluate(()=>/ADVANCED CAREER LABS/i.test(document.body.innerText)), `jobs screen ${w} shows advanced labs`);
    await p.screenshot({path:`/opt/cursor/artifacts/kids_jobs_${w}.png`,fullPage:true});
    await click('[data-kj2lab="space"]');
    ok(await p.evaluate(()=>KV.scr==='job2' && /Space Mission Control/.test(document.body.innerText)), `advanced lab opens ${w}`);
    // answer first step
    await p.evaluate(()=>{const S=KJOBS2.find(x=>x.id==='space').cases[KV.J2.i].steps[0]; const i=KV.J2.ro.indexOf(S[1]); const b=document.querySelector(`[data-kj2s="${i}"]`); kidsClick(b)});
    await p.waitForTimeout(200);
    ok(await p.evaluate(()=>KV.J2.ans!=null && /✅|❌/.test(document.body.innerText)), `advanced lab step feedback ${w}`);
    await click('[data-k="jobs"]');
    await click('[data-kj="cyber"]');
    ok(await p.evaluate(()=>KV.scr==='cyber' && KCY.length>=44 && KCY.every(m=>m.length>=6)), `cyber lab ${w}`);
    await click('[data-k="jobs"]');
    await click('[data-kj="court"]');
    ok(await p.evaluate(()=>KV.scr==='court' && KV.T.i>=5), `court prefers unfinished case ${w} got ${await p.evaluate(()=>KV.T.i)}`);
    await p.evaluate(()=>{KV={scr:'home'};render()});
    await click('[data-k="read"]');
    await click('[data-krf="5-8"]');
    ok(await p.evaluate(()=>document.querySelectorAll('.kreadtile').length===12), `grade 5-8 filter ${w}`);
    await click('[data-krid="jwst"]');
    ok(await p.evaluate(()=>/James Webb|Webb/.test(document.body.innerText)), `new story opens ${w}`);
    await p.screenshot({path:`/opt/cursor/artifacts/kids_read_${w}.png`,fullPage:true});
    // quiz tier
    await p.evaluate(()=>{const k=KS(); k.lv.sci=22; persist(); KV={scr:'show',cat:'science',stage:'play',i:0,right:0,qs:[],Q:kQ('sci')}; render()});
    ok(await p.evaluate(()=>KV.Q && KV.Q.q), `science quiz ${w}`);
    await p.evaluate(()=>{const k=KS(); k.lv.math=28; persist(); KV={scr:'show',cat:'math',stage:'play',i:0,Q:kMath(28)}; render()});
    ok(await p.evaluate(()=>/(?:%|x|−|\+|÷|ratio|:)/.test(KV.Q.q) || KV.Q.q.length>3), `math 28 quiz ${w}: `+await p.evaluate(()=>KV.Q.q));
    // shorts tap
    await p.evaluate(()=>{KV={scr:'shorts'};render()});
    await p.waitForTimeout(300);
    const tapped=await p.evaluate(()=>{const b=document.querySelector('.kshg[data-ksh], .kshday[data-ksh]'); if(!b) return 'no-card'; kidsClick(b); return KV.scr+' '+KV.id});
    ok(String(tapped).startsWith('short'), `short card tap opens player ${w}: ${tapped}`);
    await p.waitForTimeout(400);
    ok(await p.evaluate(()=>!!document.querySelector('video#kshv')), `video element present ${w}`);
    // simulate failure UI
    await p.evaluate(()=>{KV.err='simulated'; KV.needTap=1; render()});
    ok(await p.evaluate(()=>!!document.querySelector('[data-k="shretry"]') && /Retry/.test(document.body.innerText)), `retry button ${w}`);
    await p.screenshot({path:`/opt/cursor/artifacts/kids_short_retry_${w}.png`});
    // ended should keep video node
    await p.evaluate(()=>{KV.err=''; KV.needTap=0; KV.stage=null; KV.ended=0; render()});
    await p.waitForTimeout(200);
    const kept=await p.evaluate(()=>{const v=document.getElementById('kshv'); if(!v) return false; v.dataset.mark='keep'; kShEnded(); const v2=document.getElementById('kshv'); return !!(v2 && v2.dataset.mark==='keep' && KV.stage==='q')});
    ok(kept, `ended keeps video element ${w}`);
    ok(errs.filter(e=>!/favicon|net::ERR|Failed to load resource|CORS|sync\.solvinglifewith\.com/.test(e)).length===0, `no page errors ${w}: `+errs.join(' | '));
    await ctx.close();
  }

  // SW range helper unit check via fetch of sw source
  const sw=fs.readFileSync(path.join(ROOT,'sw.js'),'utf8');
  ok(sw.includes('kids-shorts-v2') && sw.includes('206'), 'service worker bumped and returns 206');
  ok(!/SHORTS=\"kids-shorts-v1\"/.test(sw), 'old shorts cache name gone from sw');

  await b.close();
  server.close();
  console.log(fails.length?('FAILED '+fails.length):'ALL PASSED');
  if(fails.length){fails.forEach(f=>console.log(' -',f)); process.exit(1)}
})().catch(e=>{console.error(e); process.exit(1)});
