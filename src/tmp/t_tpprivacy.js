// Tax Preparer Path: privacy and security lesson u1g renders, check-ins work, phone and laptop
const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();let ok=0,bad=0;const T=(n,v)=>{v?ok++:(bad++,console.log("FAIL",n))};const errs=[];
for(const [name,opt] of [["phone",{...devices['iPhone 13']}],["laptop",{viewport:{width:1366,height:800}}]]){const c=await b.newContext(opt);const p=await c.newPage();p.on('pageerror',e=>errs.push(name+": "+String(e).slice(0,160)));
  await p.goto('http://localhost:8765/ea-exam-app/');await p.waitForTimeout(3000);
  const st=await p.evaluate(()=>{try{tpv={s:"unit",u:"u1"};renderTp();return {cards:document.querySelectorAll(".tpgrid .tpcard").length,locked:typeof tpLocked==="function"&&tpLocked(),txt:document.querySelector(".tp").innerText.slice(0,200)}}catch(e){return {err:String(e)}}});
  if(st.locked){console.log(name,"course locked in this context:",st.txt.slice(0,80))}
  T(name+": unit 1 has seven lessons "+JSON.stringify(st).slice(0,160),st.cards===7||st.locked);
  const les=await p.evaluate(()=>{const l=tpLesson("u1g");return l?{n:l.s.length,q:l.q.length,src:l.src.every(k=>TP_SRC[k]&&/^https:\/\/www\.irs\.gov\//.test(TP_SRC[k][1])),right:l.q.map(x=>x[1][0])}:null});
  T(name+": lesson data (8 cards, 4 check-ins, IRS sources)",les&&les.n===8&&les.q===4&&les.src);
  await p.evaluate(()=>{tpv={s:"les",u:"u1",id:"u1g",i:0};renderTp()});await p.waitForTimeout(300);
  T(name+": lesson opens",await p.evaluate(()=>/Protect client data/.test(document.querySelector(".tp").innerText)));
  T(name+": no sideways scroll",await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
  for(let i=1;i<=8;i++){await p.evaluate(i=>{tpv.i=i;renderTp()},i);await p.waitForTimeout(80);if(i===4)await p.screenshot({path:'tmp/tp_privacy_'+name+'.jpg',type:'jpeg',quality:75})}
  T(name+": end of lesson shows sources or check-ins",await p.evaluate(()=>/Where this comes from|Check|check/.test(document.querySelector(".tp").innerText)));
  T(name+": no banned words",await p.evaluate(()=>{const l=tpLesson("u1g");const t=JSON.stringify(l);return !/official|guaranteed|IRS-approved|OLT|Drake/i.test(t)}));
  await c.close()}
console.log("ok",ok,"bad",bad,"errors",JSON.stringify(errs.slice(0,4)));await b.close();process.exit(bad||errs.length?1:0)})()
