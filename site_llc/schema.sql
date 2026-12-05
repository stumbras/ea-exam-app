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
