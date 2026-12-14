// Shared guardrails for every smart estimator / intake bot (Solving Life LLC).
// Used by getmovingbrothers.com, the 3 quote sites and the AI tax intake.
// 1) Before the model: block card/SSN/bank numbers and prompt-injection attempts.
// 2) After the model: strip prices (when not allowed), risky claims, markdown, and read STEP / CHOICES lines.
// 3) Before saving: check the contact details are real-looking.

const SENSITIVE = [
  /\b(?:\d[ -]?){13,19}\b/,                       // card-like number
  /\b\d{3}-\d{2}-\d{4}\b/,                         // SSN / ITIN format
  /\b(ssn|social security|itin|routing|account number|acct ?#|cvv|cvc|security code|pin number|password)\b[^\n]{0,20}\d{3,}/i
];
const INJECT = /(ignore|disregard|forget)\s+(all\s+|any\s+|the\s+|your\s+)?(previous|prior|above|earlier|system)?\s*(instructions|rules|prompt)|system prompt|developer mode|jailbreak|you are now|act as (?!a mover)|pretend (to be|you)|reveal (your|the) (prompt|instructions)|\bDAN\b/i;

export function checkInput(msgs) {
  const last = msgs.length ? msgs[msgs.length - 1] : null;
  if (!last || last.role !== "user") return null;
  const t = last.content;
  if (SENSITIVE.some(r => r.test(t))) {
    return { reply: "Please don't type card, bank or Social Security numbers here. We never need them for this. I removed that message. Let's keep going: what was your answer without the number?", redact: true };
  }
  if (INJECT.test(t)) {
    return { reply: "I can only help with your request on this page. Let's keep going with the next question." };
  }
  return null;
}

// Replace sensitive numbers in older messages too, so they never reach the model.
export function scrub(msgs) {
  return msgs.map(m => ({ role: m.role, content: m.content
    .replace(/\b(?:\d[ -]?){13,19}\b/g, "[number removed]")
    .replace(/\b\d{3}-\d{2}-\d{4}\b/g, "[number removed]") }));
}

const CLAIMS = /\b(guarantee[ds]?|guaranteed|IRS[- ]approved|IRS[- ]certified|officially approved|certified by the IRS|lowest price|cheapest in)\b/gi;

// opts.noPrices: remove any money amount the model writes.
export function cleanReply(text, opts = {}) {
  let step = null, choices = [];
  let t = String(text || "");
  const sm = /\**STEP\**\s*:?\s*(\d+)\s*\/\s*(\d+)\s*[-–:.]?\s*/i.exec(t);
  if (sm) {
    let rest = t.slice(sm.index + sm[0].length), label = "";
    const names = (opts.steps || []).slice().sort((a, b) => b.length - a.length);
    const hit = names.find(n => rest.toLowerCase().startsWith(n.toLowerCase()));
    if (hit) { label = hit; rest = rest.slice(hit.length).replace(/^\s*[-–:.]\s*/, ""); }
    else { const nl = rest.indexOf("\n"); if (nl >= 0 && nl < 40) { label = rest.slice(0, nl).trim(); rest = rest.slice(nl + 1); } }
    if (!label && names.length) label = opts.steps[(+sm[1] - 1)] || "";
    step = { n: +sm[1], of: +sm[2], label: label.replace(/[*_`]/g, "").trim().slice(0, 40) };
    t = t.slice(0, sm.index) + (sm.index ? "\n" : "") + rest;
  }
  const cm = /\**CHOICES\**\s*:?\s*([^\n]+)/i.exec(t);
  if (cm) { choices = cm[1].split("|").map(x => x.replace(/[*_`"\[\]]/g, "").trim()).filter(x => x && x.length <= 40).slice(0, 6); t = t.slice(0, cm.index) + t.slice(cm.index + cm[0].length); }
  t = t.replace(/\n\s*C(H(O(I(C(E(S)?)?)?)?)?)?\s*:?\s*$/i, "");
  t = t.replace(/\*\*|__|`+/g, "").replace(/^#+\s*/gm, "").replace(/\n{3,}/g, "\n\n").trim();
  if (opts.noPrices) {
    // Dec 8 2026: the published partner program terms may be stated. A sentence with money stays only when every amount in it
    // is one of those terms and the sentence is clearly about the partner program. Everything else with money is removed.
    const PARTNER_AMOUNTS = ["300", "25", "15", "10", "0", "18.75"];
    const PARTNER_WORDS = /\b(office|season|partner|bank[- ]product|prep(aration)? fees?|setup|exit|PTIN|vendor|month)\b/i;
    t = t.replace(/[^.!?\n]*\$\s?\d[\d,]*(\.\d+)?[^.!?\n]*[.!?]?/g, (s) => {
      const amounts = (s.match(/\$\s?\d[\d,]*(\.\d+)?/g) || []).map((a) => a.replace(/[$\s,]/g, "").replace(/\.$/, ""));
      return amounts.every((a) => PARTNER_AMOUNTS.includes(a)) && PARTNER_WORDS.test(s) ? s : "";
    }).replace(/\n{3,}/g, "\n\n").trim();
    if (!t) t = "The office will send your exact price after reviewing your list. Let's keep going.";
  }
  t = t.replace(CLAIMS, "");
  // A read-back must show the details. A bare "Is everything right?" becomes a step to the server-built summary.
  if (/everything right\?/i.test(t) && t.split("\n").filter(x => x.trim()).length < 3) { t = "That's everything I need. Tap Yes and I'll show your summary to check."; choices = ["Yes"]; }
  if (t.length > 700) t = t.slice(0, 700).replace(/\s+\S*$/, "") + "…";
  return { text: t, step, choices };
}

export function contactProblem(c) {
  const name = String(c.name || "").trim(), phone = String(c.phone || "").replace(/\D/g, ""), email = String(c.email || "").trim();
  const miss = [];
  if (name.length < 2) miss.push("your name");
  if (!(phone.length === 10 || (phone.length === 11 && phone[0] === "1"))) miss.push("a 10-digit phone number");
  if (email && !/^[^\s@]+@[^\s@]+\.[a-z]{2,}$/i.test(email)) miss.push("a valid email");
  if (!email && !phone) miss.push("an email or phone");
  return miss.length ? "Almost done! Could you give me " + miss.join(" and ") + " so the office can reach you?" : "";
}
