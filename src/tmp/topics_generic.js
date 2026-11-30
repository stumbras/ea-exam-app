const { chromium } = require('playwright'); const part=+process.argv[2]; const T=require('./'+process.argv[3]);
(async()=>{const b=await chromium.launch();const p=await b.newPage();await p.goto('http://localhost:8765/ea-exam-app/?utm_source=qa',{waitUntil:'load'});await p.waitForTimeout(4000);
const items=await p.evaluate(part=>BANK.filter(x=>x.p===part&&x.t==='q').map(x=>[x.s,x.opts.join(' | '),x.ex].join(' || ')),part);
const r=Object.entries(T).map(([k,re])=>[items.filter(t=>re.test(t)).length,k]).sort((a,b)=>a[0]-b[0]);console.log('n',items.length);console.log(r.slice(0,+process.argv[4]||20).map(x=>x[0]+' '+x[1]).join('\n'));await b.close()})();
