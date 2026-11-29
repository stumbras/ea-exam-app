const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();
for(const [file,k] of [['cdl.html','cdl'],['cit.html','cit'],['drive.html','drive']]){
 const ctx=await b.newContext({viewport:{width:390,height:844},deviceScaleFactor:2,isMobile:true,hasTouch:true,serviceWorkers:'block'});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message.slice(0,160)));
 await p.goto('http://localhost:8765/ea-exam-app/'+file+'?'+k,{waitUntil:'load'});await p.waitForTimeout(1500);
 const badge=await p.evaluate(()=>{const b=document.getElementById('acbadge');return b?b.textContent:'(no badge)'});
 await p.evaluate(()=>{view='home';render()});await p.waitForTimeout(300);
 await p.locator('button',{hasText:/Mock exam|Practice test|Mock test/}).first().click();await p.waitForTimeout(500);
 // answer every question with the first option, then submit
 for(let i=0;i<40;i++){const o=p.locator('.opt, button.opt, [data-opt], .choice').first();if(!(await o.count()))break;await o.click().catch(()=>{});await p.waitForTimeout(80);const nx=p.locator('button',{hasText:/^Next|Next ›|Next question/}).first();if(await nx.count())await nx.click().catch(()=>{});await p.waitForTimeout(60)}
 const sub=p.locator('button',{hasText:/Submit now|Submit|Finish/}).first();if(await sub.count()){await sub.click().catch(()=>{});await p.waitForTimeout(400);const ok=p.locator('button',{hasText:/Yes|Submit|Finish/}).first();if(await ok.count())await ok.click().catch(()=>{});await p.waitForTimeout(800)}
 const res=await p.evaluate(()=>document.body.innerText.replace(/\n+/g,' | '));
 await p.screenshot({path:`tmp/tl2_${k}.jpg`,type:'jpeg',quality:60,fullPage:false});
 console.log(file,'badge="'+badge+'"','| result has score:',/\d+\s*%|\d+ of \d+|score/i.test(res),'| more-from:',/More from Solving Life/.test(res),'| buy links:',(await p.$$eval('a[href*="solvinglifellc.com/product-page"]',a=>a.length)),'| errs:',errs.length?errs.join(' ; '):'none');
 console.log('   ',res.slice(0,300));
 await ctx.close()}
await b.close()})()
