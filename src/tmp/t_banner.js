const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  for (const [lab,ts] of [['now',null],['dec10',Date.UTC(2026,11,10)],['jan2',Date.UTC(2027,0,2)]]) {
    const p = await b.newPage({ viewport:{width:390,height:700} });
    if (ts) await p.addInitScript(t=>{ Date.now=()=>t; }, ts);
    const errs=[]; p.on('pageerror',e=>errs.push(String(e)));
    await p.goto('file:///home/claude/ea-app/pwa/company/index.html?utm_source=qa'); await p.waitForTimeout(400);
    console.log(lab, await p.evaluate(()=>{const f=document.getElementById('freeweek');return f?f.textContent.trim().slice(0,70):'(removed)'}), errs.length);
    await p.close();
  }
  await b.close();
})();
