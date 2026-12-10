/* ================= Tax Preparer Path: 1-minute animated videos (Dec 10 2026, Solving Life LLC) =================
   Every lesson gets a short animated recap (key points only, auto-play, optional voice, works offline).
   Lessons with a custom script in TPV play that instead. No downloads: drawn live in the page. */
const TPV={
 u2j:[["flow","The Form 1040 path",["Income","− adjustments = AGI","− deductions = taxable","× tax − credits","vs payments","Refund or owe"]],
  ["big","📉","2025 exam numbers","Single $15,750 · HOH $23,625 · Joint $31,500"],
  ["big","🎁","Nonrefundable credit","Takes tax to $0, never below"],
  ["big","💵","Refundable credit","Can pay you money back: EIC, extra child credit, Premium Tax Credit"],
  ["big","👵","Social Security","Up to 85% taxable. Base: $25,000 single, $32,000 joint"],
  ["big","📆","Estimated tax","Under $1,000 owed: none needed. Safe: 90% this year or 100% last year (110% over $150k)"]],
 u2i:[["big","🩺","Form 1099-SA","HSA money out. Medical: no tax. Anything else: tax + 20%"],
  ["big","📬","Form 5498-SA","Money put in. Not a bill"],
  ["big","👵","Form SSA-1099","Box 5. Up to 85% taxable, by other income"],
  ["big","🎂","65 or older","Extra $6,000 deduction, 2025 to 2028"],
  ["flow","Forgotten income",["Jury duty: taxed","Prizes: taxed","Gambling: taxed","Alimony after 2018: not taxed"]]],
 u0c:[["flow","Pick the filing status (Dec 31)",["Married on Dec 31? → Joint or Separate (some living apart can use Head of Household)","Spouse died in last 2 years + child at home? → Qualifying Surviving Spouse","Unmarried + paid over half the home costs + qualifying person? → Head of Household","Otherwise → Single"]],
  ["big","👶","Qualifying child","Relationship, age, lived with you over half the year, didn't pay over half own support, no joint return"],
  ["big","👵","Qualifying relative","Lives with you all year or is a close relative, low gross income, you pay over half their support"],
  ["big","💡","Best status wins","Check every status the client qualifies for; Head of Household usually beats Single"]],
 u2a:[["flow","Papers to collect",["W-2 jobs","1099-NEC side work","1099-INT interest","1099-G unemployment","1099-R / SSA-1099","1098 mortgage","1098-T college","1095-A marketplace"]],
  ["big","🩺","Form 1095-A","Always ask. Without Form 8962 the e-file is rejected"],
  ["big","🪪","Not tax forms, still required","ID, SSN cards or ITIN letters, last year's return, bank info"]]
};
function tpAutoScenes(l){const out=[];(l.s||[]).slice(0,6).forEach(s=>{let t=String(s[2]||"").split(/(?<=[.!?])\s+/)[0]||"";if(!t&&s[3]&&s[3].t)t=s[3].t;if(t.length>130)t=t.slice(0,127).replace(/\s+\S*$/,"")+"…";out.push(["big",s[0],s[1],t])});return out}
let TPA=null;
function tpAnimCss(){if(document.getElementById("tpacss"))return;const st=document.createElement("style");st.id="tpacss";st.textContent=`
.tpa{position:fixed;inset:0;z-index:9999;background:rgba(10,27,51,.92);display:flex;align-items:center;justify-content:center;padding:14px}
.tpa .box{width:min(560px,100%);aspect-ratio:9/12;max-height:92vh;background:linear-gradient(160deg,#0A1B33,#0E7C66);border-radius:20px;color:#fff;position:relative;overflow:hidden;display:flex;flex-direction:column;box-shadow:0 20px 60px rgba(0,0,0,.4)}
.tpa .bar{height:5px;background:rgba(255,255,255,.2)}.tpa .bar i{display:block;height:100%;width:0;background:#F4B740;transition:width .2s linear}
.tpa .stage{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;padding:44px 18px 18px;text-align:center;overflow:auto}
.tpa .emo{font-size:78px;animation:tpaPop .6s cubic-bezier(.2,1.6,.4,1) both}
.tpa h3{font:700 26px/1.2 Fraunces,Georgia,serif!important;margin:14px 0 8px!important;color:#fff!important;text-transform:none!important;letter-spacing:0!important;opacity:1;animation:tpaUp .5s .25s both}
.tpa p{color:#fff!important;font-size:19px;line-height:1.4;opacity:.95;margin:0;animation:tpaUp .5s .6s both;max-width:440px}
.tpa .fl{display:flex;flex-direction:column;gap:8px;width:100%;max-width:380px;margin-top:10px}
.tpa .fl div{color:#fff;background:rgba(255,255,255,.12);border:1px solid rgba(255,255,255,.25);border-radius:12px;padding:9px 12px;font-size:17px;font-weight:600;opacity:0;animation:tpaUp .45s both}
.tpa .fl div:last-child{background:#F4B740;color:#0A1B33;border-color:#F4B740}
.tpa .ctl{display:flex;gap:6px;padding:10px;justify-content:center;flex-wrap:wrap;background:rgba(0,0,0,.18)}
.tpa .ctl button{border:0;border-radius:999px;padding:8px 12px;font:600 13px system-ui;white-space:nowrap;width:auto!important;min-width:0!important;background:rgba(255,255,255,.15);color:#fff;cursor:pointer}
.tpa .ctl button.on{background:#F4B740;color:#0A1B33}
.tpa .tag{position:absolute;top:14px;left:16px;right:16px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-size:12px;letter-spacing:.08em;text-transform:uppercase;opacity:.8}
@keyframes tpaPop{from{transform:scale(.2);opacity:0}to{transform:scale(1);opacity:1}}
@keyframes tpaUp{from{transform:translateY(18px);opacity:0}to{transform:none;opacity:1}}
@media (prefers-reduced-motion:reduce){.tpa *{animation:none!important;opacity:1!important}}`;document.head.appendChild(st)}
function tpAnim(id){const l=tpLesson(id||tpv.id);if(!l)return;tpAnimCss();const sc=TPV[l.id]||tpAutoScenes(l);if(!sc.length)return;
 tpAnimStop();const el=document.createElement("div");el.className="tpa";el.setAttribute("role","dialog");el.setAttribute("aria-label","Lesson video");
 el.innerHTML=`<div class="box"><div class="bar"><i id="tpabar"></i></div><div class="tag">${esc(l.ic+" "+l.t)}</div><div class="stage" id="tpast"></div><div class="ctl"><button id="tpapp">⏸ Pause</button><button id="tpare">↺ Replay</button><button id="tpavo" class="${(TPA&&TPA.voice)?"on":""}">🔊 Voice</button><button id="tpax">✕ Close</button></div></div>`;
 document.body.appendChild(el);TPA={el,sc,i:0,t0:0,paused:false,voice:!!(window.__tpaVoice),timer:null};
 el.querySelector("#tpax").onclick=tpAnimStop;el.onclick=e=>{if(e.target===el)tpAnimStop()};
 el.querySelector("#tpare").onclick=()=>{TPA.i=0;tpAnimShow()};
 el.querySelector("#tpapp").onclick=e=>{TPA.paused=!TPA.paused;e.target.textContent=TPA.paused?"▶ Play":"⏸ Pause";try{TPA.paused?speechSynthesis.pause():speechSynthesis.resume()}catch(_){}};
 const vb=el.querySelector("#tpavo");vb.classList.toggle("on",TPA.voice);vb.onclick=()=>{TPA.voice=window.__tpaVoice=!TPA.voice;vb.classList.toggle("on",TPA.voice);if(!TPA.voice)try{speechSynthesis.cancel()}catch(_){}};
 tpAnimShow();TPA.timer=setInterval(tpAnimTick,100);try{const t=TPS();t.vid=t.vid||{};t.vid[l.id]=1;persist()}catch(_){}}
function tpAnimDur(s){return s[0]==="flow"?2200+s[2].length*700:5200}
function tpAnimShow(){const s=TPA.sc[TPA.i],st=document.getElementById("tpast");if(!st)return;TPA.t0=Date.now();TPA.el.querySelector("#tpabar").style.width=((TPA.i)/TPA.sc.length*100)+"%";
 if(s[0]==="flow")st.innerHTML=`<h3>${esc(s[1])}</h3><div class="fl">${s[2].map((x,k)=>`<div style="animation-delay:${.5+k*.6}s">${esc(x)}</div>`).join("")}</div>`;
 else st.innerHTML=`<div class="emo">${s[1]}</div><h3>${esc(s[2])}</h3><p>${esc(s[3]||"")}</p>`;
 if(TPA.voice)try{speechSynthesis.cancel();const u=new SpeechSynthesisUtterance(s[0]==="flow"?s[1]+". "+s[2].join(". "):s[2]+". "+(s[3]||"").replace(/·/g,","));u.rate=1.05;speechSynthesis.speak(u)}catch(_){}}
function tpAnimTick(){if(!TPA||TPA.paused)return;const s=TPA.sc[TPA.i],d=tpAnimDur(s),el=Date.now()-TPA.t0;
 const bar=TPA.el.querySelector("#tpabar");if(bar)bar.style.width=((TPA.i+Math.min(1,el/d))/TPA.sc.length*100)+"%";
 let speaking=false;try{speaking=TPA.voice&&speechSynthesis.speaking}catch(_){}
 if(el>=d&&!speaking){if(TPA.i<TPA.sc.length-1){TPA.i++;tpAnimShow()}else{TPA.paused=true;const b=TPA.el.querySelector("#tpapp");if(b)b.textContent="▶ Play";}}}
function tpAnimStop(){if(!TPA)return;clearInterval(TPA.timer);try{speechSynthesis.cancel()}catch(_){}TPA.el.remove();TPA=null}
(function(){const o=tpLes;tpLes=function(){const h=o();return h.replace(/(<button class="tpbtn alt" data-tp="unit">‹ Lessons<\/button>)/,'$1<button class="tpbtn" onclick="tpAnim()" style="margin-left:8px">🎬 1-min video</button>')}})();
