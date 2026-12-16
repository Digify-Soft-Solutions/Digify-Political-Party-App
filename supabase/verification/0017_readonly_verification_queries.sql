-- ============================================================================
-- Verification Script 0017b: Read-Only POST-MIGRATION Verification (Step 5+)
-- Run ONLY AFTER migrations 0007-0016 have been approved and executed.
-- For pre-migration Step 4 checks, use 0017_pre_migration_readonly_verification.sql.
-- Safe to run anytime after Step 5; performs zero modifications.
-- ============================================================================

SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

SELECT indexname, tablename
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

SELECT routine_name
FROM information_schema.routines
WHERE routine_schema = 'public'
ORDER BY routine_name;

SELECT id, email, full_name, role, is_active
FROM public.admin_users
ORDER BY created_at ASC;

