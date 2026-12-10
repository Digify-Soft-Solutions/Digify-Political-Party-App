-- ============================================================================
-- DEVELOPMENT-ONLY ROLLBACK PROCEDURE: Phase 1 Foundation
-- ============================================================================
-- WARNING:
-- 1. NEVER execute this script in production.
-- 2. Take a full PostgreSQL backup (pg_dump / Supabase Dashboard backup) first.
-- 3. Inspect dependent objects before running:
--      SELECT dependent_ns.nspname, dependent_view.relname
--      FROM pg_depend ...
-- 4. Storage Cleanup: PostgreSQL will NOT delete non-empty storage buckets.
--    Manually empty objects in 'public-media', 'private-media-drafts',
--    'public-docs', and 'private-docs-drafts' via Supabase Dashboard -> Storage
--    if you also intend to remove those buckets.
-- 5. auth.users Preservation: Dropping public.admin_users does NOT delete
--    accounts in auth.users.
-- 6. To run intentionally in DEV, set: SET LOCAL app.allow_dev_rollback = 'true';
-- ============================================================================

BEGIN;

DO $$
BEGIN
  IF current_setting('app.environment', true) = 'production' THEN
    RAISE EXCEPTION 'BLOCKED: Rollback script cannot be executed in production.';
  END IF;
  IF current_setting('app.allow_dev_rollback', true) IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'SAFETY GUARD: Set app.allow_dev_rollback = ''true'' inside this dev transaction after taking a backup.';
  END IF;
END $$;

-- 1. Remove Phase 1 Storage Policies (never touches unrelated buckets or auth.users)
DROP POLICY IF EXISTS rpp_storage_public_delete ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_public_insert ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_draft_delete ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_draft_update ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_draft_insert ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_admin_delete ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_admin_update ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_admin_insert ON storage.objects;
DROP POLICY IF EXISTS rpp_private_draft_buckets_admin_read ON storage.objects;
DROP POLICY IF EXISTS rpp_public_buckets_read ON storage.objects;

-- 2. Drop Phase 1 Tables in strict reverse-dependency order (RESTRICT, not CASCADE)
DROP TABLE IF EXISTS public.technical_issues RESTRICT;
DROP TABLE IF EXISTS public.admin_audit_logs RESTRICT;
DROP TABLE IF EXISTS public.media_items RESTRICT;
DROP TABLE IF EXISTS public.leadership_directory RESTRICT;
DROP TABLE IF EXISTS public.constitution_articles RESTRICT;
DROP TABLE IF EXISTS public.official_documents RESTRICT;
DROP TABLE IF EXISTS public.hero_banners RESTRICT;
DROP TABLE IF EXISTS public.announcements RESTRICT;
DROP TABLE IF EXISTS public.site_settings RESTRICT;
DROP TABLE IF EXISTS public.admin_users RESTRICT;

-- 3. Drop Phase 1 Functions (RESTRICT, not CASCADE)
DROP FUNCTION IF EXISTS public.log_storage_publication(text, text, text, text) RESTRICT;
DROP FUNCTION IF EXISTS public.fn_record_admin_audit() RESTRICT;
DROP FUNCTION IF EXISTS public.is_super_admin() RESTRICT;
DROP FUNCTION IF EXISTS public.has_admin_role(text[]) RESTRICT;
DROP FUNCTION IF EXISTS public.is_active_admin() RESTRICT;
DROP FUNCTION IF EXISTS public.fn_guard_admin_lifecycle() RESTRICT;
DROP FUNCTION IF EXISTS public.fn_enforce_actor_columns() RESTRICT;
DROP FUNCTION IF EXISTS public.set_updated_at() RESTRICT;

COMMIT;
