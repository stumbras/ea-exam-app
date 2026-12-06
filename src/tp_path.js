/* ================= Tax Preparer Path (owner Dec 6 2026) =================
   "3 tax preparer path zero to hero ... explaining in detail how to get ptin and efin ... ce requirements renewals, major dates, afsp ...
   no examination but track performance, do easy check-ins mostly to solidify knowledge, some spaced repetition, every form mentioned
   should be clickable". This is a separate course with its own card and home. It does not depend on the combined foundation course.
   Stage 1: the road map, the unit "Becoming a paid tax preparer" (six short lessons), listen mode, check-ins with spaced review,
   links into the real IRS forms viewer and the practice tax software.
   Every rule, fee and date below was checked on IRS.gov on Dec 6 2026 (notes: tmp/taxpro_research_notes.md). Re-check before each season.
   The tax software vendor is never named: the course says "professional web tax software". No IRS endorsement is claimed. */
const TP_SRC={ptin:["IRS: PTIN requirements for tax return preparers","https://www.irs.gov/ptin"],
  efin:["IRS: Become an authorized e-file provider","https://www.irs.gov/e-file-providers/become-an-authorized-e-file-provider"],
  afsp:["IRS: Annual Filing Season Program requirements","https://www.irs.gov/tax-professionals/general-requirements-for-the-annual-filing-season-program-record-of-completion"],
  dd:["IRS: News and updates for paid preparers (due diligence)","https://www.irs.gov/credits-deductions/individuals/earned-income-tax-credit/news-and-updates-for-paid-preparers"],
  wisp:["IRS Publication 5708: Written Information Security Plan","https://www.irs.gov/pub/irs-pdf/p5708.pdf"],
  p1345:["IRS Publication 1345: Handbook for e-file providers","https://www.irs.gov/pub/irs-pdf/p1345.pdf"],
  pros:["IRS: Tax professionals","https://www.irs.gov/tax-professionals"],
  ea:["IRS: Become an enrolled agent","https://www.irs.gov/tax-professionals/enrolled-agents/become-an-enrolled-agent"]};
/* lesson: {id, ic, t, mins, src:[keys], forms:[[key,label]], s:[[art,heading,text]], q:[[question,[correct,wrong,wrong],why]]} */
const TP_UNIT1=[
{id:"u1a",ic:"🧑‍💼",t:"What a paid tax preparer is",mins:4,src:["pros","ptin"],forms:[["f1040","Form 1040"]],s:[
 ["🧾","You get paid, so you are a preparer","Anyone who is paid to prepare all, or substantially all, of a federal tax return is a paid tax return preparer. It does not matter if you work from a kitchen table or an office."],
 ["🪪","One number makes it official","Every paid preparer needs a Preparer Tax Identification Number, a PTIN. You put it in the Paid Preparer box at the bottom of the return, next to your signature."],
 ["🧱","Three levels of preparers","1. PTIN only: you may prepare and sign returns.\n2. PTIN plus the Annual Filing Season Program record: you also get limited rights to speak to the IRS for clients whose returns you prepared and signed.\n3. Credentialed: enrolled agents, CPAs and attorneys. They can represent any client on any tax matter."],
 ["🚪","What a new preparer cannot do","With only a PTIN you cannot represent a client before the IRS. You can still help the client understand a letter and gather papers, and the client can talk to the IRS with you in the room."],
 ["🎯","Your path","Start with a PTIN. Add an EFIN so you can e-file. Add the Annual Filing Season Program in your first year. Later, the enrolled agent exam opens every door."]],
 q:[["Who needs a PTIN?",["Anyone paid to prepare all or most of a federal return","Only CPAs and attorneys","Only people who e-file more than 10 returns"],"The PTIN rule is about being paid to prepare the return. A credential is not required."],
    ["A preparer has a PTIN and nothing else. Can they represent a client in an IRS audit?",["No","Yes, for any client","Yes, but only by phone"],"Representation needs a credential, or the Annual Filing Season Program record for returns you prepared and signed."],
    ["Where does your PTIN go on the return?",["In the Paid Preparer section, by your signature","On the first line with the client's name","It is not written on the return"],"Open Form 1040 and scroll to the bottom of page 2 to see the Paid Preparer Use Only box."]]},
{id:"u1b",ic:"🪪",t:"Get your PTIN in 15 minutes",mins:4,src:["ptin"],forms:[["fw12","Form W-12 (paper PTIN application)"]],s:[
 ["💻","Do it online","Go to IRS.gov/taxpros and open the PTIN system. Create an account, fill in the application, pay, and the PTIN shows on the screen. Most first-time applicants finish in about 15 minutes."],
 ["💵","What it costs","$18.75 to get a PTIN and $18.75 to renew it each year. The fee is not refundable."],
 ["📋","Have these ready","Your Social Security number, your personal details, your business name and address, last year's individual tax return (for identity questions), and any felony or tax problems you must explain."],
 ["📅","It expires every December 31","Every PTIN ends on December 31. Renewal opens in the middle of October for the next year. Put a reminder on your calendar for October."],
 ["📮","Paper is slow","You can mail Form W-12 instead, but it takes about six weeks. Online is the normal way."],
 ["⚠️","If you let it lapse","A PTIN that has been expired for more than three calendar years in a row cannot be renewed. You apply again as new. Preparing returns for pay without a current PTIN can bring penalties."]],
 q:[["How much is the PTIN fee for the 2027 season?",["$18.75","$50.00","It is free"],"$18.75 to apply or to renew, not refundable."],
    ["When does every PTIN expire?",["December 31 each year","April 15 each year","Three years after it is issued"],"All PTINs expire on December 31. Renewal opens in mid-October."],
    ["What is the fastest way to get a PTIN?",["Online at IRS.gov, about 15 minutes","Mail Form W-12, about six weeks","Call the IRS help line"],"The paper Form W-12 works but takes about six weeks."]]},
{id:"u1c",ic:"📡",t:"Get your EFIN so you can e-file",mins:5,src:["efin","p1345"],forms:[["f8879","Form 8879 (e-file signature)"]],s:[
 ["📡","Why you need it","More than nine out of ten individual returns are e-filed. To send returns for clients you must be an Authorized IRS e-file Provider. The IRS gives your firm an Electronic Filing Identification Number, an EFIN."],
 ["1️⃣","Step 1: IRS e-Services account","Sign in or create an account for IRS e-Services. The e-file application lives there, under e-file provider services."],
 ["2️⃣","Step 2: the application","Enter your firm, then every principal and responsible official. Choose the provider option. A preparer who e-files for clients chooses Electronic Return Originator, ERO. You can save and come back."],
 ["🖐️","Fingerprints","If you are not an attorney, CPA, enrolled agent or similar licensed professional, you book an appointment with the IRS fingerprint vendor. The link is on the application summary page. There is no charge."],
 ["3️⃣","Step 3: suitability check","The IRS may check your credit, your own tax filing and payment record, your criminal background, and any past e-file problems."],
 ["⏳","Apply early","Approval can take up to 45 days. The IRS mails a letter with the EFIN. Apply in the fall so you are ready when the season opens."],
 ["🔒","One EFIN, guarded","One EFIN covers the firm at that location. Never share it or sell it. Check your e-Services account during the season to see how many returns were filed with it."]],
 q:[["Which provider option does a preparer who e-files for clients choose?",["Electronic Return Originator (ERO)","Online Provider","Software Developer"],"An ERO originates the electronic return for the client."],
    ["How long can EFIN approval take?",["Up to 45 days","Same day","About 15 minutes"],"Up to 45 days, so apply well before the filing season."],
    ["Who must be fingerprinted for the e-file application?",["Principals and responsible officials who are not licensed professionals","Every client","Nobody, it was ended"],"Attorneys, CPAs and enrolled agents show their credential instead."]]},
{id:"u1d",ic:"🎓",t:"Annual Filing Season Program and classes",mins:4,src:["afsp"],forms:[],s:[
 ["🎓","A voluntary step up","The Annual Filing Season Program is for preparers who are not attorneys, CPAs or enrolled agents. You take classes each year and the IRS gives you a Record of Completion."],
 ["⏱️","18 hours for most people","6 hours: the Annual Federal Tax Refresher course, with a test.\n10 hours: federal tax law.\n2 hours: ethics.\nAll from IRS-approved providers."],
 ["📆","The deadline is December 31","The classes must be finished by December 31 of the year before the filing season. For the 2027 season that means December 31, 2026."],
 ["✅","Two more boxes","Renew your PTIN for the coming year, and in your PTIN account agree to the Circular 230 duties and restrictions. Then the Record of Completion is issued."],
 ["🏅","What you get","Your name in the public IRS directory of preparers, and limited rights to represent clients whose returns you prepared and signed."],
 ["📚","Keep learning","Your PTIN account shows the classes the providers reported for you. Check it in December so nothing is missing."]],
 q:[["How many class hours does the program need for most preparers?",["18","40","2"],"6 refresher, 10 federal tax law, 2 ethics."],
    ["When must the classes be finished for the 2027 filing season?",["December 31, 2026","April 15, 2027","January 31, 2027"],"By December 31 of the year before the season."],
    ["Is the program required to prepare returns?",["No, it is voluntary","Yes, for everyone","Yes, after 11 returns"],"It is voluntary. It adds the directory listing and limited representation rights."]]},
{id:"u1e",ic:"🛡️",t:"Your duties every single return",mins:6,src:["dd","p1345","wisp"],forms:[["f8867","Form 8867 (due diligence checklist)"],["f8879","Form 8879"],["fw2","Form W-2"]],s:[
 ["✍️","Sign it and number it","Sign every return you prepare for pay and enter your PTIN. Give the client a full copy."],
 ["🗄️","Keep records three years","Keep a copy of each return, or a list of clients and returns, for three years. Keep the signed Form 8879 for three years too."],
 ["🖊️","Signature before sending","The client signs Form 8879 before you transmit. No signed form, no e-file."],
 ["📄","Wait for the real forms","Never e-file before you have the client's Forms W-2, W-2G and 1099-R. A last pay stub is not enough."],
 ["🔎","Due diligence","When a return claims the earned income credit, the child tax credits, the American opportunity credit or head of household, you must ask enough questions, write down the answers, and complete Form 8867."],
 ["💸","The price of skipping it","For returns filed in 2026 the penalty is $650 for each failure. One return with all four items can cost up to $2,600. The amount changes each year."],
 ["🔐","Protect client data","Federal law requires every tax office to have a Written Information Security Plan. IRS Publication 5708 has a template a small office can fill in."],
 ["🤐","Client information is private","Do not use or share a client's tax information for anything else without their written consent."]],
 q:[["What must you have before you e-file a return?",["A signed Form 8879 and the client's real W-2s","Only the client's last pay stub","A verbal OK by phone"],"Signature first, and never file from a pay stub."],
    ["A return claims the earned income credit. Which form do you complete?",["Form 8867","Form W-12","Form 8879 only"],"Form 8867 is the paid preparer's due diligence checklist."],
    ["What security document does federal law require a tax office to have?",["A Written Information Security Plan","A fireproof safe certificate","Nothing in writing"],"IRS Publication 5708 gives a template."]]},
{id:"u1f",ic:"🗓️",t:"Your year at a glance",mins:3,src:["ptin","afsp","efin"],forms:[["f4868","Form 4868 (extension)"]],s:[
 ["🍂","October","PTIN renewal opens in the middle of the month. Renew early. If you have no EFIN yet, apply now: approval can take up to 45 days."],
 ["🎄","December 31","Your PTIN expires. Classes for the Annual Filing Season Program must be finished."],
 ["❄️","January","The IRS announces the day it starts accepting returns. Update your software, your price list and your security plan before that day."],
 ["🌷","April 15","Most individual returns are due. Form 4868 gives the client until October 15 to file, but not more time to pay."],
 ["☀️","Summer","Extensions, amended returns, IRS letters, and your classes for next year."],
 ["🔁","Then it repeats","Good preparers keep one calendar with these dates and never miss a renewal."]],
 q:[["An extension on Form 4868 gives the client more time to do what?",["File the return","Pay the tax","Both file and pay"],"It extends the time to file, not the time to pay."],
    ["When should a new preparer apply for an EFIN?",["In the fall, well before the season","The first week of April","After the first client arrives"],"Approval can take up to 45 days."],
    ["What happens to your PTIN on December 31?",["It expires and must be renewed","Nothing","It becomes permanent"],"Every PTIN expires on December 31."]]}];

/* Unit 2 (owner Dec 6 2026): "dont just talk show real forms, how each document client brings looks, what to ask, show short video of in person
   tax preparation and or fully remote, animated short videos ok, goal is to create ready to work tax preparer ... ptin is enough for workers
   and ptin and efin to partners ... EA path ... explain why our solving life tax is different". Lessons marked play:1 are narrated scenes. */
const TP_UNIT2=[
{id:"u2a",ic:"🗂️",t:"The papers a client brings",mins:6,src:["pros"],forms:[["fw2","Form W-2"],["f1099nec","Form 1099-NEC"],["f1099int","Form 1099-INT"],["f1099g","Form 1099-G"],["f1099r","Form 1099-R"],["f1098","Form 1098"],["f1098t","Form 1098-T"],["f1095a","Form 1095-A"],["f1099k","Form 1099-K"]],s:[
 ["💼","Form W-2: a job","From each employer. Box 1 is the wages you enter. Box 2 is federal tax already taken out. Ask: is this every job you had this year, including one you left in January?"],
 ["🔧","Form 1099-NEC: side work","Pay for work as a contractor. No tax was taken out. Ask: did you have costs for this work, like miles, tools or supplies? Did anyone pay you in cash with no form?"],
 ["🏦","Form 1099-INT: bank interest","Interest from a bank. Often small and forgotten. Ask: any savings accounts, or a bonus for opening an account?"],
 ["🏛️","Form 1099-G: unemployment or a state refund","Unemployment pay is taxable. Ask: did you get unemployment at any time this year? Was tax taken out of it?"],
 ["👵","Form 1099-R and SSA-1099: retirement","Pension, IRA or 401(k) money, and Social Security benefits. Ask: did you take money out early? Did you roll it into another account?"],
 ["🏠","Form 1098: mortgage interest","Interest a homeowner paid. It matters only if the client itemizes. Ask: did you buy, sell or refinance this year?"],
 ["🎓","Form 1098-T: college","Tuition billed by a school. It leads to education credits. Ask: who paid, and what did books and required supplies cost?"],
 ["🩺","Form 1095-A: Marketplace health plan","If the client had a Marketplace plan, the return must include Form 8962. A return without it is rejected. Always ask: did anyone in the home have Marketplace insurance?"],
 ["📱","Form 1099-K: app and card payments","Payments through apps and card processors. Ask what the money was for. Personal payments from friends are not income."],
 ["🪪","Not tax forms, but required","Photo ID for each adult. Social Security card or ITIN letter for every person on the return. Last year's return. A voided check or bank letter for direct deposit. Any IRS or state letter, and an identity protection PIN if the IRS gave one."]],
 q:[["A client brings a Form 1095-A. What must the return include?",["Form 8962","Form W-12","Nothing extra"],"A Marketplace plan means Form 8962. Without it the e-file is rejected."],
    ["Which box of Form W-2 is the federal tax already withheld?",["Box 2","Box 1","Box 12"],"Box 1 is wages. Box 2 is federal income tax withheld."],
    ["A client did side jobs for cash and has no form for it. Is it income?",["Yes, it is reported","No, only amounts on a form count","Only if over $600"],"All income is reported, with or without a form."]]},
{id:"u2b",ic:"🗣️",t:"The interview: what to ask",mins:5,src:["dd","pros"],forms:[["f8867","Form 8867"],["f8332","Form 8332"]],s:[
 ["👋","Start with the person, not the screen","Look up, smile, and ask what changed this year. A new baby, a marriage, a move, a new job and a death in the family all change the return."],
 ["💍","Filing status","Were you married on December 31? Did you live with your spouse in the last six months of the year? Who paid more than half the cost of the home?"],
 ["🧒","Dependents","Who lived with you, and for how many months? How are they related to you? How old are they? Did anyone else claim them? Write the answers down."],
 ["💵","Income that has no form","Any cash work, tips, selling things online, gambling, renting a room, or digital assets? The return asks about digital assets by name."],
 ["🧾","Money going out","Child care so you could work? College? Student loan interest? A retirement or health savings deposit? Gifts to charity?"],
 ["🏦","Refund or balance due","Direct deposit is fastest. Read the routing and account numbers back out loud. If the client owes, explain the ways to pay before they leave."],
 ["✍️","When an answer does not add up","Ask one more question. If it still does not make sense, you do not have to prepare the return. Your notes protect you and the client."]],
 q:[["A client says a niece lived with them all year. What do you do first?",["Ask how long she lived there, her age, and who else could claim her, and write it down","Add her as a dependent right away","Refuse the return"],"Due diligence means asking, listening and writing the answers down."],
    ["Which date decides if a client is married for the tax year?",["December 31","January 1","April 15"],"Marital status on the last day of the year decides it."],
    ["The numbers the client gives make no sense and they will not explain. What may you do?",["Decline to prepare the return","File it as told","Guess the missing amounts"],"You are never required to sign a return you do not believe."]]},
{id:"u2c",ic:"🏢",t:"Watch: an in-person appointment",mins:4,play:1,src:["p1345"],forms:[["f8879","Form 8879"]],s:[
 ["🚪","0:00 The client walks in","Ana greets Mr. Lee by name, checks his photo ID, and tells him the price before anything else."],
 ["📂","0:02 Papers on the desk","Two W-2s, a 1099-INT, Social Security cards for the family. Ana counts them and compares with last year's return."],
 ["🗣️","0:05 The interview","Who lived in the home? Any side work? Health insurance from the Marketplace? She writes each answer in her notes."],
 ["⌨️","0:12 Into the software","Personal information first, then each form in the order it was received. She reads box numbers out loud as she types."],
 ["🔍","0:25 Review together","She turns the screen. Line by line: income, deductions, credits, refund. Mr. Lee asks why his refund is smaller. She shows him the withholding."],
 ["✍️","0:32 Signature","He signs Form 8879. Only now can she transmit. She pays herself from the fee he hands her and gives a receipt."],
 ["📨","0:35 Transmit and copy","The return goes out. She prints his full copy and files hers with the signed 8879."],
 ["✅","Next morning","The acknowledgment says Accepted. She texts him one line: your return was accepted."]],
 q:[["When does the preparer tell the client the price?",["Before starting","After e-filing","Only if asked"],"Price first. No surprises at the end."],
    ["What must happen before the return is transmitted?",["The client signs Form 8879","The refund arrives","The preparer renews the PTIN"],"The signed Form 8879 is the client's permission to e-file."],
    ["What tells you the IRS took the return?",["The acknowledgment: accepted","The client's text","The printed copy"],"Every e-filed return gets an acknowledgment, accepted or rejected."]]},
{id:"u2d",ic:"📲",t:"Watch: a fully remote return",mins:4,play:1,src:["wisp","p1345"],forms:[["f8879","Form 8879"]],s:[
 ["📲","Step 1: the client starts on a phone","Maria gets a secure link. She answers the intake questions and sees the price before she uploads anything."],
 ["📸","Step 2: photos of the papers","She photographs her W-2 and ID inside the secure portal. Never ask a client to send tax papers by plain email or text."],
 ["🧐","Step 3: you check them","Is every corner of the W-2 in the photo? Does the name match the ID? If something is missing, you ask in the portal."],
 ["📞","Step 4: a short call","Ten minutes by phone or video for the same interview questions you ask in the office. Your notes go in the file."],
 ["⌨️","Step 5: prepare and review","You prepare the return, then send her a copy to read. She asks questions by message or call."],
 ["✍️","Step 6: e-signature","She signs Form 8879 electronically through the software's signing tool, which checks who she is. Then you transmit."],
 ["🔐","Step 7: keep it safe","Her copy stays in the portal. Your office follows its written security plan: strong passwords, two-step sign-in, locked screens."]],
 q:[["How should a remote client send a W-2?",["Through the secure portal","By regular email","By text message"],"Plain email and text are not safe for tax papers."],
    ["Does a remote client skip the interview?",["No, you ask the same questions by phone or video","Yes, the photos are enough","Only new clients are interviewed"],"The duty to ask is the same in person and remote."],
    ["What does a remote client sign before you transmit?",["Form 8879, electronically","Nothing","Form W-12"],"The same signature form, signed through the software's e-signature tool."]]},
{id:"u2e",ic:"🪜",t:"Which credentials you need, and the EA ladder",mins:5,src:["ptin","efin","afsp","ea"],forms:[["f23","Form 23 (EA application)"],["fw12","Form W-12"]],s:[
 ["👷","Working at a tax desk: a PTIN is enough","A preparer who works in someone's office needs only a PTIN. The office holds the EFIN and sends the returns."],
 ["🏪","Your own office: PTIN plus EFIN","To send returns under your own name you need both. The PTIN is yours. The EFIN belongs to your firm."],
 ["🎓","Year one: add the Annual Filing Season Program","18 hours of classes by December 31. You get the IRS Record of Completion, a place in the IRS directory, and limited rights to speak for clients whose returns you prepared."],
 ["🏆","The top of the ladder: enrolled agent","An enrolled agent can represent any taxpayer on any tax matter. It is a federal credential and it works in every state."],
 ["📝","How to become one","1. Have a PTIN.\n2. Pass all three parts of the Special Enrollment Examination within three years: Individuals, Businesses, and Representation.\n3. Apply on Form 23 within one year of passing, with the $140 fee.\n4. Pass the IRS background and tax compliance check."],
 ["📚","Staying enrolled","72 hours of classes every three years, at least 16 a year, with 2 hours of ethics each year. And the PTIN is still renewed every year."],
 ["🆓","Free exam prep is in this app","Go back to Sections and open Solving Life Enrolled Agent Exam Prep when you are ready. Get work-ready first."]],
 q:[["You work as a preparer in another person's tax office. What do you need?",["A PTIN","A PTIN and your own EFIN","An enrolled agent card"],"The office's EFIN sends the returns. You sign with your PTIN."],
    ["How many parts does the enrolled agent exam have?",["Three","One","Five"],"Individuals, Businesses, and Representation, all passed within three years."],
    ["What can an enrolled agent do that a PTIN-only preparer cannot?",["Represent any client before the IRS","Prepare Form 1040","E-file returns"],"Unlimited representation is the difference."]]},
{id:"u2f",ic:"🤝",t:"How Solving Life Tax works",mins:3,src:["pros"],forms:[],s:[
 ["🤝","Our house rules","Solving Life Tax partners follow the same house rules. They are simple, and they are the reason clients come back."],
 ["💬","Full disclosure","The client sees the price before work starts. Every fee and every add-on is named. Nothing is taken from a refund that the client did not agree to in writing."],
 ["🚫","No bad practices","No return without the real forms. No guessing numbers to grow a refund. No return sent without the client's signature. No pressure to buy extras."],
 ["💲","Fair, low prices","Full preparation at a price a working family can pay."],
 ["🧰","What partners get","This training, the onboarding app, technical support when the software or a return gives trouble, and free enrolled agent exam training for the future."],
 ["⭐","What we ask from you","Follow the rules in this course on every return. Ask for help early. Treat every client's information as if it were your own."]],
 q:[["When does a Solving Life Tax client learn the price?",["Before work starts","When the refund arrives","After signing"],"Full disclosure: price first, every fee named."],
    ["A client wants a bigger refund and suggests adding costs they did not have. What do you do?",["Say no and prepare the return on the facts","Add them, it is the client's return","Add half"],"No guessing and no invented numbers, ever."],
    ["What can be taken out of a client's refund?",["Only fees the client agreed to in writing","Any fee the office chooses","Nothing can ever be taken"],"Every fee is disclosed and agreed to first."]]}];

/* Unit 3 (owner Dec 6 2026: "search all drives, create what is needed"). Built from the owner's own training handouts in Google Drive
   (Episode 1, 2, 6 and 8 PDFs, Dec 2-3 2026): invented clients, with answer keys from real runs on professional tax software for tax year 2025.
   Office-specific steps and the vendor's name are left out. The in-app practice software uses 2026 amounts, so its numbers differ a little. */
const TP_UNIT3=[
{id:"u3a",ic:"☕",t:"Return 1: single, one W-2",mins:5,src:["pros"],forms:[["fw2","Form W-2"],["f1040","Form 1040"],["f8879","Form 8879"]],s:[
 ["☕","Meet Maria","Maria Practice, 29, single, no children. A barista with one W-2. Health insurance through work. She wants her refund by direct deposit. She is invented, like every client in this course."],
 ["📱","First contact","She texts: can you do my taxes, I just have a W-2. You answer, ask her name and email, and quote the price. You never accept a Social Security number, an ID or a W-2 by text."],
 ["📝","Before any work","Engagement letter signed. Privacy notice sent. Consent form signed. Then she uploads her W-2 and photo ID through the secure portal."],
 ["⌨️","Enter it in this order","1. New return.\n2. Personal information. Save the page.\n3. The W-2, box by box.\n4. Read the tax summary.\n5. Run the checker and fix every item.\n6. The state return.\n7. View the Form 1040."],
 ["🧮","The numbers, tax year 2025","Wages $42,000.\nStandard deduction $15,750.\nTaxable income $26,250.\nTax $2,915.\nWithheld from her pay $3,900.\nRefund $985."],
 ["💡","Why she gets a refund","Her employer took out $3,900 during the year. Her tax is only $2,915. The difference comes back to her. A refund is her own money returned, not a bonus."],
 ["⚠️","Where new preparers slip","Leaving a page without saving it. Wages for the state that do not match the federal wages. Skipping the checker. Forgetting the taxpayer PIN on Form 8879."]],
 q:[["Maria's wages are $42,000 and the standard deduction is $15,750. What is her taxable income?",["$26,250","$42,000","$15,750"],"Wages minus the standard deduction: $42,000 − $15,750."],
    ["Her tax is $2,915 and $3,900 was withheld. What happens?",["She gets a $985 refund","She owes $985","She owes $2,915"],"More was withheld than she owed, so the difference is refunded."],
    ["A new client texts a photo of her Social Security card. What do you do?",["Ask her to use the secure portal and do not keep it in the chat","Save it from the chat, it is fine","Ask her to email it instead"],"Tax papers and IDs go through the secure portal only."]]},
{id:"u3b",ic:"👨‍👦",t:"Return 2: head of household, one child, credits",mins:6,src:["dd","pros"],forms:[["f8867","Form 8867"],["fw2","Form W-2"],["f1040","Form 1040"]],s:[
 ["👨‍👦","Meet James","James Practice, 35, not married. His son Leo, 6, lived with him all year. James pays the lease and the bills. Leo's mother does not claim him. One W-2."],
 ["📂","What he uploads","His W-2 and photo ID. Leo's Social Security card. Proof Leo lived with him: a school or medical record with the address. These go in your due diligence file."],
 ["🗣️","Five questions you ask and write down","1. Were you married on December 31?\n2. Did Leo live with you more than half the year? Which months?\n3. Who paid rent, utilities and food?\n4. Can anyone else claim Leo?\n5. Has the IRS ever reduced or denied these credits for you?"],
 ["⌨️","Enter it","Head of household. Add Leo and answer every question about him, or he will not save. The W-2. Then Form 8867 with your notes. The checker will not pass without it."],
 ["🧮","The numbers, tax year 2025","Wages $31,000.\nStandard deduction, head of household $23,625.\nTaxable income $7,375.\nTax $738."],
 ["🎁","The credits","Child tax credit wipes out the $738 of tax. The rest of it, $1,462, is refundable. Earned income credit $3,102. Withheld $1,200. Refund $5,764."],
 ["⏳","Tell him before he plans around it","By law the IRS holds refunds that include the earned income credit or the refundable child credit until the middle of February."],
 ["💸","Why the notes matter","If you cannot show that you asked, the penalty is $650 for each credit, for returns filed in 2026. This return has three: head of household, the child credit and the earned income credit."]],
 q:[["Why does James upload a school record for Leo?",["It shows Leo lived with him, for the due diligence file","The IRS requires it attached to every return","To prove Leo's grades"],"You keep proof of residency in your file. It is not sent with the return."],
    ["When can James expect a refund that includes the earned income credit?",["Not before the middle of February","Within 24 hours","Only after April 15"],"Refunds with these credits are held until mid-February."],
    ["The software will not let the return pass its checks. What is the most likely missing piece?",["Form 8867","Form W-12","The price list"],"Returns with these credits need the due diligence checklist completed."]]},
{id:"u3c",ic:"🩺",t:"Return 3: Marketplace health insurance",mins:6,src:["pros"],forms:[["f1095a","Form 1095-A"],["f8962","Form 8962"],["fw2","Form W-2"]],s:[
 ["🩺","Meet Nina","Nina Practice, 31, single. One W-2 for $36,000. Her job has no health plan, so she bought one on the Marketplace for all twelve months. In January she got Form 1095-A."],
 ["❓","The question for every client","Did you, your spouse or a dependent have Marketplace insurance at any time this year? Ask it every time. Get every Form 1095-A. A plan change in the middle of the year means two forms."],
 ["📄","Reading Form 1095-A","Column A: the monthly premium, $420.\nColumn B: the benchmark silver plan, $450.\nColumn C: what the Marketplace already paid for her, $250.\nForms 1095-B and 1095-C are not entered."],
 ["⌨️","Enter it","Answer Yes to the Marketplace question. Enter the W-2. Enter the 1095-A, including who was covered. Then complete Form 8962. Do not skip it."],
 ["🧮","The numbers, tax year 2025","Tax $2,195. Withheld $3,100.\nCredit she is allowed for the year: $4,118.\nAlready paid to her insurer: $3,000.\nStill owed to her: $1,118.\nRefund $2,023."],
 ["🗣️","How to say it to the client","During the year the Marketplace guessed your income and paid $250 a month toward your insurance. Your real income earned a bigger credit, so the difference, $1,118, comes back in your refund."],
 ["↩️","It can go the other way","If her income had been higher than she estimated, she would pay some of it back. Tell clients to report income changes to the Marketplace during the year."]],
 q:[["A return has a Form 1095-A but no Form 8962. What happens when it is e-filed?",["It is rejected","It is accepted with a warning","The IRS adds the form"],"A Marketplace return without Form 8962 is rejected."],
    ["Nina is allowed $4,118 and the Marketplace already paid $3,000. What goes on her return?",["A $1,118 credit","A $3,000 credit","She repays $1,118"],"Allowed minus already paid: $4,118 − $3,000."],
    ["Which health forms are entered on the return?",["Only Form 1095-A","Forms 1095-B and 1095-C","All three"],"Only the Marketplace form, 1095-A, is entered."]]},
{id:"u3d",ic:"🗺️",t:"The rest of the map",mins:7,src:["pros"],forms:[["f1099r","Form 1099-R"],["f1099div","Form 1099-DIV"],["f1099b","Form 1099-B"],["f1098t","Form 1098-T"],["fw2g","Form W-2G"],["f1040x","Form 1040-X"]],s:[
 ["🗺️","What this is","The first three returns are the ones you will see most. This is a map of the others. When one arrives for a real client, tell your office lead first, then follow the steps."],
 ["👵","Retirement: Form 1099-R","Enter box 1, box 2a, box 4 and the code in box 7. Code 1 is an early withdrawal: expect the 10% additional tax unless an exception applies. Code G is a rollover and is not taxed."],
 ["🏛️","Social Security: Form SSA-1099","Enter box 5 and any tax withheld in box 6. You never work out the taxable part yourself. The software does, and up to 85% can be taxable."],
 ["📈","Investments: 1099-DIV and 1099-B","Dividends go in from their boxes. For a sale you need the dates, the proceeds and the cost. A missing cost is the classic error: with no cost, the whole sale is taxed. Ask the client."],
 ["🎓","College: Form 1098-T","Leads to the education credits on Form 8863. The American opportunity credit can be claimed for only four tax years per student, and it needs your due diligence notes."],
 ["🏘️","Rental property","Rents in, expenses out, on Schedule E. Depreciation is required, not optional. A home that is rented is written off over 27.5 years. Land is never written off. A first-year rental goes to your office lead."],
 ["🎰","Gambling: Form W-2G","All winnings are income, with or without a form. Losses count only if the client itemizes, and never more than the winnings. For tax year 2026 and later, only 90% of losses count."],
 ["🌍","Nonresidents","The first question is always residency: a green card or the day count. Students and teachers on some visas have exempt years. Every nonresident return is reviewed by a senior preparer."],
 ["✏️","Fixing a filed return: Form 1040-X","Never overwrite the original. Amend a copy. Three columns: as filed, the change, the corrected amount. Explain in plain words what changed and why. A refund claim generally must be filed within three years."],
 ["✉️","IRS letters","The client sends a photo. Save it in the client's file, not in the chat. Note the notice number in the corner, the tax year and the reply-by date. Hand it to your office lead the same day."],
 ["🧭","Three rules for anything new","1. Never guess.\n2. Ask before you enter something you do not recognize.\n3. The checker must be clean before anyone reviews the return."]],
 q:[["Box 7 of a Form 1099-R shows code G. What does it mean?",["A direct rollover, not taxed","An early withdrawal with a penalty","A death benefit"],"Code G is a direct rollover."],
    ["A client sold stock and the form shows no cost basis. What do you do?",["Ask the client for the cost","Enter zero and move on","Leave the sale off the return"],"With no cost entered, the whole sale would be taxed."],
    ["What are the three columns on Form 1040-X?",["As filed, the change, the corrected amount","Income, deductions, credits","Federal, state, local"],"Original, change, corrected."]]}];
const TP_UNITS={u1:["Becoming a paid tax preparer","Six short lessons. About 25 minutes in all. Read or listen.",TP_UNIT1],u2:["Clients and their documents","What they bring, what to ask, and two full appointments you can watch.",TP_UNIT2],u3:["Practice returns, step by step","Three invented clients with the real numbers, then a map of every other return. After each one, do the same kind of return on the practice software.",TP_UNIT3]},TP_ALL=TP_UNIT1.concat(TP_UNIT2,TP_UNIT3);
const TP_ROAD=[["u1","🚀","Becoming a paid tax preparer","PTIN, EFIN, classes, duties, dates",1],["u2","🗂️","Clients and their documents","Real forms, what to ask, in person and remote",1],["ret","🧾","Your first return","Client intake to e-file on the practice software",1],
 ["forms","📑","Know the forms","Real IRS forms, every box explained",1],["tax","🇺🇸","How U.S. taxes work","Short and visual. Coming next",0],["u3","🧮","Practice returns, step by step","Three clients with real numbers, plus the map of the rest",1],["more","👨‍👩‍👧","More returns","Married couple, homeowner, gig worker. Coming next",0],
 ["money","💵","Fees and the money side","Pricing, add-ons, bank products. Coming next",0],["soft","🖥️","Other tax software","What changes and what stays the same. Coming next",0]];
const TP_FORMS=[["f1040","Form 1040","The individual return"],["fw2","Form W-2","Wages from an employer"],["f1099nec","Form 1099-NEC","Pay to a contractor"],["f1040sc","Schedule C","Business profit or loss"],["f8879","Form 8879","E-file signature"],["f8867","Form 8867","Due diligence checklist"],["f4868","Form 4868","Extension of time to file"],["fw12","Form W-12","PTIN application"],["f2848","Form 2848","Power of attorney"],["f8821","Form 8821","Tax information authorization"],["fw9","Form W-9","Request for taxpayer number"],["fw7","Form W-7","ITIN application"]];
const TP_INTAKE=["Greet the client and check a photo ID for each adult.","Ask who lived in the home, and who paid the bills. Write the answers down.","Collect every Form W-2 and 1099. Count them against last year's.","Get Social Security cards or ITIN letters for everyone on the return.","Ask about bank account for the refund, and read the numbers back.","Quote your fee before you start."];
let tpv={s:"home"},tpAud={on:0};
function TPS(){S.set=S.set||{};const t=S.set.tp=S.set.tp||{};t.done=t.done||{};t.rev=t.rev||{};return t}
function tpLesson(id){return TP_ALL.find(l=>l.id===id)}
function tpQid(l,i){return l.id+"q"+i}
function tpDue(){const t=TPS(),now=Date.now(),out=[];TP_ALL.forEach(l=>l.q.forEach((q,i)=>{const r=t.rev[tpQid(l,i)];if(r&&r.due<=now)out.push([l,i])}));return out}
function tpMark(l,i,ok){const t=TPS(),k=tpQid(l,i),r=t.rev[k]||{b:0},days=[1,3,7,21,60];r.b=ok?Math.min(4,r.b+1):0;r.due=Date.now()+days[r.b]*864e5;if(!ok)r.due=Date.now()+6e5;t.rev[k]=r;persist()}
function tpPct(u){const t=TPS(),L=u?TP_UNITS[u][2]:TP_ALL;return Math.round(L.filter(l=>t.done[l.id]).length/L.length*100)}
function tpStop(){tpAud.on=0;try{hush()}catch(_){}}
function tpSpeak(text){return new Promise(res=>{try{if(typeof TTS!=="undefined"&&TTS){say(text).then(res,res);return}if(!window.speechSynthesis){res();return}const u=new SpeechSynthesisUtterance(String(text).replace(/\n/g," "));u.rate=1;u.onend=res;u.onerror=res;speechSynthesis.cancel();speechSynthesis.speak(u)}catch(_){res()}})}
async function tpListen(l,from){tpStop();tpAud.on=1;const my=tpAud.tok=Math.random();for(let i=from||0;i<l.s.length;i++){if(!tpAud.on||tpAud.tok!==my)return;tpv.i=i;tpv.q=null;renderTp();await tpSpeak(l.s[i][1]+". "+l.s[i][2])}if(tpAud.on&&tpAud.tok===my){tpAud.on=0;renderTp()}}
function tpCss(){if(document.getElementById("tpcss"))return;const st=document.createElement("style");st.id="tpcss";st.textContent=`
.tp{max-width:900px;margin:0 auto;padding:14px 12px 90px}.tp *{box-sizing:border-box}.tp h1{font-size:26px;line-height:1.15;margin:0 0 4px}.tp h2{font-size:18px;margin:22px 2px 10px}
.tphero{border-radius:22px;padding:20px 18px;color:#fff;background:linear-gradient(135deg,#4338ca,#db2777 60%,#f59e0b);box-shadow:0 10px 30px rgba(67,56,202,.3)}.tphero p{margin:6px 0 0;opacity:.95;font-size:15px;line-height:1.4}
.tpbar{height:10px;border-radius:99px;background:rgba(255,255,255,.3);margin-top:14px;overflow:hidden}.tpbar i{display:block;height:100%;background:#fff;border-radius:99px;transition:width .5s}
.tpgrid{display:grid;grid-template-columns:1fr;gap:10px}@media(min-width:720px){.tpgrid{grid-template-columns:1fr 1fr}}
.tpcard{display:flex;gap:12px;align-items:center;text-align:left;width:100%;border:0;border-radius:18px;padding:14px;font:inherit;color:#fff;cursor:pointer;min-height:76px;background:linear-gradient(135deg,#1e3a8a,#3b82f6)}.tpcard:nth-child(3n+2){background:linear-gradient(135deg,#065f46,#10b981)}.tpcard:nth-child(3n){background:linear-gradient(135deg,#9a3412,#f59e0b)}
.tpcard.off{background:rgba(127,127,127,.18);color:inherit;cursor:default}.tpcard .ic{font-size:32px;flex:none}.tpcard b{display:block;font-size:16px;line-height:1.2}.tpcard span{font-size:13px;opacity:.92}.tpcard .ok{margin-left:auto;font-size:22px;flex:none}
.tpbtn{border:0;border-radius:14px;padding:0 16px;min-height:48px;font:inherit;font-weight:700;font-size:16px;cursor:pointer;background:#4338ca;color:#fff}.tpbtn.alt{background:rgba(127,127,127,.2);color:inherit}.tpbtn.gold{background:#f59e0b;color:#1f1300}.tpbtn:disabled{opacity:.45}
.tprow{display:flex;gap:8px;flex-wrap:wrap;align-items:center}.tpslide{border-radius:22px;padding:22px 18px;min-height:300px;color:#fff;background:linear-gradient(160deg,#312e81,#4338ca);display:flex;flex-direction:column;justify-content:center;animation:tpin .35s ease}
.tpslide .art{font-size:64px;line-height:1;animation:tppop .5s ease}.tpslide h3{font-size:24px;line-height:1.2;margin:14px 0 8px;text-transform:none;letter-spacing:0;color:#fff}.tp h1,.tp h2{text-transform:none;letter-spacing:0}.tpslide p{font-size:18px;line-height:1.5;margin:0;white-space:pre-line}
@keyframes tpin{from{opacity:0;transform:translateX(18px)}to{opacity:1;transform:none}}@keyframes tppop{0%{transform:scale(.4) rotate(-12deg)}70%{transform:scale(1.15)}100%{transform:none}}
@media(prefers-reduced-motion:reduce){.tpslide,.tpslide .art{animation:none}}
.tpdots{display:flex;gap:6px;justify-content:center;margin:12px 0}.tpdots i{width:9px;height:9px;border-radius:50%;background:rgba(127,127,127,.4)}.tpdots i.on{background:#4338ca;width:22px;border-radius:99px}
.tpq{border-radius:18px;padding:16px;background:rgba(127,127,127,.12)}.tpq b{font-size:18px;line-height:1.35;display:block;margin-bottom:10px}.tpa{display:block;width:100%;text-align:left;border:2px solid rgba(127,127,127,.35);background:transparent;color:inherit;border-radius:14px;padding:12px 14px;min-height:52px;font:inherit;font-size:16px;margin-top:8px;cursor:pointer}
.tpa.right{border-color:#10b981;background:rgba(16,185,129,.18)}.tpa.wrong{border-color:#ef4444;background:rgba(239,68,68,.16)}.tpwhy{margin-top:10px;font-size:15px;line-height:1.45}
.tpsrc{font-size:13px;opacity:.85;margin-top:14px;line-height:1.5}.tpsrc a{color:inherit}.tpchk{display:flex;gap:10px;align-items:flex-start;padding:12px;border-radius:14px;background:rgba(127,127,127,.12);margin-top:8px;font-size:16px;line-height:1.4;cursor:pointer;min-height:48px}.tpchk input{width:22px;height:22px;flex:none;margin-top:1px}
.tpform{display:flex;justify-content:space-between;gap:10px;align-items:center;width:100%;text-align:left;border:1px solid rgba(127,127,127,.35);background:transparent;color:inherit;border-radius:14px;padding:12px 14px;min-height:56px;font:inherit;cursor:pointer}.tpform b{font-size:16px}.tpform span{font-size:13px;opacity:.8;display:block}
.startcard.tp{background:linear-gradient(135deg,#4338ca,#db2777 65%,#f59e0b)}`;document.head.appendChild(st)}
function tpHome(){const t=TPS(),e=esc,due=tpDue(),pct=tpPct();
  return `<div class="tphero"><h1>Tax Preparer Path</h1><p>From zero to your own tax desk. Short lessons, real IRS forms, and practice returns. No exam.</p><div class="tpbar"><i style="width:${pct}%"></i></div><p style="font-size:13px">${pct}% of the lessons done</p></div>
  ${due.length?`<h2>Quick review</h2><button class="tpcard" data-tp="review" style="background:linear-gradient(135deg,#7c2d12,#f59e0b)"><span class="ic">🔁</span><span><b>${due.length} question${due.length===1?"":"s"} ready to review</b><span>Two minutes. This is how it sticks.</span></span></button>`:""}
  <h2>Your road map</h2><div class="tpgrid">${TP_ROAD.map(r=>`<button class="tpcard ${r[4]?"":"off"}" ${r[4]?`data-tp="go:${r[0]}"`:"disabled"}><span class="ic">${r[1]}</span><span><b>${e(r[2])}</b><span>${e(r[3])}</span></span>${TP_UNITS[r[0]]&&tpPct(r[0])===100?`<span class="ok">✅</span>`:""}</button>`).join("")}</div>
  <p class="tpsrc">Independent training by Solving Life LLC. Not affiliated with or endorsed by the IRS. Rules, fees and dates were checked on IRS.gov on December 6, 2026.</p>`}
function tpUnit(){const t=TPS(),e=esc,U=TP_UNITS[tpv.u]||TP_UNITS.u1;return `<div class="tprow"><button class="tpbtn alt" data-tp="home">‹ Road map</button></div><h1 style="margin-top:14px">${e(U[0])}</h1><p style="margin:4px 2px 0;opacity:.85">${e(U[1])}</p>${tpv.u==="u3"?`<div class="tprow" style="margin-top:12px"><button class="tpbtn gold" data-tp="sim" style="flex:1">Open the practice tax software ›</button></div>`:""}<h2>Lessons</h2><div class="tpgrid">${U[2].map(l=>`<button class="tpcard" data-tp="les:${l.id}"><span class="ic">${l.ic}</span><span><b>${e(l.t)}</b><span>${l.mins} min · ${l.play?"narrated scenes":l.s.length+" cards"} · ${l.q.length} check-ins</span></span>${t.done[l.id]?`<span class="ok">✅</span>`:""}</button>`).join("")}</div>`}
function tpLes(){const l=tpLesson(tpv.id),e=esc;if(!l){tpv={s:"unit",u:tpv.u};return tpUnit()}const n=l.s.length,i=Math.min(tpv.i||0,n);
  const top=`<div class="tprow"><button class="tpbtn alt" data-tp="unit">‹ Lessons</button><button class="tpbtn alt" data-tp="${tpAud.on?"stop":"listen"}" style="margin-left:auto">${tpAud.on?"⏸ Stop":l.play?"▶ Play it":"🎧 Listen"}</button></div><h2 style="margin-top:12px">${l.ic} ${e(l.t)}</h2>`;
  if(i<n){const s=l.s[i];return top+`<div class="tpslide" id="tpslide"><div class="art" aria-hidden="true">${s[0]}</div><h3>${e(s[1])}</h3><p>${e(s[2])}</p></div><div class="tpdots" aria-hidden="true">${l.s.map((_,k)=>`<i class="${k===i?"on":""}"></i>`).join("")}</div><div class="tprow"><button class="tpbtn alt" data-tp="prev" ${i?"":"disabled"}>‹ Back</button><button class="tpbtn" data-tp="next" style="flex:1">${i===n-1?"Check-in ›":"Next ›"}</button></div>`}
  const qi=tpv.qi||0;if(qi<l.q.length){const q=l.q[qi],ord=tpv.ord||(tpv.ord=[0,1,2].sort(()=>Math.random()-.5)),picked=tpv.q;
    return top+`<div class="tpq"><span style="font-size:13px;opacity:.8">Check-in ${qi+1} of ${l.q.length}</span><b>${e(q[0])}</b>${ord.map(k=>`<button class="tpa ${picked!=null?(k===0?"right":k===picked?"wrong":""):""}" data-tp="ans:${k}" ${picked!=null?"disabled":""}>${e(q[1][k])}</button>`).join("")}${picked!=null?`<div class="tpwhy"><b style="display:inline;font-size:15px">${picked===0?"Yes. ":"Not quite. "}</b>${e(q[2])}</div><div class="tprow" style="margin-top:12px"><button class="tpbtn" data-tp="qnext" style="flex:1">${qi===l.q.length-1?"Finish ›":"Next ›"}</button></div>`:""}</div>`}
  return top+`<div class="tpslide" style="background:linear-gradient(160deg,#065f46,#10b981);text-align:center;align-items:center"><div class="art">🎉</div><h3>Lesson done</h3><p>The check-in questions will come back in a few days, so they stay with you.</p></div>
  ${l.forms.length?`<h2>See the real forms</h2><div class="tpgrid">${l.forms.filter(f=>typeof FORMIDX==="undefined"||FORMIDX[f[0]]).map(f=>`<button class="tpform" data-tp="form:${f[0]}"><span><b>${e(f[1])}</b><span>Tap any box to see what goes in it</span></span><span aria-hidden="true">›</span></button>`).join("")}</div>`:""}
  <div class="tpsrc"><b>Where this comes from</b><br>${l.src.map(k=>`<a href="${TP_SRC[k][1]}" target="_blank" rel="noopener">${e(TP_SRC[k][0])}</a>`).join("<br>")}</div><div class="tprow" style="margin-top:16px"><button class="tpbtn" data-tp="unit" style="flex:1">Back to lessons</button></div>`}
function tpReview(){const due=tpv.due||(tpv.due=tpDue()),e=esc,k=tpv.k||0;if(k>=due.length)return `<div class="tpslide" style="background:linear-gradient(160deg,#065f46,#10b981);text-align:center;align-items:center"><div class="art">✅</div><h3>Review done</h3><p>Nothing else is due right now.</p></div><div class="tprow" style="margin-top:16px"><button class="tpbtn" data-tp="home" style="flex:1">Back to the road map</button></div>`;
  const l=due[k][0],q=l.q[due[k][1]],ord=tpv.ord||(tpv.ord=[0,1,2].sort(()=>Math.random()-.5)),picked=tpv.q;
  return `<div class="tprow"><button class="tpbtn alt" data-tp="home">‹ Road map</button></div><div class="tpq" style="margin-top:12px"><span style="font-size:13px;opacity:.8">Review ${k+1} of ${due.length} · ${e(l.t)}</span><b>${e(q[0])}</b>${ord.map(x=>`<button class="tpa ${picked!=null?(x===0?"right":x===picked?"wrong":""):""}" data-tp="rans:${x}" ${picked!=null?"disabled":""}>${e(q[1][x])}</button>`).join("")}${picked!=null?`<div class="tpwhy">${e(q[2])}</div><div class="tprow" style="margin-top:12px"><button class="tpbtn" data-tp="rnext" style="flex:1">Next ›</button></div>`:""}</div>`}
function tpRet(){const t=TPS(),e=esc;t.chk=t.chk||{};return `<div class="tprow"><button class="tpbtn alt" data-tp="home">‹ Road map</button></div><h1 style="margin-top:14px">Your first return</h1><p style="margin:4px 2px 0;opacity:.85">One invented client, from the door to the e-file acknowledgment. Every person and number is made up.</p>
  <h2>1. Client intake</h2>${TP_INTAKE.map((x,i)=>`<label class="tpchk"><input type="checkbox" data-tpc="${i}" ${t.chk[i]?"checked":""}><span>${e(x)}</span></label>`).join("")}
  <h2>2. Prepare it on the practice software</h2><p style="margin:0 2px 10px;line-height:1.45">It is laid out like professional web tax software: client list, new return, personal information, income, deductions, payments, summary, review, e-file. Pick a practice client and follow the guide.</p><button class="tpbtn gold" data-tp="sim" style="width:100%">Open the practice tax software ›</button>
  <h2>3. Look at what you produced</h2><div class="tpgrid">${[["fw2","Form W-2","What the client brought"],["f1040","Form 1040","What you prepared"],["f8879","Form 8879","What the client signs"]].map(f=>`<button class="tpform" data-tp="form:${f[0]}"><span><b>${e(f[1])}</b><span>${e(f[2])}</span></span><span aria-hidden="true">›</span></button>`).join("")}</div>
  <h2>4. Finish like a professional</h2>${["Review the return with the client line by line before they sign.","Client signs Form 8879. Then you transmit.","Wait for the acknowledgment: accepted or rejected. Fix and resend a reject.","Give the client a full copy and your receipt.","File your copy and the signed Form 8879. Keep them three years."].map((x,i)=>`<label class="tpchk"><input type="checkbox" data-tpc="${10+i}" ${t.chk[10+i]?"checked":""}><span>${e(x)}</span></label>`).join("")}`}
function tpFormsV(){const e=esc;return `<div class="tprow"><button class="tpbtn alt" data-tp="home">‹ Road map</button></div><h1 style="margin-top:14px">Know the forms</h1><p style="margin:4px 2px 12px;opacity:.85">These are the actual IRS forms. Open one and tap any box to see what goes in it.</p><div class="tpgrid">${TP_FORMS.filter(f=>typeof FORMIDX==="undefined"||FORMIDX[f[0]]).map(f=>`<button class="tpform" data-tp="form:${f[0]}"><span><b>${e(f[1])}</b><span>${e(f[2])}</span></span><span aria-hidden="true">›</span></button>`).join("")}</div><div class="tprow" style="margin-top:14px"><button class="tpbtn alt" data-tp="lib" style="flex:1">See all IRS forms in the app ›</button></div>`}
function renderTp(){tpCss();const V=document.getElementById("view");if(!V)return;const s=tpv.s;V.innerHTML=`<div class="tp">${s==="unit"?tpUnit():s==="les"?tpLes():s==="review"?tpReview():s==="ret"?tpRet():s==="forms"?tpFormsV():tpHome()}</div>`;try{const tb=document.getElementById("tabs");if(tb)tb.innerHTML=`<button class="bkback" data-sec="start">‹ Sections</button>`;const h=document.querySelector(".top h1"),cy=document.querySelector(".top .cycle"),lg=document.querySelector(".top .logo");if(h)h.textContent="Tax Preparer Path";if(cy)cy.textContent="Solving Life LLC · career course · no exam";if(lg)lg.textContent="TP"}catch(_){}}
function tpClick(a){const l=tpLesson(tpv.id);
  if(a==="home"||a==="unit"){tpStop();tpv={s:a,u:tpv.u};}
  else if(a.slice(0,3)==="go:"){const k=a.slice(3);tpv=TP_UNITS[k]?{s:"unit",u:k}:{s:k};}
  else if(a.slice(0,4)==="les:"){tpv={s:"les",id:a.slice(4),i:0,u:tpv.u}}
  else if(a==="next"&&l){tpStop();tpv.i=(tpv.i||0)+1;tpv.q=null;tpv.ord=null;if(tpv.i>=l.s.length)tpv.qi=0}
  else if(a==="prev"){tpStop();tpv.i=Math.max(0,(tpv.i||0)-1)}
  else if(a==="listen"&&l){if((tpv.i||0)>=l.s.length)tpv.i=0;tpListen(l,tpv.i||0);return}
  else if(a==="stop"){tpStop()}
  else if(a.slice(0,4)==="ans:"&&l){const k=+a.slice(4);tpv.q=k;tpMark(l,tpv.qi||0,k===0)}
  else if(a==="qnext"&&l){tpv.qi=(tpv.qi||0)+1;tpv.q=null;tpv.ord=null;if(tpv.qi>=l.q.length){TPS().done[l.id]=Date.now();persist()}}
  else if(a==="review"){tpv={s:"review",k:0}}
  else if(a.slice(0,5)==="rans:"){const d=tpv.due[tpv.k||0],k=+a.slice(5);tpv.q=k;tpMark(d[0],d[1],k===0)}
  else if(a==="rnext"){tpv.k=(tpv.k||0)+1;tpv.q=null;tpv.ord=null}
  else if(a.slice(0,5)==="form:"){tpStop();if(typeof formOpen==="function"&&formOpen(a.slice(5)))return;return}
  else if(a==="lib"){if(typeof formLib==="function"){formLib();view="form";render()}return}
  else if(a==="sim"){tpStop();window.TP_RET=1;try{part=BK}catch(_){}view="taxsim";render();window.scrollTo(0,0);return}
  renderTp();window.scrollTo(0,0)}
(function(){try{
  const EV=extraView;extraView=function(){if(view==="tp"){document.body.classList.remove("course");renderTp();return true}if(window.TP_RET&&(view==="home"||view==="bkland")){window.TP_RET=0;view="tp";tpv={s:"ret"};renderTp();return true}return EV.apply(this,arguments)};
  const RS=renderStart;renderStart=function(){RS.apply(this,arguments);try{tpCss();const g=document.querySelector("#view .startgrid"),bk=g&&g.querySelector(".startcard.bk");if(g&&!g.querySelector(".startcard.tp")){const b=document.createElement("button");b.className="startcard tp";b.setAttribute("data-tp","open");b.innerHTML=`<span class="lvl">Career course · no exam</span><b>Tax Preparer Path · zero to hero</b><p>Become a work-ready tax preparer: PTIN and EFIN, the papers clients bring and what to ask, real IRS forms with every box explained, and practice returns on practice tax software.</p><span class="sbar"><i style="width:${Math.max(2,tpPct())}%"></i></span><small>${tpPct()}% done · ${TP_ALL.length} lessons, narrated scenes, check-ins</small>`;if(bk)bk.insertAdjacentElement("beforebegin",b);else g.insertBefore(b,g.firstChild)}}catch(_){}};
  document.addEventListener("click",function(ev){const b=ev.target.closest&&ev.target.closest("[data-tp]");if(!b)return;ev.preventDefault();ev.stopPropagation();const a=b.getAttribute("data-tp");if(a==="open"){try{hush()}catch(_){}view="tp";tpv={s:"home"};render();window.scrollTo(0,0);return}tpClick(a)},true);
  document.addEventListener("change",function(ev){const c=ev.target&&ev.target.getAttribute&&ev.target.getAttribute("data-tpc");if(c==null)return;const t=TPS();t.chk=t.chk||{};t.chk[c]=ev.target.checked?1:0;persist()},true);
}catch(_){}})();
