/* ---------- TUTOR (Dec 7 2026): "Explain my mistake" and "Ask the tutor" on the answer screen of EA Parts 1-3,
   Series 65 and EDPNA. Server: sync.solvinglifewith.com POST /api/tutor (sync/tutor.js), signed-in users only (token from cloud_sync.js).
   EA current window (EAY 2026) sends ea1/ea2/ea3 (tax year 2025); the next window (EAY 2027) sends ea_next (tax year 2026). ---------- */
function tutorExam(p){if(p>=1&&p<=3)return EAY===2027?"ea_next":"ea"+p;return p===5?"s65":p===6?"edpna":+p===22?"co_ah":+p===23?"co_prop":+p===24?"co_cas":""}
let tuBusy=false;const TU_URL="https://sync.solvinglifewith.com/api/tutor";
function tutorToken(){try{const c=JSON.parse(localStorage.getItem("slCloud")||"null");return c&&c.token||""}catch(_){return ""}} // cloud_sync.js keeps its session here (its code is private to its own scope)
function tutorHtml(it,ok){if(!tutorExam(it.p))return "";
  return `<div class="tutor" style="margin-top:10px">${ok?"":`<button class="btn small" id="tuexplain">Explain my mistake</button> `}<button class="btn ghost small" id="tuopen">Ask the tutor</button>
  <div id="tuform" hidden style="margin-top:8px"><div class="row"><input id="tuask" maxlength="500" autocomplete="off" placeholder="Your question about this item" aria-label="Your question for the tutor" style="flex:1;min-width:0;font:16px var(--sans,system-ui);padding:10px 12px;border:1px solid var(--line);border-radius:8px;background:var(--bg);color:var(--fg)"><button class="btn pri small" id="tusend">Ask</button></div></div>
  <div class="explain" id="tuout" hidden aria-live="polite" style="white-space:pre-wrap;margin-top:8px"></div></div>`}
function tutorPayload(ask){const s=sess,cur=s.queue[s.pos],it=BYID[cur.id],V=view4(cur,it);
  const opts=V.opts||it.opts||[],typed=V.kind==="typed";
  const q=it.t==="f"&&!opts.length?(it.f||V.stem):(V.stem||it.s||"");
  return {exam:tutorExam(it.p),part:it.p<=3?it.p:0,question:String(q||"").slice(0,2000),choices:typed?[]:opts.slice(0,6),
    picked:typed?String(s.typed||""):(s.sel!=null&&opts[s.sel]!=null?opts[s.sel]:""),correct:typed?String(V.key||""):(opts[V.ans]!=null?opts[V.ans]:(it.b||"")),
    explanation:String(V.ex||it.ex||it.b||"").slice(0,3000),ask:ask||""}}
function tutorShow(text,src){const o=document.getElementById("tuout");if(!o)return;o.hidden=false;o.textContent="";
  const lines=String(text).split("\n"),i=lines.findIndex(l=>/^Source:/i.test(l.trim()));
  const main=document.createElement("div");main.textContent=(i<0?lines:lines.filter((_,k)=>k!==i)).join("\n").trim();o.appendChild(main);
  if(i>=0){const c=document.createElement("div");c.className="small";c.style.marginTop="6px";c.style.fontWeight="600";c.textContent=lines[i].trim();o.appendChild(c)}
  if(src){const n=document.createElement("div");n.className="small muted";n.style.marginTop="6px";n.textContent=src;o.appendChild(n)}}
async function tutorAsk(ask){if(tuBusy)return;const o=document.getElementById("tuout");if(!o)return;
  const tok=tutorToken();if(!tok){tutorShow("Sign in to use the tutor.");if(typeof window.slCloudOpen==="function")window.slCloudOpen();return}
  tuBusy=true;o.hidden=false;o.textContent="Thinking…";const id=sess&&sess.queue[sess.pos]&&sess.queue[sess.pos].id;
  try{const r=await fetch(TU_URL,{method:"POST",headers:{"content-type":"application/json",authorization:"Bearer "+tok},body:JSON.stringify(tutorPayload(ask))}),st=r.status,j=await r.json().catch(()=>({}));
    if(!(sess&&sess.queue[sess.pos]&&sess.queue[sess.pos].id===id))return; // moved on to the next question
    if(st===200&&j.ok)tutorShow(j.text,"AI tutor, a study aid, not tax or legal advice."+(j.left!=null?" "+j.left+" left today.":""));
    else tutorShow(st===401?"Please sign in again to use the tutor.":(j.msg||j.error||"The tutor is not available right now."))}
  catch(_){tutorShow("You seem to be offline. The tutor needs a connection.")}
  finally{tuBusy=false}}
function tutorClick(b){if(b.id==="tuexplain"){b.disabled=true;tutorAsk("");return true}
  if(b.id==="tuopen"){const f=document.getElementById("tuform");if(f){f.hidden=!f.hidden;const i=document.getElementById("tuask");if(i&&!f.hidden){i.focus();i.onkeydown=e=>{if(e.key==="Enter"){e.preventDefault();e.stopPropagation();const v=i.value.trim();if(v)tutorAsk(v)}}}}return true}
  if(b.id==="tusend"){const i=document.getElementById("tuask"),v=i&&i.value.trim();if(v)tutorAsk(v);return true}
  return false}
