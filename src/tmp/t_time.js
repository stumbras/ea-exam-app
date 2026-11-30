const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
await p.goto('http://localhost:8765/ea-exam-app/?study');await p.waitForTimeout(2000);
await p.evaluate(()=>localStorage.setItem('slTime',JSON.stringify({g:{s:{t:3*3600+1250,d:{}},k:{t:600,d:{}}},a:{}})));
for(let i=0;i<4;i++){await p.mouse.click(50,400);await p.waitForTimeout(5200)}
await p.evaluate(()=>{dispatchEvent(new Event('pagehide'))});
console.log('stats',JSON.stringify(await p.evaluate(()=>slTimeStats())));
await p.evaluate(()=>{view='start';render()});await p.waitForTimeout(500);console.log('start:',await p.evaluate(()=>(document.getElementById('sltime')||{innerText:'NONE'}).innerText.replace(/\n+/g,' | ')));
await p.evaluate(()=>{part=1;view='home';render()});await p.waitForTimeout(500);console.log('home:',await p.evaluate(()=>(document.getElementById('sltime')||{innerText:'NONE'}).innerText.replace(/\n+/g,' | ')));
await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(2000);await p.evaluate(()=>{const k=KS();k.name='T';k.setup=true;persist();KV={scr:'home'};render()});await p.waitForTimeout(500);
console.log('kids:',await p.evaluate(()=>(document.getElementById('sltime')||{innerText:'NONE'}).innerText.replace(/\n+/g,' | ')));
await p.evaluate(()=>{KV={scr:'learn'};render()});await p.waitForTimeout(400);console.log('learn has math:',await p.evaluate(()=>document.body.innerText.match(/Step by Step/g)));
await p.evaluate(()=>{KV={scr:'learn',ltr:'malg'};render()});await p.waitForTimeout(300);console.log('malg list:',(await p.innerText('.kids')).replace(/\n+/g,' | ').slice(0,260));
await p.click('[data-klesson="malg:0"]');await p.waitForTimeout(300);console.log('card1:',(await p.innerText('.klcard')).replace(/\n+/g,' | ').slice(0,200));
for(let i=0;i<4;i++){await p.click('[data-k="lnext"]');await p.waitForTimeout(200)}console.log('quiz:',(await p.innerText('.klcard')).replace(/\n+/g,' | ').slice(0,160));
console.log('errors',errs.length,errs.slice(0,3));await b.close()})()
