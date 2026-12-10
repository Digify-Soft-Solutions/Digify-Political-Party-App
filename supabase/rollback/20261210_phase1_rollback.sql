-- ============================================================================
-- Rollback Script: Phase 1 Foundation (Development Only)
-- Use ONLY if reverting Phase 1 migrations in dev.
-- ============================================================================

DROP POLICY IF EXISTS rpp_storage_admin_delete ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_admin_update ON storage.objects;
DROP POLICY IF EXISTS rpp_storage_admin_insert ON storage.objects;
DROP POLICY IF EXISTS rpp_private_draft_buckets_admin_read ON storage.objects;
DROP POLICY IF EXISTS rpp_public_buckets_read ON storage.objects;

DROP TABLE IF EXISTS public.technical_issues CASCADE;
DROP TABLE IF EXISTS public.admin_audit_logs CASCADE;
DROP TABLE IF EXISTS public.media_items CASCADE;
DROP TABLE IF EXISTS public.leadership_directory CASCADE;
DROP TABLE IF EXISTS public.constitution_articles CASCADE;
DROP TABLE IF EXISTS public.official_documents CASCADE;
DROP TABLE IF EXISTS public.hero_banners CASCADE;
DROP TABLE IF EXISTS public.announcements CASCADE;
DROP TABLE IF EXISTS public.site_settings CASCADE;
DROP TABLE IF EXISTS public.admin_users CASCADE;

DROP FUNCTION IF EXISTS public.fn_record_admin_audit() CASCADE;
DROP FUNCTION IF EXISTS public.is_super_admin() CASCADE;
DROP FUNCTION IF EXISTS public.has_admin_role(text[]) CASCADE;
DROP FUNCTION IF EXISTS public.is_active_admin() CASCADE;
DROP FUNCTION IF EXISTS public.set_updated_at() CASCADE;

