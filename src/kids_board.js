/* ================= Kids: 💬 Message Board (owner Nov 30 2026: "add message board, real live chat moderated by me the owner
   and Tomas, people can add feature requests or chat"; "add warning that bad behavior will be recorded, tracked and reported") =================
   Server: solvinglife-seo /mb. Since Dec 15 2026 (owner: "use ai to screen and approve message board posts immediately, if ai
   dont know send me email") every player post is screened by AI on the server: safe posts show at once, clearly bad ones are
   refused, and anything the AI is not sure about waits for a grown-up moderator and is emailed to the owner (moderator page:
   mod.html with the moderator key). Links, emails, phone numbers, addresses, usernames and meet-ups are refused. Tomas's posts appear at once
   with his App Creator badge; the owner's posts appear as Admin. The board refreshes every 10 s while open. */
const KMBURL="https://solvinglife-seo.linaskerbelis.workers.dev/mb";
let kMbData={m:[],mine:[]},kMbBusy=false,kMbTimer=null,kMbKind="chat",kMbMsg="";
function kMbId(){try{return kLbK().id}catch(_){return ""}}
function kMbLoad(){if(kMbBusy||!navigator.onLine)return;kMbBusy=true;fetch(KMBURL+"?pid="+encodeURIComponent(kMbId())).then(r=>r.json()).then(d=>{kMbData=d||kMbData;kMbBusy=false;if(KV.scr==="board")kMbPaint()}).catch(()=>{kMbBusy=false})}
function kMbWhen(ts){const s=Math.max(0,(Date.now()-ts)/1000);return s<60?"now":s<3600?Math.floor(s/60)+" min":s<86400?Math.floor(s/3600)+" h":Math.floor(s/86400)+" d"}
function kMbRow(r,pending){const tag=r.role==="creator"?'<em class="klbhb">🛠️ App Creator</em>':r.role==="admin"?'<em class="klbhb kmbadm">⭐ Admin</em>':"";
  return `<div class="kmbr ${pending?"pend":""} ${r.kind==="idea"?"idea":""}"><span class="kmba">${esc(r.av||"🧠")}</span><div><b>${esc(r.nick)}</b>${tag}<i>${r.kind==="idea"?"💡 idea · ":""}${pending?"⏳ waiting for a grown-up to check · ":""}${kMbWhen(r.ts)}</i><p>${esc(r.text)}</p></div></div>`}
function kMbPaint(){const box=document.getElementById("kmblist");if(!box)return;const D=kMbData;
  box.innerHTML=(D.m&&D.m.length?D.m.map(r=>kMbRow(r)).join(""):'<p class="ksmall">No messages yet. Be the first! Share an idea for the app or say hi.</p>')+(D.mine||[]).map(r=>kMbRow(r,1)).join("");
  const s=document.getElementById("kmbstat");if(s)s.textContent=kMbMsg;}
function kBoardView(v){v.innerHTML=`<div class="kids">${kToastHtml()}${kTop("💬 Message Board","home")}
  <div class="kcard kmbwarn"><b>⚠️ Board rules</b><p>Be kind. No bullying, bad words, or personal info: no full names, school, address, phone, email, social media or meet-ups. Every post is checked by our safety filter before anyone sees it, and a grown-up looks at anything it is not sure about. <b>Bad behavior is recorded, tracked and reported</b>, and players who break the rules are blocked.</p></div>
  <div class="kcard"><div class="kmbtabs"><button class="${kMbKind==="chat"?"on":""}" data-k="mbkind" data-v="chat">💬 Chat</button><button class="${kMbKind==="idea"?"on":""}" data-k="mbkind" data-v="idea">💡 Feature idea</button></div>
  <textarea id="kmbtext" maxlength="200" rows="3" placeholder="${kMbKind==="idea"?"What should we add to the app?":"Say something nice…"}"></textarea>
  <div class="kmbrow"><span class="ksmall" id="kmbstat"></span><button class="kbtn" data-k="mbsend">Send</button></div></div>
  <div class="kcard"><div class="kh">Latest</div><div id="kmblist"><p class="ksmall">Loading…</p></div></div></div>`;
  kMbPaint();kMbLoad();clearInterval(kMbTimer);kMbTimer=setInterval(()=>{if(KV.scr!=="board"){clearInterval(kMbTimer);return}if(document.visibilityState==="visible")kMbLoad()},10000)}
function kMbSend(){const t=document.getElementById("kmbtext"),text=(t&&t.value||"").trim();if(text.length<2){kMbMsg="Type a message first.";kMbPaint();return}
  if(!KS().setup){kMbMsg="Make your profile first.";kMbPaint();return}try{kLbSync(true)}catch(_){}
  kMbMsg="Sending…";kMbPaint();fetch(KMBURL,{method:"POST",headers:{"content-type":"text/plain"},body:JSON.stringify({id:kMbId(),kind:kMbKind,text})}).then(r=>r.json()).then(d=>{
    if(d&&d.ok){if(t)t.value="";kMbMsg=d.st==="ok"?"✅ Posted!":"✅ Sent! A grown-up will check it soon.";kMbLoad()}else kMbMsg="⚠️ "+((d&&d.msg)||"Couldn't send. Try again.");kMbPaint()}).catch(()=>{kMbMsg="⚠️ No connection. Try again.";kMbPaint()})}
(function(){
  if(typeof renderKids!=="function")return;
  const RK=renderKids;renderKids=function(){if(KV&&KV.scr==="board"){const v=document.getElementById("view");if(v){kBoardView(v);return}}const r=RK.apply(this,arguments);
    try{if(KV.scr==="home"&&KS().setup&&!document.getElementById("kmbbtn")){const s=document.getElementById("klbstrip")||document.querySelector(".kpilot");if(s)s.insertAdjacentHTML("afterend",'<button class="kmbbtn" id="kmbbtn" data-k="board">💬 Message Board <b>chat &amp; ideas ›</b></button>')}}catch(_){}return r};
  document.addEventListener("click",e=>{const b=e.target.closest&&e.target.closest("[data-k]");if(!b||!document.querySelector(".kids"))return;const k=b.dataset.k;
    if(k==="board"){e.stopPropagation();e.preventDefault();KV={scr:"board"};renderKids();scrollTo(0,0)}
    else if(k==="mbsend"){e.stopPropagation();e.preventDefault();kMbSend()}
    else if(k==="mbkind"){e.stopPropagation();e.preventDefault();kMbKind=b.dataset.v;const t=document.getElementById("kmbtext"),keep=t?t.value:"";renderKids();const t2=document.getElementById("kmbtext");if(t2)t2.value=keep}},true);
  const st=document.createElement("style");st.textContent=`.kmbbtn{display:flex;justify-content:space-between;align-items:center;width:100%;margin:0 0 10px;padding:12px 16px;border:0;border-radius:16px;background:linear-gradient(135deg,#60a5fa,#a78bfa);color:#0b1033;font:inherit;font-size:16px;font-weight:900;cursor:pointer}.kmbbtn b{font-size:14px}
.kmbwarn{background:rgba(250,204,21,.12)!important;border-color:rgba(250,204,21,.5)!important}.kmbwarn p{margin:6px 0 0;font-size:14px;line-height:1.45}
.kmbtabs{display:flex;gap:8px;margin-bottom:8px}.kmbtabs button{flex:1;min-height:42px;border-radius:12px;border:1px solid rgba(255,255,255,.25);background:rgba(255,255,255,.08);color:inherit;font:inherit;font-weight:800;cursor:pointer}.kmbtabs button.on{background:#ffd54a;color:#3b2400;border-color:#ffd54a}
#kmbtext{width:100%;box-sizing:border-box;border-radius:12px;border:0;padding:10px 12px;font:inherit;font-size:16px;resize:vertical}.kmbrow{display:flex;justify-content:space-between;align-items:center;gap:8px;margin-top:8px}
.kmbr{display:flex;gap:10px;padding:10px 0;border-top:1px solid rgba(255,255,255,.1)}.kmbr:first-child{border-top:0}.kmbr.pend{opacity:.6}.kmbr.idea p{border-left:3px solid #ffd54a;padding-left:8px}.kmba{font-size:26px;line-height:1}
.kmbr b{font-size:15px}.kmbr i{display:block;font-style:normal;font-size:12px;opacity:.7;margin-top:2px}.kmbr p{margin:4px 0 0;font-size:15px;line-height:1.4;word-break:break-word}.kmbadm{background:linear-gradient(135deg,#86efac,#22c55e)!important;color:#052e16!important}`;document.head.appendChild(st)})();

/* ================= Kids: 💌 Comments for the developers (owner Dec 15 2026: "add in app page to leave comments") =================
   A private page: the comment goes to the same grown-up moderator queue as board posts (kind "idea", text starts "FEEDBACK:").
   Other players never see it unless a moderator approves it. Works in the store app without the Message Board switch,
   because nothing from other players is shown here. */
(function(){
  if(typeof renderKids!=="function")return;let fbMsg="";
  function fbView(v){v.innerHTML=`<div class="kids">${kTop("💌 Comments","home")}
  <div class="kcard"><div class="kh">Tell the developers</div><p class="ksmall" style="font-size:15px;line-height:1.5">What do you like? What is broken? What should we add? Your comment goes only to the grown-ups who make the app. Do not write your real name, address, phone or school.</p>
  <textarea id="kfbtext" maxlength="185" rows="4" placeholder="Write your comment or idea…" style="width:100%;box-sizing:border-box;border-radius:12px;border:0;padding:10px 12px;font:inherit;font-size:16px;resize:vertical"></textarea>
  <div class="kmbrow"><span class="ksmall" id="kfbstat">${esc(fbMsg)}</span><button class="kbtn" data-k="fbsend">Send</button></div></div></div>`}
  function fbSend(){const t=document.getElementById("kfbtext"),s=document.getElementById("kfbstat"),text=(t&&t.value||"").trim();const say=m=>{fbMsg=m;if(s)s.textContent=m};
    if(text.length<3)return say("Type a comment first.");if(!KS().setup)return say("Make your profile first.");try{kLbSync(true)}catch(_){}
    say("Sending…");fetch(KMBURL,{method:"POST",headers:{"content-type":"text/plain"},body:JSON.stringify({id:kMbId(),kind:"idea",text:("FEEDBACK: "+text).slice(0,200)})}).then(r=>r.json()).then(d=>{
      if(d&&d.ok){if(t)t.value="";say("✅ Sent! Thank you, we read every comment.");try{slEv("feedback","kids")}catch(_){}}else say("⚠️ "+((d&&d.msg)||"Couldn't send. Try again."))}).catch(()=>say("⚠️ No connection. Try again."))}
  const RK=renderKids;renderKids=function(){if(KV&&KV.scr==="fb"){const v=document.getElementById("view");if(v){fbView(v);return}}const r=RK.apply(this,arguments);
    try{if(KV.scr==="home"&&KS().setup&&!document.getElementById("kfbbtn")){const s=document.getElementById("kmbbtn")||document.getElementById("klbstrip")||document.querySelector(".kpilot");if(s)s.insertAdjacentHTML("afterend",'<button class="kmbbtn" id="kfbbtn" data-k="fb" style="background:linear-gradient(135deg,#fde68a,#f59e0b)">💌 Comments for the developers <b>tell us ›</b></button>')}}catch(_){}return r};
  document.addEventListener("click",e=>{const b=e.target.closest&&e.target.closest("[data-k]");if(!b||!document.querySelector(".kids"))return;const k=b.dataset.k;
    if(k==="fb"){e.stopPropagation();e.preventDefault();fbMsg="";KV={scr:"fb"};renderKids();scrollTo(0,0)}
    else if(k==="fbsend"){e.stopPropagation();e.preventDefault();fbSend()}},true);
})();
