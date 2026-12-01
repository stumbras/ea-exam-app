/* ♟️ Chess in Brain Game Battles (queue item: "kids: chess pass-and-play"). Two players on one phone (pass it back and
   forth, works offline) or against the chess robot at Easy/Medium/Hard, using the same rules engine as Robot Chess
   (kids.js cMoves/cMove/cInCheck; pawns promote to a queen; no castling or en passant in this simple engine).
   Player 1 = White (moves first), Player 2 = Black. Hooks into kids_duel.js like kids_duel2.js does. */
KDU_G.push({k:"ch",ic:"♟️",n:"Chess",d:"Checkmate the other king"});
function chNew(){return{b:cFen("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR"),p:1,w:0,sel:null,dots:[],last:[],ply:0,cap:""}}
function chEnd(G){const wt=G.p===1,ms=cMoves(G.b,wt);if(!ms.length){G.w=cInCheck(G.b,wt)?(wt?2:1):3;return}
  if(G.b.filter(x=>x&&x.toUpperCase()!=="K").length===0||G.ply>=200)G.w=3}
function chDo(G,f,t){const cap=G.b[t];G.b=cMove(G.b,f,t);G.last=[f,t];G.sel=null;G.dots=[];G.ply++;G.cap=cap?KPN[cap.toUpperCase()]:"";
  try{kBeep(cap?"coin":"move")}catch(_){}G.p=3-G.p;chEnd(G);return true}
function chTap(i){const G=KDU.G;if(G.w)return false;const wt=G.p===1,pc=G.b[i];
  if(pc&&cWhite(pc)===wt){G.sel=i;G.dots=cMoves(G.b,wt).filter(m=>m[0]===i).map(m=>m[1]);return false}
  if(G.sel!=null&&G.dots.includes(i))return chDo(G,G.sel,i);G.sel=null;G.dots=[];return false}
function chBotLv(lv){return lv==="1"?2:lv==="2"?4:7}
function chView(G){const chk=!G.w&&cInCheck(G.b,G.p===1);
  const sq=G.b.map((pc,i)=>{const r=i>>3,c=i&7,cls=["ksq",(r+c)%2?"d":"l"];if(i===G.sel)cls.push("sel");if(G.last.includes(i))cls.push("last");if(G.dots.includes(i))cls.push(pc?"dot cap":"dot");if(chk&&pc===(G.p===1?"K":"k"))cls.push("hint");
    return `<button class="${cls.join(" ")}" data-du="ch:${i}">${pc?`<span class="${cWhite(pc)?"wp":"bp"}">${KGL[pc.toUpperCase()]}&#xFE0E;</span>`:""}${c===0?`<em class="krk1">${8-r}</em>`:""}${r===7?`<em class="kfl">${"abcdefgh"[c]}</em>`:""}</button>`}).join("");
  const info=chk?`<div class="kbterr">⚠️ Check! ${G.p===1?"White":"Black"} must protect the king.</div>`:G.cap?`<div class="kbts">${G.p===1?"Black":"White"} took a ${G.cap}.</div>`:"";
  return `${info}<div class="kboard" style="max-width:420px;margin:8px auto">${sq}</div><div class="kbts" style="text-align:center">${KDU.vs==="pass"?"Pass the phone after each move.":"You are White. Tap a piece, then a glowing square."}</div>`}
(function(){
  const S=kDuStart;kDuStart=function(){if(KDU.g==="ch"){KDU.G=chNew();KDU.st="play";KDU.msg="";KDU.paid=0;kDuDraw();try{slEv("feature",{f:"duel_ch_"+KDU.vs})}catch(_){}return}return S()};
  const C=kDuClick;kDuClick=function(a){if(KDU&&KDU.st==="play"&&KDU.g==="ch"&&a.startsWith("ch:")){KDU.msg="";const G=KDU.G;if(KDU.vs==="bot"&&G.p===2)return;const ok=chTap(+a.slice(3));kDuDraw();if(ok)kDuBotTurn();return}return C(a)};
  const B=kDuBotTurn;kDuBotTurn=function(){if(!KDU||KDU.st!=="play"||KDU.g!=="ch")return B();const G=KDU.G;if(KDU.vs!=="bot"||G.w||G.p!==2)return;clearTimeout(KDU.t);
    KDU.t=setTimeout(()=>{if(!KDU||KDU.G!==G||G.w||G.p!==2)return;const m=cbBest(G.b,false,chBotLv(KDU.lv));if(m)chDo(G,m[0],m[1]);else chEnd(G);kDuDraw()},450)};
  const R=kDuRules;kDuRules=function(g){return g==="ch"?"♔ White moves first. Tap a piece to see where it can go, then tap a glowing square. Put the other king in check so it can't escape (checkmate) to win. Pawns that reach the far side become queens. Playing a friend? Pass the phone after every move."
    :R(g)};
  const D=kDuDraw;kDuDraw=function(){if(!KDU||KDU.st!=="play"||KDU.g!=="ch")return D();const o=document.getElementById("kdu");if(!o)return;const G=KDU.G;
    const nm=p=>KDU.vs==="bot"?(p===1?"You (White)":"Robot 🤖 (Black)"):(p===1?"⚪ White":"⚫ Black");let st;
    if(G.w){kDuReward();st=G.w===3?"🤝 It's a draw!":KDU.vs==="bot"?(G.w===1?"🏆 Checkmate! You beat the robot!":"🤖 Checkmate. The robot wins. Try again!"):`🏆 Checkmate! ${nm(G.w)} wins!`}
    else st=KDU.vs==="bot"&&G.p===2?"🤖 Robot is thinking…":`${nm(G.p)}${KDU.vs==="bot"?": your move":"'s move"}`;
    o.innerHTML=`<div class="kbttop"><b>🎲 Brain Game Battles</b><button data-du="x">✕</button></div><div class="kbtc kdupl"><div class="kduturn${G.w?" end":""}">${st}</div>${KDU.msg?`<div class="kbterr">${esc(KDU.msg)}</div>`:""}${chView(G)}
      ${G.w?`${KDU.rw?`<div class="kbts">${KDU.rw}</div>`:""}<button class="kbtb go" data-du="again">🔁 Play again</button>`:""}<button class="kbtb" data-du="menu">◀ Games</button></div>`;kDuBotTurn()};
})();
