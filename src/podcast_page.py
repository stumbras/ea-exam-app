# Builds solvinglifewith.com/podcast: both free audio courses, where to listen, and every episode title.
# Run from site_practice.py (uses OUT, SITE, FOOT and the header there).
import html as _h, json as _j, re as _re, os as _os
_MEDIA = "/home/claude/ea-exam-app/llc/media/"
_FEED = "https://solvinglifellc-site.linaskerbelis.workers.dev/media/"
_SHOWS = [
    ("podcast.xml", "Enrolled Agent Exam Prep: Free EA Course",
     "https://open.spotify.com/show/0NRGZiPQCCfqHR0qGIvviF",
     "Short episodes for all three parts of the IRS Special Enrollment Examination (the Enrolled Agent exam): individuals, businesses, and representation, practices and procedures.",
     "enrolled-agent-exam-practice-questions", "EA practice questions"),
    ("podcast-s65.xml", "Series 65 Exam Prep: Free Investment Adviser Course",
     "https://open.spotify.com/show/3ogNRQMIACx6Ud7t2cXC9c",
     "Episodes covering the NASAA Series 65 (Uniform Investment Adviser Law) exam: economics, investment vehicles, client strategies, and laws, regulations and ethics.",
     "series-65-practice-questions", "Series 65 practice questions"),
]
def _eps(f):
    p = _MEDIA + f
    if not _os.path.exists(p): return []
    x = open(p).read()
    return [_h.unescape(t) for t in _re.findall(r"<item>.*?<title>(.*?)</title>", x, _re.S)]
_secs = []; _ld = []
for f, name, sp, desc, qp, qn in _SHOWS:
    eps = _eps(f)
    lis = "".join(f"<li>{_h.escape(t)}</li>" for t in eps)
    _secs.append(f'''<section class="pod"><h2>{_h.escape(name)}</h2><p>{_h.escape(desc)} {len(eps)} episodes so far, free, no sign-up.</p>
<p class="lst"><a class="btn btn-main" href="{sp}">Listen on Spotify</a> <a class="btn btn-main" href="https://www.youtube.com/@solvinglifellc/podcasts">Watch on YouTube</a> <a class="btn" href="{_FEED}{f}">RSS feed (any podcast app)</a></p>
<p>Then test yourself: <a href="{qp}">{qn}</a>.</p>
<details><summary>All episodes</summary><ol>{lis}</ol></details></section>''')
    _ld.append({"@type": "PodcastSeries", "name": name, "description": desc, "url": sp, "webFeed": _FEED + f,
                "author": {"@type": "Organization", "name": "Solving Life LLC", "url": "https://solvinglifellc.com"}})
_t = "Free Exam Prep Podcasts: Enrolled Agent (EA) and Series 65 Audio Courses"
_d = "Two free exam prep podcasts from Solving Life LLC: an Enrolled Agent (EA) course and a Series 65 course. Listen on Spotify, YouTube or any podcast app."
_o = f'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{_h.escape(_t)}</title>
<meta name="description" content="{_h.escape(_d)}">
<link rel="canonical" href="{SITE}podcast">
<meta property="og:title" content="{_h.escape(_t)}"><meta property="og:description" content="{_h.escape(_d)}"><meta property="og:url" content="{SITE}podcast"><meta property="og:type" content="website">
<link rel="stylesheet" href="style.css">
<style>.pod{{border:1px solid #D9E0EA;border-radius:16px;padding:18px 20px;margin:18px 0;background:#fff}}.pod ol{{margin:8px 0 0 22px}}.pod li{{margin:3px 0}}.lst .btn{{margin:4px 6px 4px 0}}{PROMO_CSS}</style>
<script type="application/ld+json">{_j.dumps({"@context": "https://schema.org", "@graph": _ld})}</script>
</head>
<body>
<header class="top"><div class="wrap"><a class="brand" href="./">Solving Life LLC</a><nav class="main" aria-label="Main"><a href="./">Home</a><a href="apps">Study apps</a><a href="free-practice-questions">Free practice questions</a></nav></div></header>
<main class="page">
<h1>Free exam prep podcasts</h1>
<p>Study in the car, at the gym or on a walk. Each episode asks a question, pauses so you can answer in your head, then gives the answer and the rule behind it. Both courses are free. The audio is AI-voiced, and the scripts are written in our own words from official sources.</p>
{"".join(_secs)}
<p>Want quizzes, mock exams and progress tracking? The <a href="apps">study apps</a> use the same material. General information only, not tax, legal or investment advice.</p>
{FOOT}'''
open(f"{OUT}/podcast.html", "w").write(_o)
urls.append(SITE + "podcast")
