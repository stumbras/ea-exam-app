const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const errs=[];const U='http://localhost:8765/ea-exam-app/';
async function run(name,dev,launch,then,standalone){const c=await b.newContext({...devices[dev]});const p=await c.newPage();p.on('pageerror',e=>errs.push(String(e)));
 if(standalone)await p.addInitScript(()=>{const mm=window.matchMedia.bind(window);window.matchMedia=q=>/standalone/.test(q)?{matches:true,addEventListener(){},addListener(){}}:mm(q)});
 await p.goto(U+launch);await p.waitForTimeout(1500);if(then){await p.evaluate(then);await p.waitForTimeout(800)}
 await p.evaluate(()=>{const k=KS();k.name='T';k.setup=true;persist();if(typeof KV!=='undefined'){KV={scr:'home'};view='kids';render()}});await p.waitForTimeout(700);
 const r=await p.evaluate(()=>({launch:sessionStorage.getItem('slLaunch'),man:document.querySelector('link[rel=manifest]').getAttribute('href'),card:(document.getElementById('kinst')||{innerText:'(no card)'}).innerText.replace(/\n+/g,' | ').slice(0,150),a:[...document.querySelectorAll('#kinst a')].map(x=>x.getAttribute('href'))}));console.log(name,JSON.stringify(r));await c.close()}
await run('iPhone Safari kids','iPhone 13','?kids');
await run('iPhone study app -> kids','iPhone 13','?study',()=>{location.href='./?kids'},true);
await run('iPhone kids app','iPhone 13','?kids',null,true);
await run('Android study app -> kids','Pixel 7','?study',()=>{location.href='./?kids'},true);
console.log('errors',errs.length,errs.slice(0,3));await b.close()})()
