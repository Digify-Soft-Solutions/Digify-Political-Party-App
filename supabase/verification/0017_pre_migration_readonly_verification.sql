-- ============================================================================
-- Verification Script 0017a: Read-Only PRE-MIGRATION Verification (Step 4)
-- Safe to run on the existing Phase 1 database BEFORE executing 0007-0016.
-- Does NOT reference nonexistent Phase 2 tables.
-- ============================================================================

-- 1. Database size
SELECT pg_size_pretty(pg_database_size(current_database())) AS database_size;

-- 2. Existing public tables & RLS status
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

-- 3. Existing row counts across Phase 1 tables
SELECT 'admin_users' AS table_name, count(*) AS row_count FROM public.admin_users
UNION ALL SELECT 'site_settings', count(*) FROM public.site_settings
UNION ALL SELECT 'announcements', count(*) FROM public.announcements
UNION ALL SELECT 'hero_banners', count(*) FROM public.hero_banners
UNION ALL SELECT 'official_documents', count(*) FROM public.official_documents
UNION ALL SELECT 'constitution_articles', count(*) FROM public.constitution_articles
UNION ALL SELECT 'leadership_directory', count(*) FROM public.leadership_directory
UNION ALL SELECT 'technical_issues', count(*) FROM public.technical_issues;

-- 4. Existing Super Admin / Admin records (no secrets/passwords)
SELECT id, email, full_name, role, is_active, created_at
FROM public.admin_users
ORDER BY created_at ASC;

-- 5. Auth users summary (count + email verification status only)
SELECT id, email, email_confirmed_at IS NOT NULL AS email_confirmed, created_at, last_sign_in_at
FROM auth.users
ORDER BY created_at ASC;

-- 6. Storage buckets & object counts
SELECT b.id AS bucket_id, b.public, count(o.id) AS object_count
FROM storage.buckets b
LEFT JOIN storage.objects o ON o.bucket_id = b.id
GROUP BY b.id, b.public
ORDER BY b.id;

-- 7. Existing indexes & functions
SELECT indexname, tablename FROM pg_indexes WHERE schemaname = 'public' ORDER BY tablename, indexname;
SELECT routine_name FROM information_schema.routines WHERE routine_schema = 'public' ORDER BY routine_name;

