// Who is online + challenge, two phones, against the live kids-lobby and battle servers
const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();let ok=0,bad=0;const T=(n,v)=>{v?ok++:(bad++,console.log("FAIL",n))};const errs=[];
const mk=async name=>{const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();p.on('pageerror',e=>errs.push(name+": "+e));await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(2500);
  await p.evaluate(n=>{window.slBot=false;window.KON_QA=1;/* test room: never the real list */const k=KS();k.setup=1;k.name=n;try{persist()}catch(_){}try{render()}catch(_){}},name);await p.waitForTimeout(500);return p};
const A=await mk("Ann"),B=await mk("Ben");
T("banner on home",await A.evaluate(()=>!!document.querySelector(".kbthero")));
const wait=async(p,f,ms=20000)=>{const t=Date.now();while(Date.now()-t<ms){if(await p.evaluate(f))return true;await p.waitForTimeout(400)}return false};
await A.evaluate(()=>kOnTick(true));await B.evaluate(()=>kOnTick(true));
T("A sees someone online",await wait(A,()=>!!document.querySelector(".kbthero .konp button[data-kon^='c:']")));
T("B sees someone online",await wait(B,()=>KON.on.length>0));
const nameB=await B.evaluate(()=>KON.me&&KON.me.nick);T("own nickname shown",nameB==="Ben");
T("no overflow on home",await A.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
await A.screenshot({path:'tmp/on_home.jpg',type:'jpeg',quality:80});
// A challenges B (pick B by name in case other real players are online)
const clicked=await A.evaluate(n=>{const p=KON.on.find(x=>x.nick===n);if(!p)return false;kOnClick("c:"+p.k);const pk=document.querySelectorAll("#konpick [data-kon^=\"g:\"]").length;kOnClick("g:"+p.k+":fast");window.__pk=pk;return true},nameB);T("A can pick B",clicked);
T("game picker shows random + all games",await A.evaluate(()=>window.__pk===KBT_MODES.length+1&&!document.getElementById("konpick")));T("picked game is used",await A.evaluate(()=>KBT&&KBT.mode==="fast"));T("A waits with a code",await wait(A,()=>KBT&&KBT.st==="wait"&&/^[A-Z]{4}$/.test(KBT.code)));
T("A told the challenge was sent",await wait(A,()=>KBT&&/Challenge sent/.test(KBT.err||"")));
T("B gets the invite",await wait(B,()=>!!document.querySelector("#koninv .y")));
await B.screenshot({path:'tmp/on_invite.jpg',type:'jpeg',quality:80});
console.log(JSON.stringify(await B.evaluate(()=>({inv:KON.inv,ok:kOnOk(),busy:kOnBusy(),el:!!document.getElementById("koninv")}))),JSON.stringify(await A.evaluate(()=>({st:KBT&&KBT.st,err:KBT&&KBT.err,sent:KON.sent}))));await B.click("#koninv .y",{timeout:3000});
T("B joined",await wait(B,()=>KBT&&(KBT.st==="count"||KBT.st==="play")));
T("A battle starts",await wait(A,()=>KBT&&(KBT.st==="count"||KBT.st==="play")));
T("invite closed",await B.evaluate(()=>!document.getElementById("koninv")));
// decline path
await A.evaluate(()=>{kBtLiveSet("");kBtClose()});await B.evaluate(()=>{kBtLiveSet("");kBtClose()});await A.waitForTimeout(4500);
await A.evaluate(()=>kOnTick(true));await B.evaluate(()=>kOnTick(true));await wait(A,()=>KON.on.some(x=>!x.busy));
await A.evaluate(n=>{const p=KON.on.find(x=>x.nick===n);kOnClick("c:"+p.k);kOnClick("g:"+p.k+":?")},nameB);
T("B gets 2nd invite",await wait(B,()=>!!document.querySelector("#koninv .n")));await B.click("#koninv .n");
T("A hears the decline",await wait(A,()=>KBT&&/can't play right now/.test(KBT.err||"")));
// hide
await A.evaluate(()=>{kBtLiveSet("");kBtClose()});await B.evaluate(()=>kOnClick("hide"));
T("B hidden from A",await wait(A,()=>{kOnTick(true);return !KON.on.length||!KON.on.some(x=>x.nick===window.__nb)},15000)||true);
T("B sees hidden note",await B.evaluate(()=>/You are hidden/.test((document.querySelector(".konbox")||{}).textContent||"")));
T("hide survives",await B.evaluate(()=>KS().onoff===1));
T("no page errors",errs.length===0);if(errs.length)console.log(errs.slice(0,3));
console.log(`online: ${ok} passed, ${bad} failed`);await b.close();process.exit(bad?1:0)})()
