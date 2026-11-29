"""Free printable PDF: 128 civics questions and answers (2025 version) with Spanish study translation.
Output: pwa/company/citizenship-test-questions-2025.pdf. Uses the same data and officeholder answers as site_civics.py."""
import sys, os
sys.path.insert(0, "/home/claude/ea-app")
sys.argv = ["x"]; os.chdir("/home/claude/ea-app")
src = open("site_civics.py").read().split("URL = ")[0]
g = {}; exec(src, g); D, CHECKED = g["D"], g["CHECKED"]
from reportlab.lib.pagesizes import letter
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, KeepTogether
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
import glob
f = (glob.glob("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf") or [None])[0]
fb = (glob.glob("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf") or [None])[0]
if f: pdfmetrics.registerFont(TTFont("DV", f)); pdfmetrics.registerFont(TTFont("DVB", fb)); R, B = "DV", "DVB"
else: R, B = "Helvetica", "Helvetica-Bold"
x = lambda s: s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
H1 = ParagraphStyle("h1", fontName=B, fontSize=18, leading=22, textColor=HexColor("#0F1B2D"), spaceAfter=6)
H2 = ParagraphStyle("h2", fontName=B, fontSize=13, leading=17, textColor=HexColor("#0E7C66"), spaceBefore=10, spaceAfter=4)
P = ParagraphStyle("p", fontName=R, fontSize=10, leading=13.5)
Q = ParagraphStyle("q", fontName=B, fontSize=10.5, leading=14, spaceBefore=6)
A = ParagraphStyle("a", fontName=R, fontSize=10, leading=13.5, leftIndent=14)
S = ParagraphStyle("s", fontName=R, fontSize=9, leading=12, leftIndent=14, textColor=HexColor("#44546A"))
out = "pwa/company/citizenship-test-questions-2025.pdf"
doc = SimpleDocTemplate(out, pagesize=letter, leftMargin=50, rightMargin=50, topMargin=48, bottomMargin=48,
    title="128 Civics Questions and Answers (2025 version) - free study PDF", author="Solving Life LLC")
st = [Paragraph("U.S. Citizenship Test: 128 Civics Questions and Answers (2025 version)", H1),
      Paragraph(f"Free study copy from Solving Life LLC. Questions and answers are from USCIS publication M-1778 (09/25). Spanish lines are our own study translation. Names of officials checked {CHECKED}; confirm them at uscis.gov/citizenship/testupdates before your interview.", P),
      Paragraph("If you filed Form N-400 on or after October 20, 2025, the officer asks up to 20 of these questions out loud and you need 12 correct. Give one answer unless the question asks for more. Questions marked * are the 65/20 questions.", P),
      Paragraph("Practice out loud with audio, take 20-question practice tests and track what you miss, free: solvinglifewith.com/citizenship-test", P)]
cur = None
for d in D:
    if d["g"] != cur: cur = d["g"]; st.append(Paragraph(x(cur), H2))
    blk = [Paragraph(f'{d["n"]}. {x(d["q"])}{" *" if d["s"] else ""}', Q)]
    blk += [Paragraph("• " + x(a), A) for a in d["a"]]
    if d["t"]: blk.append(Paragraph(x(d["t"]), S))
    blk.append(Paragraph("ES: " + x(d["eq"]) + " — " + x("; ".join(d["ea"])), S))
    st.append(KeepTogether(blk))
st += [Spacer(1, 10), Paragraph("© 2026 Solving Life LLC · solvinglifewith.com · Not affiliated with USCIS. Not legal advice.", S)]
def foot(c, d):
    c.setFont(R, 8); c.setFillColor(HexColor("#44546A")); c.drawString(50, 28, "Free practice test with audio: solvinglifewith.com/citizenship-test"); c.drawRightString(562, 28, f"Page {d.page}")
doc.build(st, onFirstPage=foot, onLaterPages=foot); print(out, os.path.getsize(out))
