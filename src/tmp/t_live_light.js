const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();
for(const [s,k] of [['citizenship/','cit'],['driving/','drive'],['motorcycle/','moto'],['cdl/','cdl']]){
 const ctx=await b.newContext({...devices['iPhone 13']});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message.slice(0,120)));let bytes=0;p.on('response',async r=>{try{if(r.url().includes('study.solvinglifewith.com')){const h=await r.headerValue('content-length');if(h)bytes+=+h}}catch(_){}});
 const t0=Date.now();await p.goto('https://study.solvinglifewith.com/'+s+'?utm_source=qa',{waitUntil:'load'});await p.waitForURL(/-app\?/,{timeout:20000}).catch(()=>{});await p.waitForLoadState('load');const lt=Date.now()-t0;await p.waitForTimeout(1500);
 const info=await p.evaluate(()=>({url:location.pathname+location.search,part:typeof part!=='undefined'?part:null,title:document.title,kids:typeof kAC}));
 await p.evaluate(()=>{view='home';render()});await p.waitForTimeout(300);const mock=p.locator('button',{hasText:/Mock exam|Practice test|Mock test/}).first();let m='';if(await mock.count()){await mock.click();await p.waitForTimeout(500);m=await p.evaluate(()=>(document.body.innerText.match(/Question 1 of \d+/)||['no Q1'])[0])}
 console.log(s.padEnd(12),JSON.stringify(info),'load+redirect',lt+'ms',m,'errs:',errs.length?errs.join(';'):'none');await ctx.close()}
await b.close()})()
