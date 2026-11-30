const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();
await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(2500);
console.log(await p.evaluate(()=>[1,2,3,4].map(()=>kBtPlain(kBtFun("cnt")).e).join("\n")));
await p.evaluate(()=>kBtOpen());await p.screenshot({path:'tmp/bt_menu3.png',fullPage:true});await b.close()})()
