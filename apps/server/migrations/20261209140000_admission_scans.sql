-- migrate:up
CREATE TABLE admission_scans (
  ticket_id text PRIMARY KEY REFERENCES tickets (id),
  actor_id text NOT NULL REFERENCES users (id),
  scan_id text NOT NULL,
  observed_at timestamptz NOT NULL
);

CREATE TABLE admission_responses (
  actor_id text NOT NULL REFERENCES users (id),
  request_key text NOT NULL,
  fingerprint text NOT NULL,
  status int NOT NULL,
  body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (actor_id, request_key)
);
CREATE INDEX admission_responses_by_time ON admission_responses (created_at);

-- A KT2 demo volume already has the first usher and its demo password.
INSERT INTO users (id, name, role, login, password_hash)
SELECT 'u-usher2', 'Mina Redar', 'usher', 'redar2', password_hash
FROM users WHERE id = 'u-usher' AND login = 'redar'
ON CONFLICT DO NOTHING;

-- migrate:down
DROP TABLE admission_responses;
DROP TABLE admission_scans;
-- Keep the second usher: tickets may already refer to this account.
