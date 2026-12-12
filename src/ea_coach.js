/* ---------- EA COACH (Dec 8 2026): study plan, readiness and a daily plan for EA Parts 1-3.
   Everything on the card is worked out on the device from the same engine as the readiness figure (xaAll), so it works
   offline and costs nothing. "Ask the AI coach" is the one online part: it sends anonymous figures only (part, readiness,
   days left, weakest topics, counts; no name, email or id) through the existing tutor endpoint (tutor_ui.js, sync/tutor.js),
   so it shares the tutor's sign-in, daily limit and monthly cost cap. If the AI is unavailable the card still works.
   Saved state: S.set.coach = {d1,d2,d3: exam date "YYYY-MM-DD" per part}. Nothing else is stored. ---------- */
let coOpen=false,coAi="",coBusy=false;
function coOn(){try{return part>=1&&part<=3&&!!XPU[part]&&!PARTS[part].bk}catch(_){return false}}
function coSet(){S.set.coach=S.set.coach||{};return S.set.coach}
function coDayNo(s){const m=/^(\d{4})-(\d{2})-(\d{2})$/.exec(s||"");return m?Math.floor(Date.UTC(+m[1],+m[2]-1,+m[3])/864e5):null}
function coDaysLeft(){const n=coDayNo(coSet()["d"+part]);return n==null?null:n-today()}
function coFmt(dayNo){return new Date(dayNo*864e5).toLocaleDateString("en-US",{month:"short",day:"numeric",timeZone:"UTC"})}
function coRecent(){let sum=0,days=0;const t=today();for(let k=0;k<=7;k++){const v=(S.days||{})[t-k];if(v&&v[0]){sum+=v[0];days++}}return days?Math.round(sum/days):0}
function coToday(){const v=(S.days||{})[today()];return v&&v[0]||0}
/* The figures behind the plan. left = answers still needed: every exam-type question not yet seen, each miss twice
   (once to fix it, once to confirm), and every fact that is due. The last days before the exam are kept for mocks. */
function coStats(){const A=xaAll(),unseen=xaUnseen().filter(i=>i.p==part).length,miss=missedPool(part,"all").length,due=dueList(part,"all").length;
  const left=unseen+miss*2+due,days=coDaysLeft(),mockDays=days==null?0:days>=21?5:days>=10?3:days>=4?1:0;
  const studyDays=days==null?null:Math.max(1,days-mockDays);
  let per=days==null?Math.min(60,Math.max(20,Math.ceil(left/45))):Math.ceil(left/studyDays);per=Math.max(10,per);
  const weak=A.D.filter(x=>x.p!=null).slice().sort((a,b)=>a.p-b.p),fresh=A.D.filter(x=>!x.n);
  return{A,unseen,miss,due,left,days,mockDays,studyDays,per,weak,fresh,recent:coRecent(),done:coToday()}}
/* Today's steps, in the order that keeps old material alive first, then fixes, then the weakest topic, then new questions. */
function coSteps(C){const out=[];let room=C.per;
  if(C.due>=5){const n=Math.min(C.due,Math.max(10,Math.round(C.per*0.25)));out.push({t:`Review ${n} facts that are due`,why:"So what you learned stays learned.",run:{mode:"easy",filt:"all"}});room-=n}
  if(C.miss>=3){const n=Math.min(C.miss,10);out.push({t:`Fix ${n} of your ${C.miss} misses`,why:"Questions you got wrong and have not answered right yet.",run:{mode:"missed",filt:"all"}});room-=n}
  const T=C.fresh[0]||C.A.top||C.weak[0];
  if(T){out.push({t:`Topic focus: ${T.name}`,why:C.fresh[0]?"Not started yet. It counts for "+T.w+"% of the exam.":T.p!=null?`Your weakest gain area, now about ${Math.round(T.p*100)}%.`:"Biggest gain for your score.",run:{mode:"exam",filt:String(T.d)}});room-=10}
  const sets=Math.max(1,Math.min(6,Math.ceil(Math.max(0,room)/10)));
  out.push({t:sets>1?`${sets} Quick 10 sets`:"One Quick 10 set",why:"New exam-type questions, mixed across all topics.",quick:1});
  if(C.days!=null&&C.days<=C.mockDays&&C.days>=0)out.unshift({t:"Full mock exam",why:"You are in the final days. Sit a timed mock, then fix what it shows.",run:{mock:1}});
  return out}
function coPhases(C){if(C.days==null||C.days<0)return[];const t=today(),end=t+C.days,P=[];
  const learnEnd=Math.max(t,end-C.mockDays-Math.max(1,Math.round((C.studyDays||1)*0.25)));
  if(C.unseen>0&&learnEnd>t)P.push([`Now to ${coFmt(learnEnd)}`,`Cover new material: about ${C.per} answers a day until every question has been seen once.`]);
  if(end-C.mockDays>learnEnd)P.push([`${coFmt(learnEnd)} to ${coFmt(end-C.mockDays)}`,"Fix weak topics and misses until each topic forecast is 75% or more."]);
  if(C.mockDays)P.push([`${coFmt(end-C.mockDays)} to ${coFmt(end)}`,`Final ${C.mockDays} day${C.mockDays>1?"s":""}: timed mock exams and review only. No new material.`]);
  P.push([coFmt(end),"Exam day. Aim to walk in with a forecast of 78% or more."]);return P}
function coVerdict(C){const p=C.A.p;if(p==null)return"Take the diagnostic or a Quick 10 first, so the coach has a number to plan from.";
  const pc=Math.round(p*100);
  if(C.days==null)return pc>=78?`Forecast ${pc}%. You look ready. Pick an exam date and the coach will plan the final stretch.`:`Forecast ${pc}%. Pick an exam date and the coach will turn the rest into a day-by-day plan.`;
  if(C.days<0)return"That exam date has passed. Set a new date to get a fresh plan.";
  if(C.days===0)return"Exam day. No new material today. Read your notes on your weakest topic, then rest.";
  const onPace=C.recent>=C.per*0.85;
  return `${C.days} day${C.days===1?"":"s"} to the exam. Forecast ${pc}%, goal 78%. You need about ${C.per} answers a day; your recent pace is ${C.recent||0}. ${onPace?"You are on pace.":C.recent?"You are behind pace: add one more session a day or move the date.":"Start today to stay on plan."}`}
function coBar(p){const pc=p==null?0:Math.round(p*100),c=p==null?"#94a3b8":p>=0.75?"#16a34a":p>=0.6?"#F4B740":"#dc2626";
  return `<span style="display:block;height:8px;border-radius:6px;background:rgba(148,163,184,.25);overflow:hidden"><i style="display:block;height:100%;width:${pc}%;background:${c}"></i></span>`}
function coachHtml(){try{if(!coOn())return"";const e=esc,C=coStats(),steps=coSteps(C),pct=Math.min(100,Math.round(100*C.done/C.per));
  const head=`<button class="cohead" data-co="toggle" aria-expanded="${coOpen}"><span class="co1">AI COACH · ${e(PARTS[part].name||("Part "+part)).toUpperCase()}<em>${coOpen?"Close":"My plan"} ›</em></span>
    <span class="co2"><b>Today: ${C.done} of ${C.per} answers</b>${C.days!=null&&C.days>=0?` · ${C.days} day${C.days===1?"":"s"} to exam`:" · no exam date yet"}</span>
    <span style="display:block;height:8px;border-radius:6px;background:rgba(148,163,184,.25);overflow:hidden"><i style="display:block;height:100%;width:${pct}%;background:#0E7C66"></i></span></button>`;
  if(!coOpen)return `<div class="cocard" id="cocard">${coCss()}${head}<div class="coq"><button class="btn small pri" data-co="ai">Ask the AI coach</button><span class="small muted">What to study today, from your own results.</span></div></div>`;
  const ph=coPhases(C);
  return `<div class="cocard open" id="cocard">${coCss()}${head}
  <div class="cobody">
    <p class="cov">${e(coVerdict(C))}</p>
    <label class="codate">Exam date for this part <input type="date" id="codate" value="${e(coSet()["d"+part]||"")}" aria-label="Exam date"></label>
    <h3>Today's plan</h3>
    <ol class="costeps">${steps.map((s,i)=>`<li><button class="btn small ${i===0?"pri":""}" data-co="run" data-i="${i}">${e(s.t)} ›</button><span class="small muted">${e(s.why)}</span></li>`).join("")}</ol>
    <h3>Readiness by topic</h3>
    <div class="cotopics">${C.A.D.map(x=>`<div><span class="small">${e(x.name)} <b>${x.p==null||!x.n?"not started":Math.round(x.p*100)+"%"}</b> <span class="muted">· ${x.w}% of exam</span></span>${coBar(x.n?x.p:null)}</div>`).join("")}</div>
    <p class="small muted">Left to cover: ${C.unseen} new question${C.unseen===1?"":"s"}, ${C.miss} miss${C.miss===1?"":"es"}, ${C.due} due fact${C.due===1?"":"s"}.</p>
    ${ph.length?`<h3>Study plan</h3><ol class="coplan">${ph.map(x=>`<li><b>${e(x[0])}</b><span>${e(x[1])}</span></li>`).join("")}</ol>`:""}
    <div class="coai"><button class="btn ghost small" data-co="ai"${coBusy?" disabled":""}>Ask the AI coach</button><span class="small muted"> Uses one tutor question. Sends figures only, never your name.</span>
      <div class="explain" id="coaiout" aria-live="polite" style="white-space:pre-wrap;margin-top:8px"${coAi?"":" hidden"}>${e(coAi)}</div></div>
  </div></div>`}catch(_){return""}}
function coCss(){return `<style>.cocard{border:1.5px solid var(--line);border-radius:16px;background:var(--surface);margin:10px 0 0;overflow:hidden}
.cohead{display:grid;gap:6px;width:100%;text-align:left;font:inherit;color:inherit;cursor:pointer;border:0;background:transparent;padding:12px 14px}
.co1{display:flex;justify-content:space-between;font-size:12px;font-weight:700;letter-spacing:.08em;opacity:.8}.co1 em{font-style:normal;color:#0E7C66}
.co2{font-size:15px}.cobody{padding:0 14px 14px}.cobody h3{margin:16px 0 8px;font-size:16px}.cov{margin:4px 0 12px;font-size:15px;line-height:1.45}
.codate{display:flex;flex-wrap:wrap;align-items:center;gap:8px;font-size:14px;font-weight:600}.codate input{font:16px system-ui;padding:8px 10px;border:1px solid var(--line);border-radius:8px;background:var(--bg);color:var(--fg);min-height:44px}
.costeps,.coplan{margin:0;padding:0;list-style:none;display:grid;gap:10px}.costeps li{display:grid;gap:4px;justify-items:start}.costeps .btn{text-align:left}
.coplan li{display:grid;gap:2px;padding-left:12px;border-left:3px solid #F4B740}.coplan span{font-size:14px;opacity:.85}
.cotopics{display:grid;gap:10px}.cotopics>div{display:grid;gap:4px}.coai{margin-top:16px}.coq{display:flex;flex-wrap:wrap;align-items:center;gap:8px;padding:0 14px 12px}</style>`}
const coDoNext0=doNextHtml;doNextHtml=function(){const h=coDoNext0();try{if(!h||!coOn())return h;return h+coachHtml()}catch(_){return h}};
function coAsk(){if(coBusy)return;const tok=typeof tutorToken==="function"?tutorToken():"";
  const show=t=>{coAi=t;const o=document.getElementById("coaiout");if(o){o.hidden=false;o.textContent=t}};
  if(!tok){show("Sign in to ask the AI coach. Your plan above works without it.");if(typeof window.slCloudOpen==="function")window.slCloudOpen();return}
  const C=coStats(),pc=v=>v==null?"none":Math.round(v*100)+"%",w=C.weak.slice(0,3).map(x=>x.name+" "+pc(x.p)).join("; ");
  const ask=("Act as my study coach for "+(+part<=3?"EA Part "+part:(PARTS[part].name||"my exam")+" (pass "+(PARTS[part].pass||70)+"%)")+". Readiness "+pc(C.A.p)+", goal 78%. "+(C.days!=null&&C.days>=0?C.days+" days to the exam. ":"No exam date yet. ")+
    "Weakest topics: "+(w||"none yet")+". Not started: "+(C.fresh.map(x=>x.name).join("; ")||"none")+". Left: "+C.unseen+" new questions, "+C.miss+" misses, "+C.due+" due facts. I do about "+C.recent+" answers a day. "+
    "In 5 short lines: what to study today, what to study this week, and one tip for my weakest topic.").slice(0,500);
  coBusy=true;show("Thinking…");{const b0=document.querySelector('[data-co="ai"]');if(b0)b0.disabled=true}
  fetch(TU_URL,{method:"POST",headers:{"content-type":"application/json",authorization:"Bearer "+tok},body:JSON.stringify({exam:tutorExam(part),part:part,question:"",choices:[],picked:"",correct:"",explanation:"",ask:ask})})
    .then(r=>r.json().catch(()=>({})).then(j=>{show(r.status===200&&j.ok?String(j.text||"").trim()+"\n\nAI coach, a study aid. Your plan above is worked out from your own answers.":r.status===401?"Please sign in again to ask the AI coach.":(j.msg||j.error||"The AI coach is not available right now. Your plan above still works."))}))
    .catch(()=>show("You seem to be offline. Your plan above still works."))
    .then(()=>{coBusy=false;const b=document.querySelector('[data-co="ai"]');if(b)b.disabled=false})}
const coExtraClick0=extraClick;extraClick=function(b){const d=b.dataset;if(d.co===undefined)return coExtraClick0(b);
  if(d.co==="toggle"){coOpen=!coOpen;render();return true}
  if(d.co==="ai"){if(!coOpen){coOpen=true;render();const o=document.getElementById("coaiout");if(o&&o.scrollIntoView)o.scrollIntoView({block:"center"})}coAsk();return true}
  if(d.co==="run"){const s=coSteps(coStats())[+d.i];if(!s)return true;if(s.quick){startSession("qd",10);return true}if(s.run){xpRun(s.run);return true}}
  return true};
document.addEventListener("change",function(ev){const t=ev.target;if(!t||t.id!=="codate")return;
  try{const v=t.value;if(v&&coDayNo(v)==null)return;const c=coSet();if(v)c["d"+part]=v;else delete c["d"+part];persist();coOpen=true;render()}catch(_){}});
