/* ================= CO Health: no-nonsense drill panel at the top of the home page (Dec 11, 2026) =================
   Linas: "drill, give info, test me, nothing else". One tap starts an adaptive smart drill (misses come back,
   weakest areas first, a short fact after every miss). Misses and a full timed 80-question mock sit right under it. */
(function(){const prev=typeof doNextHtml==="function"?doNextHtml:null;
doNextHtml=function(){try{const X=PARTS[part].x;if(!["coah","coprop","cocas","colife"].includes(X))return prev?prev():"";const AU=X==="coah"?["data-coaudio","6¾ hours · 39 parts"]:X==="coprop"?["data-propaudio","6 hours · 39 parts"]:X==="colife"?["data-lifeaudio","2.2 hours · 17 parts"]:["data-casaudio","6.1 hours · 32 parts"],MK=X==="coah"?80:X==="coprop"?75:X==="colife"?80:81;
  const miss=missedPool(part,"all").length,n=S.set.qd||10;let tot=0,seen=0;BANK.forEach(i=>{if(i.p==part&&i.t==="q"){tot++;if(S.it[i.id])seen++}});
  const dsRow=(X==="coprop"||X==="cocas")?('<div class="row" style="gap:8px;margin-top:8px"><a class="btn" href="Colorado_PC_Complete_Dump_Sheets.pdf" target="_blank" rel="noopener" style="flex:1;padding:13px 8px;font-size:1em;text-align:center;text-decoration:none;font-weight:700;border:2px solid #0e7c66;box-sizing:border-box">📄 Dump Sheets PDF</a><button class="btn" '+(X==="coprop"?"data-propdumpsheet":"data-casdumpsheet")+' style="flex:1;padding:13px 8px;font-size:1em;font-weight:700;border:2px solid #0A1B33;background:#0A1B33;color:#fff">🎧 Dump Sheets Audio</button></div>'):"";
  return `<section class="section"><div class="ledger qd" style="border:2px solid #0e7c66">
  <h3 style="margin:0 0 4px">Drill</h3><div class="small muted">Answer. Miss one and you get the fact in one line, then it comes back until you know it. Weakest areas first. ${seen} of ${tot} questions seen.</div>
  <button class="btn pri qdgo" data-qd="smart" style="font-size:1.15em;padding:16px">▶ Start drilling · ${n} questions</button>
  <button class="btn pri" ${AU[0]} style="font-size:1.15em;padding:16px;width:100%;margin-top:8px;background:#F4B740;color:#0A1B33;border-color:#F4B740">🎧 Car audio · ${AU[1]} · offline</button>
  ${dsRow}
  <button class="btn" data-hearmiss style="width:100%;margin-top:8px;padding:14px;font-size:1.05em">🎧 Hear my misses${miss?` · ${miss}`:""} · adapts to you</button>
  <div class="row" style="gap:8px;margin-top:8px"><button class="btn" data-qd="missed" ${miss?"":"disabled"}>Redo my misses · ${miss}</button><button class="btn" data-mock="${MK}">Timed exam · ${MK} questions</button><button class="btn" data-mock="20">Short exam · 20</button></div>
  </div></section>`}catch(_){return prev?prev():""}}})();
