const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();
for(const t of [0,1796626800000+60000]){const p=await b.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));if(t)await p.addInitScript(`Date.now=()=>${t}`);
await p.goto('http://localhost:8765/ea-exam-app/company/enrolled-agent-exam-prep-app.html');await p.waitForTimeout(800);
const r=await p.evaluate(()=>({fw:document.getElementById('fw').textContent.slice(0,60),q:document.getElementById('fq0').textContent.slice(0,70)}));console.log(t?'after':'now',JSON.stringify(r),errs);await p.close()}await b.close()})()
