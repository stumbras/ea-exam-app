# What to set before December 18, 2026

The site in `llc/` replaces Wix after you merge this branch to `main`. Workers Builds is already watching `main`, with root directory `/llc` and deploy command `npx wrangler deploy`. A merge redeploys Worker `solvinglifellc-site`. Do not attach `solvinglifellc.com` in this pull request. Do that on December 18.

Nothing below is filled in yet. The forms still save to D1. Confirmation email waits on the Resend secret. Upload and payment buttons stay on “text or email us” until you paste HTTPS links.

## 1. Resend (confirmation and notification email)

The zone `solvinglifewith.com` already has `resend._domainkey`. Send from an address on that domain until `solvinglifellc.com` is verified in Resend.

In the Cloudflare dashboard: Workers & Pages → `solvinglifellc-site` → Settings → Variables and Secrets.

- Secret `RESEND_API_KEY` — the Resend API key. Do not put it in git.
- Variable `MAIL_FROM` — already in `llc/wrangler.jsonc` as `Solving Life LLC <info@solvinglifewith.com>`. Change it if Resend rejects that sender.
- Variable `NOTIFY_EMAIL` — already `info@solvinglifellc.com`. Every form sends a copy here.

Each client email is sent with Reply-To set to `NOTIFY_EMAIL`.

Until the secret exists, a submission is stored and the thank-you page shows the checklist, and the page says email is not turned on yet.

## 2. D1 (where submissions are stored)

Database `solvinglifellc-intake`, id `de9cd240-026d-4e29-bbaf-8d4235575f70`, binding `DB`, already in `llc/wrangler.jsonc`. The Worker creates the `intakes` table on the first submission (`site_llc/schema.sql` is the same statement).

The table stores name, email, mobile, state, service, the price that was shown, the situation text, whether they asked for a call, and a hash of the IP. It does not store Social Security numbers, bank details, or files.

To read submissions after deploy:

```
npx wrangler d1 execute solvinglifellc-intake --remote --command "SELECT created_at, kind, name, email, service, request_call FROM intakes ORDER BY created_at DESC LIMIT 20"
```

Run that from the `llc/` directory.

## 3. Turnstile (optional extra check)

The form always has a hidden honeypot field and a limit of 5 submissions an hour per IP and 6 a day per email.

To add Turnstile:

1. Create a Turnstile widget in the Cloudflare dashboard for the preview host and, on December 18, for `www.solvinglifellc.com`.
2. Paste the site key into `TURNSTILE_SITE_KEY` in `llc/config.js` (it is public).
3. Set the secret `TURNSTILE_SECRET_KEY` on the Worker.

If you set only one of the two, the form refuses submissions so unchecked requests are not accepted. Leave both empty to run on the honeypot and the rate limit only.

## 4. Secure document upload

`SECURE_UPLOAD_URL` in `llc/config.js`. Paste the HTTPS portal address (the same place clients upload today). The confirmation email and the thank-you page link to it.

Leave it empty until you have the address. The email then says you will send the link, and tells the client not to email documents. This site does not accept file uploads.

You can also set a Worker variable `SECURE_UPLOAD_URL` to override the file without editing it. Use the same value in both places if you set both.

## 5. Invoice payment

The Wix pay page says QuickBooks (Intuit) processes the card and that you never store the card number. The live button did not expose a public PayPal, Stripe, or QuickBooks URL. Each invoice is its own link that you text or email.

`INVOICE_PAY_URL` in `llc/config.js` is the single public “Pay your invoice” button. Paste an HTTPS QuickBooks (or other) link if you want one button for every client. Leave it empty and the page tells the client to text `(720) 432-0981` for a replacement link.

Worker variable `INVOICE_PAY_URL` overrides the file.

## 6. Study-app checkout (the two Wix products)

These URLs stay:

- `/product-page/all-4-exam-study-apps-12-months-buy-one-get-all` ($49)
- `/product-page/cdl-permit-prep-app-12-months` ($10)
- `/category/all-products`

Wix checkout cannot be copied. `CHECKOUT_URLS.bundle` and `CHECKOUT_URLS.cdl` in `llc/config.js` are the HTTPS payment links. While they are empty, the button says “Text or email us to buy.”

The study app still grants access from Wix orders inside `sync/worker.js`. A new checkout will not grant access by itself until that connection is pointed at the new payment source. This pull request does not change `sync/worker.js`.

## 7. Text number

Shown everywhere as `(720) 432-0981`. Change `TEXT_NUMBER_DISPLAY` and `TEXT_NUMBER_TEL` in `llc/config.js` if the text number changes. The primary buttons say “Text or email us” and “Start your return.” A phone call is only the “Request a call” checkbox on the form.

## 8. Partner leads sheet (optional)

The `/partners` form stores rows in D1 table `partner_leads` and emails `info@solvinglifewith.com`. States AR, CT, IL, ME, MD and NY are saved with `review_flag` 1 and the email subject starts with `[Review: restricted state]`.

`FEE_SCHEDULE_URL` in `llc/config.js` stays empty until a public fee-schedule page exists. The link stays hidden.

`PARTNER_AGREEMENT_URL` in `llc/config.js` stays empty until the partner agreement is a public https page. The Privacy and Terms links on `/partners` use the existing site pages. The Partner agreement link stays hidden until that address is set.

`PARTNER_LOGIN_URL` in `llc/config.js` is the Partner login link in the `/partners` header and footer. It stays hidden when empty. The current address is staging and must be replaced with the production URL before launch. It is not shown on consumer pages.

To also append each lead to the Partner Leads Google Sheet (`1YsADG9mTGLs9_b99JwJnHwNIPj3-4Mh8lh2oQO2ZLZ0`), deploy this Apps Script as a web app (execute as you, anyone with the link) and set the Worker secret or variable `PARTNER_SHEET_WEBHOOK_URL` to the web app URL.

```javascript
function doPost(e) {
  var sheet = SpreadsheetApp.openById("1YsADG9mTGLs9_b99JwJnHwNIPj3-4Mh8lh2oQO2ZLZ0").getSheets()[0];
  var data = JSON.parse(e.postData.contents);
  var headers = ["created_at","name","business","email","phone","city","state","has_ptin","has_efin","preparers","heard","message","agree","review_flag","id"];
  if (sheet.getLastRow() === 0) sheet.appendRow(headers);
  sheet.appendRow(headers.map(function (key) { return data[key] == null ? "" : data[key]; }));
  return ContentService.createTextOutput(JSON.stringify({ ok: true })).setMimeType(ContentService.MimeType.JSON);
}
```

## 9. Prices

Posted prices are on `/pricing` and in `SERVICES` inside `llc/config.js`. The form and the confirmation email read `SERVICES`. If you change a price, change the pricing page and `SERVICES` together, then run `python3 site_llc/build_site.py` so the pages match.

## 10. Client portal and email lists

The live Wix site prints "Client portal" and does not attach a URL. Set `CLIENT_PORTAL_URL` in `llc/config.js` (or `SECURE_UPLOAD_URL`) to the HTTPS address clients already use. `/api/waitlist` stores emails in D1 table `waitlist` with a service of `itin` or `checklist-2027` and notifies info@solvinglifellc.com when Resend is on.
