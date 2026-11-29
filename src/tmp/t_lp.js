const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();
for(const u of ['enrolled-agent-exam-prep-app','series-65-exam-prep-app','cdl-permit-test-prep-app','citizenship-test','colorado-permit-practice-test','drivers-license-practice-test']){
 const ctx=await b.newContext({...devices['iPhone 13'],serviceWorkers:'block'});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message.slice(0,120)));
 const beacons=[];await ctx.route('**/solvinglife-seo.linaskerbelis.workers.dev/hit',r=>{try{beacons.push(JSON.parse(r.request().postData()||'{}'))}catch(_){};r.fulfill({status:204})});
 await p.goto('http://localhost:8765/ea-exam-app/company/'+u+'.html',{waitUntil:'load'});await p.waitForTimeout(600);
 await p.screenshot({path:'tmp/lpn_'+u+'.png'});
 const above=await p.evaluate(()=>[...document.querySelectorAll('a,button')].filter(a=>{const r=a.getBoundingClientRect();return r.top<844&&r.bottom>0&&a.offsetParent}).map(a=>(a.textContent||'').trim().slice(0,45)));
 // interact: sample question or start test
 const sq=p.locator('.sq button').first();if(await sq.count()){await sq.click();}
 else{const st=p.locator('button',{hasText:/Start/}).first();if(await st.count())await st.click()}
 await p.waitForTimeout(500);
 console.log(u,'| errs:',errs.length?errs.join(';'):'none','| above fold:',JSON.stringify(above.slice(-4)),'| events:',beacons.filter(x=>x.e).map(x=>x.e+':'+x.l).join(','));
 await ctx.close()}
await b.close()})()
