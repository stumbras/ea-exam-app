// Ad tracking: ?utm_source=&utm_campaign= is kept for 60 days and rides along with intake forms (page field) and partner forms (heard field) (Dec 11 2026).
(function(){try{var K="sl_src",u=new URLSearchParams(location.search),so=(u.get("utm_source")||"").toLowerCase().replace(/[^a-z0-9_-]/g,"").slice(0,20),ca=(u.get("utm_campaign")||"").toLowerCase().replace(/[^a-z0-9_-]/g,"").slice(0,30);
if(so)localStorage.setItem(K,JSON.stringify({s:so+(ca?"/"+ca:""),t:Date.now()}));
if(!so&&!localStorage.getItem(K)){var rh="";try{rh=new URL(document.referrer).hostname.replace(/^www\./,"")}catch(e){}
if(rh&&rh.indexOf("solvinglife")<0){var M=[[/reddit/,"reddit"],[/nextdoor/,"nextdoor"],[/craigslist/,"craigslist"],[/facebook|fb\.com|fb\.me|messenger/,"facebook"],[/instagram/,"instagram"],[/tiktok/,"tiktok"],[/^x\.com|twitter|^t\.co$/,"x"],[/youtube|youtu\.be/,"youtube"],[/linkedin|lnkd/,"linkedin"],[/yelp/,"yelp"],[/quora/,"quora"],[/chatgpt|openai/,"chatgpt"],[/perplexity/,"perplexity"],[/claude\.ai/,"claude"],[/gemini/,"gemini"],[/google/,"google"],[/bing/,"bing"],[/duckduckgo/,"duckduckgo"],[/yahoo/,"yahoo"]],hit="";
for(var i=0;i<M.length;i++)if(M[i][0].test(rh)){hit=M[i][1];break}
localStorage.setItem(K,JSON.stringify({s:(hit||"ref-"+rh.replace(/[^a-z0-9.-]/g,"").slice(0,20)),t:Date.now()}))}}
var v=JSON.parse(localStorage.getItem(K)||"null");var src=v&&Date.now()-v.t<5184e6?v.s:"";if(!src)return;
var go=function(){document.querySelectorAll('form[action="/api/intake"],form[action="/api/partner"]').forEach(function(f){f.addEventListener("submit",function(){var p=f.querySelector('[name=page]');
if(p){if(p.value.indexOf(" src=")<0)p.value=(p.value+" src="+src).slice(0,80)}else{var h=f.querySelector('[name=heard]');if(!h){h=document.createElement("input");h.type="hidden";h.name="heard";f.appendChild(h)}if(h.value.indexOf("src=")<0)h.value=(h.value+" src="+src).trim().slice(0,160)}})})};
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",go);else go()}catch(e){}})();
// Referral codes: ?ref=CODE is kept for 60 days, fills the "Referral code" box and rides along with the form (Dec 11 2026).
(function(){try{var K="sl_ref",q=new URLSearchParams(location.search).get("ref");q=q&&q.toUpperCase().replace(/[^A-Z0-9]/g,"").slice(0,12);
if(q&&q.length>=3)localStorage.setItem(K,JSON.stringify({c:q,t:Date.now()}));
var v=JSON.parse(localStorage.getItem(K)||"null");var code=v&&Date.now()-v.t<5184e6?v.c:"";
window.slRef=code;
var go=function(){document.querySelectorAll('form[action="/api/intake"],form[action="/api/partner"]').forEach(function(f){if(f.id==="insurance-form")return;var r=f.querySelector('[name=ref]');
if(!r&&code){r=document.createElement("input");r.type="hidden";r.name="ref";f.appendChild(r)}if(r&&code&&!r.value)r.value=code})};
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",go);else go()}catch(e){}})();
// Floating AI helper: price estimate + AI intake. Small, closed by default, never pops up on its own.
(function(){
if(/^\/(ai-intake|insurance)(\.html)?\/?$/.test(location.pathname)||/^\/ai-intake/.test(location.pathname))return;
var css=".sla-pill{position:fixed;left:16px;bottom:16px;z-index:60;border:0;border-radius:999px;padding:11px 16px;background:linear-gradient(135deg,#0A1B33,#0E7C66);color:#FBF6EC;font:600 15px Outfit,system-ui,sans-serif;box-shadow:0 8px 22px rgba(10,27,51,.28);cursor:pointer}.sla-pill b{color:#F4B740}.sla-p{position:fixed;left:16px;bottom:70px;z-index:61;width:min(360px,calc(100vw - 32px));max-height:min(560px,calc(100vh - 100px));overflow:auto;background:#fff;color:#0A1B33;border-radius:18px;box-shadow:0 18px 40px rgba(10,27,51,.3);padding:18px;font:15px/1.45 Outfit,system-ui,sans-serif}.sla-p[hidden]{display:none}.sla-p h3{margin:0 0 4px;font:600 20px Fraunces,Georgia,serif}.sla-p textarea{width:100%;box-sizing:border-box;min-height:78px;border:1px solid rgba(10,27,51,.25);border-radius:12px;padding:10px;font:inherit}.sla-b{display:inline-flex;align-items:center;justify-content:center;border:0;border-radius:999px;padding:10px 14px;font:600 15px Outfit,system-ui;cursor:pointer;text-decoration:none;background:#0E7C66;color:#fff;margin:8px 6px 0 0}.sla-b.l{background:#F3EEE3;color:#0A1B33}.sla-x{float:right;border:0;background:none;font-size:22px;cursor:pointer;color:#0A1B33}.sla-r{margin-top:10px;border-top:1px solid rgba(10,27,51,.1);padding-top:8px}.sla-r div{display:flex;justify-content:space-between;gap:10px;padding:3px 0}.sla-t{font-weight:700;font-size:18px;border-top:1px solid rgba(10,27,51,.15);margin-top:4px;padding-top:6px}.sla-n{font-size:13px;opacity:.8}.sla-tags{font-size:12px;letter-spacing:.04em;text-transform:uppercase;color:#0E7C66;font-weight:700}@media(max-width:700px){.sla-pill{padding:10px 13px;font-size:14px}}.sla-pill{transition:transform .18s ease,opacity .18s ease}.sla-pill.sla-away{transform:translateY(150%);opacity:0;pointer-events:none}@media(prefers-reduced-motion:reduce){.sla-pill{transition:none}}";
var st=document.createElement("style");st.textContent=css;document.head.appendChild(st);
var pill=document.createElement("button");pill.type="button";pill.className="sla-pill";pill.setAttribute("aria-expanded","false");pill.innerHTML="✨ <b>AI</b> estimate &amp; intake";
var p=document.createElement("div");p.className="sla-p";p.hidden=true;p.setAttribute("role","dialog");p.setAttribute("aria-label","AI estimate and intake");
p.innerHTML='<button class="sla-x" type="button" aria-label="Close">×</button><p class="sla-tags">Smart · Safe · Fast · Accurate</p><h3>Free AI price estimate</h3><p style="margin:2px 0 8px">Describe your situation in your own words. No SSN or account numbers.</p><textarea id="sla-q" maxlength="800" placeholder="Example: married, 2 kids, W-2 jobs, DoorDash on the side, sold some stocks, need 2023 and 2024"></textarea><button class="sla-b" type="button" id="sla-go">Estimate my price</button><div id="sla-out" aria-live="polite"></div><div class="sla-r" style="border:0"><a class="sla-b" href="/ai-intake">✨ Start AI intake</a><a class="sla-b l" href="/get-started">Regular form</a><a class="sla-b l" href="/pricing">All prices</a></div>';
document.body.appendChild(pill);document.body.appendChild(p);
function tog(o){p.hidden=!o;pill.setAttribute("aria-expanded",o?"true":"false");if(o)setTimeout(function(){document.getElementById("sla-q").focus()},50)}
pill.onclick=function(){tog(p.hidden)};p.querySelector(".sla-x").onclick=function(){tog(false)};
document.addEventListener("keydown",function(e){if(e.key==="Escape"&&!p.hidden)tog(false)});
function esc(s){return String(s).replace(/[&<>]/g,function(c){return{"&":"&amp;","<":"&lt;",">":"&gt;"}[c]})}
var lastQ="";
function show(d){var o=document.getElementById("sla-out");if(d.error){o.textContent=d.error;return}
if(d.locked){o.innerHTML='<div class="sla-r"><div class="sla-t"><span>Estimated total</span><span>$'+d.total+'</span></div><p class="sla-n">'+d.count+' items found. '+esc(d.notes[0])+'</p><p style="margin:8px 0 4px"><b>See the full line-by-line breakdown</b>: enter your email or mobile (or both). We send your estimate and a free consultation offer. No spam.</p><input id="sla-e" type="email" autocomplete="email" placeholder="Email" style="width:100%;box-sizing:border-box;padding:10px;border-radius:10px;border:1px solid rgba(10,27,51,.25);margin:4px 0"><input id="sla-ph" type="tel" autocomplete="tel" placeholder="Mobile (for text)" style="width:100%;box-sizing:border-box;padding:10px;border-radius:10px;border:1px solid rgba(10,27,51,.25);margin:4px 0"><button class="sla-b" type="button" id="sla-un">Show full breakdown</button></div>';
document.getElementById("sla-un").onclick=function(){var e=document.getElementById("sla-e").value.trim(),ph=document.getElementById("sla-ph").value.trim();if(!/@.+\./.test(e)&&ph.replace(/\D/g,"").length<10){alert("Enter a valid email or a 10-digit mobile.");return}run(e,ph)};return}
o.innerHTML='<div class="sla-r">'+d.lines.map(function(l){return"<div><span>"+esc(l[0])+"</span><span>$"+l[1]+"</span></div>"}).join("")+'<div class="sla-t"><span>Estimated total</span><span>$'+d.total+'</span></div><p class="sla-n">'+d.notes.map(esc).join(" ")+'</p><p><b>Next:</b> lock in this price with the AI intake (3 minutes), or reply to our message for a free consultation.</p></div>'}
function run(e,ph){var o=document.getElementById("sla-out");o.textContent="Thinking…";fetch("/api/ai/estimate",{method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify({text:lastQ,email:e||"",phone:ph||"",page:location.pathname,ref:window.slRef||""})}).then(function(r){return r.json()}).then(show).catch(function(){o.textContent="Could not reach the estimator. See /pricing."})}
document.getElementById("sla-go").onclick=function(){var q=document.getElementById("sla-q").value.trim();if(q.length<3){document.getElementById("sla-out").textContent="Tell us a little about your situation.";return}lastQ=q;run()};
// Dec 27 2026: the pill is fixed bottom-left and was sitting on top of form fields at some widths
// (measured: covered the Email field at 1280px, overlapped it by 23px at 1440px). The bottom-right
// corner is already taken by .reach, so instead of moving it the pill now steps out of the way
// whenever its own corner would cover a field, and slides back as soon as the field scrolls clear.
(function(){try{
var SEL="input:not([type=hidden]):not([type=submit]),select,textarea,button[type=submit]",PAD=10,away=false,queued=false;
function clash(){
  if(!p.hidden)return false;                       // panel open: user is using it on purpose
  var pw=pill.offsetWidth,ph=pill.offsetHeight;if(!pw||!ph)return false;
  var L=16,R=16+pw,B=window.innerHeight-16,T=B-ph; // the pill's resting rectangle
  var els=document.querySelectorAll(SEL);
  for(var i=0;i<els.length;i++){var e=els[i];
    if(e.type==="hidden"||e.offsetParent===null)continue;
    var r=e.getBoundingClientRect();
    if(!r.width||!r.height)continue;
    if(r.bottom<-PAD||r.top>window.innerHeight+PAD)continue;
    if(r.left<R+PAD&&r.right>L-PAD&&r.top<B+PAD&&r.bottom>T-PAD)return true}
  return false}
function sync(){queued=false;var want=clash();if(want!==away){away=want;pill.classList.toggle("sla-away",want)}}
function ping(){if(!queued){queued=true;requestAnimationFrame(sync)}}
addEventListener("scroll",ping,{passive:true});addEventListener("resize",ping,{passive:true});
addEventListener("focusin",ping);addEventListener("focusout",ping);
var _tog=tog;tog=function(o){_tog(o);ping()};
pill.onclick=function(){tog(p.hidden)};p.querySelector(".sla-x").onclick=function(){tog(false)};
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",ping);else ping();
setTimeout(ping,600);setTimeout(ping,1800);   // late-loading fonts/layout shift
}catch(e){}})();
})();
