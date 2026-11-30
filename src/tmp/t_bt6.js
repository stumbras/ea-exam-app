const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();const c=await b.newContext({...devices['iPhone 13']});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(String(e)));
await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(2500);
const r=await p.evaluate(()=>{const out={bad:[]};for(let rep=0;rep<40;rep++)for(const m of KBT_MODES.filter(m=>m.fun)){const qs=kBtMakeQs(m.k,"mine");const nf=qs.filter(q=>/^\d+ [+−×] \d+ = \?$/.test(q.q)).length;const ok=qs.length===m.N&&nf===0&&qs.every(q=>q.q.length<=300&&q.e.length<=60&&q.o.length===4&&new Set(q.o).size===4&&q.a>=0&&q.o.every(x=>x.length<=120));if(!ok)out.bad.push(m.k+" n="+qs.length+" fallback="+nf+" maxe="+Math.max(...qs.map(q=>q.e.length)))}
 out.badN=out.bad.length;out.bad=[...new Set(out.bad)].slice(0,8);out.s=KBT_MODES.filter(m=>m.fun).map(m=>{const q=kBtMakeQs(m.k,"mine")[0];return m.k+": "+q.q+" ["+q.e+"] "+q.o.join(" / ")+" => "+q.o[q.a]});return out});
console.log(JSON.stringify(r,null,1));
await p.evaluate(()=>kBtOpen());await p.click('[data-bt="m:cnt"]');await p.screenshot({path:'tmp/bt_menu3.png',fullPage:true});await p.click('[data-bt="w:pass"]');await p.click('[data-bt="new"]');await p.click('[data-bt="lgo"]');await p.screenshot({path:'tmp/bt_cnt.png'});
console.log('errors',errs.length,errs.slice(0,3));await b.close()})()
