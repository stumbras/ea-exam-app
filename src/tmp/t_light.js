// Tests the light single-app pages against the full page: same app, no page errors, practice + mock test work, answers can be chosen.
const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();let bad=0;
for(const [file,k] of [['cit-app.html','cit'],['drive-app.html','drive'],['moto-app.html','moto'],['cdl-app.html','cdl'],['','cit'],['','cdl']]){
 for(const mob of [true,false]){
 const ctx=await b.newContext(mob?{viewport:{width:390,height:844},deviceScaleFactor:2,isMobile:true,hasTouch:true,serviceWorkers:'block'}:{viewport:{width:1366,height:800},serviceWorkers:'block'});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message.slice(0,160)));p.on('console',m=>{if(m.type()==='error'&&!/Failed to load resource|ERR_|net::/.test(m.text()))errs.push('console: '+m.text().slice(0,140))});
 const t0=Date.now();await p.goto('http://localhost:8765/ea-exam-app/'+file+'?'+k,{waitUntil:'load'});const lt=Date.now()-t0;await p.waitForTimeout(1500);
 const info=await p.evaluate(()=>{const P=typeof PARTS!=='undefined'?PARTS:null;let n=0;try{n=(typeof QS!=='undefined'?QS:(typeof Q_ALL!=='undefined'?Q_ALL:[])).length}catch(_){};return {part:typeof part!=='undefined'?part:null,view:typeof view!=='undefined'?view:null,title:document.title,txt:document.body.innerText.slice(0,120).replace(/\n+/g,' | ')}});
 let flow='';
 try{const tap=p.getByText(/Tap here|Start|Learn \d+ new facts|Practice/).first();if(await tap.count()){await tap.click({timeout:4000});await p.waitForTimeout(700)}
   const opt=p.locator('.opt, button.opt, [data-opt], .choice').first();if(await opt.count()){await opt.click({timeout:3000});await p.waitForTimeout(500);flow+='answered;'}
   await p.evaluate(()=>{view='home';render()});await p.waitForTimeout(300);
   const mock=p.locator('button',{hasText:/Mock exam|Practice test|Mock test/}).first();if(await mock.count()){await mock.click({timeout:3000});await p.waitForTimeout(600);flow+='mock:'+(await p.evaluate(()=>(document.body.innerText.match(/Question 1 of \d+/)||['no Q1'])[0]))}
 }catch(e){flow+='FLOWERR '+String(e).slice(0,100)}
 await p.screenshot({path:`tmp/tl_${(file||'index').replace('.html','')}_${k}_${mob?'m':'d'}.jpg`,type:'jpeg',quality:60});
 if(errs.length)bad++;
 console.log((file||'index.html').padEnd(11),k.padEnd(6),mob?'mobile ':'desktop',`load=${lt}ms part=${info.part} view=${info.view} title="${info.title}"`,flow,'| errs:',errs.length?errs.slice(0,3).join(' ; '):'none');
 await ctx.close()}}
console.log('pages with errors:',bad);await b.close()})()
