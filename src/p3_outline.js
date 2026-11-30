/* ================= EA Part 3: IRS content-outline topics (1A–4C) and topic drills (Nov 30 2026) =================
   Owner: "updated accordingly part 3" after practising in another app that labels every Part 3 question with the IRS outline
   code (1B Requirements for EAs, 2A Power of attorney, 3A Collection...). Every Part 3 question now gets one code, picked by
   keywords inside its own domain (first match wins, most specific first; otherwise the domain's catch-all topic).
   Part 3 home: an "IRS outline topics" list with question counts and how many you missed last time; tapping one limits every
   study mode to that topic until cleared. Each Part 3 question shows its code. Loaded inside the bank section of app.html. */
const P3SUB=[
 ["1A","Practice before the IRS",null],
 ["1B","Requirements for enrolled agents",/enrollment|Form 23\b|Form 8554|Form 2587|special enrollment exam|\bPTIN\b|continuing education|\b72 hours\b|\b16 hours\b|inactive (roster|status)|enrolled retirement plan agent|renew(al|ing)? (of )?(enrollment|PTIN)/i],
 ["1C","Sanctionable acts",/disreputable|sanction|censure|suspen(d|sion)|disbar|10\.5[0-2]|10\.60|Office of Professional Responsibility|\bOPR\b|reprimand|incompeten/i],
 ["1D","Rules and penalties",/6694|6695|6700|6701|6713|7216|7407|10\.2\d|10\.3[0-7]|conflict(ing)? (of )?interest|contingent fee|solicitation|advertis|client records|due diligence|preparer penalt|aiding and abetting|best practices|Form 8867|furnish(ed)? a copy/i],
 ["2A","Power of attorney",/power of attorney|Form 2848|Form 8821|\bCAF\b|tax information authorization|third.party designee|Form 56\b|endorse|negotiate (a|the) (refund )?check/i],
 ["2B","Building the taxpayer's case",/transcript|e-Services|criminal|Form 4506|preliminary|engagement letter|competen(ce|t) to handle/i],
 ["2C","Taxpayer financial situation",/Form 433|collection information statement|ability to pay|reasonable collection potential|\bRCP\b|national standard|local standard|allowable (living )?expense|quick sale|bankruptcy|equity in/i],
 ["2D","Supporting documentation",/substantiat|receipts?\b|Cohan|reconstruct|documentation|adequate records|274\(d\)/i],
 ["2E","Legal authority and references",/revenue ruling|revenue procedure|private letter ruling|\bPLR\b|technical advice|regulation|Internal Revenue Bulletin|\bIRB\b|precedent|authority|tax court|court of federal claims|district court|court of appeals|supreme court|acquiesce|\bIRM\b/i],
 ["2F","Related issues",null],
 ["3A","Representing a taxpayer in collection",/levy|lien|installment agreement|offer in compromise|currently not collectible|\bCNC\b|collection due process|\bCDP\b|Collection Appeals|seizure|Form 9465|Form 656|\bCSED\b|trust fund recovery|\bTFRP\b|passport|collection statute/i],
 ["3B","Penalties and interest abatement",/abate|first.time|reasonable cause|penalty relief|interest suspension|failure.to.(file|pay)|accuracy.related|\b665[14]\b|\b666[23]\b|\b6404\b|Form 843/i],
 ["3C","Representing a taxpayer in audits/examinations",null],
 ["3D","Representing a taxpayer before Appeals",/appeal|Form 12203|Form 12153|\bprotest\b|30-day letter|docketed|petition|small (tax )?case|90-day letter|notice of deficiency|statutory notice/i],
 ["4A","Accuracy",null],
 ["4B","Record maintenance",/retain|retention|keep (a |the )?(cop(y|ies)|records?|list)|records? (for|of) (at least )?\d/i],
 ["4C","Electronic filing",/e-file|electronic(ally)? fil|\bERO\b|\bEFIN\b|Form 8879|Form 8878|Form 8453|acknowledg|reject|\bIP PIN\b|Form 8948|Pub(lication)? 1345|Form 8633|transmi/i],
];
/* most specific first, inside each domain; catch-alls last */
const P3ORDER={1:["1C","1D","1B","1A"],2:["2A","2C","2D","2F*","2B","2E","2F"],3:["3A","3B","3D","3C"],4:["4C","4B","4A"]};
const P3REL=/statute of limitations|\b6501\b|\b6511\b|refund claim|claim for (a )?refund|Form 843|FOIA|Freedom of Information|identity theft|Form 14039|Taxpayer Advocate|\bTAS\b|innocent spouse|Form 8857|1040-X|amended return/i;
let p3sub="";try{p3sub=sessionStorage.getItem("ea-p3sub")||""}catch(_){}
let p3Tagged=0;
function p3Tag(){if(p3Tagged===BANK.length)return;p3Tagged=BANK.length;const M={};P3SUB.forEach(x=>M[x[0]]=x);
  for(const i of BANK){if(i.p!==3)continue;const t=[i.s,i.f,i.b,(i.opts||[]).join(" "),i.ex].filter(Boolean).join(" ");let code=null;
    for(const c of P3ORDER[i.d]||[]){if(c==="2F*"){if(P3REL.test(t)){code="2F";break}continue}const re=M[c]&&M[c][2];if(!re||re.test(t)){code=c;break}}
    i.sub=code||(P3ORDER[i.d]||["1A"]).slice(-1)[0]}}
function p3Name(c){const x=P3SUB.find(s=>s[0]===c);return x?x[1]:""}
(function(){
  const BPO=BP;BP=function(p){const r=BPO(p);if(p==3&&p3sub){p3Tag();return r.filter(i=>i.sub===p3sub)}return r};
  const RH=renderHome;renderHome=function(){const out=RH.apply(this,arguments);try{if(part===3)p3HomeBlock()}catch(e){}return out};
  /* every Part 3 study mode except the mock exam keeps only the chosen topic, topped up from that topic so the length stays the same */
  const NS=newSess;newSess=function(mode,q,n,entries,newIds){try{if(part===3&&p3sub&&mode!=="mock"&&Array.isArray(q)){p3Tag();
      const missed=i=>{const r=S.it&&S.it[i.id];return r&&r[4]===0?0:r?2:1},on=i=>i&&i.p===3&&i.sub===p3sub;
      if(Array.isArray(entries)){const want=entries.length,keepE=entries.filter(e=>e.learn||on(BYID[e.id])),ids=new Set(keepE.map(e=>e.id));
        const more=shuffle(BP(3).filter(i=>i.t==="q"&&!ids.has(i.id))).sort((x,y)=>missed(x)-missed(y)).slice(0,Math.max(0,want-keepE.length)).map(i=>mkEntry(i));
        entries=keepE.concat(more);q=entries.map(e=>BYID[e.id]).filter(Boolean)}
      else{const want=q.length,keep=q.filter(on),ids=new Set(keep.map(i=>i.id));
        const more=shuffle(BP(3).filter(i=>i.t==="q"&&!ids.has(i.id))).sort((x,y)=>missed(x)-missed(y));q=keep.concat(more).slice(0,Math.max(1,want))}}}catch(e){}
    return NS.call(this,mode,q,n,entries,newIds)};
  const RS=renderSession;renderSession=function(){const out=RS.apply(this,arguments);try{p3SessChip()}catch(e){}return out};
})();
function p3HomeBlock(){p3Tag();if(document.getElementById("p3out"))return;const f=document.getElementById("filters");const sec=document.querySelector("#view section.xp")||(f&&f.closest("details.more"))||(f&&f.closest("section"));if(!sec)return;
  const all=(function(){const save=p3sub;p3sub="";const r=BP(3);p3sub=save;return r})();
  const cnt={},miss={};for(const i of all){if(i.t!=="q")continue;cnt[i.sub]=(cnt[i.sub]||0)+1;const r=S.it&&S.it[i.id];if(r&&r[4]===0)miss[i.sub]=(miss[i.sub]||0)+1}
  const el=document.createElement("section");el.className="section";el.id="p3out";
  el.innerHTML=`${p3sub?`<div class="p3on"><span>🎯 Drilling only <b>${p3sub} · ${esc(p3Name(p3sub))}</b> (${cnt[p3sub]||0} questions). Every mode below uses just this topic.</span><button class="btn small" data-p3sub="">Show all topics</button></div>`:""}
   <details class="more"${p3sub?" open":""}><summary><b>IRS outline topics (1A–4C)</b><span class="small muted">The same codes the IRS Part 3 outline and review courses use. Tap one to drill only that topic.</span></summary>
   <div class="p3list">${P3SUB.map(([c,n])=>`<button class="p3row${p3sub===c?" on":""}" data-p3sub="${c}"><b>${c}</b><span>${esc(n)}</span><em>${cnt[c]||0} q${miss[c]?` · <i>${miss[c]} missed</i>`:""}</em></button>`).join("")}</div></details>`;
  sec.parentNode.insertBefore(el,sec);
  const ps=document.querySelector("#view .pstrip");if(ps&&!ps.querySelector("[data-p3open]")){const x=document.createElement("button");x.className="btn small";x.dataset.p3open="1";x.textContent=p3sub?`🎯 ${p3sub} topic`:"🎯 IRS topics 1A–4C";ps.appendChild(x)}}
function p3SessChip(){if(typeof sess==="undefined"||!sess||!sess.queue)return;const cur=sess.queue[sess.pos];const it=cur&&BYID[cur.id];if(!it||it.p!==3)return;p3Tag();
  const m=document.querySelector("#view .card .meta");if(!m||m.querySelector(".p3chip"))return;const s=document.createElement("span");s.className="p3chip";s.textContent=`IRS ${it.sub} · ${p3Name(it.sub)}`;m.appendChild(s)}
document.addEventListener("click",e=>{const o=e.target.closest("[data-p3open]");if(o){e.preventDefault();e.stopPropagation();const d=document.querySelector("#p3out details");if(d)d.open=true;const t=document.getElementById("p3out");if(t)t.scrollIntoView({block:"start",behavior:"smooth"});return}},true);
document.addEventListener("click",e=>{const b=e.target.closest("[data-p3sub]");if(!b)return;e.preventDefault();e.stopPropagation();p3sub=b.dataset.p3sub||"";try{sessionStorage.setItem("ea-p3sub",p3sub)}catch(_){}
  if(typeof _BP==="object")_BP.n=-1;render();setTimeout(()=>{const t=document.getElementById("p3out");if(t)t.scrollIntoView({block:"start",behavior:"smooth"})},30)},true);
(function(){const st=document.createElement("style");st.textContent=`.p3list{display:grid;gap:6px;padding:6px 12px 12px}.p3row{display:grid;grid-template-columns:38px 1fr auto;gap:8px;align-items:center;text-align:left;padding:10px;border:1px solid var(--line);border-radius:10px;background:var(--surface);color:var(--fg);font:inherit;cursor:pointer;min-height:44px}.p3row b{font-family:ui-monospace,monospace}.p3row em{font-style:normal;font-size:13px;color:var(--muted)}.p3row em i{font-style:normal;color:#c2410c}.p3row.on{border-color:var(--accent);background:color-mix(in srgb,var(--accent) 10%,var(--surface))}.p3on{display:flex;gap:10px;align-items:center;justify-content:space-between;flex-wrap:wrap;padding:10px 12px;margin-bottom:8px;border-radius:10px;background:color-mix(in srgb,var(--accent) 12%,transparent)}.p3chip{display:inline-block;margin-left:6px;padding:2px 8px;border-radius:999px;font-size:12px;background:var(--sunk);color:var(--muted)}`;document.head.appendChild(st)})();
