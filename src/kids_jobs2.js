/* ================= Advanced Career Labs (Dec 23 2026) =================
   Unlocks when all 5 original Career Labs are open. Progress lives in k.jobs2 with distinct IDs
   so k.jobs ranks, trophies, and completions stay untouched. Each lab is multi-step reasoning. */
const KJ2RANK=[[0,"Rookie"],[12,"Apprentice"],[36,"Pro"],[80,"Expert"],[150,"Elite"],[260,"Legend"]];
const KJOBS2=[
 {id:"space",ic:"🚀",n:"Space Mission Control",role:"Flight Director",blurb:"Fuel, orbits, telemetry, launch calls",
  cases:[
   {t:"Low fuel on ascent",brief:"Booster telemetry: altitude 42 km, speed 1.6 km/s, fuel 18%. Target orbit needs about 7.8 km/s. Guidance asks for a call.",
    steps:[["What is the first number you check?","Fuel remaining and whether the engines can still reach orbital speed",["The paint color of the rocket","The astronaut playlist","The gift-shop hours"],"Orbit is about speed, not just height. 1.6 km/s is far below orbital speed."],
     ["Fuel is 18% and the abort corridor is still open. Best call?","Continue only if the remaining burn can still make orbit; otherwise abort to the safe zone",["Always continue","Always shut down with no check","Ask the crowd"],"Flight directors compare remaining energy with the abort window."],
     ["A sensor says 'fuel 18%' but the backup says 31%. What do you do?","Hold the risky call and cross-check both sensors plus the flow meter",["Trust the lower number blindly","Ignore both","Turn off telemetry"],"Disagreeing sensors are a reason to pause, not guess."],
     ["Final call if both sensors now agree on 18% and the math says orbit is unreachable?","Abort while the corridor is still safe",["Hope the math is wrong","Dump the crew radio","Speed up with no fuel"],"A safe abort beats a stranded trajectory."]]},
   {t:"Orbit is too low",brief:"The spacecraft is in a 160 km orbit. Drag is higher than planned. Perigee will drop overnight.",
    steps:[["What does a lower orbit usually mean for drag?","Thicker air and faster orbital decay",["No drag in any orbit","More drag only on the Moon","Drag only at night"],"Even thin air at 160 km slowly steals energy."],
     ["Best planned fix?","A small prograde burn to raise the orbit",["A burn toward Earth","Turning off solar panels","Opening the hatch"],"Prograde means burn in the direction of travel to raise the opposite side of the orbit."],
     ["Telemetry shows the burn computer rebooted. Next step?","Wait for a clean state vector, then recompute the burn",["Burn immediately with old numbers","Ignore the reboot","Ask social media"],"A bad state vector makes a 'correct' burn wrong."]]},
   {t:"Launch weather hold",brief:"Upper-level winds exceed the limit. The tank is fueled. The window closes in 40 minutes.",
    steps:[["Why can high-altitude wind scrub a launch even if the pad is calm?","The rocket flies through those winds and can exceed structural limits",["Wind only matters on the ground","Wind helps rockets always","Wind changes the fuel color"],"Max-Q and wind shear are real constraints."],
     ["The window will be missed. What happens to cryogenic fuel?","Follow the recycle procedure; do not invent a shortcut",["Leave it boiling with no plan","Launch anyway","Open the valves to the air"],"Fueled scrubs have checklists for a reason."],
     ["Who makes the final go/no-go?","The flight director, using the weather officer and the rules",["The loudest person","A coin flip","The camera operator"],"Launch rules exist so one person cannot override safety."]]},
   {t:"Lost signal",brief:"Deep-space probe: expected carrier lost for 12 minutes. Last telemetry showed a safe mode flag.",
    steps:[["Safe mode usually means the probe…","Stopped science and pointed antennas / solar panels to survive",["Exploded","Landed","Started a live stream"],"Safe mode is a designed survival state."],
     ["First recovery step?","Predict where the antenna should point and listen on the backup frequency",["Send a new landing command","Declare it lost immediately","Turn off the ground station"],"Geometry and backup radios come first."],
     ["Signal returns but timestamps are wrong. What do you trust?","A fresh telemetry frame with a valid checksum",["Any packet that arrives","The last tweet","A guessed clock"],"Checksums catch corrupted frames."]]}
  ]},
 {id:"aero",ic:"🛩️",n:"Aerospace Engineer",role:"Aircraft Designer",blurb:"Lift, drag, thrust, weight, balance",
  cases:[
   {t:"Four forces",brief:"A trainer jet is in steady, level flight.",
    steps:[["In steady level flight, lift equals…","Weight",["Thrust","Drag","Fuel flow"],"If lift equals weight, altitude holds."],
     ["Thrust equals…","Drag",["Lift","Weight","Cabin pressure"],"If thrust equals drag, speed holds."],
     ["If drag rises and thrust stays the same, the plane…","Slows down",["Speeds up","Gains weight","Loses gravity"],"Unbalanced forces change motion."]]},
   {t:"Center of mass",brief:"Cargo is loaded too far aft. The elevator feels light.",
    steps:[["Aft center of mass tends to make the plane…","Less stable in pitch",["Impossible to turn","Heavier than fuel","Unable to taxi"],"Stability wants the CG in a certified range."],
     ["Best fix before takeoff?","Move cargo forward or rebalance within limits",["Ignore the loading chart","Add more aft cargo","Deflate the tires"],"Weight-and-balance is a safety limit, not a suggestion."],
     ["Why does a stall happen?","The wing exceeds its critical angle of attack",["The engines get too quiet","The paint is dull","The radio is off"],"Stalls are about angle of attack, not only speed."]]},
   {t:"Staging tradeoff",brief:"A two-stage rocket can drop the empty first stage.",
    steps:[["Why drop an empty stage?","Less dead mass, so the remaining fuel accelerates the payload more",["To make a louder noise","To cool the ocean","To hide the rocket"],"The rocket equation punishes leftover mass."],
     ["A heavier payload requires…","More fuel or a more efficient engine, or both",["Less fuel always","No guidance","A shorter rocket always"],"Payload, fuel, and engine efficiency trade off."],
     ["Thrust must exceed weight at liftoff because…","Otherwise the rocket cannot accelerate upward",["Rockets float","Weight is optional","Thrust is only for steering"],"Net upward force needs thrust > weight plus drag."]]},
   {t:"Glide test",brief:"A glider has no engine. It is sinking slowly.",
    steps:[["A glider stays up by…","Trading height for speed and using rising air",["Creating energy from nothing","Turning off gravity","Flapping the wings like a jet"],"Lift still requires airflow over the wing."],
     ["More drag for the same lift means…","A steeper glide",["A flatter glide","Zero sink","More thrust"],"Lift-to-drag ratio sets glide angle."],
     ["If the wing is iced, stall speed usually…","Increases",["Drops to zero","Stays identical","Becomes negative"],"Ice ruins the airfoil and adds weight."]]}
  ]},
 {id:"struct",ic:"🌉",n:"Structural Engineer",role:"Bridge & Building Designer",blurb:"Loads, triangles, spans, quakes",
  cases:[
   {t:"Why triangles",brief:"A student bridge uses squares that fold into diamonds.",
    steps:[["A triangle is strong because…","Its side lengths lock the shape",["It is painted yellow","It has no joints","It ignores loads"],"A square can shear unless braced."],
     ["Adding a diagonal to a square makes…","Two triangles",["A circle","A heavier paint job","A weaker joint always"],"Trusses are networks of triangles."],
     ["A longer span with the same beam usually…","Sags more unless the beam is deeper or stronger",["Sags less","Becomes weightless","Ignores gravity"],"Bending grows quickly with span."]]},
   {t:"Loads",brief:"A footbridge must carry people, its own weight, and wind.",
    steps:[["Dead load is…","The structure's own weight",["Only the people","Only the wind","Only the paint"],"Live load is people, traffic, snow."],
     ["A safety factor means…","Design for more load than expected",["Ignore extra load","Build weaker on purpose","Skip inspection"],"Uncertainty is why engineers add margin."],
     ["If a member is in tension, it is being…","Pulled",["Pushed","Heated only","Painted"],"Compression pushes; tension pulls."]]},
   {t:"Materials",brief:"Choose steel, concrete, or wood for a short park bridge.",
    steps:[["Concrete is strong in…","Compression",["Tension only","Twisting only","Floating"],"Steel rebar helps concrete take tension."],
     ["Steel is useful because it is strong in…","Both tension and compression",["Only compression","Only floating","Only insulation"],"That is why steel beams and cables work."],
     ["Wood can work for a short span if…","It is dry, graded, and protected from rot",["It is soaked forever","It is painted once and forgotten","It is thinner than paper"],"Moisture and insects are wood's enemies."]]},
   {t:"Earthquake",brief:"A school in a seismic zone needs a retrofit.",
    steps:[["During a quake, buildings fail often because…","Sideways loads exceed what the frame can carry",["Gravity turns off","Paint peels","Windows are square"],"Shear walls and braced frames resist lateral load."],
     ["A base isolator…","Lets the ground move while the building moves less",["Makes the building heavier","Stops all shaking everywhere","Removes the foundation"],"Isolation reduces force into the structure."],
     ["After a quake, the first structural job is…","Inspect for unsafe damage before people re-enter",["Repaint immediately","Ignore cracks","Open every elevator"],"Hidden damage can make a standing building unsafe."]]}
  ]},
 {id:"robot",ic:"🤖",n:"Robotics & Coding",role:"Robotics Engineer",blurb:"Sensors, loops, tuning, paths",
  cases:[
   {t:"Line follower",brief:"A robot weaves off a black line. Left sensor reads dark, right reads light.",
    steps:[["If the left sensor sees the line, the robot should usually…","Turn toward the line (slow the left or speed the right)",["Stop forever","Speed both wheels equally","Ignore sensors"],"The control loop steers back toward the line."],
     ["A loop that reads sensors, decides, then acts is…","A control loop",["A comment","A battery","A sticker"],"Robots repeat this many times a second."],
     ["If both sensors see white, a safe default is…","Search slowly or stop, do not race blindly",["Full speed ahead","Spin at max forever","Delete the program"],"Lost-line behavior should be planned."]]},
   {t:"PID-like tuning",brief:"The arm overshoots the target and oscillates.",
    steps:[["If it overshoots and rings, the proportional gain is likely…","Too high",["Too low always","Unrelated","Negative mass"],"Too much P gain causes overshoot."],
     ["A derivative term helps by…","Damping motion as error changes quickly",["Adding random noise","Deleting sensors","Increasing battery voltage"],"D looks at how fast error is changing."],
     ["Integral term is useful when…","A steady leftover error never quite reaches the target",["The robot is off","The floor is blue","The code has comments"],"I accumulates bias, but too much I can wind up."]]},
   {t:"Grid path",brief:"A robot must go from A to B on a grid with one blocked cell.",
    steps:[["A path planner should…","Search legal neighboring cells and avoid the block",["Drive through the block","Ignore the goal","Move only diagonally through walls"],"Obstacles are constraints, not suggestions."],
     ["If two paths work, a good tie-break is…","Shorter or safer, depending on the mission",["The path that hits the wall","A random illegal move","The longest path always"],"Cost functions encode what 'best' means."],
     ["If the map is wrong, the robot should…","Stop and remap rather than trust a bad plan",["Keep going into the wall","Delete the sensors","Spin forever"],"Plans are only as good as the map."]]},
   {t:"Sensor bug",brief:"Ultrasonic distance jumps from 40 cm to 3 cm for one frame.",
    steps:[["A one-frame spike is often…","Noise",["Proof the wall teleported","A reason to delete the sensor","A successful stop"],"Filters or median checks reject spikes."],
     ["Best immediate action?","Ignore the spike unless it repeats",["Emergency reverse at max speed","Shut down the school","Change the battery color"],"One bad sample should not dominate control."],
     ["If spikes continue, check…","Wiring, power, and whether the sensor faces a soft or angled surface",["Only the paint","Only the Wi-Fi name","Only the team logo"],"Hardware and geometry cause many 'software' bugs."]]}
  ]},
 {id:"ailab",ic:"🧠",n:"AI Lab",role:"ML Engineer",blurb:"Training, bias, eval, thresholds",
  cases:[
   {t:"Overfitting",brief:"A model scores 99% on training photos and 62% on new photos.",
    steps:[["This gap usually means…","The model memorized the training set",["The new photos are illegal","Accuracy cannot be measured","The GPU is too quiet"],"Overfitting fails on unseen data."],
     ["A good next step is…","More varied data, simpler model, or regularization, then retest",["Train longer on the same 20 photos","Hide the test set forever","Raise the training score only"],"The test set must stay unused during training."],
     ["Why keep a held-out test set?","To estimate real-world performance",["To make training slower","To decorate the lab","To store passwords"],"If you tune on the test set, it stops being a fair test."]]},
   {t:"Bias",brief:"A face-unlock model fails more often on darker skin tones.",
    steps:[["A likely cause is…","Training data that under-represented those faces",["The camera being too honest","Math being illegal","Users blinking"],"Models copy the data they see."],
     ["A responsible fix starts with…","Measure error by group, then collect better data and retrain",["Ship it anyway","Hide the failure","Blame the users"],"You cannot fix a bias you refuse to measure."],
     ["Accuracy on the majority group alone is…","Not enough",["The only metric that matters","Always fair","A legal proof"],"Averages can hide harm to smaller groups."]]},
   {t:"Prompt / eval",brief:"A chatbot answers a science question confidently and wrongly.",
    steps:[["Confidence is not the same as…","Correctness",["Grammar","Font size","Volume"],"Models can be fluent and false."],
     ["A better eval is…","A set of questions with known answers, scored the same way every time",["One lucky demo","A popularity vote","The longest answer"],"Evals must be repeatable."],
     ["If the prompt never asks for sources, the model may…","Invent citations",["Become a database","Stop using language","Refuse all questions"],"Ask for evidence and check it."]]},
   {t:"Threshold",brief:"A medical-style classifier flags disease if score > 0.5.",
    steps:[["Raising the threshold usually…","Reduces false alarms but can miss more true cases",["Makes every answer perfect","Removes the need for data","Deletes false negatives always"],"Thresholds trade precision and recall."],
     ["If missing a case is very costly, you may…","Lower the threshold and accept more follow-up checks",["Always use 0.99","Ignore scores","Flip a coin"],"The right threshold depends on the cost of each error."],
     ["A score of 0.51 is…","Just over the line, not a certainty",["Proof","A diagnosis by itself","Impossible"],"Scores are not the same as confirmed truth."]]}
  ]},
 {id:"forensic",ic:"🕵️",n:"Cyber Forensics",role:"Incident Responder",blurb:"Logs, packets, hashes, response",
  cases:[
   {t:"Timeline",brief:"A laptop alert fired at 14:02. Logs: 13:58 USB insert, 14:01 unknown process, 14:02 outbound connection.",
    steps:[["The most useful first artifact is…","A timeline of logs around the alert",["The desktop wallpaper","The user's favorite song","The laptop sticker"],"Order of events tells cause from coincidence."],
     ["USB insert then unknown process suggests…","Possible malware from removable media",["A screen saver","A successful update always","A printer jam"],"Correlation is not proof, but it is a lead."],
     ["You should preserve evidence by…","Copying logs and hashing the disk image",["Rebooting and wiping","Posting the files online","Editing the logs to look tidy"],"Hashes prove the copy matches the original."]]},
   {t:"Packet trace",brief:"Firewall: internal host 10.0.0.8 sent 2 GB to 203.0.113.9 at night.",
    steps:[["203.0.113.9 is in a documentation range, but treat the alert as…","A real investigation until proven otherwise",["Definitely fake so ignore","A printer","A software update"],"Lab examples still train real habits."],
     ["Next question?","What process on 10.0.0.8 opened that connection",["What color is the cable","Who owns the desk plant","The Wi-Fi password"],"Host + process + destination is the story."],
     ["If the process is unsigned and unknown…","Isolate the host and keep evidence",["Ignore it","Email the file to friends","Delete only the desktop shortcut"],"Contain first, then eradicate."]]},
   {t:"Hash check",brief:"A downloaded installer claims to be the official app. Vendor SHA-256 does not match.",
    steps:[["A hash mismatch means…","The file is not the vendor's published file",["The file is faster","The hash is decorative","The vendor forgot math"],"Hashes detect change, even one bit."],
     ["You should…","Not run it; download again from the official site",["Run it to see","Rename it","Zip it and share"],"A wrong hash is a stop sign."],
     ["MD5 is weaker than SHA-256 because…","Collisions are practical for MD5",["MD5 is longer","SHA-256 is a password","MD5 is encrypted"],"Use modern hashes for integrity."]]},
   {t:"Incident response",brief:"Ransomware note appears on a lab PC.",
    steps:[["First response priority is…","Isolate the machine from the network",["Pay immediately","Post the note","Reboot and hope"],"Isolation slows spread."],
     ["Do not…","Wipe the disk before imaging if evidence is needed",["Unplug the network","Call the incident lead","Write down the time"],"Wiping can destroy proof and recovery clues."],
     ["Recovery depends most on…","Clean backups that were offline or immutable",["The ransom note's spelling","A louder alarm","A new wallpaper"],"Backups beat paying, and paying does not guarantee restore."]]}
  ]},
 {id:"finance",ic:"💹",n:"Finance & Investing",role:"Portfolio Analyst",blurb:"Compound growth, inflation, risk",
  cases:[
   {t:"Compound interest",brief:"$100 grows at 10% per year, compounded yearly, for 2 years.",
    steps:[["After year 1 the balance is…","$110",["$120","$100","$10"],"10% of 100 is 10."],
     ["After year 2 the balance is…","$121",["$120","$130","$111"],"Year 2 interest is 10% of 110, not of 100."],
     ["Compound growth is faster than simple interest because…","Interest earns interest",["Banks add extra gifts","Inflation stops","Taxes vanish"],"Time is the multiplier."]]},
   {t:"Inflation",brief:"A snack costs $2. Inflation is 5% this year.",
    steps:[["If wages stay flat, the snack becomes…","Harder to afford",["Free","Cheaper always","Unrelated to money"],"Inflation reduces purchasing power."],
     ["About how much will it cost after one year?","$2.10",["$2.05","$2.50","$1.90"],"5% of 2 is 0.10."],
     ["A savings rate below inflation means…","Real value of cash falls",["Cash grows in real terms","Prices freeze","Banks pay infinite interest"],"Real return ≈ interest − inflation."]]},
   {t:"Diversify",brief:"A student can put all savings in one game-company stock or a broad index fund.",
    steps:[["Putting everything in one stock is…","Concentrated risk",["Perfectly safe","Required by law","The same as cash"],"One company can fail."],
     ["Diversifying means…","Spreading money across many investments",["Buying the same stock twice","Hiding cash in a sock","Checking prices every minute"],"Different assets do not all fall together."],
     ["Higher expected return usually comes with…","Higher risk",["Zero risk","Guaranteed profit","No price changes"],"There is no free lunch in markets."]]},
   {t:"Tax basics",brief:"A summer job pays $1,000. A simple tax of 10% is withheld.",
    steps:[["Tax withheld is…","$100",["$10","$1,000","$0"],"10% of 1,000 is 100."],
     ["Take-home pay is…","$900",["$1,000","$100","$1,100"],"Gross minus tax is net."],
     ["A budget should start from…","Take-home pay, not the bigger gross number",["Wishful thinking","Only gift money","The tax itself"],"Spending plans fail if they ignore taxes."]]}
  ]},
 {id:"ceo",ic:"🚀",n:"Startup CEO",role:"Founder",blurb:"Runway, burn, pricing, hiring",
  cases:[
   {t:"Runway",brief:"Cash $60,000. Monthly burn $10,000. No new revenue yet.",
    steps:[["Runway is about…","6 months",["10 months","60 months","1 month"],"60,000 / 10,000 = 6."],
     ["If burn rises to $15,000, runway becomes…","4 months",["6 months","15 months","2 months"],"60,000 / 15,000 = 4."],
     ["A CEO watches runway because…","The company can die when cash hits zero",["Burn is a type of marketing","Cash is infinite","Months do not matter"],"Time is a resource."]]},
   {t:"Unit economics",brief:"A kit sells for $20. Parts and shipping cost $14. Ads cost $5 per sale.",
    steps:[["Contribution after ads is…","$1",["$6","$20","−$5"],"20 − 14 − 5 = 1."],
     ["If ads rise to $8 per sale, each sale…","Loses $2",["Still profits $1","Profits $8","Breaks even"],"20 − 14 − 8 = −2."],
     ["Growing sales that lose money on each unit…","Burns cash faster",["Fixes itself automatically","Is always smart","Removes the need for prices"],"Volume multiplies the loss."]]},
   {t:"Pricing",brief:"Customers say $12 is cheap and $30 is too much. Cost is $10.",
    steps:[["Price must at least cover…","Cost, or the firm loses money on every sale",["Only advertising","Only the logo","Nothing"],"Price below cost is a subsidy."],
     ["A price of $18 gives margin…","$8",["$18","$10","$28"],"18 − 10 = 8."],
     ["Raising price can reduce sales, so the CEO should…","Test demand, not guess from one opinion",["Always pick the highest number","Always pick the lowest","Ignore cost"],"Willingness to pay is measured, not assumed."]]},
   {t:"Hire or pivot",brief:"The app has 40 users after 4 months. Two features are unused.",
    steps:[["Hiring a large team now would…","Raise burn before product-market fit",["Guarantee success","Lower burn","Replace users"],"Headcount is a cash decision."],
     ["A pivot means…","Changing the plan based on evidence",["Quitting at the first bug","Ignoring users","Copying a logo"],"Pivots keep the mission but change the path."],
     ["The best evidence to collect next is…","Why the 40 users stay or leave",["A new office plant","A longer slogan","A bigger business card"],"Talk to users before spending the runway."]]}
  ]},
 {id:"med",ic:"🩺",n:"Medical Detective",role:"Diagnostician",blurb:"History, labs, differential",
  cases:[
   {t:"Fever puzzle",brief:"A child has fever, sore throat, and swollen neck nodes. No cough.",
    steps:[["A differential diagnosis is…","A list of possible causes to test",["A final guess with no evidence","A type of surgery","A vitamin"],"Detectives keep more than one hypothesis."],
     ["A useful next test for strep is…","A throat swab",["An X-ray of the foot","A hearing test only","A skin biopsy"],"Match the test to the leading hypothesis."],
     ["If the swab is negative, you should…","Revisit the list, not force the first idea",["Give antibiotics anyway","Ignore the fever","Stop all fluids"],"Negative tests eliminate hypotheses."]]},
   {t:"Chest pain adult",brief:"Sudden chest pressure, sweating, pain to the left arm.",
    steps:[["This pattern is a red flag for…","A heart attack",["A paper cut","A mild cold","A sprained ankle"],"Time-critical patterns need emergency care."],
     ["The first action is…","Call emergency services",["Wait until morning","Drive alone if dizzy","Search social media"],"Do not delay reperfusion."],
     ["A normal-looking person can still be having a heart attack because…","Symptoms vary; the pattern still matters",["Heart attacks only happen in movies","Sweating rules it out","Arm pain is always a muscle"],"Do not dismiss classic warning signs."]]},
   {t:"Labs",brief:"Very thirsty, frequent urination, glucose 320 mg/dL.",
    steps:[["This glucose is…","Far above the usual fasting range",["Normal","Impossible","A blood type"],"High glucose plus thirst suggests diabetes."],
     ["Insulin's job is to…","Help glucose enter cells",["Digest fat only","Pump the heart","Filter the blood"],"Without insulin, sugar stays in the blood."],
     ["A single high reading should be…","Confirmed and interpreted with symptoms",["Ignored","Treated as a broken thermometer always","Posted online"],"Diagnosis uses history, exam, and labs together."]]},
   {t:"Head injury",brief:"After a bike crash: headache that worsens, vomiting, confusion.",
    steps:[["Worsening headache after trauma can mean…","Bleeding or rising pressure in the skull",["A simple bruise only","Hunger","A cold"],"Red-flag symptoms need urgent care."],
     ["The child should not…","Return to play the same day",["Rest","See a clinician","Wear a helmet next time"],"Second impacts are dangerous."],
     ["Helmets help because they…","Absorb and spread impact energy",["Make crashes impossible","Replace the need for brakes","Stop all concussions forever"],"Helmets reduce risk; they do not make anyone invincible."]]}
  ]},
 {id:"chem",ic:"⚗️",n:"Chemistry Lab",role:"Chemist",blurb:"Balance, pH, molarity, safety",
  cases:[
   {t:"Balance",brief:"Hydrogen burns: H2 + O2 → H2O. The equation is not balanced.",
    steps:[["A balanced equation must have…","The same number of each atom on both sides",["The same number of molecules only","No oxygen","Equal volumes always"],"Atoms are conserved."],
     ["The balanced form is…","2 H2 + O2 → 2 H2O",["H2 + O2 → H2O","H2 + O2 → H2O2","2 H2 + 2 O2 → H2O"],"Four H and two O on each side."],
     ["Coefficients tell you…","Relative amounts of molecules",["The color of the flame","The lab room number","The brand of glassware"],"2 H2 means two hydrogen molecules."]]},
   {t:"pH",brief:"A solution has pH 3.",
    steps:[["pH 3 is…","Acidic",["Neutral","Basic","Impossible"],"Below 7 is acidic."],
     ["Compared with pH 5, pH 3 is…","100 times more acidic in hydrogen-ion terms",["A little less acidic","The same","Basic"],"Each pH unit is a factor of 10."],
     ["A base would have pH…","Above 7",["Exactly 3","Exactly 0","Below 2"],"Pure water is about 7."]]},
   {t:"Molarity",brief:"You dissolve 1 mole of salt in enough water to make 2 liters.",
    steps:[["Molarity is…","Moles of solute per liter of solution",["Grams per mile","Liters per mole","pH times volume"],"M = n / V."],
     ["The molarity here is…","0.5 M",["2 M","1 M","0.2 M"],"1 mole / 2 L = 0.5 M."],
     ["If you add water to 4 L total, molarity becomes…","0.25 M",["0.5 M","1 M","4 M"],"Same moles, larger volume, lower concentration."]]},
   {t:"Safety",brief:"A classmate wants to heat a closed container 'to see what happens.'",
    steps:[["Heating a sealed container is dangerous because…","Pressure can rise until it bursts",["Glass gets colder","Mass disappears","pH becomes 7"],"Never heat a closed system."],
     ["Goggles are required because…","Splashes and shards can injure eyes",["They look official","They replace gloves","They measure pH"],"Eyes do not heal like skin."],
     ["If a chemical spills on skin…","Rinse with plenty of water and tell the teacher",["Wipe with a dry towel only","Hide it","Smell it closely"],"Know the eyewash and shower before you start."]]}
  ]},
 {id:"climate",ic:"🌍",n:"Climate & Energy Engineer",role:"Grid Engineer",blurb:"Load, solar, batteries, carbon",
  cases:[
   {t:"Grid balance",brief:"Evening demand rises as solar output falls.",
    steps:[["The grid must keep supply and demand…","Matched moment to moment",["Unrelated","Matched once a year","Matched only at noon"],"Frequency drifts if they mismatch."],
     ["When solar falls, operators may…","Ramp other plants or discharge batteries",["Turn off all hospitals","Ignore demand","Wait until morning"],"Peaker plants and storage cover the gap."],
     ["A blackout can start if…","Demand exceeds supply and protection trips",["The sky is cloudy","A battery is full","A solar panel is blue"],"Protection systems isolate faults to save equipment."]]},
   {t:"Solar sizing",brief:"A roof gets 5 peak-sun hours. Panels are rated 4 kW.",
    steps:[["Rough daily energy is…","20 kWh",["4 kWh","5 kWh","9 kWh"],"4 kW × 5 h = 20 kWh, before losses."],
     ["Real output is lower because of…","Heat, inverter losses, dirt, and clouds",["The color of the roof tiles only","The brand of the ladder","The Wi-Fi name"],"Nameplate rating is not daily reality."],
     ["Night load must come from…","The grid, batteries, or other generation",["The solar panels in the dark","Moonlight at full noon power","Wishful thinking"],"Solar without storage does not cover night."]]},
   {t:"Battery",brief:"A 10 kWh battery is 50% full. The house needs 2 kW for 2 hours.",
    steps:[["Energy needed is…","4 kWh",["2 kWh","10 kWh","1 kWh"],"2 kW × 2 h = 4 kWh."],
     ["Usable energy now is about…","5 kWh",["10 kWh","2 kWh","50 kWh"],"50% of 10 is 5."],
     ["After the 2 hours, the battery is about…","10% full if nothing else charges it",["50%","100%","Empty and negative"],"5 − 4 = 1 kWh left, which is 10%."]]},
   {t:"Carbon math",brief:"A car trip is 40 km. The car emits 0.2 kg CO2 per km.",
    steps:[["The trip emits…","8 kg CO2",["0.2 kg","40 kg","4 kg"],"40 × 0.2 = 8."],
     ["A train emitting 0.05 kg per km for the same 40 km emits…","2 kg",["8 kg","0.05 kg","20 kg"],"40 × 0.05 = 2."],
     ["Cutting 6 kg on this trip is a…","75% reduction versus the car",["6%","50%","0%"],"6/8 = 0.75."]]}
  ]},
 {id:"game",ic:"🎮",n:"Game Designer",role:"Systems Designer",blurb:"Probability, loops, difficulty, bugs",
  cases:[
   {t:"Loot odds",brief:"A chest drops a rare item 1 time in 20.",
    steps:[["Probability of the rare item is…","5%",["20%","1%","50%"],"1/20 = 0.05."],
     ["If a player opens 20 chests, they are…","Not guaranteed the item",["Guaranteed exactly one","Guaranteed none","Guaranteed twenty"],"Independent trials can miss."],
     ["A pity timer that guarantees the item after 40 misses…","Caps bad luck",["Makes the item worthless always","Removes all chance","Breaks probability math"],"Designers use pity to reduce frustration."]]},
   {t:"Core loop",brief:"Players mine, craft, then unlock a new area.",
    steps:[["A core loop is…","The repeated actions that make the game fun",["The title screen only","The credits","The pause menu"],"If the loop is dull, more content will not save it."],
     ["A reward should…","Arrive often enough to teach the loop",["Never appear","Appear only after 100 hours","Replace play"],"Feedback keeps players learning."],
     ["If players skip crafting, the designer should…","Ask whether crafting is too slow or unclear",["Add more unskippable chores","Blame the players","Delete mining"],"Behavior is data."]]},
   {t:"Difficulty curve",brief:"Level 1 is easy. Level 2 is suddenly brutal.",
    steps:[["A sudden spike causes…","Unfair failure and quitting",["Better learning always","Higher skill instantly","No effect"],"Difficulty should teach, then test."],
     ["A better curve…","Raises challenge gradually and introduces one new idea at a time",["Stays flat forever","Jumps randomly","Hides the goal"],"Players need a chance to practice."],
     ["Playtest with new players because…","Designers already know the tricks",["New players cannot speak","Designers are always wrong","Tutorials are illegal"],"The curse of knowledge hides confusing spots."]]},
   {t:"Bug triage",brief:"A crash happens only when the inventory is full and the player saves.",
    steps:[["First triage step is…","Reproduce the bug with the same steps",["Rewrite the whole game","Ignore it","Blame the player"],"If you cannot reproduce it, you cannot prove a fix."],
     ["The likely cause is…","A missing check for a full inventory during save",["The title music","The logo color","The credits font"],"The conditions point to the save path."],
     ["After a fix, you should…","Retest the original steps and nearby cases",["Ship immediately","Delete the tests","Change the bug title"],"Fixes can create new bugs."]]}
  ]}
];
function kJobs2K(){const k=KS();k.jobs2=k.jobs2||{};return k.jobs2}
function kJobs2Open(){try{return KJOBS.every(kJobOpen)||(KS().adultUntil||0)>Date.now()}catch(_){return false}}
function kJob2Rank(id){const p=(kJobs2K()[id]||{}).pts||0;let i=0;KJ2RANK.forEach((x,j)=>{if(p>=x[0])i=j});return{i,p,nm:KJ2RANK[i][1]}}
function kJob2Done(id,score){const J=kJobs2K(),k=KS();J[id]=J[id]||{n:0,pts:0,best:0,done:{}};J[id].n++;J[id].pts+=Math.max(1,Math.round(score||1));J[id].best=Math.max(J[id].best,score||0);persist()}
function kJobs2Section(){const open=kJobs2Open();
  return `<div class="ksmall" style="margin:12px 2px 4px">ADVANCED CAREER LABS ${open?"":"· finish opening the first five labs"}</div>
   <div class="kjobs">${KJOBS2.map(X=>{const R=kJob2Rank(X.id);return `<button class="kjob ${open?"":"lock"}" data-kj2lab="${X.id}" style="--hg:linear-gradient(135deg,#312e81,#0f172a)"><span class="kji">${open?X.ic:"🔒"}</span><div><b>${esc(X.n)}</b><em>${open?`${esc(X.role)} · ${esc(X.blurb)}`:"Opens when Hospital, Cyber, Court, Business, and Circuit are all open"}</em>${open?`<i>🎖️ ${R.nm} · ⭐ ${R.p}</i>`:""}</div></button>`}).join("")}</div>`}
function kJ2New(id){const lab=KJOBS2.find(x=>x.id===id);if(!lab)return;const st=kJobs2K()[id]||{done:{}};let i=lab.cases.findIndex((_,j)=>!(st.done||{})[j]);if(i<0)i=0;KV={scr:"job2",J2:{id,i,st:0,c:0,ans:null,ro:null}};kJ2Prep()}
function kJ2Prep(){const G=KV.J2,lab=KJOBS2.find(x=>x.id===G.id),S=lab.cases[G.i].steps[G.st];G.ans=null;G.ro=kShuf([S[1],...S[2]])}
function kJ2View(v){const G=KV.J2;if(!G){KV={scr:"jobs"};return kJobsView(v)}const lab=KJOBS2.find(x=>x.id===G.id),C=lab.cases[G.i],S=C.steps[G.st];
  if(G.over){v.innerHTML=`<div class="kids">${kToastHtml()}${kTop(lab.ic+" "+lab.n,"jobs")}<div class="kcard kend"><h2>${esc(G.end)}</h2><p>${esc(lab.blurb)}</p><button class="kbtn green" data-kj2lab="${lab.id}">Next case ▶</button> <button class="kbtn ghost" data-k="jobs">Career Labs</button></div></div>`;return}
  v.innerHTML=`<div class="kids">${kToastHtml()}${kTop(lab.ic+" "+lab.n,"jobs")}<div class="kcard kgst">
   <div class="ksmall">CASE ${G.i+1} OF ${lab.cases.length} · STEP ${G.st+1} OF ${C.steps.length} · ✅ ${G.c}</div>
   <div class="kh">${esc(C.t)}</div><p>${esc(C.brief)}</p><div class="kh">${esc(S[0])}</div>
   ${G.ro.map((x,i)=>`<button class="kbtn ${G.ans==null?"ghost":x===S[1]?"green":i===G.ans?"red":"ghost"}" data-kj2s="${i}" style="width:100%;margin-top:6px;text-align:left">${esc(x)}</button>`).join("")}
   ${G.ans!=null?`<div class="gmsg ${G.ro[G.ans]===S[1]?"ok":""}">${G.ro[G.ans]===S[1]?"✅":"❌"} ${esc(S[3])}</div><button class="kbtn green" data-kj2n="1" style="width:100%;margin-top:8px">Next ▶</button>`:""}</div></div>`}
function kJ2Click(d){if(d.kj2lab){if(!kJobs2Open()){kBeep("no");kT("🔒 Advanced Career Labs open when all 5 original labs are open.");return true}kJ2New(d.kj2lab);return true}
  const G=KV.J2;if(!G||KV.scr!=="job2")return false;
  if(d.kj2s!==undefined&&G.ans==null){const lab=KJOBS2.find(x=>x.id===G.id),S=lab.cases[G.i].steps[G.st];G.ans=+d.kj2s;if(G.ro[G.ans]===S[1]){G.c++;kBeep("ok")}else kBeep("no");return true}
  if(d.kj2n&&G.ans!=null){const lab=KJOBS2.find(x=>x.id===G.id),C=lab.cases[G.i];if(G.st+1<C.steps.length){G.st++;kJ2Prep()}else{const k=KS(),max=C.steps.length,score=G.c;k.coins+=score*3;k.xp+=score*8;let t="";if(score>=max-1){kTix(1,lab.n);t=" +1 🎫"}
    const J=kJobs2K();J[G.id]=J[G.id]||{n:0,pts:0,best:0,done:{}};J[G.id].done=J[G.id].done||{};J[G.id].done[G.i]=1;kJob2Done(G.id,score);G.over=1;G.end=`${lab.ic} ${G.c}/${max} steps right. +${score*3} ⚡${t}`}return true}
  return false}
(function(){
  const RK=renderKids;renderKids=function(){if(KV&&KV.scr==="job2"&&KS().setup){const v=$("#view");kJ2View(v);try{const root=v.querySelector(".kids");if(root)root.classList.add("th-"+(KS().theme||"galaxy"))}catch(_){}try{kAfterRender()}catch(_){}return}return RK.apply(this,arguments)};
  const G=kGate;kGate=function(d){if(d&&(d.kj2lab||d.kj2s!==undefined||d.kj2n)){if(kJ2Click(d))return true}return G(d)};
})();
