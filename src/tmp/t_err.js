const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const sent=[];
await p.route('**/hit',r=>{try{sent.push(r.request().postData())}catch(_){}r.fulfill({status:204})});
await p.goto('http://localhost:8765/ea-exam-app/?study');await p.waitForTimeout(2000);await p.evaluate(()=>{window.slBot=false;for(let i=0;i<5;i++)setTimeout(()=>{throw new Error('boom test '+i)},10*i)});await p.waitForTimeout(1500);
console.log(sent.filter(x=>/"e":"err"/.test(x||'')).map(x=>x.slice(0,160)));await b.close()})()
