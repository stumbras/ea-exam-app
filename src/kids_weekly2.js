/* ================= Kids · weekly review Dec 16 2026: more geography + English, and a "10 in a row" ticket =================
   1) Geography and English were the two smallest question banks (71 and 70), and geography had only 11 questions each at
      tier 1 (youngest) and tier 5 (hardest). 18 new geography questions (map skills, landforms, canals, time zones, plates)
      and 8 new English questions. Rows: [tier, question, correct, wrong1, wrong2, wrong3, did-you-know]
   2) Better reward for focus: 10 right answers in a row (no hint) in a learning quiz now gives +1 🎟️ ticket,
      up to 2 times a day, so it cannot be farmed. 20 in a row counts as a second one. */
KB.geo.push(
 [1,"What does the key (legend) on a map tell you?","What the symbols mean","How old the map is","Who drew the map","The weather today","A map key explains symbols, like a tree for a forest or a star for a capital city."],
 [1,"Land with water all around it is called an…","island","mountain","desert","valley","Hawaii is a chain of islands in the Pacific Ocean."],
 [1,"Most rivers and lakes hold which kind of water?","fresh water","salt water","fizzy water","hot water","Ocean water is salty. Most rivers and lakes are fresh water."],
 [1,"On a compass rose, which letter stands for west?","W","E","S","N","Never Eat Soggy Waffles: North, East, South, West, going clockwise."],
 [1,"Which place is usually warm all year?","Near the equator","At the North Pole","At the South Pole","On top of a very tall mountain","The Sun shines most directly on the middle of Earth, near the equator."],
 [1,"A model of Earth shaped like a ball is called a…","globe","compass","ruler","calendar","A globe shows the true shapes of continents. Flat maps stretch some of them."],
 [2,"A piece of land with water on three sides is a…","peninsula","island","plateau","canyon","Florida is a peninsula: water on the east, south and west."],
 [2,"What does a map scale help you find?","How far apart places are","How hot it is","What time it is","How many people live there","A scale might say 1 inch = 10 miles, so 3 inches on the map is 30 miles."],
 [2,"Where the land meets the ocean is called the…","coast","canyon","valley","summit","The United States has coasts on the Atlantic, the Pacific, the Gulf and the Arctic."],
 [3,"The Panama Canal lets ships sail between which two oceans?","Atlantic and Pacific","Atlantic and Indian","Pacific and Arctic","Indian and Arctic","Before the canal opened in 1914, ships had to sail all the way around South America."],
 [3,"Where a river spreads into many small channels as it reaches the sea is called a…","delta","glacier","plateau","volcano","The Mississippi River makes a big delta in Louisiana."],
 [4,"The line at 0° longitude that runs through Greenwich, London is the…","Prime Meridian","Equator","Tropic of Cancer","Arctic Circle","Places east of it have east longitude, places west of it have west longitude."],
 [4,"Which continent has the most countries?","Africa","Asia","Europe","South America","Africa has 54 countries."],
 [5,"The 'Ring of Fire', with many volcanoes and earthquakes, circles which ocean?","Pacific","Atlantic","Indian","Arctic","Most of the world's active volcanoes sit around the edges of the Pacific Ocean."],
 [5,"Earth's outer shell is broken into huge moving pieces called…","tectonic plates","time zones","hemispheres","climate zones","Plates move a few centimeters a year, about as fast as your fingernails grow."],
 [5,"Which desert in Chile is one of the driest places on Earth?","Atacama","Sahara","Gobi","Mojave","Some parts of the Atacama go years without any rain."],
 [5,"It is noon in Colorado (Mountain Time). What time is it in New York (Eastern Time)?","2 p.m.","10 a.m.","1 p.m.","11 a.m.","Going east you add an hour per zone: Mountain, then Central (+1), then Eastern (+2)."],
 [5,"What is the latitude of the equator?","0°","90°","180°","45°","The North Pole is at 90° north and the South Pole at 90° south."]);
KB.eng.push(
 [1,"Which word comes first in ABC order?","ant","bee","cat","dog","Dictionaries list words in ABC (alphabetical) order."],
 [2,"Which is the contraction for 'do not'?","don't","dont","do'nt","doesn't","The apostrophe takes the place of the missing letter: do not → don't."],
 [2,"Which word means the opposite of 'brave'?","afraid","bold","strong","fearless","Opposites are called antonyms."],
 [3,"What does the prefix 'mis-' mean in 'misspell'?","wrongly","again","before","very","Misspell = spell wrongly. Misread = read wrongly."],
 [3,"Which sentence is in the future tense?","I will read a book.","I read a book yesterday.","I am reading a book.","I have read a book.","'Will' is a clue word for the future tense."],
 [4,"Which word is an antonym of 'ancient'?","modern","old","historic","antique","Ancient means very old, so its opposite is modern or new."],
 [4,"What is the main goal of a persuasive text?","To convince the reader","To tell a made-up story","To list steps in order","To describe a picture","Ads, reviews and speeches are often persuasive."],
 [5,"Which sentence has correct subject-verb agreement?","The dogs run fast.","The dogs runs fast.","The dog run fast.","The dogs is running fast.","Plural subject (dogs) takes a plural verb (run). One dog runs."]);
(function(){try{const A=kAnswer;kAnswer=function(sub,ok,Q){const r=A.apply(this,arguments);
  try{const k=KS(),hint=!!(Q&&Q.rm);if(ok&&!hint&&k.combo>0&&k.combo%10===0&&k.combo<=20){const t=kToday();if(!k.comboTix||k.comboTix.d!==t)k.comboTix={d:t,n:0};
    if(k.comboTix.n<2){k.comboTix.n++;kTix(1,`🔥 ${k.combo} in a row`);persist()}}}catch(_){}
  return r}}catch(_){}})();
