// Becoming Genius Command Center: legacy progress, new modes, 390/1440 layout.
const {chromium}=require('playwright');
const http=require('http');
const fs=require('fs');
const path=require('path');
const ROOT=process.env.KIDS_ROOT||'/agent/repos/ea-exam-app';
const PORT=+(process.env.KIDS_PORT||8778);
const ART=process.env.KIDS_ART||'/opt/cursor/artifacts';

function serve(){
  return new Promise(res=>{
    const s=http.createServer((req,rep)=>{
      let u=decodeURIComponent((req.url||'/').split('?')[0]);
      if(u==='/'||u==='') u='/index.html';
      const f=path.join(ROOT,u);
      if(!f.startsWith(ROOT)||!fs.existsSync(f)||fs.statSync(f).isDirectory()){rep.writeHead(404);rep.end('no');return}
      const ext=path.extname(f);
      const types={'.html':'text/html','.js':'text/javascript','.json':'application/json','.png':'image/png','.webmanifest':'application/manifest+json','.svg':'image/svg+xml','.jpg':'image/jpeg','.mp4':'video/mp4'};
      rep.writeHead(200,{'content-type':types[ext]||'application/octet-stream'});
      fs.createReadStream(f).pipe(rep);
    });
    s.listen(PORT,'127.0.0.1',()=>res(s));
  });
}

const LEGACY={
  setup:1,name:'Tomas',avatar:2,sound:false,voice:'off',guided:false,adultUntil:Date.now()+9e6,passUntil:Date.now()+9e6,
  xp:1860,coins:240,tix:4,combo:0,bestCombo:12,
  lv:{math:26,eng:20,sci:22,code:19,geo:16},
  st:{math:{n:80,c:70,run:2,h:[1,1,1,1,0,1,1,1]},eng:{n:40,c:34,run:1,h:[1,1,0,1]},sci:{n:50,c:44,run:3,h:[1,1,1]},code:{n:30,c:25,run:0,h:[1,0,1]},geo:{n:28,c:22,run:1,h:[1,1]}},
  badges:{first:1,combo5:1,lv10:1,book1:1,chest:1},
  days:{},streak:{d:'',n:6},
  rocket:{dest:3,missions:8},
  mine:{lvl:7,solved:11,stars3:3,dia:6},
  chess:{lv:8,st:{n:20,c:16,run:1,h:[]},solved:18,mates:4,forks:2,promos:1},
  jobs:{body:{n:22,pts:80,best:3},cyber:{n:10,pts:40,best:8},court:{n:5,pts:30,best:7,cases:{0:1,1:1,2:1,3:1,4:1}},biz:{n:8,pts:40,best:8},circ:{n:12,pts:50,best:10,lv:6,all:1}},
  jobs2:{space:{n:2,pts:12}},
  read:{done:{mars:{paid:1,star:1,best:5},ev:{paid:1,star:1,best:5},linux:{paid:1,star:1,best:5},chess:{paid:1,star:1,best:5},colo:{paid:1,star:1,best:5},sea:{paid:1,star:1,best:5},solar:{paid:1,star:1,best:5},bug:{paid:1,star:1,best:5},pyr:{paid:1,star:1,best:5},fly:{paid:1,star:1,best:5},wx:{paid:1,star:1,best:5},lib:{paid:1,star:1,best:5}},stars:12,n:12},
  show:{rounds:20,perfect:4,best:640},
  chest:{d:'',n:9},
  quest:{d:''},
  today:{d:''},
  goal:{prize:'',mins:120,correct:200,s0:0,c0:0,ms:{},hist:[]},
  warm:{day:'',done:1,n:12,sec:400,les:1}
};

(async()=>{
  fs.mkdirSync(ART,{recursive:true});
  const server=await serve();
  const b=await chromium.launch({channel:'chrome',args:['--autoplay-policy=no-user-gesture-required']});
  const fails=[];
  const ok=(c,m)=>{if(!c){fails.push(m);console.log('FAIL',m)}else console.log('OK',m)};

  async function open(w,h){
    const ctx=await b.newContext({viewport:{width:w,height:h},serviceWorkers:'block'});
    const p=await ctx.newPage();
    const errs=[], bad=[];
    p.on('pageerror',e=>errs.push('PE '+e.message.slice(0,180)));
    p.on('console',m=>{if(m.type()==='error')errs.push('CE '+m.text().slice(0,180))});
    p.on('response',r=>{const u=r.url(); if(r.status()>=400 && u.startsWith('http://127.0.0.1:'+PORT) && !/favicon/.test(u)) bad.push(r.status()+' '+u)});
    await p.goto(`http://127.0.0.1:${PORT}/?kids`,{waitUntil:'load'});
    await p.waitForTimeout(700);
    await p.evaluate(legacy=>{
      const k=KS();
      Object.assign(k, JSON.parse(JSON.stringify(legacy)));
      persist();
      localStorage.setItem('kidsBackup', JSON.stringify(k));
      KV={scr:'home'}; render();
    }, LEGACY);
    await p.waitForTimeout(400);
    return {ctx,p,errs,bad};
  }

  for (const [w,h,tag] of [[1440,900,'1440'],[390,844,'390']]){
    const {ctx,p,errs,bad}=await open(w,h);
    const snap=await p.evaluate(()=>{
      const k=KS();
      const raw=JSON.parse(localStorage.getItem('ea-drill-v1')||'{}');
      const saved=(raw.kids)||k;
      return {
        xp:k.xp, coins:k.coins, streak:k.streak&&k.streak.n, math:k.lv.math, sci:k.lv.sci,
        jobs:k.jobs&&k.jobs.circ&&k.jobs.circ.all, court:k.jobs&&k.jobs.court&&k.jobs.court.cases&&k.jobs.court.cases[4],
        stars:k.read&&k.read.stars, dest:k.rocket&&k.rocket.dest, dia:k.mine&&k.mine.dia, bestCombo:k.bestCombo,
        backup:!!localStorage.getItem('kidsBackup'),
        savedXp:saved.xp, savedCoins:saved.coins, savedStars:saved.read&&saved.read.stars,
        home:!!document.getElementById('karcHome'),
        title:/GENIUS COMMAND CENTER/.test((document.getElementById('karcHome')||{}).innerText||''),
        xpShown:/1860/.test((document.getElementById('karcHome')||{}).innerText||''),
        retro: !!(k.arc&&k.arc.own&&k.arc.own.look_cyber&&k.arc.own.title_inventor&&k.arc.own.hat_laurel),
        overflow: document.documentElement.scrollWidth>window.innerWidth+1,
        learn:!!document.querySelector('[data-k="learnhub"]'),
        shorts:!!document.querySelector('[data-k="shorts"], .kshortc, [data-k="arcstory"]')
      };
    });
    ok(snap.xp===1860 && snap.coins===240 && snap.streak===6, `${tag} legacy xp/coins/streak kept`);
    ok(snap.math===26 && snap.sci===22 && snap.jobs===1 && snap.court===1, `${tag} legacy levels and career labs kept`);
    ok(snap.stars===12 && snap.dest===3 && snap.dia===6 && snap.bestCombo===12, `${tag} stories, rocket, miner, combo kept`);
    ok(snap.savedXp===1860 && snap.savedCoins===240 && snap.savedStars===12 && snap.backup, `${tag} localStorage + kidsBackup still hold legacy progress`);
    ok(snap.home && snap.title && snap.xpShown && snap.retro, `${tag} command center + retro unlocks from past XP`);
    ok(await p.evaluate(()=>/Master Inventor|Planet Explorer|Code Ninja/.test((document.getElementById('karcHome')||{}).innerText||'')), `${tag} past XP auto-equips a earned title`);
    ok(await p.evaluate(()=>!(KS().arc.day&&KS().arc.day.lab)), `${tag} career-lab quest stays open until a new lab step`);
    ok(snap.learn, `${tag} existing Learning Center tile still on home`);
    ok(!snap.overflow, `${tag} no horizontal overflow (${await p.evaluate(()=>document.documentElement.scrollWidth+'/'+window.innerWidth)})`);
    await p.evaluate(()=>{const el=document.getElementById('karcHome'); if(el) el.scrollIntoView({block:'start'})});
    await p.waitForTimeout(150);
    if(tag==='1440') await p.screenshot({path:path.join(ART,'genius_home_1440.png'), fullPage:false});
    if(tag==='390') await p.screenshot({path:path.join(ART,'genius_home_390.png'), fullPage:false});

    const click=async sel=>{await p.evaluate(sel=>{const e=document.querySelector(sel); if(!e) throw new Error('missing '+sel); kidsClick(e)},sel); await p.waitForTimeout(250)};
    await click('[data-k="arcvault"]');
    ok(await p.evaluate(()=>KV.scr==='arcvault' && /Trophy Vault/.test(document.body.innerText)), `${tag} vault opens`);
    await click('[data-karclook="cyber"]');
    ok(await p.evaluate(()=>KS().arc.look==='cyber'), `${tag} neon cyber look equips from retro XP`);
    await p.evaluate(()=>{KV={scr:'home'};render()});
    await click('[data-k="arcboss"]');
    await click('[data-k="arcbossgo"]');
    ok(await p.evaluate(()=>KV.scr==='arcboss' && KV.stage==='play' && /Boss/.test(document.body.innerText) && KV.hearts===3), `${tag} boss battle starts with 3 hearts`);
    await p.evaluate(()=>{const i=KV.Q.a; const b=document.querySelector(`[data-ka="${i}"]`); kidsClick(b)});
    await p.waitForTimeout(200);
    ok(await p.evaluate(()=>KV.ans!=null && KV.hp===7), `${tag} boss takes a hit on a right answer`);
    await p.evaluate(()=>{KV={scr:'home'};render()});
    await click('[data-k="arcbolt"]');
    await click('[data-k="arcboltgo"]');
    ok(await p.evaluate(()=>KV.scr==='arcbolt' && KV.stage==='play' && !!document.getElementById('karcLeft')), `${tag} lightning round starts`);
    await p.evaluate(()=>{const i=KV.Q.a; kidsClick(document.querySelector(`[data-ka="${i}"]`))});
    await p.waitForTimeout(150);
    ok(await p.evaluate(()=>KV.right===1 && KV.score>=100), `${tag} lightning scores a right answer`);
    await p.evaluate(()=>{KV={scr:'home'};render()});
    await click('[data-k="arcstory"]');
    await click('[data-karcstory="signal"]');
    ok(await p.evaluate(()=>/Quiet Signal/.test(document.body.innerText)), `${tag} story mission opens`);
    await click('[data-k="arcnextbeat"]');
    await p.evaluate(()=>{const b=document.querySelector('[data-karcch="0"]'); if(b) kidsClick(b)});
    await p.waitForTimeout(150);
    ok(await p.evaluate(()=>KV.pick===0), `${tag} story choice checkpoint works`);

    await p.evaluate(()=>{KV={scr:'home'};render()});
    await click('[data-k="learnhub"]');
    await click('[data-k="jobs"]');
    ok(await p.evaluate(()=>/ADVANCED CAREER LABS|Career/.test(document.body.innerText)), `${tag} career labs still open`);
    await p.evaluate(()=>{KV={scr:'read'};render()});
    ok(await p.evaluate(()=>document.querySelectorAll('.kreadtile').length>=12), `${tag} reading library still lists stories`);
    await p.evaluate(()=>{KV={scr:'shorts'};render()});
    await p.waitForTimeout(250);
    ok(await p.evaluate(()=>document.querySelectorAll('.kshg, .kshday').length>0), `${tag} shorts list still renders`);
    await p.evaluate(()=>{const b=document.querySelector('.kshg[data-ksh], .kshday[data-ksh]'); if(b) kidsClick(b)});
    await p.waitForTimeout(300);
    ok(await p.evaluate(()=>KV.scr==='short' && !!document.querySelector('video#kshv, video')), `${tag} shorts player still opens`);

    const clean=errs.filter(e=>!/CORS|sync\.solvinglifewith\.com|Failed to load resource|favicon|net::ERR/.test(e));
    ok(clean.length===0, `${tag} 0 page/console errors: `+clean.join(' | '));
    ok(bad.length===0, `${tag} 0 local 4xx/5xx: `+bad.join(' | '));

    await p.evaluate(()=>{KV={scr:'arcboss',stage:'play'}; kArcBossStart(); render()});
    await p.waitForTimeout(200);
    if(tag==='1440') await p.screenshot({path:path.join(ART,'genius_boss_1440.png'), fullPage:false});
    await p.evaluate(()=>{KV={scr:'arcvault'}; render()});
    await p.waitForTimeout(200);
    if(tag==='390') await p.screenshot({path:path.join(ART,'genius_vault_390.png'), fullPage:false});
    await ctx.close();
  }

  const sw=fs.readFileSync(path.join(ROOT,'sw.js'),'utf8');
  ok(sw.includes('kids-shorts-v2') && sw.includes('206'), 'shorts cache kids-shorts-v2 intact');
  const html=fs.readFileSync(path.join(ROOT,'index.html'),'utf8');
  ok(html.includes('tiers 6-9 stay hard'), 'mix-mode science tier 6-9 fix still in build');

  await b.close(); server.close();
  console.log(fails.length?('FAILED '+fails.length):'ALL PASSED');
  if(fails.length){fails.forEach(f=>console.log(' -',f)); process.exit(1)}
})().catch(e=>{console.error(e); process.exit(1)});
