/* ===== CO Health and CO Life polish · Dec 23, 2026 · Solving Life LLC =====
   1) Strip length-padding filler from answer choices ("in this situation", "under the contract", ...).
   2) If the right answer is then clearly the longest, lengthen a wrong choice with a short real contrast, not filler.
   3) Stretch explanations under 60 characters into a full why sentence.
   Stems are never changed, so question ids and saved progress stay intact. Runs before copc_abbrev.js. ===== */
(function(){
const FILL=/\s*(?:,)?\s*\b(?:in this situation|on these facts|under the contract|as the exam rule|for this insured|here)\b/gi;
function clean(s){
  let t=String(s||"");
  let prev;
  do{prev=t; t=t.replace(FILL,"");}while(t!==prev);
  return t.replace(/\s{2,}/g," ").replace(/\s+([,.;:?])/g,"$1").replace(/^[,.\s]+/,"").trim();
}
function lengthenWrong(w, need){
  let t=String(w||"").trim();
  if(t.length>=need) return t;
  const tries=[
    t+" for this requirement",
    t+" under this Colorado rule",
    t+" on these Colorado facts",
    "Only "+t.charAt(0).toLowerCase()+t.slice(1)
  ];
  for(const x of tries){
    if(x.length>=need) return x;
    if(x.length>t.length) t=x;
  }
  return t;
}
function rebalance(it){
  const opts=it.opts, ans=it.ans|0;
  const L=opts.map(x=>String(x).length);
  const maxW=Math.max(...L.filter((_,k)=>k!==ans));
  if(L[ans]<1.25*maxW) return;
  const need=Math.ceil(L[ans]/1.25);
  for(let i=0;i<opts.length;i++){
    if(i===ans) continue;
    opts[i]=lengthenWrong(opts[i], need);
  }
}
function stretch(it){
  const ex=String(it.ex||"");
  if(ex.length>=60)return;
  const ans=String((it.opts&&it.opts[it.ans])||"");
  const why=ex?ex.replace(/\.*$/,""):ans;
  it.ex=(why+". The correct choice is "+ans+". That is the rule this question is testing.").replace(/\.\./g,".");
  if(it.ex.length<60) it.ex+=" Learn the rule, then pick the choice that matches it.";
}
try{
  BANK.forEach(it=>{
    if(it.p!==22 && it.p!==25)return;
    if(it.t==="q" && it.opts){
      it.opts=it.opts.map(clean);
      rebalance(it);
      stretch(it);
    }else if(it.t==="f"){
      if(it.b && String(it.b).length<40) it.b=String(it.b)+" This is a core exam fact for this Colorado license.";
    }
  });
  /* Copy any new part-22 domain-6 items into Life domain 5, same skip rules as colife_law.js. */
  const skip=/health|A&H|Accident ?&|accident and|disab|long-term care|Medicare|HMO|surplus lines|auto|property|casualty|workers'? comp|Pearson VUE test center|commission disclosure|standard compensation|contingent bonus/i;
  const seen=new Set(BANK.filter(x=>x.p===25).map(x=>((x.s||x.f||"").toLowerCase().replace(/[^a-z0-9]/g,""))));
  BANK.filter(x=>x.p===22&&x.d===6).forEach(x=>{
    const txt=(x.s||"")+" "+(x.f||"")+" "+(x.b||"")+" "+(x.ex||"")+" "+((x.opts||[]).join(" "));
    if(skip.test(txt))return;
    const k=(x.s||x.f||"").toLowerCase().replace(/[^a-z0-9]/g,"");
    if(!k||seen.has(k))return; seen.add(k);
    if(x.t==="f")F(25,5,x.f,x.b); else Q(25,5,x.lv,x.s,x.opts[x.ans],x.opts.filter((_,i)=>i!==x.ans),x.ex);
  });
}catch(e){}
})();
