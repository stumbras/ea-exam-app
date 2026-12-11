/* First-visit quick start (Nov 30 2026). Real visitors were leaving from the home screen: the first thing they saw was a
   support banner and an empty study-time card, not a question. For anyone with fewer than 5 answered questions in the
   current app, the home screen now opens with a live question card (5 quick questions, graded into real progress), and
   the support banner and study-time card move below the study path until then. */
(function(){
if(typeof render!=="function"||typeof BANK==="undefined")return;
const esc=s=>String(s).replace(/[&<>"]/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;"}[c]));
const ev=(e,l)=>{try{window.slEv&&slEv(e,l)}catch(_){}};
let FQ=null; // {part,items:[{it,order}],i,picked,right}
function answeredHere(){const pre="p"+part+"q";let n=0;for(const k in (S.it||{}))if(k.startsWith(pre))n++;return n}
function isNew(){try{if(view!=="home"||typeof PARTS==="undefined"||!PARTS[part]||PARTS[part].bk||PARTS[part].x==="coah")return false;
  if(FQ&&FQ.part===part)return true;return answeredHere()<5}catch(_){return false}}
function pick(pp){pp=pp||part;const pool=BANK.filter(q=>q.p===pp&&q.t==="q"&&q.opts&&q.opts.length>=3&&!(S.it&&S.it[q.id])&&!/\bnow\b|your state|your (U\.S\. )?Representative/i.test(q.s));
  if(pool.length<5)return null;pool.sort((a,b)=>(a.lv-b.lv)||(Math.random()-.5));
  const easy=pool.slice(0,Math.min(pool.length,40)).sort(()=>Math.random()-.5).slice(0,5);
  return easy.map(it=>{const o=it.opts.map((_,j)=>j);for(let j=o.length-1;j>0;j--){const r=Math.floor(Math.random()*(j+1));[o[j],o[r]]=[o[r],o[j]]}return{it,order:o}})}
const CH=[["ea",1,"🧾 Enrolled Agent"],["s65",5,"📈 Series 65"],["cit",11,"🇺🇸 Citizenship"],["drive",12,"🚗 Driver's test"],["cdl",14,"🚛 CDL permit"],["ap1",17,"💻 CompTIA A+"],["netplus",19,"🌐 CompTIA Network+"],["secplus",20,"🛡️ CompTIA Security+"],["techplus",21,"🖥️ CompTIA Tech+"]];
function chooser(){return `<div class="fq"><div class="fqk">⚡ Try 5 questions now · no sign-in</div><div class="fqq">What are you studying for?</div><div class="fqo">${CH.filter(c=>BANK.some(q=>q.p===c[1]&&q.t==="q")).map(c=>`<button data-fq="sec:${c[0]}">${c[2]}</button>`).join("")}</div></div>`}
function html(){if(!FQ)return chooser();const f=FQ,n=f.items.length;
  if(f.i>=n){return `<div class="fq"><div class="fqk">✅ Done: ${f.right} of ${n} right</div>
    <div class="fqq">${f.right>=4?"Strong start!":f.right>=2?"Good start.":"Every miss is a question you will now see again."} Your answers are saved on this device, and the app will bring back what you missed.</div>
    <button class="fqgo" data-fq="go">Keep going ▶</button><button class="fqcal" data-fq="cal">📅 Remind me daily (10 min a day)</button></div>`}
  const {it,order}=f.items[f.i],done=f.picked!=null;
  return `<div class="fq"><div class="fqk">⚡ Try it now · question ${f.i+1} of ${n}<span class="fqdots">${f.items.map((_,j)=>`<i class="${j<f.i?"on":j===f.i?"cur":""}"></i>`).join("")}</span></div>
  <div class="fqq">${esc(it.s)}</div>
  <div class="fqo">${order.map(j=>`<button data-fq="a${j}" class="${done?(j===it.ans?"ok":j===f.picked?"bad":"dim"):""}"${done?" disabled":""}>${esc(it.opts[j])}</button>`).join("")}</div>
  ${done?`<div class="fqex"><b>${f.picked===it.ans?"Right!":"Not quite."}</b> ${esc(it.ex||"")}</div><button class="fqgo" data-fq="next">${f.i+1<n?"Next question ▶":"See my score ▶"}</button>`:""}</div>`}
function draw(){const v=document.getElementById("view");if(!v)return;let box=document.getElementById("fqbox");
  if(!box){box=document.createElement("section");box.id="fqbox";box.className="section";v.insertBefore(box,v.firstChild)}
  box.innerHTML=html();
  box.querySelectorAll("[data-fq]").forEach(b=>b.addEventListener("click",()=>{const a=b.dataset.fq,f=FQ;
    if(a[0]==="a"&&f.picked==null){f.picked=+a.slice(1);const it=f.items[f.i].it,ok=f.picked===it.ans;if(ok)f.right++;
      try{grade(it,ok?2:0);persist()}catch(_){}if(f.i===0)ev("demo_start","first_q");draw()}
    else if(a==="next"){f.i++;f.picked=null;if(f.i>=f.items.length)ev("engaged","first5");draw();box.scrollIntoView({block:"start",behavior:"smooth"})}
    else if(a==="go"){const sec=f.sec;FQ=null;if(sec){const t=document.createElement("button");t.dataset.sec=sec;t.style.display="none";document.body.appendChild(t);t.click();t.remove();setTimeout(()=>{const d=document.querySelector("#view .donext");if(d)d.click()},60)}else{render();const d=document.querySelector("#view .donext");if(d)d.click()}}
    else if(a==="cal"){fqCal(f);ev("engaged","remind_cal");b.textContent="✅ Reminder added. Open it in your calendar."}
    else if(a.startsWith("sec:")){const c=CH.find(x=>x[0]===a.slice(4));const items=c&&pick(c[1]);if(items){FQ={part:"start",sec:c[0],items,i:0,picked:null,right:0};ev("demo_start","start_"+c[0]);draw()}}}))}
/* Daily reminder: a calendar file (.ics), every day at 7 PM local time, 10 minutes, with the link back to this course.
   No account or server needed; works with iPhone Calendar, Google Calendar and Outlook. */
function fqCal(f){try{const sec=f.sec||(PARTS[part]&&PARTS[part].x)||"study",nm=(f.sec?{ea:"Enrolled Agent",s65:"Series 65",cit:"Citizenship test",drive:"Driver's test",cdl:"CDL permit",ap1:"CompTIA A+",netplus:"CompTIA Network+",secplus:"CompTIA Security+",techplus:"CompTIA Tech+"}[f.sec]:PARTS[part].short)||"exam",
  url=location.origin+location.pathname+"?"+(sec==="ea"?"study":sec),d=new Date();d.setDate(d.getDate()+1);const p=n=>String(n).padStart(2,"0"),day=`${d.getFullYear()}${p(d.getMonth()+1)}${p(d.getDate())}`,now=new Date().toISOString().replace(/[-:]/g,"").slice(0,15)+"Z";
  const ics=["BEGIN:VCALENDAR","VERSION:2.0","PRODID:-//Solving Life LLC//Study reminder//EN","BEGIN:VEVENT","UID:"+now+"-"+sec+"@solvinglifewith.com","DTSTAMP:"+now,"DTSTART:"+day+"T190000","DTEND:"+day+"T191000","RRULE:FREQ=DAILY","SUMMARY:📚 10 min: "+nm+" practice","DESCRIPTION:Open your practice app: "+url,"URL:"+url,"BEGIN:VALARM","TRIGGER:PT0M","ACTION:DISPLAY","DESCRIPTION:Time for 10 minutes of "+nm+" practice","END:VALARM","END:VEVENT","END:VCALENDAR"].join("\r\n");
  const bl=new Blob([ics],{type:"text/calendar"}),a=document.createElement("a");a.href=URL.createObjectURL(bl);a.download="study-reminder.ics";document.body.appendChild(a);a.click();setTimeout(()=>{URL.revokeObjectURL(a.href);a.remove()},4000)}catch(_){}}
function tidy(){const v=document.getElementById("view");if(!v)return;
  ["slsupport","sltime"].forEach(id=>{const el=document.getElementById(id);if(el&&el.parentNode===v)v.appendChild(el)})}
const st=document.createElement("style");st.textContent=`.fq{border-radius:18px;padding:16px;background:linear-gradient(135deg,#0f2f57,#127A68);color:#fff;box-shadow:0 8px 24px rgba(0,0,0,.18)}
.fqk{display:flex;justify-content:space-between;gap:8px;align-items:center;font-weight:800;font-size:.9rem;opacity:.95}.fqdots{display:flex;gap:4px}.fqdots i{width:9px;height:9px;border-radius:50%;background:rgba(255,255,255,.3)}.fqdots i.on{background:#7ee2b8}.fqdots i.cur{background:#fff}
.fqq{font-size:1.15rem;font-weight:700;line-height:1.35;margin:10px 0 12px}.fqo{display:grid;gap:8px}
.fqo button{text-align:left;font:inherit;font-size:1rem;min-height:48px;padding:10px 14px;border-radius:12px;border:2px solid rgba(255,255,255,.35);background:rgba(255,255,255,.1);color:#fff;cursor:pointer}
.fqo button.ok{background:#16a34a;border-color:#16a34a}.fqo button.bad{background:#dc2626;border-color:#dc2626}.fqo button.dim{opacity:.55}
.fqex{margin-top:12px;padding:10px 12px;border-radius:12px;background:rgba(255,255,255,.12);line-height:1.45;font-size:.95rem}
.fqcal{margin-top:8px;width:100%;min-height:44px;border:2px solid rgba(255,255,255,.5);border-radius:14px;background:transparent;color:#fff;font:inherit;font-weight:800;cursor:pointer}
.fqgo{margin-top:12px;width:100%;min-height:50px;border:0;border-radius:14px;background:#fff;color:#0f2f57;font:inherit;font-weight:900;font-size:1.05rem;cursor:pointer}`;
document.head.appendChild(st);
if(typeof window.slSupport==="function"){const SS=window.slSupport;window.slSupport=function(){const r=SS.apply(this,arguments);try{if(FQ&&isNew())tidy()}catch(_){}return r}}
function totalAns(){return Object.keys(S.it||{}).length}
let GO=null;try{GO=new URLSearchParams(location.search).get("go")}catch(_){}
const R0=render;render=function(){const r=R0.apply(this,arguments);try{if(GO&&typeof view!=="undefined"&&view==="start"&&!FQ&&totalAns()<5){const c=CH.find(x=>x[0]===GO);GO=null;const items=c&&pick(c[1]);if(items){FQ={part:"start",sec:c[0],items,i:0,picked:null,right:0};ev("demo_start","start_"+c[0])}}if(typeof view!=="undefined"&&view==="start"&&(totalAns()<5||(FQ&&FQ.part==="start"))){if(FQ&&FQ.part!=="start")FQ=null;draw();tidy();return r}if(isNew()){if(!FQ||FQ.part!==part){const items=pick();FQ=items?{part,items,i:0,picked:null,right:0}:null}if(FQ){draw();tidy()}}}catch(_){}return r};
})();
