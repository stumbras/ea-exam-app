/* ================= 🤖 Genius Coach: the app explains its own thinking and reacts to how the child plays (Nov 30 2026) =================
   What already adapts (kept): each subject levels up after 3 right in a row with 70%+ recent accuracy and down after 2 misses;
   missed questions are saved and come back until answered right twice; the warm-up favours untouched and weak areas;
   kids_rotate.js schedules every area with spaced review.
   New here, all computed on the device from the child's own answers (no outside AI service, no data sent anywhere):
     - pace sense: tracks answer time; answers under 3 seconds that are often wrong = guessing, so the coach says slow down;
       slow but right = praises careful thinking;
     - after every quiz round: what changed (level up or down), how many misses were saved for review, and the next best area;
     - on the home screen: a short personal briefing with strongest subject, the area that needs help, saved mistakes,
       and WHY each Mission Path step was chosen (new, weak, or due for review).
   Plus a new Genius Lesson track: 🤖 AI & Robots (4 lessons, kid to elite). */
KLT.push(["ai","🤖","AI & Robots"]);
KLESS.ai=[
 ["What is AI?",["AI means artificial intelligence: computer programs that learn patterns so they can do smart jobs, like spotting a cat in a photo.","AI learns from examples. Show it thousands of cat pictures and it learns what cats usually look like.","AI is a tool made by people. It can be wrong, so smart users always check its answers."],[["AI mostly learns from…",["Examples and data","Magic","Dreams"],0],["If an AI tells you a fact, you should…",["Check it with a trusted source","Always believe it","Never read it"],0]]],
 ["Robots: sense, think, act",["A robot SENSES the world, THINKS about what it sensed, then ACTS.","Sensors are a robot's eyes and ears: cameras, microphones, touch and distance sensors.","A self-driving car uses cameras and other sensors to see lanes, signs and people, then software decides how to steer and brake."],[["Sense, think and…",["Act","Sleep","Sing"],0],["A robot's camera is a kind of…",["Sensor","Battery","Wheel"],0]]],
 ["How machines learn",["Machine learning: instead of a person writing every rule, the computer finds patterns in data.","Training works like practice: the program guesses, checks the right answer, and adjusts itself a tiny bit. Then it repeats, millions of times.","If the training data is unfair or one-sided, the AI can be unfair too. This is called bias, and engineers test for it."],[["Machine learning finds…",["Patterns in data","Gold in rocks","New planets only"],0],["One-sided training data can make an AI…",["Biased","Faster","Louder"],0]]],
 ["ELITE: Neural networks, chatbots and safety",["A neural network is many small math units connected in layers, loosely inspired by brain cells. Each connection has a weight that training adjusts.","Chatbots are large language models: they write by predicting the next word from patterns in huge amounts of text. They can sound very sure and still be wrong.","Stay safe: never give an AI or app your password, home address or private photos. Ask a parent first."],[["A chatbot writes by predicting…",["The next word","The weather","Your password"],0],["Before giving an app private information, you should…",["Ask a parent","Share everything","Post it online"],0]]]];
/* ---- pace + round memory ---- */
(function(){
  const SS=kShowStart;kShowStart=function(cat){SS(cat);try{KV.lv0=Object.assign({},KS().lv);KV.miss=0;KV.fast=0;KV.fastBad=0}catch(_){}};
  const SA=kShowAnswer;kShowAnswer=function(ok){const g=KV,Q=g&&g.Q;let el=0;try{el=(Date.now()-(Q.t0||Date.now()))/1000}catch(_){}SA(ok);
    try{const k=KS();if(Q&&!Q.rm&&Q.t0){k.pace=(k.pace||[]).concat([[Math.round(el*10)/10,ok?1:0]]).slice(-40);if(el<3){g.fast=(g.fast||0)+1;if(!ok)g.fastBad=(g.fastBad||0)+1}}if(!ok)g.miss=(g.miss||0)+1}catch(_){}};
  const SE=kShowEnd;kShowEnd=function(){SE();try{const L=kCoachRound();if(L&&KV.lines)KV.lines.push(L)}catch(_){}};
  const BC=kGeniusCard;kGeniusCard=function(){let h="";try{h=kCoachCard()}catch(_){}return h+BC()};
  const PI=kPathInfo;kPathInfo=function(id){const I=PI(id);try{const a=kAreasAll().find(x=>x.id===id);if(I&&a){const s=kAreaStat(a);I.lv=kCoachWhy(a,s)+" · "+(s.n?s.lab:"first try")}}catch(_){}return I};
})();
function kPaceStat(){const P=(KS().pace||[]);const f=P.filter(x=>x[0]<3),s=P.filter(x=>x[0]>=8);const acc=a=>a.length?Math.round(a.reduce((p,x)=>p+x[1],0)/a.length*100):null;return{n:P.length,fast:f.length,fastAcc:acc(f),slow:s.length,slowAcc:acc(s),all:acc(P)}}
function kCoachWhy(a,s){const R=kAR(),t=kToday();if(!s.n)return "🆕 new for you";if(s.p!=null&&s.p<60)return `💪 needs practice (${s.p}%)`;const L=R.last[a.id];if(L){const d=kDayDiff(L,t);if(d>=1)return `🔁 review: last time ${d} day${d===1?"":"s"} ago`}return "🔁 keep it fresh"}
function kCoachRound(){const g=KV,k=KS();if(!g||g.cat==="brain")return "";const parts=[];
  if(g.lv0){for(const s in k.lv){const a=g.lv0[s],b=k.lv[s];if(a!=null&&b!==a){const nm=(KSUB[s]||[s])[0];parts.push(b>a?`${nm} moved up to level ${b}`:`${nm} eased to level ${b} so you can build up`)}}}
  if(g.miss)parts.push(`I saved the ${g.miss} you missed; they come back in a few minutes so you can fix them`);
  if((g.fast||0)>=3&&(g.fastBad||0)>=2)parts.push("you answered some very fast and missed them: read the whole question first, your brain is faster than your thumb");
  else if(g.right===g.n)parts.push("perfect round: that topic will now come back less often");
  try{kAreaSync();const cur=g.cat&&("q:"+g.cat),hc=g.cat&&("h:"+g.cat),nx=kAreaPlan(4).find(o=>o.a.id!==cur&&o.a.id!==hc);if(nx)parts.push(`next I suggest ${nx.a.ic} ${nx.a.n}`)}catch(_){}
  return parts.length?"🤖 Coach: "+parts.map(x=>x.charAt(0).toUpperCase()+x.slice(1)).join(". ")+".":""}
function kCoachCard(){const k=KS(),nm=esc(k.name||"Genius"),h=new Date().getHours(),hi=h<12?"Good morning":h<18?"Good afternoon":"Good evening",lines=[];
  try{let best=null,bl=0;for(const s in k.lv){if(k.lv[s]>bl&&(k.st[s]||{}).n>0){bl=k.lv[s];best=s}}if(best&&bl>=3)lines.push(`Your strongest subject is ${(KSUB[best]||[best])[0]} (level ${bl}).`)}catch(_){}
  try{const A=kAreasAll().map(a=>[a,kAreaStat(a)]).filter(([a,s])=>s.n>=5&&s.p!=null).sort((x,y)=>x[1].p-y[1].p);if(A.length&&A[0][1].p<70)lines.push(`${A[0][0].ic} ${esc(A[0][0].n)} needs help: ${A[0][1].p}% right so far. I will bring it back often until it is strong.`)}catch(_){}
  try{const n=(k.rev||[]).length;if(n)lines.push(`I am holding ${n} question${n===1?"":"s"} you missed. Fix each one twice to clear it.`)}catch(_){}
  try{const P=kPaceStat();if(P.fast>=6&&P.fastAcc!=null&&P.fastAcc<60)lines.push(`Speed tip: answers under 3 seconds were right only ${P.fastAcc}% of the time. Slow down a little.`);else if(P.slow>=5&&P.slowAcc>=80)lines.push(`When you take your time you get ${P.slowAcc}% right. Careful thinking pays!`)}catch(_){}
  try{const r=kRot(),P=kPath().filter(id=>!r.done[id]);if(P.length){const I=kPathInfo(P[0]);if(I)lines.push(`I picked ${I.x[1]} ${esc(I.x[2])} first: ${esc(I.lv.split(" · ")[0].replace(/^\S+ /,""))}.`)}}catch(_){}
  if(!lines.length)lines.push("Answer a few questions and I will learn what you know, what is new and what needs practice.");
  return `<div class="kcard kcoach"><div class="kh">🤖 ${hi}, ${nm}!</div><div class="ksmall" style="line-height:1.45">${lines.slice(0,4).join("<br>")}</div></div>`}
