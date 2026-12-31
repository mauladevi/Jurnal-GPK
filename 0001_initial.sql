PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS users (
 id TEXT PRIMARY KEY, username TEXT NOT NULL UNIQUE, display_name TEXT NOT NULL,
 role TEXT NOT NULL CHECK(role IN ('admin','gpk')), password_hash TEXT NOT NULL,
 active INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS sessions (
 token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 expires_at TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS students (
 id TEXT PRIMARY KEY, name TEXT NOT NULL, class_name TEXT, active INTEGER NOT NULL DEFAULT 1,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS assignments (
 student_id TEXT PRIMARY KEY REFERENCES students(id) ON DELETE CASCADE,
 gpk_id TEXT NOT NULL REFERENCES users(id), assigned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS daily_entries (
 id TEXT PRIMARY KEY, student_id TEXT NOT NULL REFERENCES students(id),
 gpk_id TEXT NOT NULL REFERENCES users(id), entry_date TEXT NOT NULL,
 attendance TEXT, condition TEXT, academic TEXT, independence_social TEXT,
 support TEXT, follow_up TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE(student_id,gpk_id,entry_date)
);
CREATE TABLE IF NOT EXISTS ppi_targets (
 id TEXT PRIMARY KEY, student_id TEXT NOT NULL REFERENCES students(id),
 domain TEXT NOT NULL, target TEXT NOT NULL, indicator TEXT, active INTEGER NOT NULL DEFAULT 1,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS ppi_observations (
 id TEXT PRIMARY KEY, target_id TEXT NOT NULL REFERENCES ppi_targets(id),
 gpk_id TEXT NOT NULL REFERENCES users(id), observed_at TEXT NOT NULL,
 observation TEXT NOT NULL, support_level TEXT, follow_up TEXT,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_entries_date ON daily_entries(entry_date);
CREATE INDEX IF NOT EXISTS idx_entries_student ON daily_entries(student_id);
