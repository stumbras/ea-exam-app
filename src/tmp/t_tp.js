// Tax Preparer Path stage 1: card, road map, lessons, check-ins, spaced review, forms, practice software, phone and laptop
const {chromium,devices}=require('playwright');(async()=>{const b=await chromium.launch();let ok=0,bad=0;const T=(n,v)=>{v?ok++:(bad++,console.log("FAIL",n))};const errs=[];
for(const [name,opt] of [["phone",{...devices['iPhone 13']}],["laptop",{viewport:{width:1366,height:800}}]]){const c=await b.newContext(opt);const p=await c.newPage();p.on('pageerror',e=>errs.push(name+": "+String(e).slice(0,160)));
  await p.goto('http://localhost:8765/ea-exam-app/');await p.waitForTimeout(2500);
  await p.evaluate(()=>{try{view="start";render()}catch(_){}});await p.waitForTimeout(600);
  T(name+": card on the start screen, above the foundation course",await p.evaluate(()=>{const g=[...document.querySelectorAll("#view .startgrid .startcard")],i=g.findIndex(x=>x.classList.contains("tp")),j=g.findIndex(x=>x.classList.contains("bk"));return i>=0&&j===i+1&&/Tax Preparer Path/.test(g[i].innerText)&&document.querySelectorAll(".startcard.tp").length===1}));
  await p.click(".startcard.tp");await p.waitForTimeout(500);
  const over=()=>p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1);
  T(name+": home shows hero and road map",await p.evaluate(()=>/Tax Preparer Path/.test(document.querySelector(".tphero").innerText)&&document.querySelectorAll(".tpgrid .tpcard").length===7&&document.querySelectorAll(".tpcard.off").length===4));T(name+": home fits",await over());T(name+": the header names this course",await p.evaluate(()=>document.querySelector(".top h1").textContent==="Tax Preparer Path"&&!/exam window/.test(document.querySelector(".top").innerText)));
  T(name+": no vendor name, IRS disclaimer",await p.evaluate(()=>!/OLT|Drake|TaxSlayer|TurboTax/i.test(document.querySelector(".tp").innerText)&&/Not affiliated with or endorsed by the IRS/.test(document.querySelector(".tp").innerText)));
  if(name==="phone")await p.screenshot({path:'tmp/tp_home_phone.jpg',type:'jpeg',quality:78});else await p.screenshot({path:'tmp/tp_home_laptop.jpg',type:'jpeg',quality:78});
  await p.click('[data-tp="go:u1"]');await p.waitForTimeout(300);T(name+": six lessons",await p.evaluate(()=>document.querySelectorAll(".tpgrid .tpcard").length===6));
  await p.click('[data-tp="les:u1b"]');await p.waitForTimeout(300);T(name+": lesson opens on the first card",await p.evaluate(()=>/Do it online/.test(document.querySelector(".tpslide").innerText)));
  if(name==="phone")await p.screenshot({path:'tmp/tp_slide_phone.jpg',type:'jpeg',quality:78});
  let seen="";for(let i=0;i<6;i++){seen+=await p.evaluate(()=>document.querySelector(".tpslide")?document.querySelector(".tpslide").innerText:"");T(name+": slide "+i+" fits",await over());await p.click('[data-tp="next"]');await p.waitForTimeout(150)}
  T(name+": PTIN facts are on the cards",/\$18\.75/.test(seen)&&/December 31/.test(seen)&&/15 minutes/.test(seen)&&/Form W-12/.test(seen));
  T(name+": check-in appears",await p.evaluate(()=>/Check-in 1 of 3/.test(document.querySelector(".tpq").innerText)&&document.querySelectorAll(".tpa").length===3));
  T(name+": buttons at least 44 px",await p.evaluate(()=>[...document.querySelectorAll(".tp button")].every(x=>x.getBoundingClientRect().height>=44)));
  // answer first one wrong, the rest right
  await p.evaluate(()=>{const w=[...document.querySelectorAll(".tpa")].find(x=>x.dataset.tp!=="ans:0");w.click()});await p.waitForTimeout(200);
  T(name+": wrong answer is explained and the right one is shown",await p.evaluate(()=>/Not quite/.test(document.querySelector(".tpwhy").innerText)&&!!document.querySelector(".tpa.right")&&!!document.querySelector(".tpa.wrong")));
  if(name==="phone")await p.screenshot({path:'tmp/tp_check_phone.jpg',type:'jpeg',quality:78});
  await p.click('[data-tp="qnext"]');await p.waitForTimeout(150);for(let i=0;i<2;i++){await p.click('[data-tp="ans:0"]');await p.waitForTimeout(150);await p.click('[data-tp="qnext"]');await p.waitForTimeout(150)}
  T(name+": lesson finishes, shows sources and the real form",await p.evaluate(()=>/Lesson done/.test(document.querySelector(".tp").innerText)&&!!document.querySelector('.tpsrc a[href^="https://www.irs.gov/"]')&&!!document.querySelector('[data-tp="form:fw12"]')));
  T(name+": progress saved",await p.evaluate(()=>!!S.set.tp.done.u1b&&Object.keys(S.set.tp.rev).length===3));
  await p.click('[data-tp="form:fw12"]');await p.waitForTimeout(1500);T(name+": the real Form W-12 opens",await p.evaluate(()=>view==="form"&&/W-12/.test(document.getElementById("view").innerText)));
  await p.evaluate(()=>{formBack();});await p.waitForTimeout(500);T(name+": back from the form returns to the course",await p.evaluate(()=>view==="tp"&&!!document.querySelector(".tp")));
  T(name+": a missed question comes back in minutes, a right one in days",await p.evaluate(()=>{const r=Object.values(S.set.tp.rev),now=Date.now();return r.filter(x=>x.due-now<36e5).length===1&&r.filter(x=>x.due-now>2*864e5).length===2}));await p.evaluate(()=>{Object.values(S.set.tp.rev).forEach(x=>{if(x.b===0)x.due=Date.now()-1});tpClick("home")});await p.waitForTimeout(200);T(name+": the missed question is ready to review",await p.evaluate(()=>/1 question ready to review/.test(document.querySelector(".tp").innerText)));
  await p.click('[data-tp="review"]');await p.waitForTimeout(200);await p.click('[data-tp="rans:0"]');await p.waitForTimeout(150);await p.click('[data-tp="rnext"]');await p.waitForTimeout(150);T(name+": review completes",await p.evaluate(()=>/Review done/.test(document.querySelector(".tp").innerText)));
  await p.evaluate(()=>tpClick("go:ret"));await p.waitForTimeout(200);T(name+": first return page",await p.evaluate(()=>/Client intake/.test(document.querySelector(".tp").innerText)&&document.querySelectorAll(".tpchk").length===11));T(name+": first return fits",await over());
  await p.click('.tpchk input');T(name+": checklist saves",await p.evaluate(()=>S.set.tp.chk[0]===1));
  await p.click('[data-tp="sim"]');await p.waitForTimeout(900);T(name+": practice tax software opens",await p.evaluate(()=>view==="taxsim"&&/Client|Return/i.test(document.getElementById("view").innerText)));
  await p.evaluate(()=>{const x=document.querySelector('[data-nav="back"]');if(x)x.click()});await p.waitForTimeout(600);T(name+": Back from the software returns to the course",await p.evaluate(()=>view==="tp"&&/Your first return/.test(document.querySelector(".tp").innerText)));
  await p.evaluate(()=>tpClick("go:forms"));await p.waitForTimeout(200);T(name+": forms list",await p.evaluate(()=>document.querySelectorAll(".tpform").length>=10));
  await p.evaluate(()=>{const x=document.querySelector('[data-sec="start"]');if(x)x.click()});await p.waitForTimeout(500);T(name+": the header goes back to normal outside the course",await p.evaluate(()=>document.querySelector(".top h1").textContent!=="Tax Preparer Path"));T(name+": Sections returns to the start screen with progress",await p.evaluate(()=>view==="start"&&/17% of unit 1/.test(document.querySelector(".startcard.tp").innerText)));
  await p.reload();await p.waitForTimeout(2500);T(name+": progress survives reload",await p.evaluate(()=>!!(S.set.tp&&S.set.tp.done.u1b)));
  await c.close()}
T("no page errors",errs.length===0);if(errs.length)console.log(errs.slice(0,4));console.log(`tp: ${ok} passed, ${bad} failed`);await b.close();process.exit(bad?1:0)})()
