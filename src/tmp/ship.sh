#!/bin/sh
# usage: ship.sh "Version NN" "commit message"  (after build + tests)
set -e
# GUARD (Dec 1 2026): several Claude sessions (cloud, Mac desktop) share this repo. Refuse to ship over newer work.
(cd /home/claude/ea-exam-app && git fetch -q origin main && if [ -n "$(git rev-list HEAD..origin/main)" ]; then echo "STOP: origin/main has commits this session does not have. Another session shipped. Pull its src/ first (git pull, then copy src/ into the sources folder), rebuild, then ship."; exit 3; fi)
# GUARD 2 (Dec 8 2026): the site folders are edited in the repo, not here. A stale copy in pwa/ rolled solvinglifellc.com back
# on Dec 6 and Dec 7. Always take them, and the docs, from the repo before shipping.
for d in llc site_llc company sync social hq-src; do if [ -d /home/claude/ea-exam-app/$d ]; then rm -rf /home/claude/ea-app/pwa/$d && cp -r /home/claude/ea-exam-app/$d /home/claude/ea-app/pwa/$d; fi; done
for f in HISTORY.md DESIGN.md CLAUDE.md; do [ -f /home/claude/ea-exam-app/$f ] && cp /home/claude/ea-exam-app/$f /home/claude/ea-app/pwa/$f; done
cp /home/claude/ea-exam-app/HISTORY.md /home/claude/ea-app/HISTORY.md
cd /home/claude/ea-app
# share images: og:image + twitter:card on every site page that lacks one (after any generator run)
python3 /home/claude/ea-app/tools/og_inject.py
python3 - <<'PY'
s=open('ea-exam-drill.html').read().replace('<title>EA Exam Drill</title>','<title>EA Exam APP</title>')
open('tmp/web/index.html','w').write(s)
PY
# sources and HISTORY.md travel with the app, so any new session can rebuild and continue (see HISTORY.md)
python3 /home/claude/ea-app/tmp/sync_src.py "$1" "$2"
rm -rf /home/claude/ea-exam-app/src
cd /home/claude/ea-exam-app && cp -r /home/claude/ea-app/pwa/. . && git add -A
git -c user.name="Linas Kerbelis" -c user.email="stumbras@users.noreply.github.com" commit -qm "$1: $2

Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_017Y7zWT8MhmMBQSpWCTPuco"
git -c push.negotiate=true push -q origin main  # gh-pages no longer pushed (Dec 1 2026): GitHub Pages fails over 1 GB and the live site is Cloudflare from branch site
# branch "site" = the app only (no src/, HISTORY.md, README.md), for web hosts such as Cloudflare Pages
sh /home/claude/ea-app/tmp/push_site.sh "$1"
git ls-remote origin | head -3
