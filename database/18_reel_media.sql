ALTER TABLE community_reels ALTER COLUMN media_url DROP NOT NULL;
ALTER TABLE community_reels ADD COLUMN IF NOT EXISTS media_file_id UUID;
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'community_reels_media_file_id_fkey'
  ) THEN
    ALTER TABLE community_reels
      ADD CONSTRAINT community_reels_media_file_id_fkey
      FOREIGN KEY (media_file_id) REFERENCES files(id);
  END IF;
END $$;
