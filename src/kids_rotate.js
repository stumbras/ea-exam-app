/* ================= 🧠 Genius Brain: full-area rotation with spaced review (Nov 30 2026) =================
   Owner goal: education first, and every area of Becoming Genius comes around in turn.
   Before: the daily Mission Path picked 3 of only 12 activities (8 quizzes, Music, Lessons, Chess, Hacker Missions).
   Now it schedules ALL learning areas: the 67 Explorer-map areas (10 quiz subjects, 27 career/history/body topics,
   14 Genius Lesson tracks, 5 terminals, 3 desktops, 5 career labs, 3 shortcut sets) plus Music Lab and Chess.
   How it picks (adaptive, like flashcards for whole subjects):
     - every area has a review interval from how well the child knows it: new = now, weak (<60% right) = 1 day,
       learning = 2-3 days, strong = 6 days, finished tracks = 3 weeks (review only);
     - each day's 3 steps take the MOST OVERDUE area from each family, so every day mixes
       📚 knowledge, 🧑‍🚀 careers/history/body and 🛠️ skills, and nothing is skipped for long;
     - a step counts as done when real progress is recorded in that area today
       (5 answers for a quiz topic, or 1 lesson / level / task / lab round / song or game win).
   Loaded last, so it wraps the earlier kPath / kPathInfo / kPlayKey / kGate / kRotHtml. */
/* the 14 later hero topics (devices, internet, terminal, body and medicine) had no quiz-show category, so their quiz screen crashed when opened directly */
try{KHERO.forEach(H=>{if(!KCATS.some(x=>x[0]===H[0]))KCATS.splice(KCATS.length-1,0,[H[0],H[1],H[2],H[4],H[3]])})}catch(_){}
const KAREA_RE=/^[qhltgjk]:[a-z0-9]+$/;
const KFAM={know:["📚","Knowledge"],life:["🧑‍🚀","Careers, history & body"],skill:["🛠️","Skills"]};
function kAreaFam(a){return a.kind==="quiz"?"know":(a.kind==="hero"||a.kind==="job")?"life":"skill"}
function kAreasAll(){let A=[];try{A=kCovAreas().slice()}catch(_){}
  A=A.filter(a=>{if(a.kind!=="job")return true;const J=(typeof KJOBS!=="undefined")&&KJOBS.find(x=>x[0]===a.job);try{return !!J&&kJobOpen(J)}catch(_){return false}});
  A.push({id:"music",ic:"🎵",n:"Music Lab",kind:"music"},{id:"chess",ic:"♟️",n:"Chess",kind:"chess"});return A}
function kAreaStat(a){if(a.kind==="music"||a.kind==="chess"){const R=kAR();return{n:R.cnt[a.id]||0,p:null,st:(R.cnt[a.id]||0)?1:0,lab:(R.cnt[a.id]||0)?`${R.cnt[a.id]} day${R.cnt[a.id]===1?"":"s"} practised`:"not tried"}}
  try{return kCovStat(a)}catch(_){return{n:0,p:null,st:0,lab:""}}}
function kAR(){const k=KS();k.arot=k.arot||{last:{},n:{},base:{},cnt:{},day:""};const R=k.arot;R.cnt=R.cnt||{};return R}
/* review interval in days from how well the area is known */
function kAreaGap(a,s){if(!s.n)return 0;
  if(a.kind==="quiz"||a.kind==="hero"){if(s.p!=null&&s.p<60)return 1;if(s.n<20)return 2;if(s.p!=null&&s.p>=80&&s.n>=30)return 6;return 3}
  if(a.kind==="les"||a.kind==="gui"||a.kind==="desk")return s.st===2?21:2;
  if(a.kind==="term")return s.n>=6?7:2;if(a.kind==="job")return s.n>=6?5:2;return 3}
function kAreaDue(a,s,t){const R=kAR();if(!s.n)return 8;const L=R.last[a.id],ago=L?kDayDiff(L,t):10;return ago-kAreaGap(a,s)}
function kAreaNeed(a){return(a.kind==="quiz"||a.kind==="hero")?5:1}
let kAreaBusy=false;
function kAreaSync(){if(kAreaBusy)return;kAreaBusy=true;try{const R=kAR(),t=kToday(),r=kRot(),A=kAreasAll();let ch=false;
  if(R.day!==t){R.day=t;R.base={};ch=true}
  for(const a of A){if(a.kind==="music"||a.kind==="chess"){if(r.done[a.id]&&R.last[a.id]!==t){R.last[a.id]=t;R.cnt[a.id]=(R.cnt[a.id]||0)+1;ch=true}continue}
    const n=kAreaStat(a).n||0;if(R.base[a.id]===undefined){R.base[a.id]=n;ch=true}
    if(R.n[a.id]===undefined){R.n[a.id]=n;ch=true}else if(n>R.n[a.id]){R.n[a.id]=n;R.last[a.id]=t;ch=true}
    if(!r.done[a.id]&&n-R.base[a.id]>=kAreaNeed(a)&&(r.path||[]).includes(a.id)){try{kRotDone(a.id)}catch(_){r.done[a.id]=1}ch=true}}
  if(ch)persist()}catch(_){}kAreaBusy=false}
function kAreaPlan(n){const t=kToday(),r=kRot(),seed=s=>{let h=7;for(const c of t+s)h=(h*31+c.charCodeAt(0))>>>0;return h%1000/1000};
  return kAreasAll().filter(a=>!r.done[a.id]).map(a=>{const s=kAreaStat(a);return{a,s,d:kAreaDue(a,s,t)+seed(a.id)*.9}}).sort((x,y)=>y.d-x.d).slice(0,n||999)}
(function(){
  const PK=kPlayKey;kPlayKey=function(d){if(d&&d.k&&KAREA_RE.test(d.k))return d.k;if(d&&d.kcat&&typeof KHERO!=="undefined"&&KHERO.some(H=>H[0]===d.kcat))return "h:"+d.kcat;return PK(d)};
  const PI=kPathInfo;kPathInfo=function(id){if(KROT.some(x=>x[0]===id))return PI(id);const a=kAreasAll().find(x=>x.id===id);if(!a)return PI(id);
    const s=kAreaStat(a),f=KFAM[kAreaFam(a)];return{x:[id,a.ic,a.n,"karea",id],lv:(s.n?s.lab:"New area")+" · "+f[0]+" "+f[1]}};
  kPath=function(){const r=kRot();kAreaSync();
    if(!r.v2||!r.path||r.path.length<3){const P=kAreaPlan(),pick=[];for(const f of["know","life","skill"]){const c=P.find(o=>kAreaFam(o.a)===f);if(c)pick.push(c)}
      pick.sort((x,y)=>y.d-x.d);const keep=(r.path||[]).filter(id=>r.done[id]&&!pick.some(o=>o.a.id===id));r.path=pick.map(o=>o.a.id).slice(0,3);r.v2=1;if(keep.length&&r.path.length<3)r.path=r.path.concat(keep).slice(0,3);persist()}
    return r.path};
  const G=kGate;kGate=function(d){if(G(d))return true;if(d&&d.k&&KAREA_RE.test(d.k)){kAreaOpen(d.k);return true}return false};
  const RH=kRotHtml;kRotHtml=function(){let h="";try{h=RH()}catch(_){}try{h+=kGeniusCard()}catch(_){}return h};
})();
/* open any area directly */
function kAreaOpen(id){const a=kAreasAll().find(x=>x.id===id);if(!a)return;const fake=ds=>setTimeout(()=>{const b=document.createElement("button");Object.assign(b.dataset,ds);kidsClick(b)},0);
  kBeep("click");
  if(a.kind==="quiz")return fake({kcat:a.cat});
  if(a.kind==="hero")return fake({kcat:a.hero});
  if(a.kind==="les"){let i=0;try{const L=kLearnState();const n=(KLESS[a.tr]||[]).length;i=[...Array(n).keys()].find(j=>!L.done[a.tr+j]);if(i===undefined)i=Math.floor(Math.random()*n)}catch(_){}kWarmOpenLes(a.tr+":"+i);return}
  if(a.kind==="term"){try{kWarmOpenTerm(a.os)}catch(_){}if(KV.scr!=="term")KV={scr:"term"};return}
  if(a.kind==="gui"){kGuiStart(a.os);return}
  if(a.kind==="job"){const J=KJOBS.find(x=>x[0]===a.job);return fake({kj:J[6]})}
  if(a.kind==="desk"){KV={scr:"desk",dos:a.os,D:null};return}}
/* home card: what the brain plans next and how much of the map was visited lately */
function kGeniusCard(){const R=kAR(),t=kToday(),A=kAreasAll(),seen=A.filter(a=>R.last[a.id]&&kDayDiff(R.last[a.id],t)<14).length,nx=kAreaPlan(6).filter(o=>!(kRot().path||[]).includes(o.a.id)).slice(0,4);
  return `<div class="kcard kbrain"><div class="kh">🧠 Genius Brain <span class="ksmall">${seen} of ${A.length} areas practised in the last 14 days</span></div><div class="kbar sm"><i style="width:${Math.round(seen/A.length*100)}%"></i></div>
   <div class="ksmall" style="margin-top:6px">Weak topics come back sooner, strong ones later, new ones first. Coming up next:</div>
   <div class="krotrow${nx.length===4?" k4":""}">${nx.map(o=>`<button class="krotb" data-k="${o.a.id}"><span>${o.a.ic}</span><b>${esc(o.a.n)}</b><em>${o.s.n?(o.s.p!=null&&o.s.p<60?"needs practice":"review due"):"new!"}</em></button>`).join("")}</div></div>`}
