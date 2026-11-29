// Service worker check: a light page is cached under its own key, reload and offline reload stay light; the full app is not downloaded.
const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const ctx=await b.newContext({viewport:{width:390,height:844}});const p=await ctx.newPage();
 const big=[];p.on('response',r=>{const u=r.url();if(/\/ea-exam-app\/(\?|$)/.test(u))big.push('FULL '+u)});
 ctx.on('request',r=>{const u=r.url();if(/\/ea-exam-app\/(\?.*)?$/.test(u))big.push('REQ-FULL '+u)});
 await p.goto('http://localhost:8765/ea-exam-app/cit-app.html?cit',{waitUntil:'load'});await p.waitForTimeout(4000);
 const ctrl1=await p.evaluate(()=>!!navigator.serviceWorker.controller);
 const keys=await p.evaluate(async()=>{const c=await caches.open('ea-app-v1');return (await c.keys()).map(r=>r.url.replace(location.origin,''))});
 await p.reload({waitUntil:'load'});await p.waitForTimeout(1500);
 const light1=await p.evaluate(()=>({kids:typeof kAC,len:document.documentElement.outerHTML.length,part}));
 await ctx.setOffline(true);await p.reload({waitUntil:'load'}).catch(e=>console.log('offline reload err',String(e).slice(0,80)));await p.waitForTimeout(1500);
 const light2=await p.evaluate(()=>({kids:typeof kAC,len:document.documentElement.outerHTML.length,part:typeof part!=='undefined'?part:null})).catch(e=>'ERR '+e);
 console.log('controlled after first load:',ctrl1);console.log('cache keys:',keys.join(' '));console.log('reload online:',JSON.stringify(light1));console.log('reload offline:',JSON.stringify(light2));console.log('full app requests:',big.length?big.join(' '):'none');
 await b.close()})()
