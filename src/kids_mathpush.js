/* 🔢 Math first (owner Dec 1 2026: "make sure kids app pushes math"). Every day's 3-step path starts with math:
   the next unfinished step-by-step math track (Fractions & Percents → Algebra → Geometry & Powers), then AMC 8 Prep once it
   unlocks, then daily Math practice when everything is mastered. A locked AMC 8 area opened from anywhere falls back to the
   next math track. Loaded after kids_rotate.js, kids_amc8.js. */
function kMathNext(){try{const L=kLearnState();for(const t of ["mfrac","malg","mgeo","amc8"]){if(t==="amc8"&&!kAmcReady())continue;const n=(KLESS[t]||[]).length;if(n&&!(KLESS[t]||[]).every((_,i)=>L.done[t+i]))return "l:"+t}}catch(_){}return "q:math"}
(function(){
  const KP=kPath;kPath=function(){const p=KP.apply(this,arguments)||[];try{const r=kRot(),m=kMathNext();
    if(!p.some(id=>/^l:(mfrac|malg|mgeo|amc8)$|^q:math$/.test(id))){r.path=[m].concat(p.filter(x=>x!==m)).slice(0,3);persist();return r.path}
    if(p[0]!==m&&p.includes(m)){r.path=[m].concat(p.filter(x=>x!==m));persist();return r.path}}catch(_){}return p};
  const AO=kAreaOpen;kAreaOpen=function(id){if(id==="l:amc8"&&typeof kAmcReady==="function"&&!kAmcReady()){try{kToast=`🔒 AMC 8 Prep unlocks after the math tracks. ${kAmcLeft()} lessons to go: let's do the next one!`}catch(_){}return AO.call(this,kMathNext())}return AO.apply(this,arguments)};
})();
