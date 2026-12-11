-- ============================================================================
-- Migration 0005: Remove Custom Audit Logging Subsystem (Forward Migration)
-- Note: Preserves all 9 remaining tables, RLS policies, admin_users,
--       Storage buckets, and Supabase's native Auth/platform logs.
--       Do NOT execute remotely without explicit approval & backup.
-- ============================================================================

BEGIN;

-- 1. Drop custom audit triggers from all 9 operational/content tables
DROP TRIGGER IF EXISTS trg_audit_admin_users ON public.admin_users;
DROP TRIGGER IF EXISTS trg_audit_site_settings ON public.site_settings;
DROP TRIGGER IF EXISTS trg_audit_announcements ON public.announcements;
DROP TRIGGER IF EXISTS trg_audit_hero_banners ON public.hero_banners;
DROP TRIGGER IF EXISTS trg_audit_official_documents ON public.official_documents;
DROP TRIGGER IF EXISTS trg_audit_constitution_articles ON public.constitution_articles;
DROP TRIGGER IF EXISTS trg_audit_leadership_directory ON public.leadership_directory;
DROP TRIGGER IF EXISTS trg_audit_media_items ON public.media_items;
DROP TRIGGER IF EXISTS trg_audit_technical_issues ON public.technical_issues;

-- 2. Drop custom audit functions (RESTRICT, never CASCADE)
DROP FUNCTION IF EXISTS public.log_storage_publication(text, text, text, text) RESTRICT;
DROP FUNCTION IF EXISTS public.fn_record_admin_audit() RESTRICT;

-- 3. Drop custom audit log policy and table
DROP POLICY IF EXISTS admin_audit_logs_read ON public.admin_audit_logs;
DROP TABLE IF EXISTS public.admin_audit_logs RESTRICT;

COMMIT;

