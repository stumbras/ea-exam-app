/* 🎲 More brain game battles (owner: "4 connect, other smart games"): Reversi (Othello rules) and Mancala (Kalah rules:
   4 seeds in 6 pits; a last seed in your store gives another turn; a last seed in your own empty pit captures the pit
   across). Same flow as kids_duel.js: friend on one phone or robot Easy/Medium/Hard. */
KDU_G.push({k:"rv",ic:"⚪",n:"Reversi",d:"Flip the board to your color"},{k:"mc",ic:"🫘",n:"Mancala",d:"Sow seeds, fill your store"});
/* ---------- Reversi ---------- */
const RVW=[100,-20,10,5,5,10,-20,100,-20,-50,-2,-2,-2,-2,-50,-20,10,-2,1,1,1,1,-2,10,5,-2,1,0,0,1,-2,5,5,-2,1,0,0,1,-2,5,10,-2,1,1,1,1,-2,10,-20,-50,-2,-2,-2,-2,-50,-20,100,-20,10,5,5,10,-20,100];
function rvNew(){const b=Array(64).fill(0);b[27]=b[36]=2;b[28]=b[35]=1;return{b,p:1,w:0,last:-1,pass:0}}
function rvFlips(b,i,p){if(b[i])return[];const r=i>>3,c=i&7,o=3-p,F=[];for(const[dr,dc]of[[-1,-1],[-1,0],[-1,1],[0,-1],[0,1],[1,-1],[1,0],[1,1]]){const L=[];let rr=r+dr,cc=c+dc;
    while(rr>=0&&rr<8&&cc>=0&&cc<8&&b[rr*8+cc]===o){L.push(rr*8+cc);rr+=dr;cc+=dc}if(L.length&&rr>=0&&rr<8&&cc>=0&&cc<8&&b[rr*8+cc]===p)F.push(...L)}return F}
function rvMoves(b,p){const M=[];for(let i=0;i<64;i++){if(b[i])continue;const f=rvFlips(b,i,p);if(f.length)M.push([i,f])}return M}
function rvCount(b){let a=0,z=0;for(const v of b){if(v===1)a++;else if(v===2)z++}return[a,z]}
function rvDo(G,i){const f=rvFlips(G.b,i,G.p);if(!f.length||G.w)return false;G.b[i]=G.p;f.forEach(x=>G.b[x]=G.p);G.last=i;G.pass=0;G.p=3-G.p;
  if(!rvMoves(G.b,G.p).length){if(!rvMoves(G.b,3-G.p).length){const[a,z]=rvCount(G.b);G.w=a>z?1:z>a?2:3}else{G.p=3-G.p;G.pass=1}}try{kBeep("ok")}catch(_){}return true}
function rvEval(b){let s=0;for(let i=0;i<64;i++)s+=b[i]===2?RVW[i]:b[i]===1?-RVW[i]:0;return s+(rvMoves(b,2).length-rvMoves(b,1).length)*3}
function rvMini(b,d,p,a,be){const M=rvMoves(b,p);if(!d)return rvEval(b);if(!M.length){if(!rvMoves(b,3-p).length){const[x,z]=rvCount(b);return(z-x)*1000}return rvMini(b,d-1,3-p,a,be)}
  let v=p===2?-1e9:1e9;for(const[i,f]of M){const nb=b.slice();nb[i]=p;f.forEach(x=>nb[x]=p);const s=rvMini(nb,d-1,3-p,a,be);if(p===2){v=Math.max(v,s);a=Math.max(a,v)}else{v=Math.min(v,s);be=Math.min(be,v)}if(a>=be)break}return v}
function rvBot(G,lv){const M=rvMoves(G.b,2);if(!M.length)return-1;if(lv==="1"&&Math.random()<.5)return M[Math.floor(Math.random()*M.length)][0];const d=lv==="1"?1:lv==="2"?3:4;let best=M[0][0],bv=-1e9;
  for(const[i,f]of M){const nb=G.b.slice();nb[i]=2;f.forEach(x=>nb[x]=2);const v=rvMini(nb,d-1,1,-1e9,1e9)+(lv==="3"?0:Math.random()*4);if(v>bv){bv=v;best=i}}return best}
function rvView(G){const can=new Set(KDU.vs==="bot"&&G.p===2||G.w?[]:rvMoves(G.b,G.p).map(m=>m[0])),[a,z]=rvCount(G.b);
  return `<div class="krv">${G.b.map((v,i)=>`<button data-du="rv:${i}" class="${can.has(i)?"can":""}${i===G.last?" last":""}">${v?`<i class="d${v}"></i>`:""}</button>`).join("")}</div>
  <div class="kbts">⚫ ${kDuWho(1)}: ${a} · ⚪ ${kDuWho(2)}: ${z}${G.pass?` · ${G.p===1?"⚪":"⚫"} had no move and passed`:""}</div>`}
/* ---------- Mancala (Kalah) ---------- */
function mcNew(){const b=Array(14).fill(4);b[6]=b[13]=0;return{b,p:1,w:0,last:-1,msg:""}}
function mcSow(b,p,i){let n=b[i];b[i]=0;let j=i;const skip=p===1?13:6;while(n){j=(j+1)%14;if(j===skip)continue;b[j]++;n--}let extra=false;const store=p===1?6:13;
  if(j===store)extra=true;else{const mine=p===1?j<6:j>6&&j<13;if(mine&&b[j]===1&&b[12-j]>0){b[store]+=b[12-j]+1;b[j]=0;b[12-j]=0}}
  const s1=b.slice(0,6).reduce((x,y)=>x+y,0),s2=b.slice(7,13).reduce((x,y)=>x+y,0);let over=false;if(!s1||!s2){b[6]+=s1;b[13]+=s2;for(let k=0;k<6;k++){b[k]=0;b[k+7]=0}over=true}return{extra,over,j}}
function mcDo(G,i){if(G.w)return false;const mine=G.p===1?i>=0&&i<6:i>6&&i<13;if(!mine||!G.b[i])return false;const r=mcSow(G.b,G.p,i);G.last=r.j;
  if(r.over){G.w=G.b[6]>G.b[13]?1:G.b[13]>G.b[6]?2:3}else if(!r.extra)G.p=3-G.p;G.msg=r.extra&&!r.over?"Last seed in the store: go again!":"";try{kBeep("ok")}catch(_){}return true}
function mcMini(b,d,p,a,be){if(!d||(b.slice(0,6).every(x=>!x)||b.slice(7,13).every(x=>!x)))return b[13]-b[6];const pits=p===1?[5,4,3,2,1,0]:[12,11,10,9,8,7];let v=p===2?-1e9:1e9;
  for(const i of pits){if(!b[i])continue;const nb=b.slice(),r=mcSow(nb,p,i),np=r.over?p:r.extra?p:3-p,s=r.over?nb[13]-nb[6]:mcMini(nb,d-1,np,a,be);if(p===2){v=Math.max(v,s);a=Math.max(a,v)}else{v=Math.min(v,s);be=Math.min(be,v)}if(a>=be)break}return v}
function mcBot(G,lv){const P=[12,11,10,9,8,7].filter(i=>G.b[i]);if(lv==="1"&&Math.random()<.45)return P[Math.floor(Math.random()*P.length)];const d=lv==="1"?2:lv==="2"?5:8;let best=P[0],bv=-1e9;
  for(const i of P){const nb=G.b.slice(),r=mcSow(nb,2,i),v=(r.over?nb[13]-nb[6]:mcMini(nb,d-1,r.extra?2:1,-1e9,1e9))+(lv==="3"?0:Math.random()*.6);if(v>bv){bv=v;best=i}}return best}
function mcView(G){const act=i=>!G.w&&!(KDU.vs==="bot"&&G.p===2)&&G.b[i]&&(G.p===1?i<6:i>6&&i<13);const pit=i=>`<button data-du="mc:${i}" class="kmncp${act(i)?" can":""}${G.last===i?" last":""}"><b>${G.b[i]}</b><span>${"•".repeat(Math.min(G.b[i],12))}</span></button>`;
  return `<div class="kmncb"><div class="kmncs s2"><b>${G.b[13]}</b><i>${KDU.vs==="bot"?"🤖":"P2"}</i></div><div class="kmncr t">${[12,11,10,9,8,7].map(pit).join("")}</div><div class="kmncr b">${[0,1,2,3,4,5].map(pit).join("")}</div><div class="kmncs s1"><b>${G.b[6]}</b><i>${KDU.vs==="bot"?"You":"P1"}</i></div></div>
  <div class="kbts">Your pits are the bottom row${KDU.vs==="bot"?"":" for Player 1, the top row for Player 2"}. Seeds move to the right, then around.${G.msg?` <b>${G.msg}</b>`:""}</div>`}
/* hook into kids_duel.js */
(function(){const S=kDuStart;kDuStart=function(){if(KDU.g==="rv"||KDU.g==="mc"){KDU.G=KDU.g==="rv"?rvNew():mcNew();KDU.st="play";KDU.msg="";KDU.paid=0;kDuDraw();try{slEv("feature",{f:"duel_"+KDU.g+"_"+KDU.vs})}catch(_){}return}return S()};
  const C=kDuClick;kDuClick=function(a){if(KDU&&KDU.st==="play"&&(a.startsWith("rv:")||a.startsWith("mc:"))){KDU.msg="";const G=KDU.G;if(KDU.vs==="bot"&&G.p===2)return;const ok=a[0]==="r"?rvDo(G,+a.slice(3)):mcDo(G,+a.slice(3));kDuDraw();if(ok)kDuBotTurn();return}return C(a)};
  const B=kDuBotTurn;kDuBotTurn=function(){if(!KDU||KDU.st!=="play"||(KDU.g!=="rv"&&KDU.g!=="mc"))return B();const G=KDU.G;if(KDU.vs!=="bot"||G.w||G.p!==2)return;clearTimeout(KDU.t);
    KDU.t=setTimeout(()=>{if(!KDU||KDU.G!==G||G.w||G.p!==2)return;if(KDU.g==="rv"){const i=rvBot(G,KDU.lv);if(i<0){G.p=1}else rvDo(G,i)}else mcDo(G,mcBot(G,KDU.lv));kDuDraw()},700)};
  const R=kDuRules;kDuRules=function(g){return g==="rv"?"⚫ Black goes first. Place a disc so it traps a line of the other color between your new disc and one of yours (across, up and down, or diagonal). Every trapped disc flips to your color. No move? You pass. Most discs at the end wins. Corners are gold!"
    :g==="mc"?"Tap one of your pits to pick up all its seeds and drop one in each pit going around (skipping the other player's store). Last seed in your store: go again! Last seed in an empty pit on your side: capture it plus the seeds across. When one side is empty, the game ends and the store with the most seeds wins.":R(g)};
  const st=document.createElement("style");st.textContent=`.krv{display:grid;grid-template-columns:repeat(8,1fr);gap:2px;width:min(94vw,440px);margin:0 auto;background:#0d4d2a;padding:4px;border-radius:10px}
.krv button{aspect-ratio:1;border:0;padding:0;background:#1a8a4a;display:flex;align-items:center;justify-content:center;border-radius:3px}.krv button.last{background:#23a85b}.krv button.can::after{content:"";width:22%;height:22%;border-radius:50%;background:rgba(255,255,255,.45)}
.krv i{width:82%;height:82%;border-radius:50%}.krv i.d1{background:radial-gradient(circle at 35% 30%,#666,#111 65%);box-shadow:0 2px 0 #000}.krv i.d2{background:radial-gradient(circle at 35% 30%,#fff,#d8d8d8 65%);box-shadow:0 2px 0 #888}
.kmncb{display:grid;grid-template-columns:44px minmax(0,1fr) 44px;grid-template-rows:auto auto;box-sizing:border-box;gap:6px;width:min(100%,460px);margin:6px auto;padding:8px;background:#8a5a2b;border-radius:22px}
.kmncs{grid-row:1/3;display:flex;flex-direction:column;align-items:center;justify-content:center;background:#5e3a17;border-radius:18px;color:#ffe9b8}.kmncs.s2{grid-column:1;grid-row:1/3}.kmncs.s1{grid-column:3;grid-row:1/3}.kmncs b{font-size:24px}.kmncs i{font-style:normal;font-size:12px}
.kmncr{grid-column:2;display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:4px}.kmncr.t{grid-row:1}.kmncr.b{grid-row:2}.kmncp{width:100%;min-width:0;aspect-ratio:1;border:0;border-radius:50%;background:#5e3a17;color:#ffe9b8;display:flex;flex-direction:column;align-items:center;justify-content:center;padding:2px}
.kmncp b{font-size:18px}.kmncp span{font-size:9px;line-height:.9;word-break:break-all;max-width:80%;color:#ffcf6e}.kmncp.can{box-shadow:0 0 0 3px #ffd54a}.kmncp.last{background:#7a4c1f}`;document.head.appendChild(st)})();
