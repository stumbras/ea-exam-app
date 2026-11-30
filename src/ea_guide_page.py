# EA exam guide page: cost, dates, where to test, how to sign up, pass rates (facts checked Nov 28, 2026 against IRS pages)
from hero_quiz import hero_quiz
url = SITE + "enrolled-agent-exam-guide"; urls.append(url)
_EAHQ = hero_quiz("Test yourself: an EA Part 3 question", "Which form does a taxpayer sign so an enrolled agent can represent them before the IRS?",
    ["Form 8821", "Form 2848", "Form 8879", "Form 4506-T"], 1,
    "Form 2848, Power of Attorney and Declaration of Representative, authorizes representation. Form 8821 only lets someone receive tax information.",
    "Practice more free EA questions", "location.href='enrolled-agent-exam-practice-questions'",
    ["Free", "No sign-in", "All 3 exam parts", "Explanations"])
GQ = [
 ("How much does the enrolled agent exam cost?", "The fee is $317 per part, paid to PSI when you schedule; all three parts cost $951 if you pass each on the first try. The fee is non-refundable and non-transferable. After you pass, the IRS enrollment application (Form 23) costs $140, and you need a current PTIN before you can schedule."),
 ("When can I take the enrolled agent exam?", "The 2026-2027 testing window runs July 1, 2026 through February 28, 2027. Normally the exam is offered from May 1 to the end of February. There is no testing in March and April, when the IRS updates the exam for new tax law."),
 ("Where are the enrolled agent exam testing locations?", "In the U.S. you can test at a PSI test center or online at home with a live remote proctor. International candidates can test only by remote proctoring, and the IRS says international testing is currently delayed."),
 ("How do I sign up for the enrolled agent exam?", "Get a PTIN at irs.gov/ptin, create a profile on the PSI website, then pick a part, a date and a center or remote session and pay. You can also schedule by phone with PSI at 844-645-2218. You get an email confirmation with your appointment details."),
 ("What is the enrolled agent exam pass rate?", "For the 2024-2025 window the testing vendor reported pass rates of 58% for Part 1 (Individuals), 71% for Part 2 (Businesses) and 70% for Part 3 (Representation). The IRS cautions against comparing the parts because different groups of people take each one."),
 ("Do I have to take the parts in order?", "No. You can take the three parts in any order. You must pass all three within three years, then apply for enrollment within one year of passing."),
 ("How many questions are on each part?", "Each part has 100 multiple-choice questions, 85 scored and 15 unscored trial questions, and you get 3.5 hours."),
]
ld = json.dumps([{"@context":"https://schema.org","@type":"FAQPage","mainEntity":[{"@type":"Question","name":q,"acceptedAnswer":{"@type":"Answer","text":a}} for q,a in GQ]},
    {"@context":"https://schema.org","@type":"BreadcrumbList","itemListElement":[{"@type":"ListItem","position":1,"name":"Home","item":SITE},{"@type":"ListItem","position":2,"name":"Free practice questions","item":SITE+"free-practice-questions"},{"@type":"ListItem","position":3,"name":"Enrolled agent exam guide","item":url}]}])
o = HEAD.format(title="Enrolled Agent Exam 2026-27: Cost, Dates, Locations, Pass Rates",
    desc="Enrolled agent exam guide for the 2026-2027 window: $317 per part, testing July 1, 2026 to Feb 28, 2027, PSI test centers or remote, how to sign up, and pass rates.",
    url=url, ld=ld.replace("</", "<\\/"))
GE = ('<style>.gt{border-collapse:collapse;width:100%;margin:12px 0}.gt th,.gt td{border:1px solid #D9E0EA;padding:9px 10px;text-align:left;vertical-align:top}.gt th{background:#F3F6FA}</style>'
'<h1>Enrolled Agent Exam 2026-2027: Cost, Dates, Where to Test and How to Sign Up</h1>'
'<p class="muted">Checked against IRS pages on November 28, 2026. Rules change; confirm on irs.gov before you pay.</p>'
+_EAHQ+
'<p style="background:#E1F5EE;border:1px solid #0E7C66;border-radius:12px;padding:12px 14px"><b>Studying for it?</b> Try free EA practice questions for all 3 parts, or the full <a href="enrolled-agent-exam-prep-app" data-ev="app_open">EA exam prep app</a> (more than 3,200 questions with explanations, free to try).</p>'
'<p>The enrolled agent exam, officially the IRS Special Enrollment Examination (SEE), is the test you pass to become an enrolled agent, the tax credential the IRS issues directly. It has three parts. Since March 1, 2026 it is given by <b>PSI Services</b> instead of Prometric.</p>'
'<h2>Quick facts</h2><table class="gt"><tr><th>Exam fee</th><td>$317 per part, paid when you schedule ($951 for all three)</td></tr>'
'<tr><th>Testing window</th><td>July 1, 2026 to February 28, 2027 (no testing in March and April)</td></tr>'
'<tr><th>Where</th><td>PSI test centers in the U.S., or remote with a live proctor. International: remote only, currently delayed</td></tr>'
'<tr><th>Format</th><td>100 multiple-choice questions per part (85 scored), 3.5 hours</td></tr>'
'<tr><th>Parts</th><td>Part 1 Individuals · Part 2 Businesses · Part 3 Representation, Practices and Procedures</td></tr>'
'<tr><th>Time limit</th><td>Pass all three parts within three years, any order</td></tr>'
'<tr><th>After passing</th><td>Apply on Form 23 within one year ($140), then a tax compliance and background check</td></tr>'
'<tr><th>Requirements</th><td>A PTIN. No degree or work experience needed</td></tr></table>'
'<h2>How to sign up, step by step</h2><ol>'
'<li><b>Get or renew your PTIN</b> at irs.gov/ptin. You need it before you can schedule.</li>'
'<li><b>Create a profile on the PSI website</b> (the IRS enrolled agent FAQ links to it).</li>'
'<li><b>Pick a part, a date and a place:</b> a PSI test center or a remote session at home.</li>'
'<li><b>Pay $317</b> by MasterCard, Visa or American Express. You can also call PSI at 844-645-2218.</li>'
'<li><b>Watch for the confirmation email</b> with your date, time, location and confirmation number.</li></ol>'
'<h2>Pass rates</h2><table class="gt"><tr><th>Part</th><th>2024-2025 pass rate</th></tr><tr><td>Part 1 · Individuals</td><td>58%</td></tr><tr><td>Part 2 · Businesses</td><td>71%</td></tr><tr><td>Part 3 · Representation</td><td>70%</td></tr></table>'
'<p>These are the last full-year rates reported by the testing vendor. Many people start with Part 1, the largest part, so its group of test-takers differs from the other two; the IRS says not to compare the parts directly.</p>'
'<h2>How much does it cost in total?</h2><p>Exam fees of $951 if you pass each part once, the $140 enrollment fee, and your yearly PTIN fee. Budget one retake ($317) to be safe, plus whatever you spend on study materials.</p>'
'<h2>Practice before you pay $317</h2><p>Try our <a href="enrolled-agent-exam-practice-questions">36 free enrolled agent practice questions</a> for all three parts, with answers and explanations. The full Solving Life EA app adds adaptive drills, timed mock exams and audio review you can play in the car; it is free for 1 hour, and $49 unlocks every exam app for 12 months.</p>'
'<p><a class="btn btn-main" href="https://study.solvinglifewith.com/ea/">Start the EA app free</a> <a class="btn btn-main" href="https://www.solvinglifellc.com/product-page/all-4-exam-study-apps-12-months-buy-one-get-all?utm_source=ea_guide&utm_medium=site&utm_campaign=ea_exam">Get all apps: $49</a></p>'
'<h2>Questions people ask</h2><div class="fq">' + "".join(f"<details><summary>{E(q)}</summary><p>{E(a)}</p></details>" for q,a in GQ) + '</div>'
'<p class="muted">Sources: IRS Enrolled agents frequently asked questions; IRS Become an enrolled agent; IRS Publication 5279. Solving Life LLC is not affiliated with the IRS or PSI.</p>')
o += GE + FOOT
open(f"{OUT}/enrolled-agent-exam-guide.html", "w").write(o)
