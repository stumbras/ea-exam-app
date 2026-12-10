// "Ask the tutor" / "Explain my mistake" for the EA (Parts 1-3, current and next window), Series 65 and EDPNA apps.
// Route: POST /api/tutor (Bearer token of the sync sign-in) {exam, question, choices, picked, correct, explanation, ask, part?}
// The model call goes to the HQ worker "sl-board" (it holds the Claude key and its own metered caps in ai.js) through the
// service binding HQ_AI: POST https://sl-board.internal/tx/tutor (HQ trusts the private sl-board.internal host; TUTOR_HOOK optional),
// body {exam, system, prompt, user, team} -> {text, usd} or {error}. No binding: a friendly message.
// Limits (KV binding P of this worker):
//   "tu:<sub>:<YYYY-MM-DD Denver>" = questions used today (expires after 2 days)
//   "tucost:<YYYY-MM Denver>"      = estimated spend this month in micro-dollars (input $1/M tokens, output $5/M tokens)
// Paid users (access "full") get PAID_DAILY a day; free users FREE_DAILY; team accounts are unlimited per user.
// Every call, team included, counts toward the global monthly cap MONTHLY_CAP_USD.

export const PAID_DAILY = 30;
export const FREE_DAILY = 0;
export const MONTHLY_CAP_USD = 30;
export const PRICE_IN = 1, PRICE_OUT = 5; // dollars per million tokens, only to estimate when HQ sends no usd
export const TEAM = ["info@solvinglifewith.com", "linaskerbelis@gmail.com", "info@solvinglifellc.com", "cristyesplanada@gmail.com"];
const EXAMS = ["ea1", "ea2", "ea3", "ea_next", "s65", "edpna", "taxsim", "taxpro"]; // taxsim: Solving Life Tax Pro simulator coach; taxpro: assistant for a real return in pro software
const MAX_OUT = 700;

// Day and month in America/Denver, so the daily limit resets at local midnight.
export function denverDay(now = Date.now()) { return new Intl.DateTimeFormat("en-CA", { timeZone: "America/Denver", year: "numeric", month: "2-digit", day: "2-digit" }).format(new Date(now)); }
export const costMicro = (inTok, outTok) => Math.ceil((+inTok || 0) * PRICE_IN + (+outTok || 0) * PRICE_OUT); // tokens * $/M = micro-dollars
// What one answer cost: HQ's usd when it sends one, else a high estimate (about 3 characters a token in, a full answer out).
export function callMicro(usd, system, prompt) { const n = +usd; return Number.isFinite(n) && n >= 0 ? Math.ceil(n * 1e6) : costMicro(Math.ceil((system.length + prompt.length) / 3), MAX_OUT); }

const EA_PARTS = { 1: "Part 1 (Individuals)", 2: "Part 2 (Businesses)", 3: "Part 3 (Representation, Practices and Procedures)" };
export function systemPrompt(exam, part) {
  if (exam === "taxsim" || exam === "taxpro") return [
    "You are the Solving Life Tax AI coach for tax preparers who use professional tax software (input screens such as Personal Info, Dependent Info, W2, 1099INT, 1099R, Schedule C, Schedule E, 1065 Page 1, 1120S Page 1, 1125-E, Schedule K-1, 1041 Page 1, Schedule L).",
    "Use federal law for tax year 2025, including the 2025 law changes (Schedule 1-A tips, overtime, car loan interest and the senior deduction; $40,000 SALT cap). For Colorado use the DR 0104 rules for 2025 (flat 4.4%).",
    exam === "taxsim" ? "The preparer is practicing on a made-up return in the training simulator. Coach them: point to the screen and field, explain the rule, and say what to check next. Do not just hand over the final numbers when they are learning." :
      "The preparer is working on a real client's return in their pro software. Tell them which screen and field to use, the rule, the documents to ask for, and what to double check. You support the preparer; the preparer makes every final decision and signs the return. When something needs research or professional judgment, say so clearly.",
    "Never ask for or repeat names, SSNs, ITINs, EINs, addresses, birth dates or account numbers. If any appear in the message, ignore them and remind the preparer not to share them.",
    "Name the source for each rule you state (form instructions, publication, IRC section). If you are not sure, say so and write: check the official source.",
    "Write plain text for a phone screen: no markdown, no tables, under 220 words, short steps.",
    "End with one line that starts with \"Source:\"."
  ].join("\n");
  const common = [
    "Answer only with what the official sources say. Name the source and section for every rule you state (for example: Pub. 17, chapter 10; Circular 230 section 10.34; 20 CFR 404.1740).",
    "If you are not sure, or the sources do not settle it, say so plainly and write: check the official source.",
    "Never give tax, legal or investment advice for a real person's situation. If the student asks about their own case, say this is a study tool and they should ask a licensed professional.",
    "The study app's own explanation for the question is given to you as context. Use it, and if it seems to conflict with the official source, say so and tell the student to check the official source.",
    "Write plain text for a phone screen: no markdown, no tables, under 180 words, simple English. When the student picked a wrong answer, first say why that choice is wrong, then why the correct one is right, then give one short memory tip.",
    "End with one line that starts with \"Source:\" and names the publication or regulation and section."
  ];
  let head;
  if (exam === "s65") head = ["You are a tutor for the NASAA Series 65 exam (Uniform Investment Adviser Law Exam).",
    "Official sources: the NASAA Series 65 content outline, the Uniform Securities Act (1956, as amended) and NASAA model rules and statements of policy, the Investment Advisers Act of 1940 and SEC rules."];
  else if (exam === "edpna") head = ["You are a tutor for the SSA EDPNA exam (Eligible for Direct Payment Non-Attorney representatives).",
    "Official sources: 20 CFR Part 404 Subpart R (representation of parties), 20 CFR Part 416 Subpart O, the SSA Program Operations Manual System (POMS) and the Hearings, Appeals and Litigation Law Manual (HALLEX)."];
  else if (exam === "ea_next") head = ["You are a tutor for the IRS Special Enrollment Examination (Enrolled Agent exam)" + (EA_PARTS[part] ? ", " + EA_PARTS[part] : "") + ", NEXT exam window, which tests tax year 2026 law.",
    "Use tax year 2026 law and amounts ONLY. Do not quote tax year 2025 amounts; if the student asks about 2025, say this app section covers tax year 2026 and they should switch the exam year in the app.",
    "Official sources: Internal Revenue Code, Treasury regulations, IRS publications and form instructions for tax year 2026, Rev. Proc. 2025-32 (tax year 2026 inflation adjustments), Circular 230 (31 CFR Part 10)."];
  else head = ["You are a tutor for the IRS Special Enrollment Examination (Enrolled Agent exam), " + (EA_PARTS[exam.slice(2)] || "Parts 1-3") + ", CURRENT exam window (to Feb 28, 2027), which tests tax year 2025 law.",
    "Use tax year 2025 law and amounts ONLY. Do not quote tax year 2026 amounts; if the student asks about 2026, say the next exam window covers tax year 2026 and they can switch the exam year in the app.",
    "Official sources: Internal Revenue Code, Treasury regulations, IRS publications and form instructions for tax year 2025 (for example Pub. 17), Circular 230 (31 CFR Part 10)."];
  return head.concat(common).join("\n");
}

const clip = (v, n) => String(v == null ? "" : v).slice(0, n);
export function userPrompt(b) {
  const ch = Array.isArray(b.choices) ? b.choices.slice(0, 6).map((c, i) => "ABCDEF"[i] + ". " + clip(c, 400)).join("\n") : "";
  const parts = ["Question: " + clip(b.question, 2000)];
  if (ch) parts.push("Choices:\n" + ch);
  if (b.correct) parts.push("Correct answer: " + clip(b.correct, 400));
  if (b.picked) parts.push("Student picked: " + clip(b.picked, 400));
  if (b.explanation) parts.push("The app's explanation: " + clip(b.explanation, 3000));
  parts.push(b.ask ? "Student's question: " + clip(b.ask, 500) : "Explain the student's mistake.");
  return parts.join("\n\n");
}

const R = (ok, status, o) => ({ status, body: { ok, ...o } });

// accessOf(sub) -> {access, email} from the sync worker.
export async function tutor(env, sub, accessOf, body, now = Date.now()) {
  const b = body || {};
  if (!EXAMS.includes(b.exam)) return R(false, 400, { msg: "This study section has no tutor yet." });
  if (!String(b.question || "").trim() && !String(b.ask || "").trim()) return R(false, 400, { msg: "Type a question for the tutor first." });
  if (!env.HQ_AI || typeof env.HQ_AI.fetch !== "function") return R(false, 503, { code: "off", msg: "The tutor is not available yet. Please try again later." });
  const a = await accessOf(sub), email = String(a && a.email || "").toLowerCase(), team = TEAM.includes(email);
  const limit = team ? Infinity : a && a.access === "full" ? PAID_DAILY : FREE_DAILY;
  if (!limit) return R(false, 403, { code: "paid", msg: "The tutor is part of full access. Get full access to ask the tutor and explain your mistakes." });
  const day = denverDay(now), dk = "tu:" + sub + ":" + day, mk = "tucost:" + day.slice(0, 7);
  const used = +(await env.P.get(dk)) || 0;
  if (used >= limit) return R(false, 429, { code: "daily", msg: "You used all " + limit + " tutor questions for today. New questions open at midnight (Mountain time)." });
  const spent = +(await env.P.get(mk)) || 0;
  if (spent >= MONTHLY_CAP_USD * 1e6) return R(false, 429, { code: "cap", msg: "The tutor is resting until next month. Your explanations and practice questions still work." });
  const system = systemPrompt(b.exam, +b.part || 0), prompt = userPrompt(b);
  let r, j;
  try {
    r = await env.HQ_AI.fetch(new Request("https://sl-board.internal/tx/tutor", { method: "POST",
      headers: { "content-type": "application/json", "x-tutor-hook": env.TUTOR_HOOK || "" },
      body: JSON.stringify({ exam: b.exam, system, prompt, user: sub, team }) }));
    j = await r.json().catch(() => ({}));
  } catch (_) { return R(false, 502, { code: "net", msg: "The tutor could not be reached. Try again in a minute." }); }
  if (!r.ok || j.error) return R(false, 502, { code: "hq", msg: "The tutor is busy right now. Try again in a minute." }); // HQ's error text is not shown to users
  const text = String(j.text || "").trim();
  await env.P.put(mk, String(spent + callMicro(j.usd, system, prompt)), { expirationTtl: 40 * 864e5 });
  if (!team) await env.P.put(dk, String(used + 1), { expirationTtl: 2 * 864e5 });
  if (!text) return R(false, 502, { code: "empty", msg: "The tutor had no answer. Try asking another way." });
  return R(true, 200, { text, left: team ? null : limit - used - 1 });
}
