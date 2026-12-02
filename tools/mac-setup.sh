#!/bin/bash
# Solving Life LLC - MacBook Pro (Apple Silicon) full setup
# Run:  curl -fsSL https://raw.githubusercontent.com/stumbras/ea-exam-app/main/tools/mac-setup.sh | bash
# Safe to run again: anything already installed is skipped. Asks for your Mac password once.
set -u
log(){ printf "\n\033[1;32m==> %s\033[0m\n" "$*"; }

log "1/8 Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
grep -q 'brew shellenv' ~/.zprofile 2>/dev/null || echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
brew update

log "2/8 Developer tools"
for p in git gh node python@3.12 uv tmux cocoapods ffmpeg poppler tesseract jq wget; do
  brew list "$p" >/dev/null 2>&1 || brew install "$p" || echo "skip $p"
done

log "3/8 Apps (Chrome, Drive, Android Studio, LM Studio, AnythingLLM, VS Code)"
for c in google-chrome google-drive android-studio lm-studio anythingllm visual-studio-code; do
  brew list --cask "$c" >/dev/null 2>&1 || brew install --cask "$c" || echo "skip $c (maybe already installed)"
done

log "4/8 Claude Code + Playwright"
command -v claude >/dev/null 2>&1 || curl -fsSL https://claude.ai/install.sh | bash
npm install -g playwright >/dev/null 2>&1 && npx playwright install chromium || echo "playwright skipped"

log "5/8 UI-TARS Desktop (local computer-use agent)"
if [ ! -d "/Applications/UI TARS.app" ] && [ ! -d "/Applications/UI-TARS.app" ]; then
  URL=$(curl -fsSL https://api.github.com/repos/bytedance/UI-TARS-desktop/releases/latest \
        | grep -o '"browser_download_url": *"[^"]*arm64[^"]*\.dmg"' | head -1 | sed 's/.*"\(https[^"]*\)"/\1/')
  if [ -n "${URL:-}" ]; then
    curl -fL "$URL" -o /tmp/uitars.dmg && hdiutil attach -nobrowse -quiet /tmp/uitars.dmg -mountpoint /tmp/uitars \
      && cp -R /tmp/uitars/*.app /Applications/ && hdiutil detach -quiet /tmp/uitars || echo "UI-TARS: install manually from github.com/bytedance/UI-TARS-desktop/releases"
  else
    echo "UI-TARS: download manually from github.com/bytedance/UI-TARS-desktop/releases"
  fi
fi

log "6/8 ONE local AI model for everything: UI-TARS-1.5-7B in LM Studio"
# One vision model does both jobs: controls the screen (UI-TARS Desktop) AND reads tax documents (extract.py).
# Claude (your Max plan) does the hard thinking and the review. ~8 GB download.
open -a "LM Studio" 2>/dev/null; sleep 8
LMS="$HOME/.lmstudio/bin/lms"; [ -x "$LMS" ] || LMS="$(command -v lms || true)"
if [ -n "$LMS" ]; then
  "$LMS" bootstrap >/dev/null 2>&1 || true
  "$LMS" get "UI-TARS-1.5-7B" --yes || echo "In LM Studio: search UI-TARS-1.5-7B and click Download"
  "$LMS" server start --port 1234 || true
else
  echo "Open LM Studio once, search UI-TARS-1.5-7B, Download, then Developer > Start Server (port 1234)"
fi

log "7/8 Tax workflow scripts in ~/sl/taxflow  (client data stays on this Mac)"
mkdir -p ~/sl/taxflow ~/TaxIntake/{inbox,out,done}
cat > ~/sl/taxflow/extract.py <<'PY'
#!/usr/bin/env python3
"""Reads every PDF/JPG/PNG in ~/TaxIntake/inbox/<CLIENT>/ with the LOCAL vision model (LM Studio, UI-TARS-1.5-7B)
and writes ~/TaxIntake/out/<CLIENT>/worksheet.json + worksheet.csv. Nothing leaves the Mac."""
import base64, csv, json, os, subprocess, sys, tempfile, urllib.request, glob, shutil
HOME=os.path.expanduser('~'); INBOX=f'{HOME}/TaxIntake/inbox'; OUT=f'{HOME}/TaxIntake/out'
MODEL=os.environ.get('TAX_VISION_MODEL','ui-tars-1.5-7b')
API=os.environ.get('TAX_AI_URL','http://localhost:1234/v1/chat/completions')
PROMPT=("You read U.S. tax documents. Identify the form (W-2, 1099-NEC, 1099-INT, 1099-DIV, 1099-B, 1099-R, "
 "1099-G, 1099-K, 1098, 1098-T, SSA-1099, 1095-A, K-1, bank statement, other). Return ONLY JSON: "
 '{"form":"...","tax_year":"...","payer":"...","recipient_name":"...","boxes":{"<box number or label>":"<value as printed>"}}. '
 "Copy numbers exactly as printed. If unreadable, use null. Do not guess.")
def pages(path):
    if path.lower().endswith('.pdf'):
        d=tempfile.mkdtemp(); subprocess.run(['pdftoppm','-r','150','-png',path,f'{d}/p'],check=True)
        return sorted(glob.glob(f'{d}/p*.png'))
    return [path]
def ask(img):
    b=base64.b64encode(open(img,'rb').read()).decode()
    body=json.dumps({"model":MODEL,"temperature":0,"messages":[{"role":"user","content":[
        {"type":"text","text":PROMPT},{"type":"image_url","image_url":{"url":"data:image/png;base64,"+b}}]}]}).encode()
    try:
        r=urllib.request.urlopen(urllib.request.Request(API,body,{'Content-Type':'application/json'}),timeout=600)
        txt=json.loads(r.read())['choices'][0]['message']['content']
        return json.loads(txt[txt.index('{'):txt.rindex('}')+1])
    except Exception as e: return {"form":"unreadable","error":str(e)}
def run(client):
    src=f'{INBOX}/{client}'; dst=f'{OUT}/{client}'; os.makedirs(dst,exist_ok=True); rows=[]
    for f in sorted(os.listdir(src)):
        if not f.lower().endswith(('.pdf','.png','.jpg','.jpeg')): continue
        for i,img in enumerate(pages(f'{src}/{f}')):
            d=ask(img); d['source_file']=f; d['page']=i+1; rows.append(d); print('read',f,'p',i+1,d.get('form'))
    json.dump(rows,open(f'{dst}/worksheet.json','w'),indent=2)
    with open(f'{dst}/worksheet.csv','w',newline='') as fh:
        w=csv.writer(fh); w.writerow(['source_file','page','form','tax_year','payer','box','value'])
        for d in rows:
            for k,v in (d.get('boxes') or {}).items(): w.writerow([d.get('source_file'),d.get('page'),d.get('form'),d.get('tax_year'),d.get('payer'),k,v])
    print('worksheet ->',dst)
if __name__=='__main__':
    targets=sys.argv[1:] or [c for c in os.listdir(INBOX) if os.path.isdir(f'{INBOX}/{c}')]
    for c in targets: run(c)
PY
cat > ~/sl/taxflow/redact.py <<'PY'
#!/usr/bin/env python3
"""Makes ~/TaxIntake/out/<CLIENT>/redacted.json: removes names, SSN/ITIN/EIN, account and routing
numbers, addresses and birth dates, so only the numbers needed for review can go to Claude."""
import json, os, re, sys
HOME=os.path.expanduser('~'); OUT=f'{HOME}/TaxIntake/out'
ID=re.compile(r'\b\d{3}-?\d{2}-?\d{4}\b|\b\d{2}-\d{7}\b|\b\d{8,17}\b')
DROP=('name','recipient','address','street','city','zip','ssn','tin','ein','account','routing','birth','dob','phone','email','control')
def clean(v):
    if isinstance(v,dict): return {k:('[removed]' if any(x in k.lower() for x in DROP) else clean(x)) for k,x in v.items()}
    if isinstance(v,list): return [clean(x) for x in v]
    if isinstance(v,str): return ID.sub('[id removed]',v)
    return v
for c in (sys.argv[1:] or os.listdir(OUT)):
    p=f'{OUT}/{c}/worksheet.json'
    if not os.path.exists(p): continue
    rows=clean(json.load(open(p)))
    for r in rows: r.pop('recipient_name',None); r['payer']='[payer]'
    json.dump(rows,open(f'{OUT}/{c}/redacted.json','w'),indent=2); print('redacted ->',f'{OUT}/{c}/redacted.json')
PY
cat > ~/sl/taxflow/review.sh <<'SH'
#!/bin/bash
# Usage: review.sh "LASTNAME, Firstname"   -> extract (local AI) -> redact -> Claude review report
set -e; C="$1"; D=~/TaxIntake/out/"$C"
python3 ~/sl/taxflow/extract.py "$C"
python3 ~/sl/taxflow/redact.py "$C"
echo "---- Check redacted.json has NO names/SSNs before it goes to Claude ----"; head -c 1500 "$D/redacted.json"; echo
read -p "Send redacted data to Claude for review? (y/N) " ok; [ "$ok" = "y" ] || exit 0
claude -p "You are reviewing a U.S. individual tax return draft for tax year 2026 (filed in 2027). The JSON below is extracted document data with identity removed. 1) List every income document and the totals by type. 2) Flag missing documents, inconsistencies, and anything needing preparer follow-up (EITC/CTC/AOTC/HOH due diligence, dependents, estimated payments, state issues). 3) Note current-year rules that apply, citing IRS publications. Do not invent facts; say what you need. Output a short checklist for the preparer." < "$D/redacted.json" > "$D/review.md"
echo "Review -> $D/review.md"; open "$D/review.md" 2>/dev/null || true
SH
chmod +x ~/sl/taxflow/*.py ~/sl/taxflow/review.sh
grep -q 'alias taxreview' ~/.zprofile || echo 'alias taxreview="~/sl/taxflow/review.sh"' >> ~/.zprofile

log "8/8 Mac settings: no sleep while plugged in"
sudo pmset -c sleep 0 displaysleep 15 || true

cat <<'TXT'

=====================================================================
 DONE. Now, by hand (only you can do these):
 1. Xcode: Mac App Store -> install -> open once -> accept license.
 2. GitHub:   gh auth login     (GitHub.com, browser login)
 3. Claude Code:  claude        (sign in with your Claude Max account)
 4. Google Drive app: sign in as info@solvinglifewith.com
 5. System Settings > Privacy & Security: allow Accessibility + Screen
    Recording for Claude and UI TARS.
 6. UI TARS app > Settings: provider OpenAI-compatible, URL http://localhost:1234/v1,
    model ui-tars-1.5-7b  (same model LM Studio serves to the tax scripts).
 7. FileVault ON: System Settings > Privacy & Security > FileVault.

 TAX WORKFLOW (test with FAKE documents first):
   put files in ~/TaxIntake/inbox/"LASTNAME, Firstname"/
   then run:   taxreview "LASTNAME, Firstname"
   -> worksheet.csv (local AI), redacted.json, review.md (Claude)
=====================================================================
TXT
