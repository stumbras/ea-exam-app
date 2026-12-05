var __defProp = Object.defineProperty;
var __name = (target, value) => __defProp(target, "name", { value, configurable: true });

// config.js
var SECURE_UPLOAD_URL = "";
var INVOICE_PAY_URL = "";
var TEXT_NUMBER_DISPLAY = "(720) 432-0981";
var EMAIL = "info@solvinglifellc.com";
var CHECKLISTS = {
  everyone: [
    "Photo ID for you and your spouse, if you file together",
    "Social Security cards or ITIN letters",
    "Dates of birth",
    "Last year's tax return",
    "Bank details for direct deposit (enter these only in the secure upload, never by email or text)",
    "IRS IP PIN and any IRS or state letters"
  ],
  w2: [
    "All Forms W-2, 1099-G and 1099-INT",
    "Children's Social Security numbers and birth dates",
    "Child-care provider name, identification number and amounts paid",
    "Form 1098 for mortgage interest, and property-tax records"
  ],
  self: [
    "Forms 1099-NEC and 1099-K",
    "Income and expense records",
    "Mileage log",
    "Home-office details",
    "Estimated tax payments already made"
  ],
  business: [
    "EIN and formation documents",
    "Profit and loss and balance sheet",
    "Bank and card statements",
    "Payroll reports and Forms 1099 you issued",
    "Records of equipment or other assets you bought"
  ],
  itin: [
    "A valid passport",
    "Visa or entry documents, if you have them",
    "Proof of a foreign address, if you live abroad",
    "The tax return, or the reason a Form W-7 is needed"
  ],
  abroad: [
    "Foreign income statements",
    "A list of days in and out of the United States",
    "Highest balances of foreign accounts, if an FBAR may apply",
    "Records of foreign taxes paid"
  ],
  student: [
    "Forms 1098-T and 1098-E",
    "Scholarship and grant records",
    "Visa type and Form I-20 or DS-2019, if you have one",
    "U.S. entry and travel dates"
  ],
  casino: [
    "All Forms W-2G and 1099-MISC",
    "Casino win/loss statements",
    "Online sportsbook or casino annual statements",
    "Foreign visitors: Form 1042-S, passport, visa or ESTA, and travel dates"
  ],
  invest: [
    "Forms 1099-B, 1099-DA, 1099-DIV and 1099-INT",
    "Year-end brokerage statements",
    "Cost basis that was not reported on a form",
    "Exchange and wallet CSV exports",
    "Last year's return if you have a loss carryover"
  ],
  books: [
    "QuickBooks Online access, if you already have a file",
    "Bank and credit-card statements",
    "Receipts and invoices",
    "Loan statements",
    "Prior financial reports"
  ]
};
var SERVICES = [
  { id: "individual", label: "Individual or family return", price: "$60 single, $80 married filing jointly, or $100 if the return includes children. One state return and e-file are included.", lists: ["everyone", "w2"] },
  { id: "self-employed", label: "Self-employed or gig income (Schedule C)", price: "+$60 added to the individual return. A partnership (Form 1065) or S corporation (Form 1120-S) is $250.", lists: ["everyone", "self"] },
  { id: "investments", label: "Investments, stock sales, or crypto", price: "Stocks, ETFs and funds are +$25. Crypto sales, swaps and staking start at +$50. High-volume day trading starts at $250. A trader tax-status review starts at $150.", lists: ["everyone", "invest"] },
  { id: "rental", label: "Rental property (Schedule E)", price: "+$40 for each rental property, added to the return.", lists: ["everyone", "w2"] },
  { id: "nonresident", label: "Nonresident return (Form 1040-NR)", price: "$170.", lists: ["everyone", "student"] },
  { id: "expat", label: "Expat return", price: "From $200, including the FBAR when one is required.", lists: ["everyone", "abroad"] },
  { id: "business-return", label: "Partnership (1065) or S corporation (1120-S)", price: "$250.", lists: ["business"] },
  { id: "itin", label: "ITIN (Form W-7) with a return we prepare", price: "$150 for the first person. A renewal is $100 per person.", lists: ["itin"] },
  { id: "gambling", label: "Casino or gambling winnings", price: "For a U.S. return, winnings are included in the Form 1040 price, from $60. For a foreign visitor, the treaty review is free, an ITIN is $150, and Form 1040-NR is $170. We confirm the price before work starts.", lists: ["casino"] },
  { id: "irs-letter", label: "IRS notice review", price: "$75 to review the letter and draft a response for you to sign and send.", lists: ["everyone"] },
  { id: "bookkeeping", label: "Monthly bookkeeping", price: "From $150 a month. Bookkeeping with payroll starts at $250 a month. Form 1099-NEC filing is $15 per contractor.", lists: ["books"] },
  { id: "cleanup", label: "Bookkeeping cleanup", price: "$40 an hour. QuickBooks Online setup is $150.", lists: ["books"] },
  { id: "other", label: "Something else", price: "We confirm the price in writing before any work starts.", lists: ["everyone"] }
];
var STATES = [
  "AL",
  "AK",
  "AZ",
  "AR",
  "CA",
  "CO",
  "CT",
  "DE",
  "DC",
  "FL",
  "GA",
  "HI",
  "ID",
  "IL",
  "IN",
  "IA",
  "KS",
  "KY",
  "LA",
  "ME",
  "MD",
  "MA",
  "MI",
  "MN",
  "MS",
  "MO",
  "MT",
  "NE",
  "NV",
  "NH",
  "NJ",
  "NM",
  "NY",
  "NC",
  "ND",
  "OH",
  "OK",
  "OR",
  "PA",
  "RI",
  "SC",
  "SD",
  "TN",
  "TX",
  "UT",
  "VT",
  "VA",
  "WA",
  "WV",
  "WI",
  "WY",
  "Outside the US"
];

// worker.js
var SECURITY = {
  "strict-transport-security": "max-age=31536000; includeSubDomains",
  "x-content-type-options": "nosniff",
  "referrer-policy": "strict-origin-when-cross-origin",
  "content-security-policy": "frame-ancestors 'none'",
  "x-frame-options": "DENY",
  "permissions-policy": "camera=(), microphone=(), geolocation=()"
};
var SERVICE_BY_ID = Object.fromEntries(SERVICES.map((s) => [s.id, s]));
var GONE_DEMOS = /* @__PURE__ */ new Set([
  "/product-page/compact-bluetooth-speaker-1",
  "/product-page/sculpted-candle-1"
]);
var schemaReady = null;
var worker_default = {
  async fetch(req, env) {
    const url = new URL(req.url);
    if (url.pathname === "/api/intake") return intake(req, env);
    if (url.pathname === "/api/waitlist") return waitlist(req, env);
    if (url.pathname === "/api/partner") return partnerLead(req, env);
    if (url.pathname.startsWith("/media/")) return media(req, env);
    if (url.pathname.startsWith("/product-page/")) return productPage(req, env, url.pathname);
    if (url.pathname.startsWith("/profile/")) return gone();
    return env.ASSETS.fetch(req);
  }
};
function httpsUrl(value) {
  const v = String(value || "").trim();
  if (!v) return "";
  try {
    const u = new URL(v);
    return u.protocol === "https:" ? u.toString() : "";
  } catch {
    return "";
  }
}
__name(httpsUrl, "httpsUrl");
function siteConfig(env) {
  return {
    upload: httpsUrl(env.SECURE_UPLOAD_URL || SECURE_UPLOAD_URL),
    pay: httpsUrl(env.INVOICE_PAY_URL || INVOICE_PAY_URL),
    from: String(env.MAIL_FROM || "Solving Life LLC <info@solvinglifewith.com>").replace(/[\r\n]/g, ""),
    notify: String(env.NOTIFY_EMAIL || EMAIL).trim(),
    text: TEXT_NUMBER_DISPLAY
  };
}
__name(siteConfig, "siteConfig");
async function ensureSchema(env) {
  if (!env.DB) return;
  if (!schemaReady) {
    schemaReady = env.DB.batch([
      env.DB.prepare(`CREATE TABLE IF NOT EXISTS intakes (
        id TEXT PRIMARY KEY,
        created_at TEXT NOT NULL,
        kind TEXT NOT NULL,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        mobile TEXT,
        state TEXT,
        service TEXT,
        price_shown TEXT,
        situation TEXT,
        contact_pref TEXT,
        request_call INTEGER NOT NULL DEFAULT 0,
        source_path TEXT,
        ip_hash TEXT,
        email_client TEXT,
        email_notify TEXT
      )`),
      env.DB.prepare("CREATE INDEX IF NOT EXISTS idx_intakes_ip ON intakes (ip_hash, created_at)"),
      env.DB.prepare("CREATE INDEX IF NOT EXISTS idx_intakes_email ON intakes (email, created_at)"),
      env.DB.prepare(`CREATE TABLE IF NOT EXISTS partner_leads (
        id TEXT PRIMARY KEY, created_at TEXT NOT NULL, name TEXT NOT NULL, business TEXT,
        email TEXT NOT NULL, phone TEXT, city TEXT, state TEXT, has_ptin TEXT, has_efin TEXT,
        preparers TEXT, heard TEXT, message TEXT, agree INTEGER NOT NULL DEFAULT 0,
        review_flag INTEGER NOT NULL DEFAULT 0, ip_hash TEXT, email_notify TEXT
      )`),
      env.DB.prepare("CREATE INDEX IF NOT EXISTS idx_partner_email ON partner_leads (email, created_at)"),
      env.DB.prepare(`CREATE TABLE IF NOT EXISTS waitlist (
        id TEXT PRIMARY KEY, created_at TEXT NOT NULL, email TEXT NOT NULL,
        service TEXT NOT NULL, source_path TEXT, ip_hash TEXT, email_notify TEXT
      )`),
      env.DB.prepare("CREATE INDEX IF NOT EXISTS idx_waitlist_email ON waitlist (email, created_at)")
    ]).catch((err) => {
      schemaReady = null;
      throw err;
    });
  }
  await schemaReady;
}
__name(ensureSchema, "ensureSchema");
function gone() {
  return new Response("This page is gone.\n", {
    status: 410,
    headers: { ...SECURITY, "content-type": "text/plain; charset=utf-8", "cache-control": "no-store" }
  });
}
__name(gone, "gone");
async function productPage(req, env, pathname) {
  const path = pathname.replace(/\/+$/, "").replace(/\.html$/, "") || "/";
  if (GONE_DEMOS.has(path)) return gone();
  return env.ASSETS.fetch(req);
}
__name(productPage, "productPage");
var RESTRICTED_STATES = /* @__PURE__ */ new Set(["AR", "CT", "IL", "ME", "MD", "NY"]);
var PTIN_OK = /* @__PURE__ */ new Set(["yes", "applying", "not_yet"]);
var EFIN_OK = /* @__PURE__ */ new Set(["yes", "applied", "not_yet"]);
async function partnerLead(req, env) {
  if (req.method !== "POST") return html("Join the founding-partner list", '<p>Use the form on the <a href="/partners">partners page</a>.</p>', 405);
  const host = new URL(req.url).host;
  const origin = req.headers.get("origin");
  if (origin) {
    try {
      if (new URL(origin).host !== host) return html("Could not send", "<p>Open the form on this site and try again.</p>", 403);
    } catch {
      return html("Could not send", "<p>Open the form on this site and try again.</p>", 403);
    }
  }
  let form;
  try {
    form = await req.formData();
  } catch {
    return html("Could not read the form", "<p>Please try again.</p>", 400);
  }
  const trap = String(form.get("company_website") || "").trim();
  const started = Number(form.get("started") || 0);
  if (trap || started && Date.now() - started < 1500) {
    return html("Thanks. We got your note and will be in touch by email.", "<p>Thanks. We got your note and will be in touch by email.</p>", 200);
  }
  const name = clean(form.get("name"), 120);
  const business = clean(form.get("business"), 160);
  const email = String(form.get("email") || "").trim().toLowerCase().slice(0, 190);
  const phone = clean(form.get("phone"), 40);
  const city = clean(form.get("city"), 80);
  const state = String(form.get("state") || "").trim();
  const hasPtin = String(form.get("has_ptin") || "");
  const hasEfin = String(form.get("has_efin") || "");
  const preparers = clean(form.get("preparers"), 20);
  const heard = clean(form.get("heard"), 160);
  const message = clean(form.get("message"), 2e3);
  const agree = form.get("agree") === "yes" ? 1 : 0;
  const errors = [];
  if (name.length < 2) errors.push("Enter your name.");
  if (business.length < 2) errors.push("Enter the office or business name.");
  if (!/^[^\s@]{1,64}@[^\s@]{1,190}\.[a-z]{2,}$/i.test(email)) errors.push("Enter a valid email address.");
  if (phone && phone.replace(/\D/g, "").length < 10) errors.push("Check the phone number.");
  if (!STATES.includes(state) || state === "Outside the US") errors.push("Choose a state.");
  if (!PTIN_OK.has(hasPtin)) errors.push("Say whether you have a PTIN.");
  if (!EFIN_OK.has(hasEfin)) errors.push("Say whether you have an EFIN.");
  if (!agree) errors.push("Agree to be contacted by email.");
  if (/\b\d{3}-?\d{2}-?\d{4}\b/.test(message)) errors.push("Do not include a Social Security number or an EFIN.");
  if (errors.length) return html("Please check the form", `<ul>${errors.map((e) => `<li>${esc(e)}</li>`).join("")}</ul><p><a href="/partners#join">Back to the form</a></p>`, 400);
  const siteKey = String(env.TURNSTILE_SITE_KEY || "").trim();
  const secret = String(env.TURNSTILE_SECRET_KEY || "").trim();
  if (siteKey || secret) {
    if (!siteKey || !secret) return html("Form protection is not finished", `<p><a href="mailto:info@solvinglifewith.com?subject=Founding%20partner">Email info@solvinglifewith.com</a></p>`, 503);
    if (!await verifyTurnstile(secret, String(form.get("cf-turnstile-response") || ""), req.headers.get("cf-connecting-ip") || "")) {
      return html("Please confirm you are a person", "<p>The check did not pass. Try the form again.</p>", 400);
    }
  }
  if (!env.DB) return html("The form is not ready yet", `<p><a href="mailto:info@solvinglifewith.com?subject=Founding%20partner">Email info@solvinglifewith.com</a></p>`, 503);
  const ipHash = await hashIp(req.headers.get("cf-connecting-ip") || "unknown", env.RATE_SALT || "solvinglifellc-intake");
  await ensureSchema(env);
  const dayAgo = new Date(Date.now() - 864e5).toISOString();
  const n = await env.DB.prepare("SELECT COUNT(*) AS n FROM partner_leads WHERE email = ? AND created_at > ?").bind(email, dayAgo).first();
  if (n && n.n >= 4) return html("Please wait", "<p>We already have a recent note from this email.</p>", 429);
  const id = crypto.randomUUID();
  const created = (/* @__PURE__ */ new Date()).toISOString();
  const review = RESTRICTED_STATES.has(state) ? 1 : 0;
  const row = { id, created_at: created, name, business, email, phone, city, state, has_ptin: hasPtin, has_efin: hasEfin, preparers, heard, message, agree, review_flag: review };
  await env.DB.prepare(`INSERT INTO partner_leads (id, created_at, name, business, email, phone, city, state, has_ptin, has_efin, preparers, heard, message, agree, review_flag, ip_hash, email_notify)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`).bind(
    id,
    created,
    name,
    business,
    email,
    phone,
    city,
    state,
    hasPtin,
    hasEfin,
    preparers,
    heard,
    message,
    agree,
    review,
    ipHash,
    "pending"
  ).run();
  let status = "skipped";
  const notify = "info@solvinglifewith.com";
  const subject = (review ? "[Review: restricted state] " : "") + `Partner lead: ${business} \u2014 ${name}`;
  const text = ["New founding-partner form.", "", ...Object.entries(row).map(([k, v]) => k + ": " + v)].join("\n");
  if (env.RESEND_API_KEY) {
    const cfg = siteConfig(env);
    const mail = await sendMail(env, { ...cfg, notify }, notify, subject, text);
    status = mail.ok ? "sent" : "failed";
  }
  const hook = String(env.PARTNER_SHEET_WEBHOOK_URL || "");
  if (hook.startsWith("https://")) {
    await fetch(hook, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify(row) }).catch(() => null);
  }
  await env.DB.prepare("UPDATE partner_leads SET email_notify = ? WHERE id = ?").bind(status, id).run();
  return html("Thanks. We got your note and will be in touch by email.", `<p>Thanks. We got your note and will be in touch by email.</p><p>Prefer email? <a href="mailto:info@solvinglifewith.com?subject=Founding%20partner">info@solvinglifewith.com</a></p>`, 200);
}
__name(partnerLead, "partnerLead");
async function waitlist(req, env) {
  if (req.method !== "POST") return html("Email list", "<p>Use the form on the site.</p>", 405);
  const host = new URL(req.url).host;
  const origin = req.headers.get("origin");
  if (origin) {
    try {
      if (new URL(origin).host !== host) return html("Could not send", "<p>Open the form on this site and try again.</p>", 403);
    } catch {
      return html("Could not send", "<p>Open the form on this site and try again.</p>", 403);
    }
  }
  let form;
  try {
    form = await req.formData();
  } catch {
    return html("Could not read the form", "<p>Please try again.</p>", 400);
  }
  const trap = String(form.get("company_website") || "").trim();
  const started = Number(form.get("started") || 0);
  if (trap || started && Date.now() - started < 1500) {
    return html("You're on the list", "<p>Thanks. We'll email you.</p>", 200);
  }
  const email = String(form.get("email") || "").trim().toLowerCase().slice(0, 190);
  const service = clean(form.get("service"), 40);
  const source = clean(form.get("page"), 80);
  const allowed = /* @__PURE__ */ new Set(["itin", "checklist-2027"]);
  const errors = [];
  if (!/^[^\s@]{1,64}@[^\s@]{1,190}\.[a-z]{2,}$/i.test(email)) errors.push("Enter a valid email address.");
  if (!allowed.has(service)) errors.push("Choose a list.");
  if (errors.length) return html("Please check the form", `<ul>${errors.map((e) => `<li>${esc(e)}</li>`).join("")}</ul><p><a href="/">Back</a></p>`, 400);
  const siteKey = String(env.TURNSTILE_SITE_KEY || "").trim();
  const secret = String(env.TURNSTILE_SECRET_KEY || "").trim();
  if (siteKey || secret) {
    if (!siteKey || !secret) return html("Form protection is not finished", `<p><a href="mailto:${esc(EMAIL)}">${esc(EMAIL)}</a></p>`, 503);
    if (!await verifyTurnstile(secret, String(form.get("cf-turnstile-response") || ""), req.headers.get("cf-connecting-ip") || "")) {
      return html("Please confirm you are a person", "<p>The check did not pass. Try the form again.</p>", 400);
    }
  }
  if (!env.DB) return html("The form is not ready yet", `<p><a href="mailto:${esc(EMAIL)}">Email ${esc(EMAIL)}</a></p>`, 503);
  const ipHash = await hashIp(req.headers.get("cf-connecting-ip") || "unknown", env.RATE_SALT || "solvinglifellc-intake");
  await ensureSchema(env);
  const dayAgo = new Date(Date.now() - 864e5).toISOString();
  const n = await env.DB.prepare("SELECT COUNT(*) AS n FROM waitlist WHERE email = ? AND service = ? AND created_at > ?").bind(email, service, dayAgo).first();
  if (n && n.n >= 3) return html("You're already on the list", "<p>We already have this email for that note.</p>", 200);
  const id = crypto.randomUUID();
  const created = (/* @__PURE__ */ new Date()).toISOString();
  await env.DB.prepare("INSERT INTO waitlist (id, created_at, email, service, source_path, ip_hash, email_notify) VALUES (?, ?, ?, ?, ?, ?, ?)").bind(id, created, email, service, source, ipHash, "pending").run();
  let status = "skipped";
  if (env.RESEND_API_KEY) {
    const cfg = siteConfig(env);
    const subject = service === "itin" ? "ITIN waitlist" : "2027 tax checklist request";
    const mail = await sendMail(env, cfg, cfg.notify, `${subject}: ${email}`, `Id: ${id}
Email: ${email}
Service: ${service}
Page: ${source}
`);
    status = mail.ok ? "sent" : "failed";
    if (service === "checklist-2027") {
      await sendMail(env, cfg, email, "Your 2027 tax document checklist \u2014 Solving Life LLC", [
        "Here is the checklist from Solving Life LLC.",
        "",
        "Everyone: photo ID, Social Security cards or ITIN letters, dates of birth, last year's return, bank details entered only in the secure upload, IRS IP PIN and letters.",
        "W-2 and families: W-2s, 1099-G, 1099-INT, children's information, child-care amounts, Form 1098.",
        "Self-employed: 1099-NEC, 1099-K, income and expenses, mileage, home office, estimated payments.",
        "",
        "The full lists are on https://www.solvinglifellc.com/what-to-bring",
        "This is general information, not tax or legal advice.",
        "We answer 7 days a week, 5 AM to 11 PM Mountain."
      ].join("\n"));
    }
  }
  await env.DB.prepare("UPDATE waitlist SET email_notify = ? WHERE id = ?").bind(status, id).run();
  if (service === "itin") {
    return html("You're on the list", "<p>Thanks. We'll email you when ITIN service opens. Please don't send a passport or a Social Security number.</p>", 200);
  }
  return html("Checklist sent", `<p>Thanks. The 2027 document checklist is on <a href="/what-to-bring">What to bring</a>. If email is turned on, a copy is on its way.</p>`, 200);
}
__name(waitlist, "waitlist");
async function intake(req, env) {
  if (req.method !== "POST") return html("Start your return", '<p>Send the form from the <a href="/get-started">start page</a>.</p>', 405);
  const len = Number(req.headers.get("content-length") || 0);
  if (len > 2e4) return html("That message is too long", "<p>Please shorten it, or text us.</p>", 413);
  const host = new URL(req.url).host;
  const origin = req.headers.get("origin");
  if (origin) {
    try {
      if (new URL(origin).host !== host) return html("Could not send", "<p>Open the form on this site and try again.</p>", 403);
    } catch {
      return html("Could not send", "<p>Open the form on this site and try again.</p>", 403);
    }
  }
  let form;
  try {
    form = await req.formData();
  } catch {
    return html("Could not read the form", "<p>Please try again.</p>", 400);
  }
  const trap = String(form.get("company_website") || "").trim();
  const started = Number(form.get("started") || 0);
  if (trap || started && Date.now() - started < 1500) {
    return html("Request received", "<p>Thank you. If we need anything else we will reply by text or email.</p>", 200);
  }
  const kindRaw = String(form.get("kind") || "");
  const kind = kindRaw === "contact" ? "contact" : kindRaw === "inquiry" ? "inquiry" : "intake";
  const name = clean(form.get("name"), 120);
  const email = String(form.get("email") || "").trim().toLowerCase().slice(0, 190);
  const mobile = clean(form.get("mobile"), 40);
  const state = String(form.get("state") || "").trim();
  const serviceId = String(form.get("service") || "").trim();
  const situation = clean(form.get("situation") || form.get("message"), 2e3);
  const pref = form.get("contact_pref") === "email" ? "email" : "text";
  const requestCall = form.get("request_call") === "yes" ? 1 : 0;
  const source = clean(form.get("page"), 80);
  const errors = [];
  if (name.length < 2) errors.push("Enter your name.");
  if (!/^[^\s@]{1,64}@[^\s@]{1,190}\.[a-z]{2,}$/i.test(email)) errors.push("Enter a valid email address.");
  if (kind === "intake") {
    if (!SERVICE_BY_ID[serviceId]) errors.push("Choose a service.");
    if (!STATES.includes(state)) errors.push("Choose a state.");
    if (mobile.replace(/\D/g, "").length < 10) errors.push("Enter a mobile number we can text.");
    if (situation.length < 10) errors.push("Tell us a bit about your situation (at least a sentence).");
  } else if (kind === "inquiry") {
    if (!SERVICE_BY_ID[serviceId]) errors.push("Choose a service.");
    if (situation.length < 5) errors.push("Enter a message.");
    if (mobile && mobile.replace(/\D/g, "").length < 10) errors.push("Check the phone number.");
  } else if (situation.length < 5) {
    errors.push("Enter a message.");
  }
  if (/\b\d{3}-?\d{2}-?\d{4}\b/.test(situation) || /\b\d{3}-?\d{2}-?\d{4}\b/.test(name)) {
    errors.push("Do not include a Social Security number. Send that only through the secure upload link we send you.");
  }
  if (errors.length) {
    return html("Please check the form", `<ul>${errors.map((e) => `<li>${esc(e)}</li>`).join("")}</ul><p><a href="${kind === "contact" ? "/contact" : "/get-started"}">Back to the form</a></p>`, 400);
  }
  const siteKey = String(env.TURNSTILE_SITE_KEY || "").trim();
  const secret = String(env.TURNSTILE_SECRET_KEY || "").trim();
  if (siteKey || secret) {
    if (!siteKey || !secret) return html("Form protection is not finished", "<p>Text or email us and we will take your request directly.</p>", 503);
    const token = String(form.get("cf-turnstile-response") || "");
    const ok = await verifyTurnstile(secret, token, req.headers.get("cf-connecting-ip") || "");
    if (!ok) return html("Please confirm you are a person", `<p>The check did not pass. Try the form again, or text ${esc(TEXT_NUMBER_DISPLAY)}.</p>`, 400);
  }
  if (!env.DB) {
    return html("The form is not ready yet", mailtoFallback(kind, name, email, mobile, situation), 503);
  }
  const ipHash = await hashIp(req.headers.get("cf-connecting-ip") || "unknown", env.RATE_SALT || "solvinglifellc-intake");
  try {
    await ensureSchema(env);
    const hourAgo = new Date(Date.now() - 36e5).toISOString();
    const dayAgo = new Date(Date.now() - 864e5).toISOString();
    const ipHour = await env.DB.prepare("SELECT COUNT(*) AS n FROM intakes WHERE ip_hash = ? AND created_at > ?").bind(ipHash, hourAgo).first();
    const emailDay = await env.DB.prepare("SELECT COUNT(*) AS n FROM intakes WHERE email = ? AND created_at > ?").bind(email, dayAgo).first();
    if (ipHour && ipHour.n >= 5 || emailDay && emailDay.n >= 6) {
      return html("Please wait and try again", `<p>We already have a recent message from you. Text ${esc(TEXT_NUMBER_DISPLAY)} or email ${esc(EMAIL)} if it is urgent.</p>`, 429);
    }
  } catch (err) {
    return html("We could not save that", `<p>Please text ${esc(TEXT_NUMBER_DISPLAY)} or email ${esc(EMAIL)}. We did not store this submission.</p>`, 500);
  }
  const service = SERVICE_BY_ID[serviceId] || null;
  const cfg = siteConfig(env);
  const id = crypto.randomUUID();
  const created = (/* @__PURE__ */ new Date()).toISOString();
  const price = service ? service.price : "";
  let clientStatus = "skipped";
  let notifyStatus = "skipped";
  try {
    await env.DB.prepare(`INSERT INTO intakes (id, created_at, kind, name, email, mobile, state, service, price_shown, situation, contact_pref, request_call, source_path, ip_hash, email_client, email_notify)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`).bind(
      id,
      created,
      kind,
      name,
      email,
      mobile,
      state || "",
      serviceId,
      price,
      situation,
      pref,
      requestCall,
      source,
      ipHash,
      "pending",
      "pending"
    ).run();
  } catch {
    return html("We could not save that", `<p>Please text ${esc(TEXT_NUMBER_DISPLAY)} or email ${esc(EMAIL)}.</p>`, 500);
  }
  const checklist = checklistFor(service);
  if (env.RESEND_API_KEY) {
    const clientMail = await sendMail(env, cfg, email, clientSubject(kind, service), clientBody({ name, kind, service, price, checklist, pref, requestCall, cfg }));
    clientStatus = clientMail.ok ? "sent" : "failed";
    const notifyMail = await sendMail(env, cfg, cfg.notify, `New ${kind}: ${service ? service.label : "message"} \u2014 ${name}`, notifyBody({ id, name, email, mobile, state, service, price, situation, pref, requestCall, source }));
    notifyStatus = notifyMail.ok ? "sent" : "failed";
    await env.DB.prepare("UPDATE intakes SET email_client = ?, email_notify = ? WHERE id = ?").bind(clientStatus, notifyStatus, id).run();
  } else {
    await env.DB.prepare("UPDATE intakes SET email_client = ?, email_notify = ? WHERE id = ?").bind("skipped", "skipped", id).run();
  }
  return html("Request received", thankYou({ name, kind, service, price, checklist, pref, requestCall, cfg, clientStatus }), 200);
}
__name(intake, "intake");
function checklistFor(service) {
  if (!service) return CHECKLISTS.everyone;
  const items = [];
  for (const key of service.lists || []) items.push(...CHECKLISTS[key] || []);
  return items;
}
__name(checklistFor, "checklistFor");
function clientSubject(kind, service) {
  if (kind === "contact") return "We received your message \u2014 Solving Life LLC";
  return `Next step for your ${service ? service.label.toLowerCase() : "request"} \u2014 Solving Life LLC`;
}
__name(clientSubject, "clientSubject");
function clientBody({ name, kind, service, price, checklist, pref, requestCall, cfg }) {
  const lines = [
    `Hello ${name},`,
    "",
    kind === "contact" ? "We received your message to Solving Life LLC. We reply by text or email." : "We received your request to start with Solving Life LLC. This is an automatic reply so you have the next steps right away.",
    ""
  ];
  if (service) {
    lines.push(`Service: ${service.label}`, `Posted price: ${price}`, "Itemized deductions are +$20. Each extra state return is +$20. You get the full price in writing before we start.", "");
  }
  lines.push(pref === "email" ? "You asked us to reply by email." : "You asked us to reply by text.", "");
  if (requestCall) lines.push("You asked for a phone call. We will use that only because you checked the box. Most of the work still happens by text and email.", "");
  if (kind === "intake") {
    lines.push("Documents to gather (send only what applies to you):", ...checklist.map((item) => `- ${item}`), "");
    lines.push(
      "What happens next:",
      "1. We answer 7 days a week, 5 AM to 11 PM Mountain. There is no promised reply time.",
      "2. You get the price in writing before any work starts.",
      cfg.upload ? `3. Upload documents only at this secure page: ${cfg.upload}` : "3. We will send a secure upload link. Do not email or text Social Security numbers, bank details, or tax documents.",
      "4. We prepare the work and go through it with you by text or email.",
      cfg.pay ? `5. You pay the invoice here before we e-file: ${cfg.pay}` : "5. We text or email a QuickBooks payment link. You pay that invoice before we e-file. We do not take our fee out of your refund.",
      ""
    );
  }
  lines.push(
    "This message is general information about our process, not tax or legal advice.",
    "",
    `Solving Life LLC`,
    `${cfg.text} (text)`,
    EMAIL,
    "6350 Quitman Ct, Arvada, CO 80003",
    "We answer 7 days a week, 5 AM to 11 PM Mountain."
  );
  return lines.join("\n");
}
__name(clientBody, "clientBody");
function notifyBody(row) {
  return [
    "New website form submission.",
    "",
    `Id: ${row.id}`,
    `Name: ${row.name}`,
    `Email: ${row.email}`,
    `Mobile: ${row.mobile || ""}`,
    `State: ${row.state || ""}`,
    `Service: ${row.service ? row.service.label : ""}`,
    `Price shown: ${row.price || ""}`,
    `Preferred contact: ${row.pref}`,
    `Requested a call: ${row.requestCall ? "YES" : "no"}`,
    `Page: ${row.source || ""}`,
    "",
    "Situation:",
    row.situation,
    "",
    "Do not ask the client to email Social Security numbers or documents."
  ].join("\n");
}
__name(notifyBody, "notifyBody");
function thankYou({ name, kind, service, price, checklist, pref, requestCall, cfg, clientStatus }) {
  const mailNote = clientStatus === "sent" ? "We also emailed you the same checklist and next steps." : clientStatus === "failed" ? "We saved your request, but the confirmation email did not send. The checklist is below, and we still have your message." : "We saved your request. Confirmation email is not turned on yet, so keep the checklist below. We still have your message.";
  const items = checklist.map((item) => `<li>${esc(item)}</li>`).join("");
  return `<p>Thank you, ${esc(name)}. ${esc(mailNote)}</p>
  ${service ? `<p><b>${esc(service.label)}</b><br>${esc(price)}</p>` : ""}
  <p>We will reply by ${pref === "email" ? "email" : "text"}${requestCall ? ", and you asked for a call" : ""}.</p>
  ${kind === "intake" ? `<h2>Documents to gather</h2><ul>${items}</ul>
  <p>${cfg.upload ? `Upload documents only on the <a href="${esc(cfg.upload)}">secure upload page</a>.` : "We will send a secure upload link. Do not email or text Social Security numbers, bank details, or tax documents."}</p>
  <p>${cfg.pay ? `When the invoice is ready, pay it on the <a href="${esc(cfg.pay)}">payment page</a>.` : "We will text or email a QuickBooks payment link. You pay before we e-file. We do not take our fee out of your refund."}</p>` : ""}
  <p><a href="/">Back to the home page</a></p>`;
}
__name(thankYou, "thankYou");
function mailtoFallback(kind, name, email, mobile, situation) {
  const subject = encodeURIComponent(kind === "contact" ? "Website message" : "Start my return");
  const body = encodeURIComponent(`Name: ${name}
Email: ${email}
Mobile: ${mobile}

${situation}
`);
  return `<p>The form store is not connected yet. Your answers were not saved on the server.</p>
  <p><a href="mailto:${esc(EMAIL)}?subject=${subject}&amp;body=${body}">Email this request to ${esc(EMAIL)}</a> or text ${esc(TEXT_NUMBER_DISPLAY)}.</p>
  <p>Do not include a Social Security number or documents in that email.</p>`;
}
__name(mailtoFallback, "mailtoFallback");
async function sendMail(env, cfg, to, subject, text) {
  try {
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: { authorization: "Bearer " + env.RESEND_API_KEY, "content-type": "application/json" },
      body: JSON.stringify({
        from: cfg.from,
        to: [to],
        reply_to: cfg.notify,
        subject: subject.replace(/[\r\n]/g, " "),
        text
      })
    });
    if (res.ok) return { ok: true };
    return { ok: false };
  } catch {
    return { ok: false };
  }
}
__name(sendMail, "sendMail");
async function verifyTurnstile(secret, token, ip) {
  if (!token) return false;
  const body = new URLSearchParams({ secret, response: token });
  if (ip) body.set("remoteip", ip);
  try {
    const res = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", { method: "POST", body });
    const data = await res.json();
    return !!data.success;
  } catch {
    return false;
  }
}
__name(verifyTurnstile, "verifyTurnstile");
async function hashIp(ip, salt) {
  const buf = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(salt + "|" + ip));
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, "0")).join("").slice(0, 32);
}
__name(hashIp, "hashIp");
function clean(value, max) {
  return String(value || "").replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F]/g, "").trim().slice(0, max);
}
__name(clean, "clean");
function esc(s) {
  return String(s || "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
}
__name(esc, "esc");
function html(title, body, status) {
  return new Response(`<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>${esc(title)} | Solving Life LLC</title><link rel="stylesheet" href="/style.css"></head><body><main class="page"><h1>${esc(title)}</h1>${body}<p class="muted">General information, not tax or legal advice.</p></main></body></html>`, {
    status,
    headers: { ...SECURITY, "content-type": "text/html; charset=utf-8", "cache-control": "no-store" }
  });
}
__name(html, "html");
async function media(req, env) {
  const range = req.headers.get("Range");
  const res = await env.ASSETS.fetch(new Request(req.url, { method: "GET" }));
  if (res.status !== 200) return res;
  const h = new Headers(res.headers);
  for (const [k, v] of Object.entries(SECURITY)) h.set(k, v);
  h.set("Accept-Ranges", "bytes");
  h.set("Access-Control-Allow-Origin", "*");
  const size = +h.get("Content-Length") || 0;
  if (req.method === "HEAD") return new Response(null, { status: 200, headers: h });
  const m = range && /^bytes=(\d*)-(\d*)$/.exec(range.trim());
  if (!m || m[1] === "" && m[2] === "") return new Response(res.body, { status: 200, headers: h });
  const buf = await res.arrayBuffer(), total = buf.byteLength || size;
  let start, end;
  if (m[1] === "") {
    const n = Math.min(+m[2], total);
    start = total - n;
    end = total - 1;
  } else {
    start = +m[1];
    end = m[2] === "" ? total - 1 : Math.min(+m[2], total - 1);
  }
  if (start >= total || start > end) return new Response(null, { status: 416, headers: { "Content-Range": "bytes */" + total, "Accept-Ranges": "bytes" } });
  h.set("Content-Range", "bytes " + start + "-" + end + "/" + total);
  h.set("Content-Length", String(end - start + 1));
  return new Response(buf.slice(start, end + 1), { status: 206, headers: h });
}
__name(media, "media");

// ../../../../home/ubuntu/.npm/_npx/32026684e21afda6/node_modules/wrangler/templates/middleware/middleware-ensure-req-body-drained.ts
var drainBody = /* @__PURE__ */ __name(async (request, env, _ctx, middlewareCtx) => {
  try {
    return await middlewareCtx.next(request, env);
  } finally {
    try {
      if (request.body !== null && !request.bodyUsed) {
        const reader = request.body.getReader();
        while (!(await reader.read()).done) {
        }
      }
    } catch (e) {
      console.error("Failed to drain the unused request body.", e);
    }
  }
}, "drainBody");
var middleware_ensure_req_body_drained_default = drainBody;

// ../../../../home/ubuntu/.npm/_npx/32026684e21afda6/node_modules/wrangler/templates/middleware/middleware-miniflare3-json-error.ts
function reduceError(e) {
  return {
    name: e?.name,
    message: e?.message ?? String(e),
    stack: e?.stack,
    cause: e?.cause === void 0 ? void 0 : reduceError(e.cause)
  };
}
__name(reduceError, "reduceError");
var jsonError = /* @__PURE__ */ __name(async (request, env, _ctx, middlewareCtx) => {
  try {
    return await middlewareCtx.next(request, env);
  } catch (e) {
    const error = reduceError(e);
    const body = JSON.stringify(error);
    const headers = {
      "Content-Type": "application/json",
      "MF-Experimental-Error-Stack": "true"
    };
    const encoded = encodeURIComponent(body);
    if (encoded.length <= 8192) {
      headers["MF-Experimental-Error-Stack-Payload"] = encoded;
    }
    return new Response(body, { status: 500, headers });
  }
}, "jsonError");
var middleware_miniflare3_json_error_default = jsonError;

// .wrangler/tmp/bundle-WnV2TT/middleware-insertion-facade.js
var __INTERNAL_WRANGLER_MIDDLEWARE__ = [
  middleware_ensure_req_body_drained_default,
  middleware_miniflare3_json_error_default
];
var middleware_insertion_facade_default = worker_default;

// ../../../../home/ubuntu/.npm/_npx/32026684e21afda6/node_modules/wrangler/templates/middleware/common.ts
var __facade_middleware__ = [];
function __facade_register__(...args) {
  __facade_middleware__.push(...args.flat());
}
__name(__facade_register__, "__facade_register__");
function __facade_invokeChain__(request, env, ctx, dispatch, middlewareChain) {
  const [head, ...tail] = middlewareChain;
  const middlewareCtx = {
    dispatch,
    next(newRequest, newEnv) {
      return __facade_invokeChain__(newRequest, newEnv, ctx, dispatch, tail);
    }
  };
  return head(request, env, ctx, middlewareCtx);
}
__name(__facade_invokeChain__, "__facade_invokeChain__");
function __facade_invoke__(request, env, ctx, dispatch, finalMiddleware) {
  return __facade_invokeChain__(request, env, ctx, dispatch, [
    ...__facade_middleware__,
    finalMiddleware
  ]);
}
__name(__facade_invoke__, "__facade_invoke__");

// .wrangler/tmp/bundle-WnV2TT/middleware-loader.entry.ts
var __Facade_ScheduledController__ = class ___Facade_ScheduledController__ {
  constructor(scheduledTime, cron, noRetry) {
    this.scheduledTime = scheduledTime;
    this.cron = cron;
    this.#noRetry = noRetry;
  }
  scheduledTime;
  cron;
  static {
    __name(this, "__Facade_ScheduledController__");
  }
  #noRetry;
  noRetry() {
    if (!(this instanceof ___Facade_ScheduledController__)) {
      throw new TypeError("Illegal invocation");
    }
    this.#noRetry();
  }
};
function wrapExportedHandler(worker) {
  if (__INTERNAL_WRANGLER_MIDDLEWARE__ === void 0 || __INTERNAL_WRANGLER_MIDDLEWARE__.length === 0) {
    return worker;
  }
  for (const middleware of __INTERNAL_WRANGLER_MIDDLEWARE__) {
    __facade_register__(middleware);
  }
  const fetchDispatcher = /* @__PURE__ */ __name(function(request, env, ctx) {
    if (worker.fetch === void 0) {
      throw new Error("Handler does not export a fetch() function.");
    }
    return worker.fetch(request, env, ctx);
  }, "fetchDispatcher");
  return {
    ...worker,
    fetch(request, env, ctx) {
      const dispatcher = /* @__PURE__ */ __name(function(type, init) {
        if (type === "scheduled" && worker.scheduled !== void 0) {
          const controller = new __Facade_ScheduledController__(
            Date.now(),
            init.cron ?? "",
            () => {
            }
          );
          return worker.scheduled(controller, env, ctx);
        }
      }, "dispatcher");
      return __facade_invoke__(request, env, ctx, dispatcher, fetchDispatcher);
    }
  };
}
__name(wrapExportedHandler, "wrapExportedHandler");
function wrapWorkerEntrypoint(klass) {
  if (__INTERNAL_WRANGLER_MIDDLEWARE__ === void 0 || __INTERNAL_WRANGLER_MIDDLEWARE__.length === 0) {
    return klass;
  }
  for (const middleware of __INTERNAL_WRANGLER_MIDDLEWARE__) {
    __facade_register__(middleware);
  }
  return class extends klass {
    #fetchDispatcher = /* @__PURE__ */ __name((request, env, ctx) => {
      this.env = env;
      this.ctx = ctx;
      if (super.fetch === void 0) {
        throw new Error("Entrypoint class does not define a fetch() function.");
      }
      return super.fetch(request);
    }, "#fetchDispatcher");
    #dispatcher = /* @__PURE__ */ __name((type, init) => {
      if (type === "scheduled" && super.scheduled !== void 0) {
        const controller = new __Facade_ScheduledController__(
          Date.now(),
          init.cron ?? "",
          () => {
          }
        );
        return super.scheduled(controller);
      }
    }, "#dispatcher");
    fetch(request) {
      return __facade_invoke__(
        request,
        this.env,
        this.ctx,
        this.#dispatcher,
        this.#fetchDispatcher
      );
    }
  };
}
__name(wrapWorkerEntrypoint, "wrapWorkerEntrypoint");
var WRAPPED_ENTRY;
if (typeof middleware_insertion_facade_default === "object") {
  WRAPPED_ENTRY = wrapExportedHandler(middleware_insertion_facade_default);
} else if (typeof middleware_insertion_facade_default === "function") {
  WRAPPED_ENTRY = wrapWorkerEntrypoint(middleware_insertion_facade_default);
}
var middleware_loader_entry_default = WRAPPED_ENTRY;
export {
  __INTERNAL_WRANGLER_MIDDLEWARE__,
  middleware_loader_entry_default as default
};
//# sourceMappingURL=worker.js.map
