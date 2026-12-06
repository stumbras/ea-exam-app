// Battle record: history, wins/losses, streak, badges (kids_btstats.js)
const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
let ok=0,bad=0;const T=(n,v)=>{v?ok++:(bad++,console.log("FAIL",n))};
await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(2500);
const setup=await p.evaluate(()=>{const k=KS();if(!k.setup){k.setup=1;k.name=k.name||"Tester"}return !!KS().setup});T("setup",setup);
await p.evaluate(()=>kBtOpen());await p.waitForTimeout(300);
T("empty record card on menu",await p.evaluate(()=>{const e=document.querySelector("#kbsrec");return !!e&&/No battles yet/.test(e.textContent)}));
const play=(mc,oc,mms,oms,nick,mode)=>p.evaluate(([mc,oc,mms,oms,nick,mode])=>{KBT.me=1;KBT.qs=new Array(10).fill({q:"x",o:["a"],a:0});KBT.mode=mode;KBT.bsDone=0;KBT.rew=0;KBT.srv={mode,p1:{c:mc,ms:mms,nick:"Me",av:"🦊"},p2:{c:oc,ms:oms,nick,av:"🐼"}};kBsRecord();return JSON.parse(JSON.stringify(KS().bts))},[mc,oc,mms,oms,nick,mode]);
let s=await play(10,4,30000,50000,"Panda <b>One</b>","all");T("win counted",s.n===1&&s.w===1&&s.cur===1&&s.best===1);T("first+perfect+fast badges",["first","perf","fast"].every(x=>s.bd.includes(x)));
s=await play(10,4,30000,50000,"x","all");T("no double count without reset",s.n===2);
s=await p.evaluate(()=>{kBsRecord();return KS().bts});T("same battle recorded once",s.n===2);
s=await play(3,7,60000,50000,"Tiger","math");T("loss resets streak",s.l===1&&s.cur===0&&s.best===2);
s=await play(5,5,40000,40000,"Owl","math");T("tie",s.t===1);
s=await play(5,5,30000,40000,"Owl","math");T("tie on score goes to faster",s.w===3);
T("rivals + friendly badge",s.riv.length>=3&&s.bd.includes("rivals"));T("accuracy sums",s.asked===50&&s.right===33);
for(let i=0;i<40;i++)s=await play(6,2,60000,60000,"R"+i,"m"+(i%6));T("history capped at 30",s.h.length===30);T("badges all sane",s.bd.includes("w10")&&s.bd.includes("st5")&&s.bd.includes("b25")&&s.bd.includes("modes")&&new Set(s.bd).size===s.bd.length);
await p.evaluate(()=>{KBT.st="menu";KBT.final=0;kBtDraw(1)});await p.waitForTimeout(200);
const card=await p.evaluate(()=>{const e=document.querySelector("#kbsrec");return e?{t:e.textContent,html:e.innerHTML,n:document.querySelectorAll("#kbsrec").length,w:e.getBoundingClientRect().width,sw:document.documentElement.scrollWidth,iw:innerWidth}:null});
T("record card shown once",card&&card.n===1);T("shows wins",card&&/wins/.test(card.t)&&/Badges 10 of 10/.test(card.t));T("no overflow",card&&card.sw<=card.iw+1);
await p.evaluate(()=>{const k=KS();k.bts.h[0].o="Panda <b>One</b>";KBT.st="menu";document.querySelector("#kbsrec").remove();kBtDraw(1)});
T("names are escaped",await p.evaluate(()=>!document.querySelector("#kbsrec .kbsh b b")&&/Panda <b>One<\/b>/.test(document.querySelector("#kbsrec .kbsh b").textContent)));
await p.evaluate(()=>document.querySelector("#kbsrec details").open=true);await p.screenshot({path:'tmp/bt_record.jpg',type:'jpeg',quality:80});
T("survives reload",await (async()=>{await p.evaluate(()=>{try{persist()}catch(_){}});await p.waitForTimeout(600);await p.reload();await p.waitForTimeout(2500);return p.evaluate(()=>KS().bts&&KS().bts.n===45)})());
T("battle banner is first on home",await p.evaluate(()=>{const k=document.querySelector(".kids");if(!k)return false;const cards=[...k.querySelectorAll(".kcard")];return cards.length>0&&cards[0].classList.contains("kbthero")&&/streak/.test(cards[0].textContent)&&k.querySelectorAll(".kbtcard").length===1&&document.documentElement.scrollWidth<=innerWidth+1}));await p.screenshot({path:"tmp/bt_home.jpg",type:"jpeg",quality:80});await p.click(".kbhgo");await p.waitForTimeout(300);T("banner opens battle",await p.evaluate(()=>!!document.getElementById("kbt")));
T("no page errors",errs.length===0);if(errs.length)console.log(errs.slice(0,3));
console.log(`btstats: ${ok} passed, ${bad} failed`);await b.close();process.exit(bad?1:0)})()
