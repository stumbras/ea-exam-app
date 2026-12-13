/* ================= 🍿 Reward Theater (Nov 30 2026, owner: "plus superfun reward videos") =================
   Pure-fun comedy reels with the Genius Shorts cast. They are rewards for learning, never free scrolling:
   finishing today's Mission Path unlocks one reel free (once a day), or a reel can be unlocked for 2 🎟️ (tickets only come
   from learning). Unlocked reels can be rewatched any time. Dec 13 2026: the reel player is its own screen ("rwreel", kRwReelView); it used to reuse the name kRewardView and the screen "reward",
   which replaced the daily chest, chess promotion and birthday prize screens with the theater. Videos: solvinglifellc-site /media/rewards/<id>.mp4 + .jpg. */
const KRW_BASE="https://www.solvinglifellc.com/media/rewards/",KRW_COST=2;
function kRwK(){const k=KS();k.rw=k.rw||{u:{},free:""};k.rw.u=k.rw.u||{};return k.rw}
function kRwFree(){try{return !!kRot().pathBon&&kRwK().free!==kToday()}catch(_){return false}}
function kRwCard(){if(typeof KREWARDS==="undefined"||!KREWARDS.length)return "";const R=kRwK(),n=Object.keys(R.u).length,fr=kRwFree();
  return `<button class="krwcard" data-k="rewards"><span class="krwic">🍿</span><span><b>Reward Theater</b><i>${fr?"🎁 You finished today's path: one reel is FREE!":`${n}/${KREWARDS.length} unlocked · finish the Mission Path or use ${KRW_COST} 🎟️`}</i></span></button>`}
function kRewardsView(v){const R=kRwK(),k=KS(),fr=kRwFree();
  v.innerHTML=`<div class="kids">${kToastHtml()}${kTop("🍿 Reward Theater","home")}
   <div class="kcard"><div class="ksmall">${fr?"🎁 <b>Today's free reel is ready</b>, because you finished your Mission Path. Pick any locked reel!":`Finish today's Mission Path for a free reel, or unlock one for ${KRW_COST} 🎟️. You have ${k.tix||0} 🎟️.`}</div></div>
   <div class="kshgrid">${KREWARDS.map(r=>{const u=R.u[r[0]];return `<button class="kshg krw${u?"":" locked"}" data-krw="${r[0]}"><img src="${KRW_BASE}${r[0]}.jpg" alt="" loading="lazy"><b>${r[1]} ${esc(r[2])}</b><i>${u?"▶ Watch":fr?"🎁 Free today":`🔒 ${KRW_COST} 🎟️`}</i></button>`}).join("")}</div></div>`}
function kRwReelView(v){const r=KREWARDS.find(x=>x[0]===KV.id);if(!r){KV={scr:"rewards"};return kRewardsView(v)}
  v.innerHTML=`<div class="kids">${kToastHtml()}${kTop(r[1]+" "+r[2],"rewards")}<div class="kshplay"><video src="${KRW_BASE}${r[0]}.mp4" poster="${KRW_BASE}${r[0]}.jpg" controls playsinline autoplay preload="metadata"></video></div>
   <button class="kbtn green" data-k="rewards" style="width:100%;margin-top:10px">🍿 Back to Reward Theater</button><button class="kbtn" data-k="learnhub" style="width:100%;margin-top:8px">🎓 Earn more: Learning Center</button></div>`}
function kRwOpen(id){const R=kRwK(),k=KS();if(R.u[id]){KV={scr:"rwreel",id};return}
  if(kRwFree()){R.u[id]=1;R.free=kToday();persist();kT("🎁 Free reel unlocked for finishing your Mission Path!");kBeep("yes");KV={scr:"rwreel",id};return}
  if((k.tix||0)>=KRW_COST){k.tix-=KRW_COST;R.u[id]=1;persist();kT(`🔓 Reel unlocked for ${KRW_COST} 🎟️. Enjoy!`);kBeep("yes");KV={scr:"rwreel",id};return}
  kBeep("no");kT(`You need ${KRW_COST} 🎟️. Learn to earn tickets, or finish today's Mission Path for a free reel!`)}
(function(){
  const RK=renderKids;renderKids=function(){if(KV&&(KV.scr==="rewards"||KV.scr==="rwreel")&&KS().setup){const v=$("#view");KV.scr==="rewards"?kRewardsView(v):kRwReelView(v);try{const root=v.querySelector(".kids");if(root)root.classList.add("th-"+(KS().theme||"galaxy"))}catch(_){}try{kAfterRender()}catch(_){}return}return RK.apply(this,arguments)};
  const G=kGate;kGate=function(d){if(d&&d.k==="rewards"){KV={scr:"rewards"};kBeep("click");return true}if(d&&d.krw){kRwOpen(d.krw);return true}return G(d)};
  const BC=kGeniusCard;kGeniusCard=function(){let h=BC();try{h+=kRwCard()}catch(_){}return h};
  if(typeof kPathCheck==="function"){const PC=kPathCheck;kPathCheck=function(lines){const had=!!kRot().pathBon;PC.apply(this,arguments);try{if(!had&&kRot().pathBon&&lines)lines.push("🍿 Bonus: a free Reward Theater reel is waiting for you!")}catch(_){}}}
})();
(function(){const st=document.createElement("style");st.textContent=`.krwcard{display:flex;gap:12px;align-items:center;width:100%;margin:8px 0;padding:12px;border:3px solid #14163a;border-radius:18px;background:linear-gradient(135deg,#ffd84d,#ff7ac6);color:#14163a;text-align:left;cursor:pointer;font:inherit}.krwic{font-size:34px}.krwcard span{display:flex;flex-direction:column;gap:2px}.krwcard b{font-size:18px}.krwcard i{font-style:normal;font-size:13px}.krw.locked img{filter:grayscale(.7) brightness(.7)}`;document.head.appendChild(st)})();
