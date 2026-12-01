/* ---------- Kids app is store-safe: poker removed (no simulated betting for children) ---------- */
(function(){
try{if(typeof KCTBG!=="undefined")for(let i=KCTBG.length-1;i>=0;i--)if(KCTBG[i][0]==="pokerroom")KCTBG.splice(i,1)}catch(_){}
try{if(typeof KCTMENU!=="undefined")delete KCTMENU.pokerroom}catch(_){}
const BAD=new Set(["poker","pokerroom","pkplay","pkpz"]);
function scrub(root){try{(root.querySelectorAll?root:document).querySelectorAll("[data-k]").forEach(e=>{if(BAD.has(e.getAttribute("data-k")))e.remove()})}catch(_){}}
document.addEventListener("click",e=>{const t=e.target.closest&&e.target.closest("[data-k]");if(t&&BAD.has(t.getAttribute("data-k"))){e.stopImmediatePropagation();e.preventDefault();t.remove()}},true);
const start=()=>{scrub(document);new MutationObserver(m=>{for(const r of m)for(const n of r.addedNodes)if(n.nodeType===1){if(n.hasAttribute("data-k")&&BAD.has(n.getAttribute("data-k")))n.remove();else scrub(n)}}).observe(document.documentElement,{childList:true,subtree:true})};
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",start);else start();
})();
