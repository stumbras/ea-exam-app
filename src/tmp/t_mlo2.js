const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await (await b.newContext({viewport:{width:390,height:844},isMobile:true,serviceWorkers:'block'})).newPage();
await p.goto('http://localhost:8765/ea-exam-app/?mlo',{waitUntil:'load'});await p.waitForTimeout(1800);
console.log(await p.evaluate(()=>({kids:acKids(),state:acState(),on:typeof AC_ON!=="undefined"?AC_ON:null})));await b.close()})()
