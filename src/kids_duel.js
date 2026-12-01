/* 🎲 Brain game battles (owner: "play chess, battle other games, add battle specific games… checkers… mostly brain
   games"). Three classic two-player strategy games, each playable against a friend on one phone (pass and play, works
   offline and on airplanes) or against a robot with three levels:
   - Checkers (American rules: 8x8, captures are required, multi-jumps continue, kings move both ways one square)
   - Connect Four (7 columns x 6 rows, four in a row wins)
   - Dots and Boxes (4x4 boxes; finishing a box earns a point and another turn) */
let KDU=null;
const KDU_G=[{k:"ck",ic:"🔴",n:"Checkers",d:"Jump and capture. Get kings!"},{k:"c4",ic:"🟡",n:"Connect Four",d:"Four in a row wins"},{k:"db",ic:"🔲",n:"Dots & Boxes",d:"Close boxes, earn turns"}];
const KDU_LV=[["1","🙂 Easy"],["2","🤔 Medium"],["3","🧠 Hard"]];
function kDuOpen(){kDuClose(true);KDU={st:"menu",g:"ck",vs:"bot",lv:"2"};const o=document.createElement("div");o.id="kdu";o.className="kbtov";
  o.addEventListener("click",e=>{e.stopPropagation();const b=e.target.closest("[data-du]");if(b)kDuClick(b.dataset.du)});document.body.appendChild(o);kDuDraw();try{slEv("feature",{f:"duel_open"})}catch(_){}}
function kDuClose(silent){clearTimeout(KDU&&KDU.t);const o=document.getElementById("kdu");if(o)o.remove();KDU=null;if(!silent){try{render()}catch(_){}}}
function kDuWho(p){const G=KDU.G;return KDU.vs==="bot"?(p===1?"You":"Robot 🤖"):"Player "+p}
/* ---------- Connect Four ---------- */
function c4New(){return{b:Array(42).fill(0),p:1,w:0,last:-1,line:[]}}
function c4Drop(b,c,p){for(let r=5;r>=0;r--)if(!b[r*7+c]){b[r*7+c]=p;return r*7+c}return-1}
function c4Win(b){const D=[[0,1],[1,0],[1,1],[1,-1]];for(let r=0;r<6;r++)for(let c=0;c<7;c++){const v=b[r*7+c];if(!v)continue;for(const[dr,dc]of D){const L=[r*7+c];for(let k=1;k<4;k++){const rr=r+dr*k,cc=c+dc*k;if(rr<0||rr>5||cc<0||cc>6||b[rr*7+cc]!==v)break;L.push(rr*7+cc)}if(L.length===4)return{v,L}}}return null}
function c4Score(b,p){let s=0;const o=3-p,W=[];for(let r=0;r<6;r++)for(let c=0;c<7;c++){if(c<4)W.push([0,1,r,c]);if(r<3)W.push([1,0,r,c]);if(r<3&&c<4)W.push([1,1,r,c]);if(r<3&&c>2)W.push([1,-1,r,c])}
  for(const[dr,dc,r,c]of W){let m=0,t=0;for(let k=0;k<4;k++){const v=b[(r+dr*k)*7+c+dc*k];if(v===p)m++;else if(v===o)t++}if(m&&!t)s+=m===3?50:m===2?5:1;if(t&&!m)s-=t===3?60:t===2?5:1}
  for(let r=0;r<6;r++)s+=(b[r*7+3]===p?4:b[r*7+3]===o?-4:0);return s}
function c4Mini(b,d,p,me,a,be){const w=c4Win(b);if(w)return w.v===me?100000+d:-100000-d;if(b.every(x=>x))return 0;if(!d)return c4Score(b,me);
  const cols=[3,2,4,1,5,0,6].filter(c=>!b[c]);if(p===me){let v=-1e9;for(const c of cols){const i=c4Drop(b,c,p);v=Math.max(v,c4Mini(b,d-1,3-p,me,a,be));b[i]=0;a=Math.max(a,v);if(a>=be)break}return v}
  let v=1e9;for(const c of cols){const i=c4Drop(b,c,p);v=Math.min(v,c4Mini(b,d-1,3-p,me,a,be));b[i]=0;be=Math.min(be,v);if(a>=be)break}return v}
function c4Bot(G,lv){const b=G.b.slice(),cols=[3,2,4,1,5,0,6].filter(c=>!b[c]);if(lv==="1"&&Math.random()<.45)return cols[Math.floor(Math.random()*cols.length)];
  const d=lv==="1"?2:lv==="2"?4:6;let best=cols[0],bv=-1e9;for(const c of cols){const i=c4Drop(b,c,2);const v=c4Mini(b,d-1,1,2,-1e9,1e9)+(lv==="3"?0:Math.random()*3);b[i]=0;if(v>bv){bv=v;best=c}}return best}
function c4Play(c){const G=KDU.G;if(G.w||G.b[c])return false;G.last=c4Drop(G.b,c,G.p);const w=c4Win(G.b);if(w){G.w=w.v;G.line=w.L}else if(G.b.every(x=>x))G.w=3;else G.p=3-G.p;try{kBeep("ok")}catch(_){}return true}
function c4View(G){const cells=G.b.map((v,i)=>`<i class="${v?"c"+v:""}${i===G.last?" new":""}${G.line.includes(i)?" win":""}"></i>`).join("");
  return `<div class="kc4">${[0,1,2,3,4,5,6].map(c=>`<button data-du="c4:${c}" aria-label="Column ${c+1}"></button>`).join("")}<div class="kc4g">${cells}</div></div>`}
/* ---------- Checkers ---------- */
function ckNew(){const b=Array(64).fill(0);for(let r=0;r<8;r++)for(let c=0;c<8;c++)if((r+c)%2){if(r<3)b[r*8+c]=2;else if(r>4)b[r*8+c]=1}return{b,p:1,w:0,sel:-1,path:[],last:[],cap:[0,0]}}
function ckDirs(v){const k=v>2,o=v>2?v-2:v;return k?[[-1,-1],[-1,1],[1,-1],[1,1]]:o===1?[[-1,-1],[-1,1]]:[[1,-1],[1,1]]}
function ckOwn(v,p){return v===p||v===p+2}
function ckJumps(b,i,v,acc,out){let any=false;const r=i>>3,c=i&7,p=v>2?v-2:v;for(const[dr,dc]of ckDirs(v)){const r1=r+dr,c1=c+dc,r2=r+2*dr,c2=c+2*dc;if(r2<0||r2>7||c2<0||c2>7)continue;
    const m=r1*8+c1,t=r2*8+c2,mv=b[m];if(mv&&!ckOwn(mv,p)&&!b[t]){any=true;const nb=b.slice();nb[t]=v;nb[i]=0;nb[m]=0;const crown=(p===1&&r2===0)||(p===2&&r2===7);
      if(crown&&v<=2){nb[t]=v+2;out.push({path:acc.concat(t),caps:(acc.caps||[]).concat(m),b:nb})}else{const a2=acc.concat(t);a2.caps=(acc.caps||[]).concat(m);if(!ckJumps(nb,t,v,a2,out))out.push({path:a2,caps:a2.caps,b:nb})}}}return any}
function ckMoves(b,p){const J=[],S=[];for(let i=0;i<64;i++){const v=b[i];if(!ckOwn(v,p))continue;const a=[i];a.caps=[];ckJumps(b,i,v,a,J);
    if(!J.length){const r=i>>3,c=i&7;for(const[dr,dc]of ckDirs(v)){const rr=r+dr,cc=c+dc;if(rr<0||rr>7||cc<0||cc>7||b[rr*8+cc])continue;const nb=b.slice();nb[rr*8+cc]=(p===1&&rr===0)||(p===2&&rr===7)?p+2:v;nb[i]=0;S.push({path:[i,rr*8+cc],caps:[],b:nb})}}}return J.length?J:S}
function ckEval(b){let s=0;for(let i=0;i<64;i++){const v=b[i];if(!v)continue;const r=i>>3,val=v>2?3:1+(v===2?r:7-r)*.04+((i&7)>1&&(i&7)<6?.05:0);s+=v===2||v===4?val:-val}return s}
function ckMini(b,d,p,a,be){const M=ckMoves(b,p);if(!M.length)return p===2?-1000-d:1000+d;if(!d)return ckEval(b);
  if(p===2){let v=-1e9;for(const m of M){v=Math.max(v,ckMini(m.b,d-1,1,a,be));a=Math.max(a,v);if(a>=be)break}return v}let v=1e9;for(const m of M){v=Math.min(v,ckMini(m.b,d-1,2,a,be));be=Math.min(be,v);if(a>=be)break}return v}
function ckBot(G,lv){const M=ckMoves(G.b,2);if(lv==="1"&&Math.random()<.5)return M[Math.floor(Math.random()*M.length)];const d=lv==="1"?1:lv==="2"?3:5;let best=M[0],bv=-1e9;
  for(const m of M){const v=ckMini(m.b,d-1,1,-1e9,1e9)+(lv==="3"?0:Math.random()*.3);if(v>bv){bv=v;best=m}}return best}
function ckApply(G,m){G.cap[G.p-1]+=m.caps.length;G.b=m.b;G.last=m.path;G.sel=-1;G.path=[];G.p=3-G.p;if(!ckMoves(G.b,G.p).length)G.w=3-G.p;try{kBeep("ok")}catch(_){}}
function ckTap(i){const G=KDU.G;if(G.w)return;const M=ckMoves(G.b,G.p);
  if(G.path.length){const pre=G.path,nx=M.filter(m=>pre.every((x,k)=>m.path[k]===x)&&m.path[pre.length]===i);if(nx.length){const np=pre.concat(i),done=nx.find(m=>m.path.length===np.length);if(done)return ckApply(G,done),true;G.path=np;G.sel=i;return true}}
  if(M.some(m=>m.path[0]===i)){G.sel=i;G.path=[i];return true}
  if(ckOwn(G.b[i],G.p)){KDU.msg=M[0].caps.length?"You must jump! A capture is required.":"That piece can't move.";return true}return false}
function ckView(G){const M=ckMoves(G.b,G.p),pre=G.path,tg=new Set(pre.length?M.filter(m=>pre.every((x,k)=>m.path[k]===x)).map(m=>m.path[pre.length]).filter(x=>x!=null):[]),can=new Set(M.map(m=>m.path[0]));
  const bot=KDU.vs==="bot"&&G.p===2;let h="";for(let i=0;i<64;i++){const r=i>>3,c=i&7,dark=(r+c)%2,v=G.b[i];
    h+=`<button class="${dark?"dk":"lt"}${i===G.sel?" sel":""}${tg.has(i)?" tg":""}${G.last.includes(i)?" last":""}" ${dark?`data-du="ck:${i}"`:"disabled"}>${v?`<i class="p${v>2?v-2:v}${v>2?" k":""}${!bot&&!G.w&&!pre.length&&can.has(i)?" can":""}"></i>`:""}</button>`}
  return `<div class="kck">${h}</div><div class="kbts">Captured: 🔴 ${G.cap[0]} · ⚫ ${G.cap[1]}</div>`}
/* ---------- Dots and Boxes (N x N boxes) ---------- */
const DBN=4;
function dbNew(){return{h:Array((DBN+1)*DBN).fill(0),v:Array(DBN*(DBN+1)).fill(0),box:Array(DBN*DBN).fill(0),sc:[0,0],p:1,w:0,last:""}}
function dbSides(G,r,c){return(G.h[r*DBN+c]?1:0)+(G.h[(r+1)*DBN+c]?1:0)+(G.v[r*(DBN+1)+c]?1:0)+(G.v[r*(DBN+1)+c+1]?1:0)}
function dbLine(G,t,i){const A=t==="h"?G.h:G.v;if(G.w||A[i])return false;A[i]=G.p;G.last=t+i;let got=0;for(let r=0;r<DBN;r++)for(let c=0;c<DBN;c++)if(!G.box[r*DBN+c]&&dbSides(G,r,c)===4){G.box[r*DBN+c]=G.p;G.sc[G.p-1]++;got++}
  if(G.box.every(x=>x))G.w=G.sc[0]>G.sc[1]?1:G.sc[1]>G.sc[0]?2:3;else if(!got)G.p=3-G.p;try{if(got)kBeep("ok")}catch(_){}return true}
function dbFree(G){const L=[];G.h.forEach((x,i)=>{if(!x)L.push(["h",i])});G.v.forEach((x,i)=>{if(!x)L.push(["v",i])});return L}
function dbBoxesOf(t,i){const B=[];if(t==="h"){const r=Math.floor(i/DBN),c=i%DBN;if(r>0)B.push([r-1,c]);if(r<DBN)B.push([r,c])}else{const r=Math.floor(i/(DBN+1)),c=i%(DBN+1);if(c>0)B.push([r,c-1]);if(c<DBN)B.push([r,c])}return B}
function dbBot(G,lv){const F=dbFree(G),rnd=a=>a[Math.floor(Math.random()*a.length)];if(lv==="1"&&Math.random()<.4)return rnd(F);
  const take=F.filter(([t,i])=>dbBoxesOf(t,i).some(([r,c])=>dbSides(G,r,c)===3));if(take.length)return rnd(take);
  const safe=F.filter(([t,i])=>dbBoxesOf(t,i).every(([r,c])=>dbSides(G,r,c)<2));if(safe.length)return rnd(safe);
  if(lv!=="3")return rnd(F);/* hard: give away the fewest boxes */let best=F[0],bn=1e9;for(const m of F){const g={h:G.h.slice(),v:G.v.slice(),box:G.box.slice()};(m[0]==="h"?g.h:g.v)[m[1]]=1;
    let n=0,ch=true;while(ch){ch=false;for(let r=0;r<DBN;r++)for(let c=0;c<DBN;c++)if(!g.box[r*DBN+c]&&dbSides(g,r,c)===3){g.box[r*DBN+c]=1;n++;ch=true;if(!g.h[r*DBN+c])g.h[r*DBN+c]=1;else if(!g.h[(r+1)*DBN+c])g.h[(r+1)*DBN+c]=1;else if(!g.v[r*(DBN+1)+c])g.v[r*(DBN+1)+c]=1;else g.v[r*(DBN+1)+c+1]=1}}
    if(n<bn){bn=n;best=m}}return best}
function dbView(G){const S=100/DBN;let h="";
  for(let r=0;r<DBN;r++)for(let c=0;c<DBN;c++){const o=G.box[r*DBN+c];if(o)h+=`<div class="kdbx b${o}" style="left:${c*S}%;top:${r*S}%;width:${S}%;height:${S}%">${o===1?"🔴":"🔵"}</div>`}
  for(let r=0;r<=DBN;r++)for(let c=0;c<DBN;c++){const i=r*DBN+c,v=G.h[i];h+=`<button class="kdbl h${v?" on p"+v:""}${G.last==="h"+i?" new":""}" data-du="db:h:${i}" style="left:${c*S}%;top:${r*S}%;width:${S}%"></button>`}
  for(let r=0;r<DBN;r++)for(let c=0;c<=DBN;c++){const i=r*(DBN+1)+c,v=G.v[i];h+=`<button class="kdbl v${v?" on p"+v:""}${G.last==="v"+i?" new":""}" data-du="db:v:${i}" style="left:${c*S}%;top:${r*S}%;height:${S}%"></button>`}
  for(let r=0;r<=DBN;r++)for(let c=0;c<=DBN;c++)h+=`<b class="kdbd" style="left:${c*S}%;top:${r*S}%"></b>`;
  return `<div class="kdbw"><div class="kdb">${h}</div></div><div class="kbts">🔴 ${kDuWho(1)}: ${G.sc[0]} · 🔵 ${kDuWho(2)}: ${G.sc[1]}</div>`}
/* ---------- flow ---------- */
function kDuStart(){KDU.G=KDU.g==="c4"?c4New():KDU.g==="ck"?ckNew():dbNew();KDU.st="play";KDU.msg="";KDU.paid=0;kDuDraw();try{slEv("feature",{f:"duel_"+KDU.g+"_"+KDU.vs})}catch(_){}}
function kDuBotTurn(){if(!KDU||KDU.st!=="play"||KDU.vs!=="bot")return;const G=KDU.G;if(G.w||G.p!==2)return;clearTimeout(KDU.t);
  KDU.t=setTimeout(()=>{if(!KDU||KDU.G!==G||G.w||G.p!==2)return;if(KDU.g==="c4")c4Play(c4Bot(G,KDU.lv));else if(KDU.g==="ck"){const m=ckBot(G,KDU.lv);if(m)ckApply(G,m);else G.w=1}else{const m=dbBot(G,KDU.lv);dbLine(G,m[0],m[1])}kDuDraw()},KDU.g==="db"?550:650)}
function kDuReward(){if(KDU.paid)return;KDU.paid=1;try{const k=KS();if(!k.setup)return;k.du=k.du||{d:"",n:0};if(k.du.d!==kToday()){k.du.d=kToday();k.du.n=0}if(k.du.n>=6)return;k.du.n++;
  const win=KDU.vs==="bot"&&KDU.G.w===1,xp=KDU.vs==="bot"?(win?6*+KDU.lv:2):4;k.xp+=xp;k.coins+=win?10:3;KDU.rw=`+${xp} ⚡ XP · +${win?10:3} coins`;persist()}catch(_){}}
function kDuClick(a){if(!KDU)return;KDU.msg="";
  if(a==="x")return kDuClose();if(a==="menu"){KDU.st="menu";return kDuDraw()}if(a==="go"||a==="again")return kDuStart();
  if(a.startsWith("g:")){KDU.g=a.slice(2);return kDuDraw()}if(a.startsWith("vs:")){KDU.vs=a.slice(3);return kDuDraw()}if(a.startsWith("lv:")){KDU.lv=a.slice(3);return kDuDraw()}
  if(KDU.st!=="play")return;const G=KDU.G;if(KDU.vs==="bot"&&G.p===2)return;let ok=false;
  if(a.startsWith("c4:"))ok=c4Play(+a.slice(3));else if(a.startsWith("ck:"))ok=ckTap(+a.slice(3));else if(a.startsWith("db:")){const[,t,i]=a.split(":");ok=dbLine(G,t,+i)}
  kDuDraw();if(ok)kDuBotTurn()}
function kDuDraw(){const o=document.getElementById("kdu");if(!o||!KDU)return;const top=`<div class="kbttop"><b>🎲 Brain Game Battles</b><button data-du="x">✕</button></div>`;let h="";
  if(KDU.st==="menu"){const g=KDU_G.find(x=>x.k===KDU.g);h=`${top}<div class="kbtc"><div class="kbth">Strategy games for two brains</div><div class="kbts">Play a friend on this phone (pass it back and forth, no internet needed) or beat the robot.</div>
    <div class="kbtlab">1. Pick a game</div><div class="kbtmodes">${KDU_G.map(x=>`<button data-du="g:${x.k}" class="${x.k===KDU.g?"on":""}"><span>${x.ic}</span><b>${x.n}</b><i>${x.d}</i></button>`).join("")}</div>
    <div class="kbtlab">2. Who do you play?</div><div class="kbtlv"><button data-du="vs:bot" class="${KDU.vs==="bot"?"on":""}">🤖 The robot</button><button data-du="vs:pass" class="${KDU.vs==="pass"?"on":""}">🔁 A friend, one phone</button></div>
    ${KDU.vs==="bot"?`<div class="kbtlab">3. Robot level</div><div class="kbtlv">${KDU_LV.map(l=>`<button data-du="lv:${l[0]}" class="${KDU.lv===l[0]?"on":""}">${l[1]}</button>`).join("")}</div>`:""}
    <div class="kbtmd">${kDuRules(KDU.g)}</div><button class="kbtb go" data-du="go">▶️ Play ${g.n}</button></div>`}
  else{const G=KDU.G,g=KDU_G.find(x=>x.k===KDU.g),col=KDU.g==="c4"?["🟡","🔴"]:KDU.g==="ck"?["🔴","⚫"]:KDU.g==="rv"?["⚫","⚪"]:KDU.g==="mc"?["⬇️","⬆️"]:["🔴","🔵"];let st;
    if(G.w){kDuReward();st=G.w===3?"🤝 It's a draw!":KDU.vs==="bot"?(G.w===1?"🏆 You beat the robot!":"🤖 The robot wins. Try again!"):`🏆 ${col[G.w-1]} Player ${G.w} wins!`}
    else st=KDU.vs==="bot"&&G.p===2?"🤖 Robot is thinking…":`${col[G.p-1]} ${KDU.vs==="bot"?"Your turn":"Player "+G.p+"'s turn"}`;
    const view=KDU.g==="c4"?c4View(G):KDU.g==="ck"?ckView(G):KDU.g==="rv"?rvView(G):KDU.g==="mc"?mcView(G):dbView(G);
    h=`${top}<div class="kbtc kdupl"><div class="kduturn${G.w?" end":""}">${st}</div>${KDU.msg?`<div class="kbterr">${esc(KDU.msg)}</div>`:""}${view}
      ${G.w?`${KDU.rw?`<div class="kbts">${KDU.rw}</div>`:""}<button class="kbtb go" data-du="again">🔁 Play again</button>`:""}<button class="kbtb" data-du="menu">◀ Games</button></div>`}
  o.innerHTML=h;kDuBotTurn()}
function kDuRules(g){return g==="ck"?"🔴 Red moves first, diagonally forward on dark squares. Jump over an enemy piece to capture it. If you can jump, you must, and keep jumping if you can. Reach the far side to become a 👑 king that moves both ways. Take all pieces or block every move to win."
  :g==="c4"?"Tap a column to drop your disc. It falls to the lowest empty spot. Get four in a row across, up and down, or diagonally. Block your opponent's three-in-a-rows!"
  :"Take turns drawing one line between two dots. Close the 4th side of a box to win it and go again. Careful: drawing the 3rd side of a box gives it away. Most boxes wins."}
(function(){try{const st=document.createElement("style");st.textContent=`
.kdupl{max-width:460px;margin:0 auto}.kduturn{font-size:20px;font-weight:800;margin:6px 0 10px}.kduturn.end{font-size:24px;color:#ffd54a}
.kc4{position:relative;display:grid;grid-template-columns:repeat(7,1fr);width:min(92vw,420px);margin:0 auto}.kc4>button{position:relative;z-index:2;grid-row:1;height:calc(min(92vw,420px)*6/7);background:transparent;border:0;border-radius:10px}.kc4>button:active{background:rgba(255,255,255,.12)}
.kc4g{position:absolute;inset:0;display:grid;grid-template-columns:repeat(7,1fr);gap:5px;padding:6px;background:#1f4fd8;border-radius:14px;pointer-events:none}.kc4g i{aspect-ratio:1;border-radius:50%;background:#0b1033;box-shadow:inset 0 3px 6px rgba(0,0,0,.5)}
.kc4g i.c1{background:radial-gradient(circle at 35% 30%,#fff6a8,#f5c400 60%,#c99a00)}.kc4g i.c2{background:radial-gradient(circle at 35% 30%,#ffb3b3,#e8262b 60%,#a3121a)}.kc4g i.new{animation:kc4drop .35s ease-out}.kc4g i.win{outline:4px solid #fff;outline-offset:-4px}
@keyframes kc4drop{from{transform:translateY(-240px)}to{transform:none}}
.kck{display:grid;grid-template-columns:repeat(8,1fr);width:min(94vw,440px);margin:0 auto;border:6px solid #6b3f1d;border-radius:8px;overflow:hidden}.kck button{aspect-ratio:1;border:0;padding:0;display:flex;align-items:center;justify-content:center}
.kck .lt{background:#f2dfb8}.kck .dk{background:#7a4a24}.kck .last{background:#9c6a2f}.kck .sel{background:#2f8f4f}.kck .tg{background:#3fb06a;box-shadow:inset 0 0 0 3px #b9ffcf}
.kck i{width:78%;height:78%;border-radius:50%;display:flex;align-items:center;justify-content:center;font-style:normal;font-size:16px}.kck i.p1{background:radial-gradient(circle at 35% 30%,#ff9a9a,#d81b23 60%,#8d0e14);box-shadow:0 3px 0 #5a070b}.kck i.p2{background:radial-gradient(circle at 35% 30%,#777,#222 60%,#000);box-shadow:0 3px 0 #000}
.kck i.k::after{content:"👑"}.kck i.can{outline:3px solid #ffd54a;outline-offset:1px}
.kdbw{width:min(84vw,360px);margin:14px auto}.kdb{position:relative;width:100%;aspect-ratio:1}.kdbd{position:absolute;width:14px;height:14px;margin:-7px 0 0 -7px;border-radius:50%;background:#fff;z-index:3;pointer-events:none}
.kdbl{position:absolute;border:0;padding:0;background:transparent;z-index:2}.kdbl.h{height:30px;margin-top:-15px}.kdbl.v{width:30px;margin-left:-15px}
.kdbl::before{content:"";position:absolute;background:rgba(255,255,255,.14);border-radius:4px}.kdbl.h::before{left:6px;right:6px;top:12px;height:6px}.kdbl.v::before{top:6px;bottom:6px;left:12px;width:6px}
.kdbl.on.p1::before{background:#ff5a5f}.kdbl.on.p2::before{background:#4aa8ff}.kdbl.new::before{box-shadow:0 0 10px #fff}.kdbx{position:absolute;display:flex;align-items:center;justify-content:center;font-size:26px}.kdbx.b1{background:rgba(255,90,95,.25)}.kdbx.b2{background:rgba(74,168,255,.25)}`;document.head.appendChild(st)}catch(_){}})();
