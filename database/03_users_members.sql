CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  phone VARCHAR(20) UNIQUE NOT NULL,
  username VARCHAR(50) UNIQUE,
  password_hash TEXT NOT NULL,
  status account_status NOT NULL DEFAULT 'ACTIVE',
  phone_verified BOOLEAN NOT NULL DEFAULT FALSE,
  last_login_at TIMESTAMPTZ,
  failed_attempts INT NOT NULL DEFAULT 0,
  locked_until TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  full_name VARCHAR(150) NOT NULL,
  photo_url TEXT,
  bio TEXT,
  location VARCHAR(160),
  occupation VARCHAR(160),
  is_online BOOLEAN,
  current_activity TEXT,
  story TEXT,
  interests TEXT[],
  gallery_urls TEXT[],
  friends_count INTEGER,
  followers_count INTEGER,
  date_of_birth DATE,
  gender VARCHAR(10),
  joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  is_leader BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_members_full_name ON members(full_name);
CREATE INDEX idx_users_status ON users(status);
