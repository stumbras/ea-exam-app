// Public site settings for solvinglifellc.com. This file is served to the browser and
// bundled into the Worker. Do not put API keys or other secrets here.
//
// Paste the secure document portal and payment links when you have them.
// Leave a string empty until then. The pages and the confirmation email
// explain the fallback (text or email us) when a link is empty.

/** HTTPS page where clients upload tax documents. Not a file-upload form on this site. */
export const SECURE_UPLOAD_URL = "";

/**
 * Client portal link in the header. The live Wix site prints "Client portal"
 * in the footer and does not attach a URL. Paste the same HTTPS address clients
 * already use. When this is empty, the header uses SECURE_UPLOAD_URL, then the contact page.
 */
export const CLIENT_PORTAL_URL = "";

/** QuickBooks / Intuit (or other) page where a client pays an invoice. One link for the public pay page. */
export const INVOICE_PAY_URL = "";

/** Store checkout links that replace the Wix cart. Empty until a checkout is connected. */
export const CHECKOUT_URLS = {
  bundle: "",
  cdl: ""
};

/** Public fee-schedule URL for /partners. Hidden when empty. */
export const FEE_SCHEDULE_URL = "";

/** Partner agreement URL. The link stays hidden until this is an https address. */
export const PARTNER_AGREEMENT_URL = "";

/**
 * Partner login, shown on /partners only. The header and footer links stay
 * hidden until this is an https address, the same way the agreement link works.
 * Staging URL. Replace this with the production URL before launch.
 */
export const PARTNER_LOGIN_URL = "https://sltax-partner-staging-web.linaskerbelis.workers.dev/partner/login";

/** Cloudflare Turnstile site key (public). The secret is the Worker secret TURNSTILE_SECRET_KEY. */
export const TURNSTILE_SITE_KEY = "0x4AAAAAAG4Hi7ZDKENq8wRB";

export const TEXT_NUMBER_DISPLAY = "(720) 640-1644";
export const TEXT_NUMBER_TEL = "+17206401644";
export const EMAIL = "info@solvinglifellc.com";

export const CHECKLISTS = {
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
  insurance: [
    "The declarations page of your current policy, if you have one",
    "What you want covered: vehicles (year, make, model), the home or rental address, or what your business does",
    "Who drives or who works for the business (names only; never send a driver's license or Social Security number by email or text)",
    "The date you want coverage to start"
  ],
  books: [
    "QuickBooks Online access, if you already have a file",
    "Bank and credit-card statements",
    "Receipts and invoices",
    "Loan statements",
    "Prior financial reports"
  ]
};

/** Prices match /pricing and the service pages. The intake form and confirmation email use this list. */
export const SERVICES = [
  { id: "individual", label: "Individual or family return", price: "$124 single, $144 married filing jointly, or $165 if the return includes children. One state return and e-file are included.", lists: ["everyone", "w2"] },
  { id: "self-employed", label: "Self-employed or gig income (Schedule C)", price: "+$98 for each business, added to the individual return. A past-year or late return adds $77 for each year. You get the full price in writing before any work starts. A partnership (Form 1065) or S corporation (Form 1120-S) is $510.", lists: ["everyone", "self"] },
  { id: "investments", label: "Investments, stock sales, or crypto", price: "Stocks, ETFs and funds are +$52. Crypto sales, swaps and staking start at +$52. High-volume day trading starts at $258. A trader tax-status review starts at $155.", lists: ["everyone", "invest"] },
  { id: "rental", label: "Rental property (Schedule E)", price: "+$93 for each rental property, added to the return.", lists: ["everyone", "w2"] },
  { id: "nonresident", label: "Nonresident return (Form 1040-NR)", price: "$175.", lists: ["everyone", "student"] },
  { id: "expat", label: "Expat return", price: "From $206, including the FBAR when one is required.", lists: ["everyone", "abroad"] },
  { id: "business-return", label: "Partnership (1065) or S corporation (1120-S)", price: "$510.", lists: ["business"] },
  { id: "itin", label: "ITIN (Form W-7) with a return we prepare", price: "$155 for the first person. A renewal is $103 per person.", lists: ["itin"] },
  { id: "gambling", label: "Casino or gambling winnings", price: "For a U.S. return, winnings are included in the Form 1040 price, from $124. For a foreign visitor, the treaty review is free, an ITIN is $155, and Form 1040-NR is $175. We confirm the price before work starts.", lists: ["casino"] },
  { id: "irs-letter", label: "IRS notice review", price: "$77 to review the letter and draft a response for you to sign and send.", lists: ["everyone"] },
  { id: "bookkeeping", label: "Monthly bookkeeping", price: "From $155 a month. Bookkeeping with payroll starts at $258 a month. Form 1099-NEC filing is included with monthly bookkeeping.", lists: ["books"] },
  { id: "cleanup", label: "Bookkeeping cleanup", price: "$41 an hour. QuickBooks Online setup is $155.", lists: ["books"] },
  { id: "insurance", label: "Insurance quote (Colorado)", price: "You get a quote in writing before you decide. Auto, homeowners, renters, landlord, general liability and commercial auto, for Colorado residents and businesses. A quote is not coverage: coverage starts only when the insurance company confirms it in writing.", lists: ["insurance"] },
  { id: "other", label: "Something else", price: "We confirm the price in writing before any work starts.", lists: ["everyone"] }
];

export const STATES = [
  "AL","AK","AZ","AR","CA","CO","CT","DE","DC","FL","GA","HI","ID","IL","IN","IA","KS","KY","LA","ME","MD","MA","MI","MN","MS","MO","MT","NE","NV","NH","NJ","NM","NY","NC","ND","OH","OK","OR","PA","RI","SC","SD","TN","TX","UT","VT","VA","WA","WV","WI","WY","Outside the US"
];

// Visitor counter (added Dec 15 2026). The same free tracker solvinglifewith.com uses (Worker solvinglife-seo, POST /hit):
// one page-view ping and one "engaged" ping (15 seconds on the page plus a real scroll, tap or key). No cookies, no personal data.
// This file is also bundled into the Worker, so everything here runs only in a browser.
if (typeof document !== "undefined" && typeof window !== "undefined" && typeof navigator !== "undefined" && navigator.sendBeacon && !window.__slHit) {
  window.__slHit = 1;
  try {
    const qa = /[?&]utm_source=qa/.test(location.search);
    if (!navigator.webdriver || qa) {
      const B = "https://solvinglife-seo.linaskerbelis.workers.dev/hit";
      const U = new URLSearchParams(location.search).get("utm_source") || "";
      const S = (o) => { o.h = location.hostname; o.p = location.pathname; o.r = document.referrer; o.u = U; navigator.sendBeacon(B, JSON.stringify(o)); };
      S({});
      if (!window.slEv) window.slEv = (e, l) => { try { S({ e: e, l: l || "" }); } catch (x) {} };
      let t = 0, a = 0, s = 0;
      const c = () => { if (!s && a && t >= 15) { s = 1; window.slEv("engaged", location.pathname.slice(0, 40)); } };
      ["scroll", "pointerdown", "keydown", "touchstart"].forEach((n) => addEventListener(n, () => { a = 1; c(); }, { passive: true, once: true }));
      setInterval(() => { if (document.visibilityState === "visible") { t++; c(); } }, 1000);
    }
  } catch (e) {}
}
