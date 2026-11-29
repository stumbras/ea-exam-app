// Live check: landing page beacon events reach the SEO worker (label qa-live, removed afterwards).
const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const ctx=await b.newContext({...devices['iPhone 13']});const p=await ctx.newPage();
const sent=[];p.on('request',r=>{if(r.url().includes('solvinglife-seo')&&r.method()==='POST')sent.push(r.postData())});
await p.goto('https://solvinglifewith.com/cdl-permit-test-prep-app?utm_source=qa',{waitUntil:'load'});await p.waitForTimeout(1500);
await p.locator('.sq button').first().click();await p.waitForTimeout(800);
const ev=await p.evaluate(()=>typeof window.slEv);
console.log('slEv',ev,'beacons',sent.length,sent.map(s=>{try{const j=JSON.parse(s);return (j.e||'view')+':'+(j.l||j.p)}catch(_){return '?'}}).join(' '));await b.close()})()
