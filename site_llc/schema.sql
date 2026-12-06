-- Intake store for solvinglifellc-site. The Worker also creates this table on first use.
CREATE TABLE IF NOT EXISTS intakes (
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
);
CREATE INDEX IF NOT EXISTS idx_intakes_ip ON intakes (ip_hash, created_at);
CREATE INDEX IF NOT EXISTS idx_intakes_email ON intakes (email, created_at);
CREATE TABLE IF NOT EXISTS partner_leads (
  id TEXT PRIMARY KEY,
  created_at TEXT NOT NULL,
  name TEXT NOT NULL,
  business TEXT,
  email TEXT NOT NULL,
  phone TEXT,
  city TEXT,
  state TEXT,
  has_ptin TEXT,
  has_efin TEXT,
  preparers TEXT,
  heard TEXT,
  message TEXT,
  agree INTEGER NOT NULL DEFAULT 0,
  review_flag INTEGER NOT NULL DEFAULT 0,
  ip_hash TEXT,
  email_notify TEXT
);
CREATE INDEX IF NOT EXISTS idx_partner_email ON partner_leads (email, created_at);
CREATE TABLE IF NOT EXISTS waitlist (
  id TEXT PRIMARY KEY,
  created_at TEXT NOT NULL,
  email TEXT NOT NULL,
  service TEXT NOT NULL,
  source_path TEXT,
  ip_hash TEXT,
  email_notify TEXT
);
CREATE INDEX IF NOT EXISTS idx_waitlist_email ON waitlist (email, created_at);
