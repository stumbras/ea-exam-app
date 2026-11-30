"""Hero 'try one question now' card for the free landing pages (Nov 30 2026; owner: make the pages professional and inviting so
people don't leave). Visitors answered almost nothing (7 days: 50 landing visitors, 1 engaged 15 s+, 1 tried the test), so the
first thing on the page is now a real question they can tap in one second, plus trust chips, then the full test button.
Styles are in pwa/company/style.css (.hq*). Each page has one card; ids are fixed (hq)."""
import html, json
E = html.escape

def hero_quiz(kicker, q, opts, right, why, next_label, next_js, chips):
    """opts: list of 4 strings in display order; right: index of the right answer; next_js: JS run by the follow-up button."""
    ch = "".join(f"<span>✓ {E(c)}</span>" for c in chips)
    bt = "".join(f'<button type="button" data-i="{i}">{E(o)}</button>' for i, o in enumerate(opts))
    data = json.dumps({"r": right, "w": why}).replace("</", "<\\/")
    return (f'<section class="hq" id="hq" aria-label="Try a question"><div class="hqk">{E(kicker)}</div><div class="hqq">{E(q)}</div>'
            f'<div class="hqo">{bt}</div><div class="hqr" id="hqr" aria-live="polite"></div>'
            f'<button type="button" class="hqn" id="hqn" hidden>{E(next_label)} &rarr;</button></section>'
            f'<div class="chips">{ch}</div>'
            '<script>(function(){var D=' + data + ',box=document.getElementById("hq"),done=false;'
            'box.querySelectorAll(".hqo button").forEach(function(b){b.addEventListener("click",function(){if(done)return;done=true;var i=+b.dataset.i,ok=i===D.r;'
            'box.querySelectorAll(".hqo button").forEach(function(x){var j=+x.dataset.i;x.disabled=true;if(j===D.r)x.className="ok";else if(j===i)x.className="bad";else x.className="dim"});'
            'document.getElementById("hqr").innerHTML="<b>"+(ok?"✅ Correct!":"❌ Not quite.")+"</b> "+D.w;var n=document.getElementById("hqn");n.hidden=false;'
            'try{window.slEv&&slEv("demo_start","hero")}catch(e){}})});'
            'document.getElementById("hqn").addEventListener("click",function(){' + next_js + '})})();</script>')
