const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(2500);
const r=await p.evaluate(()=>{const out={setup:KS().setup,lv:JSON.stringify(KS().lv)};const src=[["math",""],["sci",""],["eng","words"],["code",""],["geo","flags"]];out.t=src.map(([s,c])=>{try{const Q=kQ(s,c);return s+":"+(Q?(kBtPlain(Q)?"ok":"notplain "+String(Q.pic||"").slice(0,60)+" o="+(Q.o&&Q.o.length)):"null")}catch(e){return s+":ERR "+e.message}});out.n=kBtMakeQs().length;return out});
console.log(JSON.stringify(r,null,1),errs);await b.close()})()
