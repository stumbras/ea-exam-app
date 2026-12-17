// Circuit Lab endless levels (Dec 16 2026): open levels 1, 6, 15, 30 at phone size, solve each from the known answer by tapping, check no errors.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await (await b.newContext({viewport:{width:390,height:844},deviceScaleFactor:2,userAgent:'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36'})).newPage();
const errs=[];p.on('pageerror',e=>errs.push('PE '+e.message.slice(0,200)));
await p.goto('http://localhost:8765/ea-exam-app/?kids');await p.waitForTimeout(1500);
await p.evaluate(()=>{const k=KS();k.setup=1;k.name="QA Fake";k.sound=false;k.guided=false;persist();const J=kJobsK();J.circ=J.circ||{};J.circ.lv=29;persist()});
let res=[];
for(const lv of [0,5,14,29]){
  const r=await p.evaluate(async(lv)=>{kCirNew(lv);render();const X=KV.X;const sol=lv<KCIR.length?KCIR[lv].map(r=>[...r].map(c=>KCIRT[c]?KCIRT[c][1]:0)):kCirGen(lv).map(r=>r.map(t=>t?t[1]:0));
    const head=document.querySelector('.ksmall').innerText;let taps=0;
    for(let y=0;y<X.g.length;y++)for(let x=0;x<X.g[0].length;x++){const t=X.g[y][x];if(!t||t[0]==="B"||!kCirOnLoop(X.g,sol,y,x))continue;let need=t[0]==="L"?(sol[y][x]-t[1]+4)%4:(sol[y][x]-t[1]+4)%2;
      while(need-->0&&!KV.X.done){document.querySelector(`.kcirt[data-x="${y},${x}"]`).click();taps++}}
    const W=X.g[0].length;const grid=document.querySelector('.kcir').getBoundingClientRect();
    return {lv:lv+1,head,done:KV.X.done,lim:X.lim,par:X.par,taps,size:W+'x'+X.g.length,gridW:Math.round(grid.width),end:KV.X.end||'',next:[...document.querySelectorAll('button')].map(b=>b.innerText).find(t=>/Next circuit/.test(t))||''}},lv);
  res.push(r);await p.screenshot({path:`/tmp/circ${lv+1}.jpg`,type:'jpeg',quality:60});}
// one level unsolved to show the board with a limit
await p.evaluate(()=>{kCirNew(29);render()});await p.screenshot({path:'/tmp/circ30board.jpg',type:'jpeg',quality:60});
const J=await p.evaluate(()=>kJobsK().circ);
console.log(JSON.stringify(res,null,1));console.log('saved level',J.lv,'errors',errs.length,errs.join(' | '));await b.close()})();
