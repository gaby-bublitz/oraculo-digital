ALTER TABLE knowledge.source_versions
    ADD COLUMN IF NOT EXISTS media_type VARCHAR(150);

UPDATE knowledge.source_versions
SET media_type = CASE
    WHEN LOWER(object_key) LIKE '%.pdf'
        THEN 'application/pdf'
    WHEN LOWER(object_key) LIKE '%.docx'
        THEN 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
    WHEN LOWER(object_key) LIKE '%.txt'
      OR LOWER(object_key) LIKE '%.md'
        THEN 'text/plain'
END
WHERE media_type IS NULL;

ALTER TABLE knowledge.source_versions
    ALTER COLUMN media_type SET NOT NULL;
