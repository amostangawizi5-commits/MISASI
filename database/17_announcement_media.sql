ALTER TABLE announcements ADD COLUMN IF NOT EXISTS image_file_id UUID;
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'announcements_image_file_id_fkey'
  ) THEN
    ALTER TABLE announcements
      ADD CONSTRAINT announcements_image_file_id_fkey
      FOREIGN KEY (image_file_id) REFERENCES files(id);
  END IF;
END $$;
