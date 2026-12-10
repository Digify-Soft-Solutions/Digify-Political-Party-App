-- ============================================================================
-- Migration 0004: Clearly Fictional Development Seed Data (Dev Only)
-- - Separate from production migrations.
-- - Uses fictional placeholder values only (no real/unverified names, addresses, or URLs).
-- - Unpublished by default (is_published = false).
-- - Idempotent via deterministic UUIDs + ON CONFLICT DO NOTHING.
-- ============================================================================

BEGIN;

DO $$
BEGIN
  IF current_setting('app.environment', true) IS DISTINCT FROM 'development' THEN
    RAISE EXCEPTION 'SAFETY GUARD: Set app.environment = ''development'' inside this transaction before running the dev seed.';
  END IF;
END $$;

INSERT INTO public.site_settings (key, value_json, is_public)
VALUES
  (
    'dev_placeholder_identity',
    '{"name_hi":"विकास परीक्षण संगठन (डेमो)","name_en":"Development Placeholder Organization (Dev)","motto_hi":"परीक्षण आदर्श वाक्य","website":"https://dev-placeholder.example.invalid"}',
    false
  ),
  (
    'dev_placeholder_offices',
    '{"hq_en":"Placeholder Office 1, Dev City, Test State - 000001","central_en":"Placeholder Office 2, Dev Sector, Test State - 000002"}',
    false
  ),
  (
    'dev_privacy_policy_summary',
    '{"hi":"यह केवल स्थानीय एवं विकास परीक्षण डेटा है।","en":"Synthetic development placeholder privacy summary."}',
    false
  )
ON CONFLICT (key) DO NOTHING;

INSERT INTO public.leadership_directory (
  id, vertical, designation_hi, designation_en, holder_name_hi, holder_name_en, appointment_status, sort_order, is_published
)
VALUES
  (
    '00000000-0000-4000-8000-000000000101',
    'national',
    'परीक्षण पद १ (डेमो)',
    'Placeholder Role 1 (Dev)',
    'परीक्षण नाम १',
    'Placeholder Name 1',
    'confirmed',
    1,
    false
  ),
  (
    '00000000-0000-4000-8000-000000000102',
    'mens',
    'परीक्षण पद २ (डेमो)',
    'Placeholder Role 2 (Dev)',
    NULL,
    NULL,
    'vacant',
    2,
    false
  ),
  (
    '00000000-0000-4000-8000-000000000103',
    'womens',
    'परीक्षण पद ३ (डेमो)',
    'Placeholder Role 3 (Dev)',
    NULL,
    NULL,
    'vacant',
    1,
    false
  )
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.technical_issues (id, title, platform, severity, status, description)
VALUES
  (
    '00000000-0000-4000-8000-000000000201',
    'Dev Seed: Verify post-migration RLS & storage policies',
    'backend',
    'low',
    'open',
    'Synthetic development tracking item. Safe to remove after initial QA.'
  )
ON CONFLICT (id) DO NOTHING;

COMMIT;
