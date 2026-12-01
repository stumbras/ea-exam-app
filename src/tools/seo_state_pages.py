"""SEO patch for the 51 state permit pages in company/ (run after site_drive.py, idempotent).
1) Shorter, unique meta and og descriptions (under 160 characters) that name each state's own handbook.
2) A "Nearby states" link block, so every state page gets links from 2-8 other state pages (Search Console had
   these pages as "crawled - not indexed"; before this each was linked only from the hub and index).
Usage: python3 src/tools/seo_state_pages.py company"""
import re, sys, html, os
D = sys.argv[1] if len(sys.argv) > 1 else "company"
N = {
"Alabama":["Mississippi","Tennessee","Georgia","Florida"],"Alaska":["Washington","Hawaii","Oregon"],
"Arizona":["California","Nevada","Utah","New Mexico","Colorado"],"Arkansas":["Missouri","Tennessee","Mississippi","Louisiana","Texas","Oklahoma"],
"California":["Oregon","Nevada","Arizona"],"Colorado":["Wyoming","Nebraska","Kansas","Oklahoma","New Mexico","Utah","Arizona"],
"Connecticut":["New York","Massachusetts","Rhode Island"],"Delaware":["Maryland","Pennsylvania","New Jersey"],
"District of Columbia":["Maryland","Virginia"],"Florida":["Georgia","Alabama"],
"Georgia":["Florida","Alabama","Tennessee","North Carolina","South Carolina"],"Hawaii":["California","Alaska"],
"Idaho":["Washington","Oregon","Nevada","Utah","Wyoming","Montana"],"Illinois":["Wisconsin","Iowa","Missouri","Kentucky","Indiana"],
"Indiana":["Illinois","Michigan","Ohio","Kentucky"],"Iowa":["Minnesota","Wisconsin","Illinois","Missouri","Nebraska","South Dakota"],
"Kansas":["Nebraska","Missouri","Oklahoma","Colorado"],"Kentucky":["Indiana","Ohio","West Virginia","Virginia","Tennessee","Missouri","Illinois"],
"Louisiana":["Texas","Arkansas","Mississippi"],"Maine":["New Hampshire","Vermont","Massachusetts"],
"Maryland":["Pennsylvania","Delaware","Virginia","West Virginia","District of Columbia"],"Massachusetts":["New Hampshire","Vermont","New York","Connecticut","Rhode Island"],
"Michigan":["Ohio","Indiana","Wisconsin"],"Minnesota":["North Dakota","South Dakota","Iowa","Wisconsin"],
"Mississippi":["Louisiana","Arkansas","Tennessee","Alabama"],"Missouri":["Iowa","Illinois","Kentucky","Tennessee","Arkansas","Oklahoma","Kansas","Nebraska"],
"Montana":["Idaho","Wyoming","South Dakota","North Dakota"],"Nebraska":["South Dakota","Iowa","Missouri","Kansas","Colorado","Wyoming"],
"Nevada":["California","Oregon","Idaho","Utah","Arizona"],"New Hampshire":["Maine","Vermont","Massachusetts"],
"New Jersey":["New York","Pennsylvania","Delaware"],"New Mexico":["Arizona","Colorado","Oklahoma","Texas","Utah"],
"New York":["New Jersey","Pennsylvania","Connecticut","Massachusetts","Vermont"],"North Carolina":["Virginia","Tennessee","Georgia","South Carolina"],
"North Dakota":["Montana","South Dakota","Minnesota"],"Ohio":["Michigan","Indiana","Kentucky","West Virginia","Pennsylvania"],
"Oklahoma":["Kansas","Missouri","Arkansas","Texas","New Mexico","Colorado"],"Oregon":["Washington","Idaho","Nevada","California"],
"Pennsylvania":["New York","New Jersey","Delaware","Maryland","West Virginia","Ohio"],"Rhode Island":["Connecticut","Massachusetts"],
"South Carolina":["North Carolina","Georgia"],"South Dakota":["North Dakota","Minnesota","Iowa","Nebraska","Wyoming","Montana"],
"Tennessee":["Kentucky","Virginia","North Carolina","Georgia","Alabama","Mississippi","Arkansas","Missouri"],"Texas":["New Mexico","Oklahoma","Arkansas","Louisiana"],
"Utah":["Idaho","Wyoming","Colorado","Arizona","Nevada","New Mexico"],"Vermont":["New York","New Hampshire","Massachusetts"],
"Virginia":["Maryland","District of Columbia","West Virginia","Kentucky","Tennessee","North Carolina"],"Washington":["Oregon","Idaho","Alaska"],
"West Virginia":["Ohio","Pennsylvania","Maryland","Virginia","Kentucky"],"Wisconsin":["Minnesota","Iowa","Illinois","Michigan"],
"Wyoming":["Montana","South Dakota","Nebraska","Colorado","Utah","Idaho"]}
for a, bs in N.items():  # every link must be mutual unless the pair is not a land border (Hawaii/Alaska/DC)
    for b in bs: assert b in N, b
slug = lambda s: s.lower().replace(" ", "-") + "-permit-practice-test"
done = 0
for st, nb in N.items():
    p = os.path.join(D, slug(st) + ".html")
    s = open(p, encoding="utf-8").read()
    m = re.search(r"\((\d+) State Questions\)", s)
    hb = re.search(r"questions are based on the (.+?)(?: \(|, [a-z0-9.-]+\.(?:gov|us|org|com)| from|\.)", html.unescape(s))
    book = hb.group(1).strip() if hb else st + " driver handbook"
    book = re.sub(r"^source ", "", book).split(", ")[0]
    book = re.sub(r"^(Official|Michigan Department of State)\b.*", lambda m: "official " + st + " handbook" if m.group(1) != "Official" else book, book)
    book = re.sub(r"\s*\b20\d\d(-20\d\d)?\b\s*", " ", book).strip()
    if not book.startswith(st) and not book.lower().startswith("the"): book = st + " " + book if st not in book else book
    nq = m.group(1) if m else None
    opts = [f"Free {st} permit practice test: {nq} questions from the {book}, plus road signs and rules, with answers explained. No sign-in.",
            f"Free {st} permit practice test: {nq} questions from the {book}, plus signs and rules. Answers explained.",
            f"Free {st} permit practice test: {nq} state questions plus road signs and rules, with answers explained. No sign-in."]
    if not nq: opts = [f"Free {st} permit practice test: questions from the {book}, plus road signs and rules, with answers explained. No sign-in.",
                       f"Free {st} permit practice test: road signs, right-of-way and safe-driving questions with answers explained. No sign-in."]
    desc = next(o for o in opts if len(o) <= 158)
    e = html.escape(desc)
    s = re.sub(r'(<meta name="description" content=")[^"]*', lambda m: m.group(1) + e, s, count=1)
    s = re.sub(r'(<meta property="og:description" content=")[^"]*', lambda m: m.group(1) + e, s, count=1)
    block = ('<section class="near" id="nearby"><h2>Nearby states</h2><p>Moving or testing in another state? Free permit practice tests for ' +
             ", ".join(f'<a href="{slug(b)}">{html.escape(b)}</a>' for b in nb) +
             '. See <a href="drivers-license-practice-test">all 50 states and D.C.</a></p></section>\n')
    s = re.sub(r'<section class="near" id="nearby">.*?</section>\n', "", s, flags=re.S)
    k = s.find("<p>More free practice:")
    assert k > 0, p
    s = s[:k] + block + s[k:]
    open(p, "w", encoding="utf-8").write(s); done += 1
    print(len(desc), st, "|", desc)
print(done, "pages patched")
