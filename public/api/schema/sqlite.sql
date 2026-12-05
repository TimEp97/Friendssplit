-- FriendSplit – Datenbankschema für SQLite (lokale Entwicklung und Tests).
-- Inhaltlich identisch zu mysql.sql.

CREATE TABLE IF NOT EXISTS fs_events (
  id                   TEXT    NOT NULL PRIMARY KEY,
  access_code          TEXT    NOT NULL UNIQUE,
  name                 TEXT    NOT NULL,
  event_date           TEXT    NULL,
  location             TEXT    NULL,
  notes                TEXT    NULL,
  created_by_person_id TEXT    NULL,
  closed_at            TEXT    NULL,
  closed_by_person_id  TEXT    NULL,
  created_at           TEXT    NOT NULL,
  updated_at           TEXT    NOT NULL
);

CREATE TABLE IF NOT EXISTS fs_persons (
  id           TEXT NOT NULL PRIMARY KEY,
  display_name TEXT NOT NULL,
  paypal_me    TEXT NULL,
  paypal_email TEXT NULL,
  auth_user_id TEXT NULL,
  created_at   TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS fs_event_participants (
  event_id  TEXT    NOT NULL REFERENCES fs_events (id) ON DELETE CASCADE,
  person_id TEXT    NOT NULL REFERENCES fs_persons (id) ON DELETE CASCADE,
  role      TEXT    NOT NULL DEFAULT 'member',
  position  INTEGER NOT NULL DEFAULT 0,
  joined_at TEXT    NOT NULL,
  PRIMARY KEY (event_id, person_id)
);

CREATE TABLE IF NOT EXISTS fs_expenses (
  id                   TEXT    NOT NULL PRIMARY KEY,
  event_id             TEXT    NOT NULL REFERENCES fs_events (id) ON DELETE CASCADE,
  description          TEXT    NOT NULL,
  amount_cents         INTEGER NOT NULL CHECK (amount_cents > 0),
  category             TEXT    NOT NULL,
  icon                 TEXT    NOT NULL,
  paid_by_person_id    TEXT    NOT NULL REFERENCES fs_persons (id),
  spent_at             TEXT    NOT NULL,
  notes                TEXT    NULL,
  client_token         TEXT    NULL,
  version              INTEGER NOT NULL DEFAULT 1,
  created_by_person_id TEXT    NULL,
  updated_by_person_id TEXT    NULL,
  created_at           TEXT    NOT NULL,
  updated_at           TEXT    NOT NULL,
  UNIQUE (event_id, client_token)
);
CREATE INDEX IF NOT EXISTS idx_expenses_event ON fs_expenses (event_id, spent_at);

CREATE TABLE IF NOT EXISTS fs_expense_shares (
  expense_id  TEXT    NOT NULL REFERENCES fs_expenses (id) ON DELETE CASCADE,
  person_id   TEXT    NOT NULL REFERENCES fs_persons (id),
  share_cents INTEGER NOT NULL,
  PRIMARY KEY (expense_id, person_id)
);

CREATE TABLE IF NOT EXISTS fs_settlements (
  id                   TEXT    NOT NULL PRIMARY KEY,
  event_id             TEXT    NOT NULL REFERENCES fs_events (id) ON DELETE CASCADE,
  from_person_id       TEXT    NOT NULL REFERENCES fs_persons (id),
  to_person_id         TEXT    NOT NULL REFERENCES fs_persons (id),
  amount_cents         INTEGER NOT NULL CHECK (amount_cents > 0),
  status               TEXT    NOT NULL DEFAULT 'erledigt',
  paid_at              TEXT    NULL,
  created_by_person_id TEXT    NULL,
  created_at           TEXT    NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_settlements_event ON fs_settlements (event_id);

CREATE TABLE IF NOT EXISTS fs_activity (
  id         TEXT NOT NULL PRIMARY KEY,
  event_id   TEXT NOT NULL REFERENCES fs_events (id) ON DELETE CASCADE,
  person_id  TEXT NULL,
  action     TEXT NOT NULL,
  summary    TEXT NOT NULL,
  created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_activity_event ON fs_activity (event_id, created_at);

CREATE TABLE IF NOT EXISTS fs_users (
  id                TEXT    NOT NULL PRIMARY KEY,
  display_name      TEXT    NOT NULL,
  username_key      TEXT    NOT NULL UNIQUE,
  email             TEXT    NOT NULL UNIQUE,
  pending_email     TEXT    NULL,
  password_hash     TEXT    NOT NULL,
  role              TEXT    NOT NULL DEFAULT 'user',
  paypal_me         TEXT    NULL,
  paypal_email      TEXT    NULL,
  email_verified_at TEXT    NULL,
  blocked           INTEGER NOT NULL DEFAULT 0,
  last_login_at     TEXT    NULL,
  created_at        TEXT    NOT NULL,
  updated_at        TEXT    NOT NULL
);

CREATE TABLE IF NOT EXISTS fs_sessions (
  token_hash TEXT NOT NULL PRIMARY KEY,
  user_id    TEXT NOT NULL REFERENCES fs_users (id) ON DELETE CASCADE,
  created_at TEXT NOT NULL,
  expires_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_sessions_user ON fs_sessions (user_id);

CREATE TABLE IF NOT EXISTS fs_devices (
  token_hash   TEXT NOT NULL PRIMARY KEY,
  user_id      TEXT NOT NULL REFERENCES fs_users (id) ON DELETE CASCADE,
  created_at   TEXT NOT NULL,
  last_used_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS fs_codes (
  token_hash TEXT    NOT NULL PRIMARY KEY,
  user_id    TEXT    NOT NULL REFERENCES fs_users (id) ON DELETE CASCADE,
  purpose    TEXT    NOT NULL,
  code_hash  TEXT    NOT NULL,
  attempts   INTEGER NOT NULL DEFAULT 0,
  sends      INTEGER NOT NULL DEFAULT 1,
  sent_at    TEXT    NOT NULL,
  expires_at TEXT    NOT NULL
);

CREATE TABLE IF NOT EXISTS fs_user_tokens (
  token_hash TEXT NOT NULL PRIMARY KEY,
  user_id    TEXT NOT NULL REFERENCES fs_users (id) ON DELETE CASCADE,
  purpose    TEXT NOT NULL,
  expires_at TEXT NOT NULL,
  created_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_user_tokens_user ON fs_user_tokens (user_id, purpose);

CREATE TABLE IF NOT EXISTS fs_invites (
  code       TEXT    NOT NULL PRIMARY KEY,
  created_by TEXT    NOT NULL,
  note       TEXT    NOT NULL DEFAULT '',
  created_at TEXT    NOT NULL,
  expires_at TEXT    NOT NULL,
  max_uses   INTEGER NOT NULL DEFAULT 1,
  uses       INTEGER NOT NULL DEFAULT 0,
  kind       TEXT    NOT NULL DEFAULT 'single'
);

CREATE TABLE IF NOT EXISTS fs_invite_uses (
  code    TEXT NOT NULL,
  user_id TEXT NOT NULL REFERENCES fs_users (id) ON DELETE CASCADE,
  used_at TEXT NOT NULL,
  PRIMARY KEY (code, user_id)
);

CREATE TABLE IF NOT EXISTS fs_friends (
  requester_id TEXT NOT NULL REFERENCES fs_users (id) ON DELETE CASCADE,
  addressee_id TEXT NOT NULL REFERENCES fs_users (id) ON DELETE CASCADE,
  status       TEXT NOT NULL,
  created_at   TEXT NOT NULL,
  accepted_at  TEXT NULL,
  PRIMARY KEY (requester_id, addressee_id)
);

CREATE TABLE IF NOT EXISTS fs_rate_limits (
  bucket       TEXT    NOT NULL PRIMARY KEY,
  hits         INTEGER NOT NULL,
  window_start TEXT    NOT NULL
);

CREATE TABLE IF NOT EXISTS fs_meta (
  k TEXT NOT NULL PRIMARY KEY,
  v TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_persons_user ON fs_persons (auth_user_id);
