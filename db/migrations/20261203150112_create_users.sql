-- migrate:up
CREATE TABLE users(
    id UUID PRIMARY KEY DEFAULT gen_random_uuid,
    email citext UNIQUE NOT NULL,
    password_hash text NOT NULL,
    name text,
    created_at TIMESTAMPTZ DEFAULT NOT NULL CURRENT_TIMESTAMP
);

-- migrate:down
DROP TABLE IF EXISTS users;

