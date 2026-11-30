/* ================= Estimated grade levels everywhere =================
   Kids (and parents) measure "smart" by school grade, so every knowledge area and every Genius Short shows one.
   - Topic grade range: the U.S. school grades where that material is usually taught (an estimate).
   - Your grade in a topic: for core subjects, the adaptive subject level (kGrade). For other topics, where the
     child lands inside the topic's range, from real answers (accuracy), finished lessons or lab rounds.
   Nothing here is an official test score; screens say "about" and "estimate". */
const KGR_AREA={"q:flags":[1,5],"q:maps":[2,6],"q:space":[2,6],"q:tesla":[3,7],"q:spacex":[3,7],"q:math":[1,9],"q:science":[1,9],"q:bee":[1,8],"q:words":[1,8],"q:code":[2,9],
 "h:law":[5,9],"h:biz":[4,8],"h:sci2":[3,7],"h:eng2":[4,8],"h:doc":[4,8],"h:inv":[3,7],"h:af":[4,8],"h:sf":[4,8],"h:cyb":[4,8],"h:us":[3,8],"h:eu":[5,9],"h:as":[5,9],"h:wh":[5,9],
 "h:osw":[2,6],"h:osm":[2,6],"h:osp":[1,5],"h:osa":[1,5],"h:osl":[4,8],"h:web":[2,6],"h:cli":[4,8],"h:bones":[3,7],"h:musc":[3,7],"h:organ":[3,7],"h:germ":[3,7],"h:meds":[5,9],"h:medw":[5,9],"h:cell":[5,9],
 "l:money":[4,8],"l:gov":[4,8],"l:law":[5,9],"l:crypto":[6,9],"l:cyber":[5,9],"l:med":[5,9],"l:eng":[4,8],"l:sci":[4,8],"l:logic":[5,9],"l:biz":[4,8],"l:inv":[3,7],"l:mil":[4,8],"l:pilot":[5,9],"l:body":[4,8],"l:ai":[4,8],
 "j:body":[4,8],"j:cyber":[4,8],"j:court":[5,9],"j:biz":[4,8],"j:circ":[4,8]};
/* each Genius Short: grades where the idea is usually taught (estimate) */
const KGR_SH={venus:[2,5],lightning:[2,5],googol:[3,6],words:[2,5],earth:[2,5],flags:[1,4],bug:[3,6],ev:[3,6],rockets:[3,6],law:[5,8],money:[3,6],bones:[2,5],germs:[2,5],heart:[2,5],nature:[3,6],mach:[4,7],gps:[4,7],cyber:[3,6],usa:[3,6],pyramid:[3,6],ai:[4,7],
 profit:[4,7],fairtest:[4,7],triangles:[4,7],vaccine:[5,8],printing:[5,8],paper:[4,7],passwords:[3,6],terminal:[5,8],muscles:[3,6],antibiotics:[5,8],dna:[6,9],branches:[4,7],blockchain:[7,9],phishing:[4,7],flight:[5,8],adhominem:[6,9],circuits:[4,7],linux:[5,8],taskmgr:[4,7],binsearch:[5,8],
 inflation:[6,9],supplydemand:[5,8],interest:[5,8],brackets:[7,9],greenhouse:[5,8],blackhole:[6,9],photosynthesis:[4,7],atoms:[5,8],plates:[5,8],lightspeed:[5,8],packets:[6,9],encryption:[6,9],hallucinate:[5,8],billrights:[5,8],jury:[5,8],athens:[5,8],neurons:[6,9],sleep:[3,6],coinflip:[5,7],percent:[5,7],
 reuse:[4,7],regen:[5,8],nepal:[3,6],timezones:[4,7],spelling:[3,5],prefixes:[3,6],spotlight:[2,5],permissions:[3,6],updates:[3,6],itis:[5,8],stages:[5,8],patent:[6,9],gsuit:[6,9],bloodtypes:[6,9],hearsay:[7,9],codes:[5,8],fever:[4,7],mitochondria:[6,9],industrial:[6,9],silkroad:[5,8],
 redmars:[3,6],apollo:[3,6],bluesky:[4,7],icefloats:[4,7],primes:[4,6],negatives:[5,7],loops:[4,7],binary:[4,7],acdc:[6,9],orbit:[5,8],blackbox:[4,7],contract:[5,8],oppcost:[6,9],budget:[3,6],soap:[3,6],babybones:[2,5],liver:[4,7],billlaw:[4,7],ransomware:[5,8],volcano:[3,6],
 falling:[3,6],magnets:[3,5],silentspace:[3,6],moonphases:[2,5],jupiter:[2,5],fractions:[3,5],median:[5,7],algorithm:[2,5],ifelse:[3,6],aibias:[5,8],rule72:[6,9],stocks:[5,8],ballot:[4,7],miranda:[6,9],heartbeats:[2,5],sway:[4,7],spacejunk:[4,7],wifi:[4,7],concrete:[4,7],greatwall:[3,6]};
function kGrN(g){return g>=9?"HS":String(g)}
function kGrRange(b){return b?(b[0]===b[1]?"Gr "+kGrN(b[0]):`Gr ${kGrN(b[0])}–${kGrN(b[1])}`):""}
function kGrRangeLong(b){return b?(b[1]>=9?`about ${kOrd(b[0])} grade to high school`:`about ${kOrd(b[0])}–${kOrd(b[1])} grade`):""}
function kGrRangePlain(b){return b?(b[1]>=9?`${kOrd(b[0])}-grade to high-school`:`${kOrd(b[0])}–${kOrd(b[1])}-grade`):""}
function kShBand(S){return KGR_SH[S[0]]||KGR_AREA[S[1]]||null}
/* the child's estimated grade (hero topics: accuracy above 50%, scaled up only as answers reach 20) */
/* the child's estimated grade inside one area, or null when there is not enough to go on */
function kAreaGrade(a,s){try{const k=KS(),b=KGR_AREA[a.id];
  if(a.kind==="quiz"){const sub=a.sub;if(!s||!s.n||!sub||!k.lv||k.lv[sub]==null)return null;const st=(k.st||{})[sub]||{n:0};const sc=k.scan&&k.scan.done&&k.scan.subs&&k.scan.subs[sub];if(st.n<8&&!sc)return null;return kGrade(k.lv[sub])}
  if(!b)return null;const span=b[1]-b[0];
  if(a.kind==="hero"){if(!s||s.n<6||s.p==null)return null;const f=Math.max(0,Math.min(1,(s.p-50)/40))*Math.min(1,s.n/20);return b[0]+Math.round(span*f)}
  if(a.kind==="les"){const d=s?s.n:0;if(!d)return null;return b[0]+Math.round(span*Math.min(1,d/4))}
  if(a.kind==="job"){const n=s?s.n:0;if(!n)return null;return b[0]+Math.round(span*Math.min(1,n/6))}
  return null}catch(_){return null}}
/* Explorer map chips get a grade badge: white = your estimate, gray = the topic's range */
function kGrChip(a,s){const g=kAreaGrade(a,s),b=KGR_AREA[a.id];if(g!=null)return `<u class="kcg">🎓 you ≈ Gr ${kGrN(g)}</u>`;if(b&&(a.kind==="hero"||a.kind==="les"||a.kind==="job"||a.kind==="quiz"))return `<u class="kcg dim">${kGrRange(b)}</u>`;return ""}
/* the best topics, for the home report card */
function kGrTop(n){try{const A=kCovAreas(),out=[];for(const a of A){if(a.kind==="quiz")continue;const s=kCovStat(a),g=kAreaGrade(a,s);if(g!=null)out.push([g,a])}out.sort((x,y)=>y[0]-x[0]);return out.slice(0,n)}catch(_){return[]}}
(function(){const st=document.createElement("style");st.textContent=`.kcg{display:inline-block;margin-top:3px;font-size:11px;font-weight:900;text-decoration:none;background:#14163a;color:#fff;border-radius:8px;padding:1px 6px}.kcg.dim{background:rgba(0,0,0,.08);color:inherit;font-weight:800;opacity:.75}.kcov .kcg{grid-column:2;justify-self:start;white-space:nowrap}.kcov .kcg.dim{background:rgba(255,255,255,.12)}
.krtop{display:block;font-size:12px;font-weight:800;margin-top:3px}.kshgr{display:flex;align-items:center;justify-content:center;gap:6px;flex-wrap:wrap;margin:2px 0 8px;font-size:13px;font-weight:900}.kshgr b{background:#14163a;color:#fff;border-radius:10px;padding:2px 8px}.kshgr.ok b{background:#1f8a4c}`;document.head.appendChild(st)})();
