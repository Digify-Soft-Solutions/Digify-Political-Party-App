-- ============================================================================
-- Proposed Migration 0015: Storage Bucket Hardening (Portraits & Banners)
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

-- Ensure public-media allows compressed portraits & banners (<= 5 MB, image MIME only)
UPDATE storage.buckets
SET file_size_limit = 5242880,
    allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp']
WHERE id IN ('public-media', 'private-media-drafts');

-- Ensure public-docs & private-docs-drafts restrict to PDFs (<= 10 MB)
UPDATE storage.buckets
SET file_size_limit = 10485760,
    allowed_mime_types = ARRAY['application/pdf']
WHERE id IN ('public-docs', 'private-docs-drafts');

COMMIT;

