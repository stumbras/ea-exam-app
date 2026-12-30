/* ================= Kids · weekly review Dec 30 2026: thin middle tiers =================
   After Dec 23 the thinnest banks were coding tier 5 (14), English tier 5 (15), English tier 2 (16) and science tier 2 (16),
   and science tier 2 asks two ideas twice (biggest planet, what magnets pull). New rows cover topics that were missing:
   coding — if/else, loops that count, lists, true/false (Boolean) values, pixels; English — punctuation, past tense, alphabetical order,
   theme, point of view, context clues, root words; science — life cycles, sound, living vs non-living, states of matter.
   Rows: [tier, question, correct, wrong1, wrong2, wrong3, did-you-know] */
KB.code.push(
 [5,"if score > 10: print('Win') else: print('Try again'). The score is 7. What prints?","Try again","Win","7","Nothing","An if/else picks ONE path. 7 is not more than 10, so the else part runs."],
 [5,"for i in range(3): print('Go'). How many times does Go print?","3","1","2","4","range(3) counts 0, 1, 2. That is 3 turns of the loop."],
 [5,"pets = ['cat', 'dog', 'fish']. In Python, what is pets[0]?","cat","dog","fish","0","Most programming languages start counting a list at 0, so the first item is number 0."],
 [5,"In code, a Boolean can only be one of two values. Which one is a Boolean?","True","7","'hello'","3.5","Booleans are True or False. Computers use them for questions like 'is the game over?'"],
 [5,"A picture on a screen is made of tiny colored dots. What are they called?","Pixels","Bytes","Clicks","Atoms","A phone screen can have millions of pixels. Each one mixes red, green and blue light."]
);
KB.eng.push(
 [2,"Which mark goes at the end of 'What time is it'?","?","!",".",",","A question ends with a question mark. A strong feeling can end with !, and a telling sentence ends with a period."],
 [2,"Yesterday I ___ to the park. Which word fits?","walked","walk","walking","walks","Many verbs add -ed to show something already happened: walk becomes walked."],
 [2,"Which word comes first in ABC (alphabetical) order?","apple","banana","cherry","grape","Look at the first letter: a comes before b, c and g."],
 [5,"What is the theme of a story?","The big lesson or message","The name of the main character","The last page","The number of chapters","A theme can be something like 'friendship matters' or 'never give up.'"],
 [5,"'I opened the door and saw my dog smiling at me.' What point of view is this?","First person","Second person","Third person","No point of view","First person uses I and me. Third person uses he, she or they."],
 [5,"'The desert was arid; no rain had fallen for months.' What does 'arid' mean?","Very dry","Very cold","Very crowded","Very green","The clue 'no rain had fallen' tells you. Using nearby words like this is called a context clue."],
 [5,"The words 'telescope', 'telephone' and 'television' share 'tele'. What does 'tele' mean?","Far away","Small","Loud","Under water","Tele comes from Greek. A telescope lets you see far away, a telephone lets you talk far away."]
);
KB.sci.push(
 [2,"What does a caterpillar turn into?","A butterfly","A spider","A bee","A worm","Egg, caterpillar, chrysalis, butterfly: this change is called metamorphosis."],
 [2,"Sound is made when something…","vibrates (shakes very fast)","gets colder","turns blue","stops moving","Touch your throat while you hum. You can feel it vibrate."],
 [2,"Which one is NOT living?","A rock","A tree","A mushroom","A fish","Living things grow, need food or energy, and make more of their kind. A rock does none of these."],
 [2,"Ice, water and steam are the same stuff in three…","states (solid, liquid, gas)","colors","planets","seasons","Heat melts ice into water and boils water into steam. Cooling turns them back."]
);
/* Science tier 2 asked the same two ideas twice: keep "Which is the biggest planet?" and "A magnet pulls on which object?" */
KB.sci=KB.sci.filter(q=>!(q[0]===2&&(q[1]==="Which planet is the largest in our solar system?"||q[1]==="What do magnets attract?")));
/* Reward polish (Dec 30 2026): a personal record for "right in a row".
   k.bestCombo was already tracked but never shown. Now the quiz meter shows the record (🏅 best 12), it stays visible
   after today's 2 streak tickets are used (so the run still has a goal), and breaking the old record (5 or more)
   pops one "🏅 New record!" message per run. No coins, tickets or levels change. */
let kW4Rec=false;
(function(){try{const A=kAnswer;kAnswer=function(sub,ok,Q){const k0=KS(),prev=k0.bestCombo||0,r=A.apply(this,arguments);
  try{const k=KS(),hint=!!(Q&&Q.rm);if(!ok||(k.combo||0)===0)kW4Rec=false;
    else if(!hint&&!kW4Rec&&prev>=4&&k.combo>prev){kW4Rec=true;kT(`🏅 New record: ${k.combo} right in a row! Old best was ${prev}.`)}}catch(_){}
  return r}}catch(_){}})();
function kW3Meter(){const h=document.querySelector("#view .kq .kqh");if(!h||h.querySelector(".kw3m"))return;const k=KS(),c=k.combo||0,best=k.bestCombo||0;
  const t=kToday(),used=(k.comboTix&&k.comboTix.d===t)?k.comboTix.n:0;if(c<1)return;
  const goal=c<10?10:20,left=goal-c,tix=used<2&&left>0,rec=best>=5?(c>=best?" · 🏅 record!":` · 🏅 ${best}`):"";
  if(!tix&&!rec)return;const m=document.createElement("span");m.className="kw3m";
  m.textContent=tix?`🔥 ${c}/${goal} → +1 🎟️${rec}`:`🔥 ${c} in a row${rec}`;
  m.title=(tix?`${left} more right in a row (no hint) for a ticket. `:"")+(best>=5?`Your record is ${best} in a row.`:"");
  m.style.cssText="display:inline-block;margin-left:6px;padding:2px 8px;border-radius:999px;background:linear-gradient(135deg,#ff9f1c,#ff4d6d);color:#fff;font:800 12px system-ui;white-space:nowrap;vertical-align:middle;max-width:100%;overflow:hidden;text-overflow:ellipsis";
  const s=h.querySelector(".ksub");(s||h).appendChild(m)}
