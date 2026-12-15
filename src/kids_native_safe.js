/* ---------- Kids app from Google Play / App Store (?app=native): children's-store safe mode ----------
   No chat or user-to-user content: the Message Board, live Brain Battle (online codes) and the online leaderboard
   are switched off. Everything else (lessons, games, pass-and-play battles vs friend/robot) works offline as before.
   Progress saving stays a grown-up step ("Parents: save progress"). The website keeps all features. */
(function(){
let nat=false;try{nat=/[?&]app=native/.test(location.search)||localStorage.getItem("slNative")==="1"}catch(_){}
if(!nat)return;
try{const st=document.createElement("style");st.textContent="#instcard{display:none!important}";(document.head||document.documentElement).appendChild(st)}catch(_){}
/* Dec 15 2026: the kids store app must not show the website bar (All apps, Home, Tax & bookkeeping help): those are links out of a children's app to the tax business. The bar is added at the edge (x-slb), so it is hidden here and its links are removed. Kids app only; the adult store app keeps it. */
try{if(/[?&]kids\b/.test(location.search)){const sb=document.createElement("style");sb.textContent=".slb,[class^=\"slb-\"],[class*=\" slb-\"]{display:none!important}";(document.head||document.documentElement).appendChild(sb);const zap=()=>{try{document.querySelectorAll(".slb,[class^=\"slb-\"],[class*=\" slb-\"]").forEach(e=>e.remove())}catch(_){}};if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",zap);else zap();setTimeout(zap,1500)}}catch(_){}
const off=()=>"";
try{kBtCard=off}catch(_){} try{kBtOpen=function(){}}catch(_){}
try{kLbCard=off}catch(_){} try{kInCard=off}catch(_){} try{kLbStrip=off}catch(_){} try{kLbSync=function(){}}catch(_){} try{kHbPut=function(){}}catch(_){}
try{kMbLoad=function(){}}catch(_){} try{kMbSend=function(){}}catch(_){}
try{kBoardView=function(v){v.innerHTML=`<div class="kids">${kTop("Becoming Genius","home")}<div class="kcard"><div class="kh">📚 Keep learning!</div><div class="ksmall">Tap the home button to pick your next lesson or game.</div></div></div>`}}catch(_){}
const BAD=new Set(["board","mbkind","mbsend"]);
const scrub=r=>{try{r.querySelectorAll("[data-k],.kbtcard").forEach(e=>{if(e.classList.contains("kbtcard")||BAD.has(e.getAttribute("data-k")))e.remove()})}catch(_){}};
const start=()=>{scrub(document);new MutationObserver(m=>{for(const x of m)for(const n of x.addedNodes)if(n.nodeType===1)scrub(n.parentNode||n)}).observe(document.documentElement,{childList:true,subtree:true})};
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",start);else start();
})();
