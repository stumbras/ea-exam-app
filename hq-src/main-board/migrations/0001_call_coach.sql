-- Solving Life LLC. Reference only. Do not apply this file from the study app.
-- Add it by hand to the existing sl-board D1 binding LLC when the coach is mounted.
-- Transcripts and summaries live here. Recordings stay in private R2, not in this table's audio bytes.

CREATE TABLE IF NOT EXISTS call_coach (
  id TEXT PRIMARY KEY,
  line_id TEXT NOT NULL DEFAULT 'regular',
  direction TEXT NOT NULL DEFAULT 'in',
  from_number TEXT,
  to_number TEXT,
  caller_name TEXT,
  topic TEXT,
  started_at TEXT,
  duration_sec INTEGER,
  r2_key TEXT,
  transcript TEXT,
  summary TEXT,
  actions_json TEXT,
  lead_id TEXT,
  client_id TEXT,
  owner_only INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS call_coach_phone ON call_coach (from_number);
CREATE INDEX IF NOT EXISTS call_coach_name ON call_coach (caller_name);
CREATE INDEX IF NOT EXISTS call_coach_topic ON call_coach (topic);
