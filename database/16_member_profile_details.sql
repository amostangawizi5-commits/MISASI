-- Optional public profile details shown on an authenticated member profile.
ALTER TABLE members ADD COLUMN IF NOT EXISTS bio TEXT;
ALTER TABLE members ADD COLUMN IF NOT EXISTS location VARCHAR(160);
ALTER TABLE members ADD COLUMN IF NOT EXISTS occupation VARCHAR(160);
ALTER TABLE members ADD COLUMN IF NOT EXISTS is_online BOOLEAN;
ALTER TABLE members ADD COLUMN IF NOT EXISTS current_activity TEXT;
ALTER TABLE members ADD COLUMN IF NOT EXISTS story TEXT;
ALTER TABLE members ADD COLUMN IF NOT EXISTS interests TEXT[];
ALTER TABLE members ADD COLUMN IF NOT EXISTS gallery_urls TEXT[];
ALTER TABLE members ADD COLUMN IF NOT EXISTS friends_count INTEGER;
ALTER TABLE members ADD COLUMN IF NOT EXISTS followers_count INTEGER;
