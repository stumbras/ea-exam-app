/* ================= CO Health: "Hear my misses" adaptive audio (Dec 11, 2026, Solving Life LLC) =================
   Reads aloud only the questions you missed (drills, 10-question sets, 20/80 exams), newest misses first:
   the question, the correct answer, why, then "Remember: answer". Uses the phone's own voice, so it works offline
   and changes every time you drill. Best on-device English voice is picked automatically. */
(function(){
const ss=window.speechSynthesis;let q=[],i=0,on=false,box=null,rate=1;
function voice(){try{const v=ss.getVoices().filter(x=>/^en(-|_)US/i.test(x.lang)||/^en/i.test(x.lang));
  const pref=[/premium/i,/enhanced/i,/natural/i,/neural/i,/Samantha/i,/Ava/i,/Google US English/i,/Allison/i,/Zoe/i,/Joelle/i];
  for(const p of pref){const f=v.find(x=>p.test(x.name)&&/en(-|_)US/i.test(x.lang));if(f)return f}
  return v.find(x=>/en(-|_)US/i.test(x.lang))||v[0]||null}catch(_){return null}}
function clean(t){return String(t||"").replace(/C\.R\.S\./g,"Colorado statute").replace(/&/g," and ").replace(/(\d)%/g,"$1 percent").replace(/\(([^)]*)\)/g,", $1,").replace(/\s+/g," ").trim()}
function lines(it){const a=it.opts&&it.ans!=null?it.opts[it.ans]:"";return [clean(it.s),"Answer: "+clean(a)+".",clean(it.ex),"Remember: "+clean(a)+"."]}
function say(t,done){const u=new SpeechSynthesisUtterance(t);const v=voice();if(v)u.voice=v;u.rate=rate;u.onend=done;u.onerror=done;ss.speak(u)}
function next(){if(!on)return;if(i>=q.length){on=false;draw("Done. Drill again, then come back: this list changes with every miss.");return}
  const L=lines(q[i]);let k=0;draw();
  const step=()=>{if(!on)return;if(k>=L.length){i++;setTimeout(next,700);return}const t=L[k++];if(!t||t==="Answer: ."){step();return}say(t,()=>setTimeout(step,k===1?900:350))};step()}
function draw(msg){if(!box)return;const it=q[i];box.querySelector(".lsnow").innerHTML=msg?`<b>${msg}</b>`:it?`<div class="small muted">${i+1} of ${q.length}</div><div style="margin:6px 0"><b>${esc(it.s)}</b></div><div>✅ ${esc(it.opts[it.ans])}</div>`:"";
  box.querySelector("[data-ls='pp']").textContent=on?"⏸ Pause":"▶ Play"}
function esc(s){return String(s||"").replace(/[&<>]/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;"}[c]))}
function open(){if(!ss){alert("This phone has no speech voice.");return}
  q=missedPool(part,"all").slice(0,60);i=0;on=false;try{rate=+(localStorage.getItem("ls_rate")||1)}catch(_){}
  if(box)box.remove();box=document.createElement("div");box.style.cssText="position:fixed;inset:0;z-index:9999;overflow:auto;background:var(--bg,#fff);color:inherit;padding:16px";
  box.innerHTML=`<div style="max-width:640px;margin:0 auto"><button class="btn" data-ls="x">‹ Back</button>
  <h2 style="margin:10px 0 4px">🎧 Hear my misses</h2><div class="small muted">${q.length?`${q.length} questions you missed, newest first. Each one: the question, the right answer, why, then the answer again.`:"No misses yet. Drill 10 questions or take a short exam first, then come back."} Uses your phone's voice, works offline. Keep the screen on while it plays.</div>
  <div class="lsnow" style="margin:14px 0;min-height:70px"></div>
  <div class="row" style="gap:6px"><button class="btn pri" data-ls="pp" style="padding:14px 22px">▶ Play</button><button class="btn" data-ls="prev">⏮</button><button class="btn" data-ls="skip">⏭</button>
  <span class="small" style="margin-left:6px">Speed</span><button class="btn" data-lr="0.9">0.9×</button><button class="btn" data-lr="1">1×</button><button class="btn" data-lr="1.2">1.2×</button></div></div>`;
  document.body.appendChild(box);draw()}
function stop(){on=false;try{ss.cancel()}catch(_){}}
document.addEventListener("click",e=>{const t=e.target.closest("[data-hearmiss],[data-ls],[data-lr]");if(!t)return;
  if(t.hasAttribute("data-hearmiss")){e.preventDefault();open();return}
  if(!box||!box.contains(t))return;e.preventDefault();const a=t.dataset.ls;
  if(t.dataset.lr){rate=+t.dataset.lr;try{localStorage.setItem("ls_rate",rate)}catch(_){}return}
  if(a==="x"){stop();box.remove();box=null;return}
  if(a==="pp"){if(on){stop();draw()}else if(q.length){on=true;if(i>=q.length)i=0;next()}return}
  if(a==="skip"){stop();i=Math.min(q.length,i+1);on=true;next();return}
  if(a==="prev"){stop();i=Math.max(0,i-1);on=true;next();return}});
try{ss&&ss.getVoices();if(ss)ss.onvoiceschanged=()=>{}}catch(_){}
})();
