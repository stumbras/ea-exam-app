const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));p.on('console',m=>{if(m.type()==='error')errs.push('console '+m.text().slice(0,150))});
await p.addInitScript(()=>{const mm=window.matchMedia.bind(window);window.matchMedia=q=>/standalone/.test(q)?{matches:true,addEventListener(){},addListener(){}}:mm(q)});
await p.goto(process.argv[2]+'?study');await p.waitForTimeout(3000);
const els=await p.evaluate(()=>[...document.querySelectorAll('a,button,[data-nav],[data-v],[data-go]')].filter(e=>/kid|genius/i.test(e.outerHTML)).map(e=>e.outerHTML.slice(0,200)));console.log(els.join('\n'));
const h=await p.$('[data-v="kids"],[data-nav="kids"],a[href*="kids"],button:has-text("Kids")');if(h){await h.click();await p.waitForTimeout(3000);console.log('after url',p.url(),'view',await p.evaluate(()=>typeof view!=='undefined'?view:'?'),await p.evaluate(()=>document.body.innerText.slice(0,200).replace(/\n+/g,' | ')))}
console.log('errors',errs.slice(0,5));await b.close()})()
