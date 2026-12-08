# Solving Life LLC design system (2027)

One look for every Solving Life LLC site and app: solvinglifellc.com, the study app, HQ, and the lead and demo sites.
Written Dec 8, 2026. The tokens live in `llc/style.css` (`:root`). Use the names, never raw values.

The direction is "night desk and gold": deep navy surfaces, warm cream paper, one teal action color, gold as the single accent.
It keeps the colors and fonts the brand already had and uses them with more contrast and bigger type.
No reference sites were compared for this version; it is built from the existing brand and the owner's rules.

## Voice

- Plain, short, warm. A family business that answers fast.
- Public face: Cristy Esplanada, co-owner. "Filipino-American, family-owned."
- Always "Solving Life LLC" in full. Never "official", "guaranteed", "IRS-approved" or "IRS-certified".
- Calls to action point to the website, text or Messenger. Never "call us".

## Color

| Token | Value | Role |
|---|---|---|
| `--navy` | `#0A1B33` | Hero and footer backgrounds, headings on light |
| `--navy-2` | `#13294B` | Raised surfaces on navy, hover on navy |
| `--ink` | `#0F172A` | Body text on light |
| `--muted` | `#475569` | Secondary text on light (7.5:1 on paper) |
| `--paper` | `#FBF6EC` | Warm page background for feature bands |
| `--card` | `#FFFFFF` | Cards, forms |
| `--line` | `#E5DFD2` | Borders and dividers on light |
| `--brand` | `#0E7C66` | Primary action: buttons, links, focus ring |
| `--brand-2` | `#0A5F4E` | Hover and pressed for primary |
| `--tint` | `#E3F1EE` | Quiet buttons and chips on light |
| `--gold` | `#F4B740` | The one accent: eyebrows, key numbers, partner program buttons |
| `--gold-ink` | `#3B2A00` | Text on gold |
| `--ok` / `--warn` / `--err` | `#15803D` / `#B45309` / `#B91C1C` | Status |

Rules: one primary action per screen in teal (gold on partner pages). White text on teal is 5.1:1. Cream text on navy is 15:1.
Never a white or outline button on a light background: use `--tint`.

Dark surfaces (study app, HQ): background `--navy`, cards `--navy-2`, text `#F6F1E7`, muted `#A9B6C9`, lines `#22385C`.

## Typography

- Display: **Fraunces 600** (headings, big numbers). Body and UI: **Outfit 400 and 600**. Both self-hosted in `llc/fonts/`.
- Scale (px): 14, 16, 18, 22, 28, 36, 48, 64. Body 17 to 18 on phones, line height 1.55. Headings line height 1.08, letter spacing -0.01em.
- Hero heading: `clamp(36px, 6vw, 64px)`, at most 3 lines on desktop. Text blocks 60 to 70 characters wide.
- Eyebrow: Outfit 600, 13px, uppercase, letter spacing 0.12em, gold on navy or teal on light.

## Spacing and layout

- Scale: 4, 8, 12, 16, 24, 32, 48, 72, 96.
- Content width 1120px, side padding 20px on phones. Sections 72px apart on desktop, 48px on phones.
- Phone first: test at 390 x 844. Nothing scrolls sideways.

## Shape and depth

- Radius: 12 (inputs, chips), 18 (cards), 28 (hero media), 999 (buttons).
- Shadows: `--shadow` `0 10px 28px rgba(10,27,51,.10)` for cards, `--shadow-lg` `0 24px 60px rgba(10,27,51,.22)` for hero media. Nothing else.

## Components

- **Button, primary:** teal fill, white text, 48px tall, pill. Hover `--brand-2`. Focus: 3px gold ring.
- **Button, gold:** gold fill, `--gold-ink` text. Partner program only.
- **Button, quiet:** `--tint` fill on light; `rgba(255,255,255,.10)` with a cream 1px line on navy.
- **Hero:** navy, eyebrow, heading, one sentence, at most two buttons, a row of true trust facts, one photo of Cristy with a floating fact card.
- **Card:** white, 18 radius, 1px `--line`, `--shadow`. Number or icon top left, heading, one or two lines.
- **Step list:** gold numbered circles on a navy band.
- **Forms:** labels above fields, 48px fields, consent boxes unchecked.
- **Navigation:** brand left, links, one primary button. On phones: brand, Menu, and one primary button in a single row.

## Imagery and icons

- Real photos of Cristy and real screens of our own products first. No stock people presented as staff or clients.
- Images are JPG or WebP, never PNG. Share image: `llc/img/og-default.jpg`.
- Icons: simple 2px line icons drawn inline as SVG. No emoji as icons.

## Where it applies

1. solvinglifellc.com home and /partners (done first, Dec 8, 2026).
2. Study app at study.solvinglifewith.com (dark surface tokens).
3. HQ dashboard (dark surface tokens).
4. Then one by one: the other solvinglifellc.com pages, solvinglifewith.com, getmovingbrothers.com, the Local Quotes pages.
