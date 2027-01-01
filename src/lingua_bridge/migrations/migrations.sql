PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

CREATE TABLE IF NOT EXISTS schema_migrations (
  version INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  applied_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE IF NOT EXISTS call_sessions (
  session_id TEXT PRIMARY KEY,
  started_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  ended_at TEXT,
  privacy_mode TEXT NOT NULL DEFAULT 'LOCAL_ONLY',
  assistance_level INTEGER NOT NULL DEFAULT 2,
  source_lang TEXT NOT NULL DEFAULT 'auto',
  target_lang TEXT NOT NULL DEFAULT 'pt-BR',
  summary TEXT,
  uplink_state TEXT NOT NULL DEFAULT 'IDLE',
  downlink_state TEXT NOT NULL DEFAULT 'IDLE'
);

CREATE TABLE IF NOT EXISTS call_memory_entries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id TEXT REFERENCES call_sessions(session_id) ON DELETE SET NULL,
  entry_type TEXT NOT NULL CHECK (entry_type IN (
    'term',
    'acronym',
    'service_name',
    'team_phrase',
    'accent_correction',
    'practice_expression',
    'decision',
    'pending_item'
  )),
  source_term TEXT NOT NULL,
  normalized_term TEXT NOT NULL,
  accent_hint TEXT,
  notes TEXT,
  confidence REAL NOT NULL DEFAULT 1.0,
  hit_count INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  UNIQUE (entry_type, normalized_term, accent_hint)
);

CREATE TABLE IF NOT EXISTS transcription_corrections (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id TEXT REFERENCES call_sessions(session_id) ON DELETE SET NULL,
  source_lang TEXT NOT NULL,
  accent_hint TEXT,
  recognized_text TEXT NOT NULL,
  corrected_text TEXT NOT NULL,
  confirmed INTEGER NOT NULL DEFAULT 1 CHECK (confirmed IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE IF NOT EXISTS transcript_chunks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id TEXT NOT NULL REFERENCES call_sessions(session_id) ON DELETE CASCADE,
  chunk_id TEXT NOT NULL,
  direction TEXT NOT NULL CHECK (direction IN ('UPLINK', 'DOWNLINK')),
  stage TEXT NOT NULL CHECK (stage IN ('interim', 'final')),
  source_lang TEXT NOT NULL,
  accent_hint TEXT,
  confidence REAL,
  text TEXT NOT NULL,
  translated_text TEXT,
  glossary_matches TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(glossary_matches)),
  tier_used INTEGER CHECK (tier_used IN (0, 1, 2)),
  timestamp_ms INTEGER NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  UNIQUE (session_id, chunk_id, stage)
);

CREATE TABLE IF NOT EXISTS voice_profiles (
  profile_id TEXT PRIMARY KEY,
  label TEXT NOT NULL,
  target_lang TEXT NOT NULL,
  reference_audio_path TEXT NOT NULL,
  reference_text_path TEXT NOT NULL,
  cloning_authorized INTEGER NOT NULL DEFAULT 0 CHECK (cloning_authorized IN (0, 1)),
  is_local_only INTEGER NOT NULL DEFAULT 1 CHECK (is_local_only IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE IF NOT EXISTS bridge_events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id TEXT REFERENCES call_sessions(session_id) ON DELETE CASCADE,
  event_name TEXT NOT NULL,
  direction TEXT CHECK (direction IN ('UPLINK', 'DOWNLINK')),
  chunk_id TEXT,
  audio_ref TEXT,
  payload TEXT NOT NULL DEFAULT '{}' CHECK (json_valid(payload)),
  timestamp_ms INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS weaning_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id TEXT REFERENCES call_sessions(session_id) ON DELETE SET NULL,
  from_level INTEGER NOT NULL CHECK (from_level BETWEEN 0 AND 4),
  to_level INTEGER NOT NULL CHECK (to_level BETWEEN 0 AND 4),
  reason TEXT NOT NULL,
  automatic INTEGER NOT NULL DEFAULT 0 CHECK (automatic IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE IF NOT EXISTS writing_reviews (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  channel TEXT NOT NULL CHECK (channel IN ('slack', 'teams', 'pr', 'issue', 'comment', 'email')),
  original_text TEXT NOT NULL,
  revised_text TEXT NOT NULL,
  preserved_terms TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(preserved_terms)),
  change_summary TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE IF NOT EXISTS memory_embeddings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  memory_entry_id INTEGER NOT NULL REFERENCES call_memory_entries(id) ON DELETE CASCADE,
  model_name TEXT NOT NULL,
  dimensions INTEGER NOT NULL,
  embedding BLOB NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  UNIQUE (memory_entry_id, model_name)
);

CREATE INDEX IF NOT EXISTS idx_call_memory_lookup
  ON call_memory_entries (entry_type, normalized_term);

CREATE INDEX IF NOT EXISTS idx_transcription_corrections_lookup
  ON transcription_corrections (source_lang, accent_hint, recognized_text);

CREATE INDEX IF NOT EXISTS idx_transcript_chunks_session_ts
  ON transcript_chunks (session_id, timestamp_ms DESC);

CREATE INDEX IF NOT EXISTS idx_bridge_events_session_event
  ON bridge_events (session_id, event_name, timestamp_ms DESC);

INSERT OR IGNORE INTO schema_migrations (version, name)
VALUES (1, 'initial_schema');

COMMIT;