/* Citizenship study videos (owner Nov 30 2026: "add videos to citizenship app now"). 13 short vertical videos, 10 official
   USCIS 2025 civics questions each (question read aloud, then the official answer), made by /home/claude/civics/civ_vid.py
   and served from pwa/video/cit/. Shows a "🎬 Watch & learn" card on the citizenship app home; videos play in a pop-up. */
(function(){
if(typeof render!=="function")return;
const N=13,seen=()=>{try{return JSON.parse(localStorage.getItem("citVidSeen")||"{}")}catch(_){return{}}};
function isCit(){try{return view==="home"&&typeof PARTS!=="undefined"&&PARTS[part]&&PARTS[part].x==="cit"}catch(_){return false}}
function cardHtml(){const s=seen(),done=Object.keys(s).length;
  return `<section class="section" id="citvid"><div class="cvbox"><div class="cvh"><b>🎬 Watch &amp; learn</b><span>${done} of ${N} watched</span></div>
  <p class="cvp">Each video reads 10 official questions and answers out loud. Great for listening practice.</p>
  <div class="cvgrid">${Array.from({length:N},(_,i)=>{const v=i+1,a=(i*10)+1,b=Math.min(128,i*10+10);return `<button class="cvb ${s[v]?"on":""}" data-cv="${v}"><i>${s[v]?"✅":"▶️"}</i><b>Video ${v}</b><em>Questions ${a}–${b}</em></button>`}).join("")}</div></div></section>`}
function play(v){const id=String(v).padStart(2,"0");const m=document.createElement("div");m.className="cvmodal";
  m.innerHTML=`<div class="cvin"><button class="cvx" aria-label="Close">✕</button><video src="video/cit/cit_${id}.mp4" controls playsinline autoplay preload="metadata"></video><div class="cvnav">${v>1?`<button data-go="${v-1}">◀ Video ${v-1}</button>`:"<span></span>"}${v<N?`<button data-go="${v+1}">Video ${v+1} ▶</button>`:"<span></span>"}</div></div>`;
  document.body.appendChild(m);const vid=m.querySelector("video");
  const close=()=>{try{vid.pause()}catch(_){}m.remove();if(isCit())render()};
  m.querySelector(".cvx").onclick=close;m.addEventListener("click",e=>{if(e.target===m)close()});
  m.querySelectorAll("[data-go]").forEach(b=>b.onclick=()=>{try{vid.pause()}catch(_){}m.remove();play(+b.dataset.go)});
  vid.addEventListener("ended",()=>{const s=seen();s[v]=1;try{localStorage.setItem("citVidSeen",JSON.stringify(s))}catch(_){}try{window.slEv&&slEv("engaged","citvid_"+v)}catch(_){}});
  try{window.slEv&&slEv("demo_start","citvid_"+v)}catch(_){}}
const st=document.createElement("style");st.textContent=`.cvbox{border-radius:18px;padding:16px;background:linear-gradient(135deg,#102a49,#2563eb);color:#fff}
.cvh{display:flex;justify-content:space-between;align-items:center;font-size:1.05rem}.cvh span{font-size:.85rem;opacity:.85}.cvp{margin:6px 0 12px;opacity:.9;font-size:.95rem}
.cvgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(140px,1fr));gap:8px}
.cvb{display:flex;flex-direction:column;align-items:flex-start;gap:2px;padding:10px 12px;border-radius:12px;border:1px solid rgba(255,255,255,.3);background:rgba(255,255,255,.1);color:#fff;font:inherit;cursor:pointer;text-align:left}
.cvb i{font-style:normal}.cvb em{font-style:normal;font-size:.8rem;opacity:.85}.cvb.on{background:rgba(34,197,94,.25)}
.cvmodal{position:fixed;inset:0;z-index:9999;background:rgba(0,0,0,.85);display:flex;align-items:center;justify-content:center;padding:12px}
.cvin{position:relative;width:min(420px,100%);max-height:100%;display:flex;flex-direction:column;gap:8px}.cvin video{width:100%;max-height:80vh;border-radius:14px;background:#000}
.cvx{position:absolute;top:-6px;right:-6px;z-index:2;width:40px;height:40px;border-radius:50%;border:0;background:#fff;color:#000;font-size:18px;cursor:pointer}
.cvnav{display:flex;justify-content:space-between;gap:8px}.cvnav button{flex:1;min-height:44px;border:0;border-radius:12px;background:#fff;color:#102a49;font:inherit;font-weight:800;cursor:pointer}`;
document.head.appendChild(st);
const R0=render;render=function(){const r=R0.apply(this,arguments);try{if(isCit()&&!document.getElementById("citvid")){const v=document.getElementById("view");if(v){const fq=document.getElementById("fqbox");const html=cardHtml();if(fq)fq.insertAdjacentHTML("afterend",html);else v.insertAdjacentHTML("afterbegin",html);
  document.querySelectorAll("#citvid [data-cv]").forEach(b=>b.onclick=()=>play(+b.dataset.cv))}}}catch(_){}return r};
})();
