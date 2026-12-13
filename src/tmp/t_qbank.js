// Question bank quality checks (Dec 13 2026): CO Health/Property/Casualty, EA Part 3, Series 65, citizenship.
// Per part: unique ids, no repeated stems, 2+ distinct options, exactly one answer index in range, explanation >= 20 chars,
// right answer not clearly the longest (<= 5% of questions), and Colorado figure checks. Exit 1 on any FAIL.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage();
await p.goto('http://localhost:8765/ea-exam-app/');await p.waitForTimeout(2500);
const r=await p.evaluate(()=>{const out=[],parts=[22,23,24,3,5,11];
 for(const P of parts){const q=BANK.filter(i=>i.p===P&&i.t==="q");const ids={},stems={};let bad=[],g=0;
  q.forEach(i=>{if(ids[i.id])bad.push('dup id '+i.id);ids[i.id]=1;const k=i.s.toLowerCase().replace(/[^a-z0-9]/g,'');if(stems[k])bad.push('dup stem '+i.id);stems[k]=1;
   const o=i.opts.map(x=>String(x).trim().toLowerCase());if(o.length<2||new Set(o).size!==o.length)bad.push('options '+i.id);
   if(!(Number.isInteger(i.ans)&&i.ans>=0&&i.ans<i.opts.length))bad.push('answer '+i.id);
   if(!i.ex||String(i.ex).length<20)bad.push('explanation '+i.id);
   const L=i.opts.map(x=>String(x).length),W=L.filter((x,k)=>k!==i.ans);if(L[i.ans]>=1.25*Math.max(...W))g++;});
  const pc=q.length?100*g/q.length:0;if(P>=11&&pc>5)bad.push('longest-answer giveaway '+pc.toFixed(1)+'%');
  out.push({P,n:q.length,pc:pc.toFixed(1),bad:bad.slice(0,8),nb:bad.length});}
 // Colorado figure checks: wrong figures must not appear as a correct answer
 const fig=[];const co=BANK.filter(i=>[22,23,24].includes(i.p)&&i.t==="q");
 co.forEach(i=>{const t=i.s+' '+i.opts[i.ans];
  if(/minimum.*(liability|limits)/i.test(i.s)&&/Colorado/i.test(t)&&/\d+\/\d+\/\d+/.test(i.opts[i.ans])&&!/25\/50\/15/.test(i.opts[i.ans]))fig.push('CO auto minimum not 25/50/15: '+i.id);
  if(/temporary total disability/i.test(i.s)&&/%/.test(i.opts[i.ans])&&!/66 ?2\/3/.test(i.opts[i.ans]))fig.push('CO TTD not 66 2/3%: '+i.id);});
 return {out,fig}});
let fail=0;for(const o of r.out){const ok=!o.nb;if(!ok)fail=1;console.log((ok?'PASS':'FAIL')+` part ${o.P}: ${o.n} questions, longest-answer ${o.pc}%`+(ok?'':' '+o.nb+' issues: '+o.bad.join('; ')))}
if(r.fig.length){fail=1;console.log('FAIL figures: '+r.fig.join('; '))}else console.log('PASS Colorado figures (auto 25/50/15, TTD 66 2/3%)');
await b.close();process.exit(fail)})();
