/* ================= Becoming Genius Command Center (Dec 25 2026) =================
   Fresh look, daily adventure quests, avatar gear, companion, vault, combo fever,
   solo Boss Showdown, 60-second Lightning Round, and interactive Story Missions.
   Progress lives in k.arc. Existing keys (xp, coins, lv, streak, jobs, read, chest, quest,
   badges, shorts, kidsBackup, ea-drill-v1) are never renamed or reset. Retro-unlocks
   read the XP, levels, streak and badges Tomas already earned. */
const KARC_LOOKS=[
  ["command","🚀","Space Command",0,"The default Genius Command Center"],
  ["galaxy","🌌","Galaxy",0,"Classic star field"],
  ["cyber","💚","Neon Cyber",400,"Unlock at 400 XP"],
  ["dino","🦖","Dino Lab",800,"Unlock at 800 XP"],
  ["oceanx","🌊","Ocean Explorer",1200,"Unlock at 1,200 XP"],
  ["neon","💚","Neon Hacker",0,"Classic theme"],
  ["ocean","🌊","Ocean",0,"Classic theme"],
  ["lava","🔥","Lava",600,"Unlock at 600 XP"],
  ["candy","🍭","Candy Pop",0,"Classic theme"],
  ["jungle","🌿","Jungle",0,"Classic theme"],
  ["pro","⚫","Pro",1500,"Unlock at 1,500 XP"]];
const KARC_HATS=[
  ["none","🙂","No hat",0],
  ["cap","🧢","Pilot cap",0],
  ["star","⭐","Star crown",200],
  ["helm","⛑️","Lab helmet",500],
  ["visor","🕶️","Cyber visor",900],
  ["laurel","🏆","Genius laurel",1500]];
const KARC_PETS=[
  ["bot","🤖","Lab Bot",0],
  ["fox","🦊","Comet Fox",300],
  ["drake","🐲","Spark Drake",700],
  ["owl","🦉","Night Owl",1100]];
const KARC_TITLES=[
  ["cadet","Cadet",0],
  ["rocket","Rocket Architect",250],
  ["ninja","Code Ninja",500],
  ["planet","Planet Explorer",800],
  ["inventor","Master Inventor",1200],
  ["legend","Genius Legend",2000]];
const KARC_FX=[
  ["confetti","🎊","Confetti burst",0],
  ["stars","✨","Star shower",200],
  ["fire","🔥","Fever sparks",600]];
const KARC_GEAR=[
  ["hat","Pilot gear",KARC_HATS],
  ["pet","Lab companion",KARC_PETS],
  ["title","Title",KARC_TITLES],
  ["fx","Celebration",KARC_FX]];
const KARC_FACTS=[
  "Sunlight takes about 8 minutes to reach Earth.",
  "An octopus has three hearts and blue blood.",
  "The Mariana Trench is almost 11 kilometers deep.",
  "A bolt of lightning is hotter than the surface of the Sun.",
  "Honey bees share food locations with a waggle dance.",
  "Sound cannot travel through empty space.",
  "The James Webb Space Telescope launched on December 25, 2021.",
  "Earth's Moon is slowly drifting away, about 3.8 centimeters a year.",
  "A day on Venus is longer than a year on Venus.",
  "Sharks have lived on Earth longer than trees."];
const KARC_STORIES=[
 {id:"signal",ic:"📡",title:"The Quiet Signal",topic:"Space mystery",
  beats:[
   {t:"n",x:"The lab radio hissed, then went silent. A thin spike appeared on the graph, repeating every 11 seconds. Your companion bot tilted its head. “That is not noise,” it said. “Something out past the Moon is tapping a rhythm.”"},
   {t:"c",q:"What should the team check first?",o:["Whether the spike is a real repeating signal or a glitch in our own radio","Whether the Moon has turned green","Whether lunch is ready"],a:0,why:"Scientists check their instruments before they announce a discovery."},
   {t:"n",x:"You swap in the backup antenna. The spike is still there. Light from the Moon takes a little more than a second to reach Earth, and this delay is longer, so the source is farther away. The rhythm matches no known satellite."},
   {t:"c",q:"Why can sound not carry this signal through space?",o:["Space is almost empty, and sound needs matter to travel","Space is too cold for radios","The Moon blocks every sound"],a:0,why:"Sound is a vibration of matter. Radio waves can travel through empty space; sound cannot."},
   {t:"n",x:"The team traces the spike to a small student satellite that lost its clock. It is not aliens. It is a stuck timer, tapping every 11 seconds. You write the log: check the tool, measure the delay, then name the cause."}],
  quiz:{q:"What did the repeating spike turn out to be?",o:["A stuck timer on a student satellite","A message from Mars","A thunderstorm on Earth","A new planet"],a:0}},
 {id:"bridge",ic:"🌉",title:"The Paper Bridge Test",topic:"Inventions",
  beats:[
   {t:"n",x:"The town needs a footbridge over a creek. You have paper, tape, and a box of toy cars. A strong bridge does not just look fancy. It spreads weight along triangles and keeps the deck from twisting."},
   {t:"c",q:"Which shape is strongest for a bridge frame?",o:["A triangle","A circle drawn in crayon","A single straight stick"],a:0,why:"A triangle keeps its shape when pushed. Squares can fold unless they are braced."},
   {t:"n",x:"You fold the paper into beams and tape triangles under the deck. The first toy car rolls across. The second car is heavier. The deck sags in the middle, so you add a second layer and two more triangles."},
   {t:"c",q:"Why did the heavier car make the deck sag?",o:["The load was bigger than the beams could spread","Paper is allergic to cars","The creek pulled the bridge down"],a:0,why:"Weight is a force. A bridge must carry that force into the supports on each bank."},
   {t:"n",x:"On the last test, three cars cross without a tear. You sketch the design in your notebook: triangles, a stiff deck, and supports that share the load. Invention is a loop: try, measure, improve."}],
  quiz:{q:"What made the paper bridge stronger?",o:["Triangle braces and a stiffer deck","Painting it gold","Making it thinner","Removing the supports"],a:0}},
 {id:"reef",ic:"🐠",title:"Night Dive Notes",topic:"Ocean science",
  beats:[
   {t:"n",x:"The research boat rocks above a coral reef. Down below, parrotfish crunch coral and leave sand behind. Your job is to log what you see and not guess. Clear water, warm surface, and a drop-off into darker blue."},
   {t:"c",q:"Why does the water look darker as you go deeper?",o:["Water absorbs light, starting with reds","Fish turn off the Sun","Coral paints the water black"],a:0,why:"Water soaks up light. Red fades first, which is why deep water looks blue, then dark."},
   {t:"n",x:"A sea turtle glides past. Farther out, the reef wall falls toward deeper water. You remember that the Mariana Trench, the deepest known part of the ocean, is almost 11 kilometers down, far below any reef."},
   {t:"c",q:"What do parrotfish leave behind after they crunch coral?",o:["Sand","Fresh water","Ice"],a:0,why:"Parrotfish grind coral skeletons. A lot of tropical beach sand comes from that process."},
   {t:"n",x:"Back on deck you write three facts, not wishes: light fades with depth, parrotfish make sand, and the deepest trench is almost 11 kilometers down. The reef keeps working while you sleep."}],
  quiz:{q:"About how deep is the Mariana Trench?",o:["Almost 11 kilometers","11 meters","11 miles exactly","110 kilometers"],a:0}},
 {id:"spark",ic:"⚡",title:"The Workshop Spark",topic:"Electricity",
  beats:[
   {t:"n",x:"The workshop lamp dies in the middle of a robot build. The battery pack is full, but the lamp stays dark. A circuit is a loop. If the loop is broken, the current cannot travel."},
   {t:"c",q:"What must a circuit have for the lamp to light?",o:["A complete loop from the battery, through the lamp, and back","A louder speaker","A painted switch"],a:0,why:"Current flows only in a closed loop. A gap, like an open switch, stops it."},
   {t:"n",x:"You find a loose wire at the battery clip. After you reseat it, the lamp glows. The robot's motor also needs that loop, plus a switch so you can start and stop it on purpose."},
   {t:"c",q:"What does a switch do in a circuit?",o:["Opens or closes the loop","Makes the battery bigger","Turns metal into plastic"],a:0,why:"A closed switch completes the path. An open switch breaks it."},
   {t:"n",x:"You label the wires and tape the clip so it cannot wiggle free. The robot rolls again. Careful checking beats guessing, especially when electricity is involved. Ask a grown-up before opening any real battery pack."}],
  quiz:{q:"Why was the lamp dark even with a full battery?",o:["A loose wire broke the circuit loop","The lamp was sleepy","The room was too quiet","Batteries only work at noon"],a:0}}
];
let KARC_LIGHT=null,KARC_BOSS=null;

function kArcRankXp(k){return Math.max(0,+k.xp||0)}
function kArcMaxLv(k){try{return Math.max(1,...Object.values(k.lv||{math:1}).map(n=>+n||1),+(k.chess&&k.chess.lv)||1)}catch(_){return 1}}
function kArc(){const k=KS();if(!k.arc||typeof k.arc!=="object")k.arc={};
  const a=k.arc,t=kToday();
  if(a.v!==1)a.v=1;
  if(!a.own||typeof a.own!=="object")a.own={};
  if(!a.look)a.look="command";
  if(!a.hat)a.hat="cap";
  if(!a.pet)a.pet="bot";
  if(!a.title)a.title="cadet";
  if(!a.fx)a.fx="confetti";
  if(!a.story||typeof a.story!=="object")a.story={};
  if(a.lightBest==null)a.lightBest=0;
  if(a.bossWins==null)a.bossWins=0;
  if(!a.day||a.day.d!==t)a.day={d:t,combo:0,bolt:0,story:0,lab:0,chest:0,claimed:{},labN:kArcLabN(k)};
  kArcRetro(k,a);kArcDaySync();
  if(k.setup&&!a.ready){const best=(list,kind)=>{let id=list[0][0];for(const it of list)if(a.own[kind+"_"+it[0]]||it[0]==="none"||it[0]==="cap"||it[0]==="bot"||it[0]==="cadet"||it[0]==="confetti")id=it[0];return id};
    a.title=best(KARC_TITLES,"title");a.hat=best(KARC_HATS,"hat");a.pet=best(KARC_PETS,"pet");a.fx=best(KARC_FX,"fx");a.ready=1;a.picked=1}
  return a}
function kArcOwn(a,id,need,xp){if(xp>=need)a.own[id]=1}
function kArcRetro(k,a){const xp=kArcRankXp(k),lv=kArcMaxLv(k),st=(k.streak&&k.streak.n)||0,bad=k.badges||{};
  a.own.look_command=1;a.own.hat_none=1;a.own.hat_cap=1;a.own.pet_bot=1;a.own.title_cadet=1;a.own.fx_confetti=1;
  kArcOwn(a,"look_cyber",400,xp);kArcOwn(a,"look_dino",800,xp);kArcOwn(a,"look_oceanx",1200,xp);kArcOwn(a,"look_lava",600,xp);kArcOwn(a,"look_pro",1500,xp);
  kArcOwn(a,"hat_star",200,xp);kArcOwn(a,"hat_helm",500,xp);kArcOwn(a,"hat_visor",900,xp);kArcOwn(a,"hat_laurel",1500,xp);
  kArcOwn(a,"pet_fox",300,xp);kArcOwn(a,"pet_drake",700,xp);kArcOwn(a,"pet_owl",1100,xp);
  kArcOwn(a,"title_rocket",250,xp);kArcOwn(a,"title_ninja",500,xp);kArcOwn(a,"title_planet",800,xp);kArcOwn(a,"title_inventor",1200,xp);kArcOwn(a,"title_legend",2000,xp);
  kArcOwn(a,"fx_stars",200,xp);kArcOwn(a,"fx_fire",600,xp);
  if(lv>=10)a.own.hat_helm=1;if(lv>=15)a.own.hat_visor=1;if(st>=3)a.own.pet_fox=1;if(st>=7)a.own.pet_owl=1;
  if(bad.combo5)a.own.fx_fire=1;if(bad.lv10)a.own.title_ninja=1;if((k.rocket&&k.rocket.dest||0)>=2)a.own.title_planet=1;
  if((k.read&&k.read.stars||0)>=6)a.own.hat_star=1}
function kArcHas(kind,id){const a=kArc();if(kind==="look"){const L=KARC_LOOKS.find(x=>x[0]===id);if(!L)return false;if(!L[3])return true;return !!a.own["look_"+id]||kArcRankXp(KS())>=L[3]}
  return !!a.own[kind+"_"+id]||id==="none"||id==="cap"||id==="bot"||id==="cadet"||id==="confetti"||id==="command"||id==="galaxy"}
function kArcLookClass(){const a=kArc();return "th-arc-"+(a.look||"command")}
function kArcTitle(){const a=kArc(),T=KARC_TITLES.find(x=>x[0]===a.title)||KARC_TITLES[0];return T[1]}
function kArcHat(){const a=kArc(),H=KARC_HATS.find(x=>x[0]===a.hat)||KARC_HATS[1];return H[1]}
function kArcPet(){const a=kArc(),P=KARC_PETS.find(x=>x[0]===a.pet)||KARC_PETS[0];return P}
function kArcMood(){const k=KS(),st=(k.streak&&k.streak.n)||0,c=k.combo||0;if(c>=5)return "ON FIRE";if(st>=7)return "streak legend";if(st>=3)return "happy";if((k.today&&k.today.combo||0)>=3)return "proud";return "ready"}
function kArcMul(c){return c>=10?5:c>=5?3:c>=3?2:c>=2?2:1}
function kArcDayN(){const d=kArc().day;return (d.combo?1:0)+(d.bolt?1:0)+((d.story||d.lab)?1:0)}
function kArcMark(key){const a=kArc();if(key==="combo"&&(KS().combo||0)>=5)a.day.combo=1;if(key==="bolt")a.day.bolt=1;if(key==="story")a.day.story=1;if(key==="lab")a.day.lab=1}
function kArcBurst(kind){try{if(window.matchMedia&&matchMedia("(prefers-reduced-motion: reduce)").matches)return;
  const a=kArc(),fx=kind||a.fx||"confetti",n=fx==="fire"?28:22,box=document.createElement("div");box.className="karcburst";
  for(let i=0;i<n;i++){const s=document.createElement("i");s.style.setProperty("--x",(Math.random()*100).toFixed(1)+"%");s.style.setProperty("--d",(Math.random()*.4).toFixed(2)+"s");s.style.setProperty("--h",String(Math.floor(Math.random()*360)));s.textContent=fx==="stars"?"✦":fx==="fire"?"🔥":["●","▲","■"][i%3];box.appendChild(s)}
  document.body.appendChild(box);setTimeout(()=>box.remove(),1400)}catch(_){}}
function kArcSfx(kind){try{const k=KS();if(!k||k.sound===false)return;if(kind==="fever")kBeep("spark");else if(kind==="hit")kBeep("drum");else if(kind==="win")kBeep("chest");else kBeep(kind||"click")}catch(_){}}
function kArcFact(){return KARC_FACTS[Math.floor(Math.random()*KARC_FACTS.length)]}

function kArcHomeHtml(){const k=KS(),a=kArc(),ri=kRank(k.xp),cur=KRANKS[ri],next=KRANKS[ri+1],pct=next?Math.max(4,(k.xp-cur[0])/(next[0]-cur[0])*100):100;
  const pet=kArcPet(),mood=kArcMood(),qn=kArcDayN(),chest=qn>=3&&!a.day.chest,sn=(k.streak&&k.streak.n)||0;
  return `<section class="karc" id="karcHome">
    <div class="karc-hero">
      <button type="button" class="karc-av" data-k="arcvault" aria-label="Open avatar vault">
        <span class="karc-hat">${kArcHat()}</span><span class="karc-face">${KAV[k.avatar||0]}</span>
        <span class="karc-pet" title="${esc(pet[2])}">${pet[1]}</span>
      </button>
      <div class="karc-id">
        <div class="karc-kicker">GENIUS COMMAND CENTER</div>
        <b>${esc(k.name||"Astronaut")}</b>
        <em>${esc(kArcTitle())} · ${esc(cur[1])}</em>
        <div class="karc-xp" role="meter" aria-valuenow="${Math.round(pct)}" aria-valuemin="0" aria-valuemax="100"><i style="width:${pct}%"></i></div>
        <small>${k.xp} XP · ⚡ ${k.coins}${next?` · ${next[0]-k.xp} to ${esc(next[1])}`:" · top rank"} · 🔥 ${sn}-day</small>
      </div>
      <div class="karc-side">
        <button type="button" class="karc-tog" data-k="tSfx">${k.sound===false?"🔇 Sound off":"🔊 Sound on"}</button>
        <div class="karc-mood">${pet[1]} ${esc(mood)}</div>
      </div>
    </div>
    <div class="karc-quests">
      <div class="karc-qh"><b>🗺️ Today's Adventure</b><span>${qn}/3 quests</span></div>
      <div class="karc-meter"><i style="width:${qn/3*100}%"></i></div>
      <div class="karc-qgrid">
        <button type="button" class="karc-q ${a.day.combo?"done":""}" data-kcat="mix"><span>🔥</span><b>Win a 5-combo</b><em>${a.day.combo?"Done":"Get 5 right in a row"}</em></button>
        <button type="button" class="karc-q ${a.day.bolt?"done":""}" data-k="arcbolt"><span>⚡</span><b>Lightning Round</b><em>${a.day.bolt?"Done":"Finish a 60-second sprint"}</em></button>
        <button type="button" class="karc-q ${(a.day.story||a.day.lab)?"done":""}" data-k="arcstory"><span>📖</span><b>Story or Lab</b><em>${(a.day.story||a.day.lab)?"Done":"Finish a Story Mission or Career Lab step"}</em></button>
      </div>
      ${chest?`<button type="button" class="kchest karc-chest" data-k="arcmystery">🎁 Open today's Mystery Chest!</button>`:qn>=3?`<div class="ksmall">Mystery Chest opened. Come back tomorrow for a new adventure.</div>`:`<div class="ksmall">Fill all 3 quests to unlock the Daily Mystery Chest.</div>`}
    </div>
    <div class="karc-modes">
      <button type="button" class="karc-mode m1" data-k="arcboss"><span>👑</span><b>Boss Showdown</b><em>3 hearts · boss HP bar</em></button>
      <button type="button" class="karc-mode m2" data-k="arcbolt"><span>⚡</span><b>Lightning Round</b><em>Best ${a.lightBest||0}</em></button>
      <button type="button" class="karc-mode m3" data-k="arcstory"><span>🚀</span><b>Story Missions</b><em>${Object.keys(a.story).length}/${KARC_STORIES.length} cleared</em></button>
      <button type="button" class="karc-mode m4" data-k="arcvault"><span>🏆</span><b>Trophy Vault</b><em>Gear, looks, titles</em></button>
    </div>
  </section>`}

function kArcHud(){const k=KS(),c=k.combo||0,mul=kArcMul(c),fever=c>=5;
  return `<div class="karc-hud ${fever?"fever":""}"><span>🔥 Combo <b>${c}</b></span><span>${mul}x${fever?" ON FIRE!":""}</span><span>⚡ ${k.coins}</span></div>`}

function kArcVaultView(v){const k=KS(),a=kArc();
  const looks=KARC_LOOKS.map(L=>{const on=a.look===L[0],ok=kArcHas("look",L[0]);return `<button type="button" class="karc-item ${on?"on":""} ${ok?"":"lock"}" data-karclook="${L[0]}"><span>${L[1]}</span><b>${esc(L[2])}</b><em>${ok?(on?"Wearing":"Wear"):esc(L[4])}</em></button>`}).join("");
  const gear=KARC_GEAR.map(([kind,lab,list])=>`<div class="kcard"><div class="kh">${esc(lab)}</div><div class="karc-grid">${list.map(it=>{const id=it[0],ok=kArcHas(kind,id),on=a[kind]===id;return `<button type="button" class="karc-item ${on?"on":""} ${ok?"":"lock"}" data-karcgear="${kind}:${id}"><span>${kind==="title"?"🏷️":it[1]}</span><b>${esc(kind==="title"?it[1]:it[2])}</b><em>${ok?(on?"Equipped":kind==="title"||!it[3]?"Equip":"Owned"):(it[3]||it[2]||0)+" XP"}</em></button>`}).join("")}</div></div>`).join("");
  v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop("Trophy Vault","home")}
    <div class="kcard karc-vhero"><div class="karc-av big"><span class="karc-hat">${kArcHat()}</span><span class="karc-face">${KAV[k.avatar||0]}</span><span class="karc-pet">${kArcPet()[1]}</span></div>
      <div><b>${esc(k.name)}</b><div class="krank">${esc(kArcTitle())}</div><div class="ksmall">Past XP already unlocked gear. Spend coins only if you want extras early. You have ⚡ ${k.coins}.</div></div></div>
    <div class="kcard"><div class="kh">Looks</div><div class="karc-grid">${looks}</div></div>${gear}</div>`}

function kArcBuy(kind,id){const k=KS(),a=kArc();
  if(kind==="look"){const L=KARC_LOOKS.find(x=>x[0]===id);if(!L)return;if(!kArcHas("look",id)){if(k.coins>=Math.ceil(L[3]/20)){k.coins-=Math.ceil(L[3]/20);a.own["look_"+id]=1;kT(`Unlocked ${L[2]}!`)}else{kT(`Need ${L[3]} XP, or ${Math.ceil(L[3]/20)} coins to unlock early.`);kBeep("no");return}}
    a.look=id;if(["galaxy","neon","mid","lava","ocean","bloom","candy","jungle","pro"].includes(id))k.theme=id;persist();kArcSfx("coin");return}
  const table={hat:KARC_HATS,pet:KARC_PETS,title:KARC_TITLES,fx:KARC_FX}[kind];if(!table)return;const it=table.find(x=>x[0]===id);if(!it)return;
  const need=kind==="title"?it[2]:it[3];
  if(!kArcHas(kind,id)){const price=Math.max(8,Math.ceil((need||0)/25));if(k.coins>=price){k.coins-=price;a.own[kind+"_"+id]=1;kT(`Unlocked ${kind==="title"?it[1]:it[2]}!`)}else{kT(`Need ${need} XP, or ${price} coins.`);kBeep("no");return}}
  a[kind]=id;a.picked=1;persist();kArcSfx("ok")}

function kArcMystery(){const k=KS(),a=kArc();if(kArcDayN()<3||a.day.chest)return;a.day.chest=1;const coins=18+Math.min(20,k.streak.n||0);k.coins+=coins;k.xp+=25;
  const gifts=["hat_star","pet_fox","fx_stars","title_rocket"];const g=gifts.find(id=>!a.own[id])||"";if(g)a.own[g]=1;
  persist();kArcBurst();kArcSfx("win");kFx=true;kLine("Mystery chest! Your adventure paid off!",4);
  KV={scr:"reward",emoji:"🎁",title:"Daily Mystery Chest!",lines:[`+${coins} ⚡ coins`,`+25 XP`,g?"A vault gift from today's adventure!":"Bonus loot for a perfect adventure day!","Come back tomorrow for 3 new quests."]}}

function kArcLabN(k){let n=0;const walk=o=>{if(!o||typeof o!=="object")return;if(typeof o.n==="number")n+=o.n;else if(typeof o.pts==="number")n+=o.pts;else for(const v of Object.values(o))walk(v)};walk(k.jobs);walk(k.jobs2);return n}
function kArcDaySync(){const k=KS(),a=k.arc;if(!k.setup||!a||!a.day)return;const n=kArcLabN(k);if(!a.day.labBase){a.day.labN=n;a.day.labBase=1;return}if(n>a.day.labN){a.day.lab=1;a.day.labN=n}}

function kArcPickQ(){for(let i=0;i<10;i++){const Q=kQ(kSubPick(),"mix");if(Q&&Q.kind!=="bee"&&Array.isArray(Q.o)&&Q.o.length===4)return Q}return kMath(Math.max(1,KS().lv.math||4))}
function kArcAnsHtml(Q,ans,nk){return kQuestion(Q,ans,nk,false)}

function kArcBoltStart(){kArc();KV={scr:"arcbolt",stage:"play",left:60,score:0,right:0,combo:0,bestc:0,Q:kArcPickQ(),ans:null,t0:Date.now()};
  clearInterval(KARC_LIGHT);KARC_LIGHT=setInterval(()=>{if(!KV||KV.scr!=="arcbolt"||KV.stage!=="play"){clearInterval(KARC_LIGHT);return}KV.left=Math.max(0,60-Math.floor((Date.now()-KV.t0)/1000));if(KV.left<=0)kArcBoltEnd();else{const el=document.getElementById("karcLeft");if(el)el.textContent=KV.left+"s"}},250);
  kLine("Lightning round! Sixty seconds!",2)}
function kArcBoltEnd(){clearInterval(KARC_LIGHT);const k=KS(),a=kArc(),g=KV;if(!g||g.scr!=="arcbolt"||g.stage==="done")return;g.stage="done";
  const rec=g.score>(a.lightBest||0);if(rec)a.lightBest=g.score;k.xp+=20+g.right*4;k.coins+=4+Math.floor(g.right/2);kArcMark("bolt");persist();kArcBurst();kArcSfx("win");
  g.fact=kArcFact();g.rec=rec;try{render()}catch(_){}}
function kArcBoltView(v){const g=KV,a=kArc();
  if(g.stage==="pick"||!g.stage){v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop("Lightning Round","home")}<div class="kcard kend"><div style="font-size:52px">⚡</div><h2>60-second Lightning Round</h2><p>Answer as many as you can. Combos raise your score. Beat your best!</p><p><b>Personal best: ${a.lightBest||0}</b></p><button class="kbtn big" data-k="arcboltgo">Start sprint ▶</button></div></div>`;return}
  if(g.stage==="done"){v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop("Lightning Round","home")}<div class="kcard kend"><h2>${g.rec?"🏆 New personal best!":"⏱️ Time!"}</h2><div class="kscore">${g.score}</div><p>${g.right} right · best combo ${g.bestc||0}</p><p>💡 ${esc(g.fact||kArcFact())}</p><div class="kpad"><button class="kbtn big" data-k="arcboltgo">Again ▶</button><button class="kbtn ghost" data-k="home">Home</button></div></div></div>`;return}
  v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop("Lightning Round","arcbolt")}${kArcHud()}<div class="khud show"><div><b id="karcLeft">${g.left}s</b></div><div class="kscore sm">${g.score}</div><div class="ksmall">${g.right} right</div></div>${kArcAnsHtml(g.Q,g.ans,"arcboltnext")}</div>`}

function kArcBossStart(){kArc();const hp=8;KV={scr:"arcboss",stage:"play",hp,max:hp,hearts:3,i:0,right:0,Q:kArcPickQ(),ans:null,hit:0};kLine("Boss showdown! Protect your hearts!",3)}
function kArcBossView(v){const g=KV;
  if(g.stage==="pick"||!g.stage){v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop("Boss Showdown","home")}<div class="kcard kend"><div style="font-size:52px">👑</div><h2>Topic Boss Showdown</h2><p>Eight mixed questions. You have 3 hearts. Every right answer hits the boss. Win for a chest and a trophy.</p><p>Wins so far: <b>${kArc().bossWins||0}</b></p><button class="kbtn big" data-k="arcbossgo">Enter the arena ▶</button></div></div>`;return}
  if(g.stage==="win"||g.stage==="lose"){const win=g.stage==="win";v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop("Boss Showdown","home")}<div class="kcard kend"><div style="font-size:52px">${win?"🏆":"💥"}</div><h2>${win?"Boss defeated!":"The boss held on"}</h2><p>${g.right} hits · ${g.hearts} hearts left</p><p>💡 ${esc(g.fact||kArcFact())}</p><div class="kpad"><button class="kbtn big" data-k="arcbossgo">Rematch ▶</button><button class="kbtn ghost" data-k="home">Home</button></div></div></div>`;return}
  const pct=Math.max(0,g.hp/g.max*100);
  v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop("Boss Showdown","arcboss")}${kArcHud()}
    <div class="karc-boss ${g.hit?"hit":""}"><div class="karc-bosstop"><span>👑 Boss</span><span>${"❤️".repeat(g.hearts)}${"🖤".repeat(Math.max(0,3-g.hearts))}</span></div>
      <div class="karc-hp"><i style="width:${pct}%"></i></div><div class="ksmall">HP ${g.hp}/${g.max} · question ${Math.min(8,g.i+1)} of 8</div></div>
    ${kArcAnsHtml(g.Q,g.ans,"arcbossnext")}</div>`}

function kArcStoryList(v){const a=kArc();v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop("Story Missions","home")}
  <div class="kcard"><div class="kh">5-minute adventure stories</div><div class="ksmall">Choices, checkpoints, XP. These sit beside the reading library and never change story stars you already earned.</div></div>
  <div class="karc-grid">${KARC_STORIES.map(S=>`<button type="button" class="karc-item ${a.story[S.id]?"on":""}" data-karcstory="${S.id}"><span>${S.ic}</span><b>${esc(S.title)}</b><em>${esc(S.topic)}${a.story[S.id]?" · cleared":""}</em></button>`).join("")}</div>
  <button class="kbtn ghost" data-k="read" style="width:100%">📖 Open the reading library</button></div>`}
function kArcStoryView(v){const S=KARC_STORIES.find(x=>x.id===KV.id);if(!S){KV={scr:"arcstory"};return kArcStoryList(v)}
  if(KV.stage==="quiz"){const Q=S.quiz,done=KV.pick!=null;v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop(S.title,"arcstory")}<div class="kcard"><div class="kh">Checkpoint</div><p>${esc(Q.q)}</p>
    <div class="kopts">${Q.o.map((o,i)=>`<button class="kopt ${done?(i===Q.a?"good":i===KV.pick?"bad":"dim"):""}" data-karcsq="${i}" ${done?"disabled":""}><em>${"ABCD"[i]}</em><span>${esc(o)}</span></button>`).join("")}</div>
    ${done?`<button class="kbtn big" data-k="arcdone">${KV.pick===Q.a?"Claim reward ▶":"Finish ▶"}</button>`:""}</div></div>`;return}
  if(KV.stage==="done"){v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop(S.title,"arcstory")}<div class="kcard kend"><h2>${KV.ok?"🌟 Mission clear!":"Mission finished"}</h2><p>${esc(KV.line||"")}</p><p>💡 ${esc(kArcFact())}</p><button class="kbtn big" data-k="arcstory">More stories</button></div></div>`;return}
  const b=S.beats[KV.bi||0];if(!b){KV.stage="quiz";KV.pick=null;return kArcStoryView(v)}
  if(b.t==="n"){v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop(S.title,"arcstory")}<div class="kcard karc-story"><div class="kh">${S.ic} ${esc(S.topic)}</div><p>${esc(b.x)}</p><button class="kbtn big" data-k="arcnextbeat">Continue ▶</button></div></div>`;return}
  const done=KV.pick!=null;v.innerHTML=`<div class="kids ${kArcLookClass()}">${kToastHtml()}${kTop(S.title,"arcstory")}<div class="kcard karc-story"><div class="kh">Your choice</div><p>${esc(b.q)}</p>
    <div class="kopts">${b.o.map((o,i)=>`<button class="kopt ${done?(i===b.a?"good":i===KV.pick?"bad":"dim"):""}" data-karcch="${i}" ${done?"disabled":""}><em>${"ABCD"[i]}</em><span>${esc(o)}</span></button>`).join("")}</div>
    ${done?`<div class="kfb ${KV.pick===b.a?"ok":"no"}">${esc(b.why)}</div><button class="kbtn big" data-k="arcnextbeat">Continue ▶</button>`:""}</div></div>`}

function kArcStoryFinish(){const k=KS(),a=kArc(),S=KARC_STORIES.find(x=>x.id===KV.id);if(!S)return;const first=!a.story[S.id],ok=!!KV.quizOk;
  if(first){a.story[S.id]=ok?2:1;k.xp+=ok?40:18;k.coins+=ok?12:5}kArcMark("story");persist();kArcBurst();kArcSfx(ok?"win":"ok");
  KV.stage="done";KV.ok=ok;KV.line=first?(ok?"+40 XP and +12 coins. Story clear saved in the Command Center.":"+18 XP. Replay later to go for the full reward."):"Replay complete. First-clear rewards stay already earned."}

function kArcAnswer(i){const g=KV,Q=g&&g.Q;if(!Q||g.ans!=null)return;const right=i===Q.a;g.ans=i;kAnswer(Q.s||"math",right,Q);
  if(g.scr==="arcbolt"){if(right){g.right++;g.combo=(g.combo||0)+1;g.bestc=Math.max(g.bestc||0,g.combo);const mul=kArcMul(g.combo);g.score+=100*mul;if(g.combo>=5){kArcMark("combo");kArcBurst("fire");kArcSfx("fever")}}else g.combo=0}
  if(g.scr==="arcboss"){g.hit=right?1:0;if(right){g.right++;g.hp=Math.max(0,g.hp-1);kArcSfx("hit");if((KS().combo||0)>=5)kArcMark("combo")}else{g.hearts=Math.max(0,g.hearts-1)}
    if(g.hp<=0){g.stage="win";kArcBossWin()}else if(g.hearts<=0){g.stage="lose";g.fact=kArcFact();persist()}}}
function kArcBossWin(){const k=KS(),a=kArc();a.bossWins=(a.bossWins||0)+1;k.xp+=50;k.coins+=16;persist();kArcBurst();kArcSfx("win");
  try{kTrophy("arcboss","👑","Boss Showdown win!","Defeated a Boss Showdown.")}catch(_){}
  KV.fact=kArcFact()}
function kArcNext(){const g=KV;if(!g)return;
  if(g.scr==="arcbolt"){if(g.stage!=="play")return;if(g.left<=0)return kArcBoltEnd();g.Q=kArcPickQ();g.ans=null;return}
  if(g.scr==="arcboss"){if(g.stage!=="play")return;g.i++;g.hit=0;if(g.i>=8){if(g.hp<=0||g.hearts>0){g.stage=g.hp<=0||g.right>=5?"win":"lose";if(g.stage==="win")kArcBossWin();else{g.fact=kArcFact();persist()}}return}g.Q=kArcPickQ();g.ans=null}}

function kArcIs(d){if(!d)return false;if(d.k&&String(d.k).indexOf("arc")===0)return true;if(d.karclook||d.karcgear||d.karcstory||d.karcch!==undefined||d.karcsq!==undefined)return true;
  if(d.ka!==undefined&&KV&&(KV.scr==="arcbolt"||KV.scr==="arcboss"))return true;return false}
function kArcPlay(d){return !!(d&&(d.k==="arcbolt"||d.k==="arcboltgo"||d.k==="arcboss"||d.k==="arcbossgo"||d.k==="arcstory"||d.karcstory))}
function kArcClick(d){kArc();kArcDaySync();
  if(d.k==="arcvault"){KV={scr:"arcvault"};kBeep("click");return}
  if(d.k==="arcmystery"){kArcMystery();return}
  if(d.k==="arcbolt"){clearInterval(KARC_LIGHT);KV={scr:"arcbolt",stage:"pick"};kBeep("click");return}
  if(d.k==="arcboltgo"){kArcBoltStart();return}
  if(d.k==="arcboss"){KV={scr:"arcboss",stage:"pick"};kBeep("click");return}
  if(d.k==="arcbossgo"){kArcBossStart();return}
  if(d.k==="arcstory"){KV={scr:"arcstory"};kBeep("click");return}
  if(d.karcstory){KV={scr:"arcstory",id:d.karcstory,bi:0,pick:null,stage:"play",quizOk:0};kBeep("click");return}
  if(d.k==="arcnextbeat"){KV.bi=(KV.bi||0)+1;KV.pick=null;kBeep("click");return}
  if(d.karcch!==undefined&&KV.pick==null){const S=KARC_STORIES.find(x=>x.id===KV.id),b=S&&S.beats[KV.bi];if(!b)return;KV.pick=+d.karcch;kBeep(KV.pick===b.a?"ok":"no");return}
  if(d.karcsq!==undefined&&KV.pick==null){const S=KARC_STORIES.find(x=>x.id===KV.id);if(!S)return;KV.pick=+d.karcsq;KV.quizOk=KV.pick===S.quiz.a?1:0;kBeep(KV.quizOk?"ok":"no");return}
  if(d.k==="arcdone"){kArcStoryFinish();return}
  if(d.karclook){kArcBuy("look",d.karclook);return}
  if(d.karcgear){const parts=String(d.karcgear).split(":");kArcBuy(parts[0],parts[1]);return}
  if(d.ka!==undefined&&KV&&(KV.scr==="arcbolt"||KV.scr==="arcboss")&&KV.ans==null&&KV.stage==="play"){kArcAnswer(+d.ka);return}
  if((d.k==="arcboltnext"||d.k==="arcbossnext")&&KV&&KV.ans!=null){kArcNext();return}}

function kArcPaint(v){try{if(!v)return;const root=v.querySelector(".kids");if(!root)return;root.classList.add(kArcLookClass());
  if((KS().combo||0)>=5)root.classList.add("karc-fever");else root.classList.remove("karc-fever");
  const scr=KV&&KV.scr;if(scr==="show"){if(!root.querySelector(".karc-hud")){const top=root.querySelector(".ktop");if(top)top.insertAdjacentHTML("afterend",kArcHud())}}
}catch(_){}}
function kArcInjectHome(){try{const k=KS();if(!k.setup||(KV.scr&&KV.scr!=="home"))return;kArc();kArcDaySync();const root=document.querySelector("#view .kids");if(!root||root.querySelector("#karcHome"))return;
  const html=kArcHomeHtml(),hero=root.querySelector(".kdlhero"),top=root.querySelector(".ktop");
  if(hero)hero.insertAdjacentHTML("afterend",html);else if(top)top.insertAdjacentHTML("afterend",html);else root.insertAdjacentHTML("afterbegin",html);
  kArcPaint(document.getElementById("view"))}catch(_){}}

(function(){
  try{const A=kAnswer;kAnswer=function(sub,ok,Q){const r=A.apply(this,arguments);try{if(ok&&!(Q&&Q.rm)){const c=KS().combo||0,mul=kArcMul(c);if(mul>1)KS().xp+=mul-1;if(c>=5){kArcMark("combo");if(c===5||c===10){kArcBurst("fire");kArcSfx("fever")}}}}catch(_){}return r}}catch(_){}
  try{const W=kWarmGate;kWarmGate=function(d){if(d&&kArcPlay(d)&&typeof kWarmNeeded==="function"&&kWarmNeeded()){kBeep("no");kLine("Brain warm up first! Then everything opens.",2);setTimeout(kWarmShow,0);return true}return W(d)}}catch(_){}
  try{const P=kPlayKey;kPlayKey=function(d){if(kArcPlay(d))return"arcplay";return P(d)}}catch(_){}
  const RK=renderKids;renderKids=function(){try{if(KV&&KS().setup&&["arcvault","arcbolt","arcboss","arcstory"].includes(KV.scr)){const v=$("#view");
      if(KV.scr==="arcvault")kArcVaultView(v);else if(KV.scr==="arcbolt")kArcBoltView(v);else if(KV.scr==="arcboss")kArcBossView(v);else if(KV.id)kArcStoryView(v);else kArcStoryList(v);
      try{kAfterRender()}catch(_){}kArcPaint(v);return}}catch(e){try{console.error(e)}catch(_){}}
    const r=RK.apply(this,arguments);try{kArcInjectHome();kArcPaint($("#view"))}catch(_){}return r};
  const G=kGate;kGate=function(d){if(kArcIs(d)){if(kArcPlay(d)&&G({k:"show"}))return true;kArcClick(d);try{render()}catch(_){}return true}return G(d)};
})();

(function(){const st=document.createElement("style");st.textContent=`
body.kidsmode .wrap{max-width:1180px}
@media(min-width:1100px){body.kidsmode .wrap{max-width:1280px}}
.kids{font-family:ui-rounded,system-ui,-apple-system,Segoe UI,sans-serif;overflow-x:hidden}
.kids.th-arc-command{background:radial-gradient(circle at 15% -10%,#3b2bbd 0,#12143a 42%,#070814 100%)}
.kids.th-arc-cyber{background:radial-gradient(circle at 80% 0%,#05351c 0,#02140c 55%,#000 100%)}
.kids.th-arc-dino{background:radial-gradient(circle at 20% 0%,#3f6212 0,#1a2e05 50%,#0b1204 100%)}
.kids.th-arc-oceanx{background:radial-gradient(circle at 30% 0%,#0e7490 0,#082f49 55%,#020617 100%)}
.karc{display:grid;gap:10px;margin:4px 0 8px}
.karc-hero{display:grid;grid-template-columns:auto 1fr auto;gap:12px;align-items:center;padding:14px;border-radius:22px;background:linear-gradient(135deg,rgba(255,210,63,.18),rgba(99,102,241,.22));border:1px solid rgba(255,255,255,.16);box-shadow:0 10px 28px rgba(0,0,0,.28)}
.karc-av{position:relative;width:84px;height:84px;border:0;border-radius:24px;background:rgba(0,0,0,.25);cursor:pointer;display:grid;place-items:center}
.karc-av.big{width:96px;height:96px}
.karc-hat{position:absolute;top:-8px;font-size:22px}
.karc-face{font-size:42px;line-height:1}
.karc-pet{position:absolute;right:-6px;bottom:-6px;font-size:26px;filter:drop-shadow(0 2px 4px #000)}
.karc-id{min-width:0;display:grid;gap:3px}
.karc-kicker{font:900 11px/1 system-ui;letter-spacing:.12em;color:#ffd23f}
.karc-id b{font-size:22px;line-height:1.15}
.karc-id em{font-style:normal;color:#c7d2fe;font-weight:800}
.karc-id small{color:rgba(255,255,255,.78);font-size:13px}
.karc-xp{height:12px;border-radius:99px;background:rgba(255,255,255,.14);overflow:hidden}
.karc-xp i{display:block;height:100%;background:linear-gradient(90deg,#22d3ee,#a78bfa,#f472b6);transition:width .45s ease}
.karc-side{display:grid;gap:8px;justify-items:end}
.karc-tog{border:0;border-radius:999px;padding:8px 10px;background:rgba(255,255,255,.12);color:#fff;font:800 13px system-ui;cursor:pointer}
.karc-mood{font-size:13px;font-weight:800;opacity:.9}
.karc-quests,.karc-vhero{padding:12px;border-radius:20px;background:rgba(255,255,255,.07);border:1px solid rgba(255,255,255,.12)}
.karc-qh{display:flex;justify-content:space-between;gap:8px;font-weight:900}
.karc-meter{height:10px;border-radius:99px;background:rgba(255,255,255,.12);overflow:hidden;margin:8px 0}
.karc-meter i{display:block;height:100%;background:linear-gradient(90deg,#f59e0b,#ef4444)}
.karc-qgrid,.karc-modes,.karc-grid{display:grid;gap:8px}
.karc-qgrid{grid-template-columns:1fr}
.karc-modes{grid-template-columns:1fr 1fr}
.karc-grid{grid-template-columns:1fr 1fr}
.karc-q,.karc-mode,.karc-item{border:0;border-radius:16px;padding:12px;text-align:left;color:#fff;font:inherit;cursor:pointer;background:rgba(255,255,255,.1);display:grid;gap:2px;min-height:72px}
.karc-q span,.karc-mode span,.karc-item span{font-size:22px}
.karc-q b,.karc-mode b,.karc-item b{font-size:15px}
.karc-q em,.karc-mode em,.karc-item em{font-style:normal;font-size:12px;opacity:.85}
.karc-q.done{outline:2px solid #34d399}
.karc-mode.m1{background:linear-gradient(135deg,#7c3aed,#db2777)}
.karc-mode.m2{background:linear-gradient(135deg,#f59e0b,#ef4444)}
.karc-mode.m3{background:linear-gradient(135deg,#0ea5e9,#4f46e5)}
.karc-mode.m4{background:linear-gradient(135deg,#059669,#0f766e)}
.karc-item.on{outline:2px solid #ffd23f}
.karc-item.lock{opacity:.55}
.karc-vhero{display:grid;grid-template-columns:auto 1fr;gap:12px;align-items:center}
.karc-hud{display:flex;flex-wrap:wrap;gap:8px;justify-content:space-between;padding:8px 12px;border-radius:14px;background:rgba(0,0,0,.28);font-weight:900}
.karc-hud.fever{background:linear-gradient(90deg,#f97316,#ef4444);animation:karcfever 1s ease-in-out infinite}
.karc-boss{padding:12px;border-radius:18px;background:rgba(0,0,0,.28)}
.karc-boss.hit{animation:karcshake .35s ease}
.karc-bosstop{display:flex;justify-content:space-between;font-weight:900}
.karc-hp{height:14px;border-radius:99px;background:#3f1d1d;overflow:hidden;margin:8px 0}
.karc-hp i{display:block;height:100%;background:linear-gradient(90deg,#fb7185,#f43f5e);transition:width .3s ease}
.karc-story p{font-size:18px;line-height:1.55}
.karc-chest{width:100%}
.kids .kbtn{transition:transform .12s ease,filter .12s ease}
.kids .kbtn:active,.karc-mode:active,.karc-q:active{transform:translateY(2px) scale(.99)}
.kids .kopt{transition:transform .12s ease,border-color .12s ease}
.kids .kbar i,.karc-xp i{transition:width .4s ease}
.karcburst{position:fixed;inset:0;pointer-events:none;z-index:10000;overflow:hidden}
.karcburst i{position:absolute;top:-10px;left:var(--x);font-style:normal;animation:karcfall 1.3s ease-in var(--d) forwards;color:hsl(var(--h) 90% 60%)}
@keyframes karcfall{to{transform:translateY(110vh) rotate(240deg);opacity:.2}}
@keyframes karcfever{50%{filter:brightness(1.15)}}
@keyframes karcshake{25%{transform:translateX(-4px)}75%{transform:translateX(4px)}}
.kids.karc-fever{box-shadow:0 0 0 3px rgba(249,115,22,.55),0 0 40px rgba(239,68,68,.25)}
@media(min-width:820px){.karc-qgrid{grid-template-columns:1fr 1fr 1fr}.karc-modes{grid-template-columns:repeat(4,1fr)}.karc-grid{grid-template-columns:repeat(3,1fr)}}
@media(max-width:420px){.karc-hero{grid-template-columns:auto 1fr}.karc-side{grid-column:1/-1;grid-auto-flow:column;justify-content:space-between;align-items:center}.karc-id b{font-size:20px}}
@media(prefers-reduced-motion:reduce){.karc-hud.fever,.karcburst i,.karc-boss.hit{animation:none}}
`;document.head.appendChild(st)})();
