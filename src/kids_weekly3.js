/* ================= Kids · weekly review Dec 23 2026: youngest coding + English tiers, and a "🔥 in a row" meter =================
   1) After the Dec 23 advanced update, the thinnest banks were the ones an 8-year-old plays most: coding tier 1 (12),
      coding tier 2 (13) and English tier 1 (14), and several of those rows repeat the same idea (3 "bug", 3 "loop").
      New rows cover topics that were missing: step order, output devices, files and folders, undo, events,
      robot moves on a grid, asking a grown-up online; and for English: plurals, capital letters for names,
      question words, compound words, feeling words and sentence order. Rows: [tier, question, correct, wrong1, wrong2, wrong3, did-you-know]
   2) The "10 in a row = +1 🎟️" reward (Dec 16) was invisible until it happened. Quiz questions now show a small
      "🔥 6/10 → +1 🎟️" meter while a run is going and tickets are still available today, so he can see the goal. */
KB.code.push(
 [1,"To brush your teeth you put paste on the brush, then brush. What do coders call putting steps in the right order?","Sequencing","Painting","Sleeping","Shouting","Computers do steps in exactly the order you write them, so order matters."],
 [1,"Which one is an output device (it shows or plays things FROM the computer)?","Speaker","Mouse","Keyboard","Microphone","Screens, speakers and printers are outputs. Mice, keyboards and microphones are inputs."],
 [1,"Where do you keep your saved pictures and stories on a computer?","In files and folders","Inside the computer mouse","Inside the mouse","On the space bar","A folder is like a box that holds files, so you can find them again."],
 [1,"You made a mistake while drawing on the computer. Which button often takes it back?","Undo","Print","Delete all","Turn off","Undo goes back one step. On many computers the shortcut is Ctrl+Z (Cmd+Z on a Mac)."],
 [1,"A game asks for your home address. What should you do?","Ask a grown-up first","Type it in fast","Share it with friends","Guess a fake one and keep going","Never share your address, school or phone number online without asking a trusted grown-up."],
 [1,"A robot faces right. It moves forward 2 squares. Which way did it go?","Right","Left","Up","Down","A robot moves the way it is facing until it gets a turn command."],
 [2,"In a game, 'WHEN the green flag is clicked, start the music.' The click is called an…","event","error","eraser","email","Events start code: a click, a key press, or a timer going off."],
 [2,"A robot needs to go forward 4 times. Which program is shorter?","repeat 4 [forward]","forward forward forward forward","forward 1","turn turn turn turn","Loops make code shorter and easier to fix. Change 4 to 10 and it still works."],
 [2,"A robot starts on square 1 and moves forward 3 squares. Which square is it on now?","4","3","5","1","Start at 1, then count the moves: 2, 3, 4."],
 [2,"Your program says 'say Hello' but nothing appears. What is the best first step?","Read the code to find the bug","Unplug it and give up on coding","Add lots of random blocks until it works","Start a brand new game instead","Finding and fixing bugs is called debugging. Every coder does it every day."],
 [2,"What does 'the cloud' mean for your files?","They are saved on computers far away, through the internet","They float up into the real clouds in the sky","They get wet and break when it rains","They stay only on the desk by your computer","Cloud storage keeps a copy on big computers called servers, so you can open it on another device."]
);
KB.eng.push(
 [1,"What is the plural (more than one) of 'dog'?","dogs","doges","dogz","doggy","Most words add -s to mean more than one: cat, cats; star, stars."],
 [1,"Which name is written correctly?","Maria","maria","mARIA","MAria","Names of people start with a capital letter."],
 [1,"Which word starts a question about a place?","Where","What","When","Who","Where = place, When = time, Who = person, What = thing."],
 [1,"Sun + flower makes which word?","sunflower","flowersun","sunfly","sunner","Two small words that join into one big word make a compound word."],
 [1,"Which word names a feeling?","happy","table","jump","blue","Feeling words like happy, sad, scared and proud help us tell others how we feel."],
 [1,"Which words are in the right order for a sentence?","The cat is sleeping.","Sleeping the is cat.","Cat the sleeping is.","Is cat sleeping the.","A sentence starts with a capital letter, makes sense in order, and ends with a period."]
);
/* 🔥 meter on quiz questions */
(function(){try{const RK=renderKids;renderKids=function(){const r=RK.apply(this,arguments);try{kW3Meter()}catch(_){}return r}}catch(_){}})();
function kW3Meter(){const h=document.querySelector("#view .kq .kqh");if(!h||h.querySelector(".kw3m"))return;const k=KS(),c=k.combo||0;
  const t=kToday(),used=(k.comboTix&&k.comboTix.d===t)?k.comboTix.n:0;if(used>=2||c<1)return;
  const goal=c<10?10:20,left=goal-c;if(left<=0)return;const m=document.createElement("span");m.className="kw3m";
  m.textContent=`🔥 ${c}/${goal} → +1 🎟️`;m.title=`${left} more right in a row (no hint) for a ticket`;
  m.style.cssText="display:inline-block;margin-left:6px;padding:2px 8px;border-radius:999px;background:linear-gradient(135deg,#ff9f1c,#ff4d6d);color:#fff;font:800 12px system-ui;white-space:nowrap;vertical-align:middle";
  const s=h.querySelector(".ksub");(s||h).appendChild(m)}
