/* ---------- STUDY REPORT TO HQ (Dec 8 2026, owner: "I can see on my dashboard her study time and progress").
   Signed-in users only. Every 5 minutes of use, and when the app goes to the background, the app posts totals to
   sync.solvinglifewith.com POST /api/study: study time (today, last 7 days, total seconds, days) from study_time.js and
   the Tax Preparer Path progress from tp_path.js. The sync worker passes it to HQ only for team accounts (TEAM in
   sync/tutor.js) and drops it for everyone else. No answers, no names: numbers only. HQ shows it on the Main board. ---------- */
(function(){let last=0;const SR_URL="https://sync.solvinglifewith.com/api/study";
function srSend(force){try{if(typeof HOSTED==="undefined"||!HOSTED)return;const now=Date.now();if(!force&&now-last<5*60000)return;
  const tok=typeof tutorToken==="function"?tutorToken():"";if(!tok||typeof slTimeStats!=="function")return;last=now;const s=slTimeStats(false);let tp={};
  try{const t=TPS();tp={pct:tpPct(),done:TP_ALL.filter(l=>t.done[l.id]).length,total:TP_ALL.length};if(typeof window.tjReport==="function")tp.j=window.tjReport()}catch(_){}
  fetch(SR_URL,{method:"POST",keepalive:true,headers:{"content-type":"application/json",authorization:"Bearer "+tok},body:JSON.stringify({app:"study",time:{t:s.total,today:s.today,week:s.week,days:s.days},ex:(typeof slTimeByExam==="function"?slTimeByExam().slice(0,12).map(x=>({n:x.name,d:Math.round(x.today),w:Math.round(x.week),t:Math.round(x.total)})):[]),tp:tp})}).catch(()=>{})}catch(_){}}
window.slStudyReport=srSend;setTimeout(()=>srSend(true),8000);setInterval(()=>{if(!document.hidden)srSend(false)},60000);
document.addEventListener("visibilitychange",()=>{if(document.hidden)srSend(true)});})();
