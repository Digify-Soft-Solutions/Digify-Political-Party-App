-- ============================================================================
-- RPP Akhand Bharat — Phase 2 Rollback Script (0016 down to 0007)
-- WARNING: Destructive for Phase 2 tables only. Preserves Phase 1 foundation,
--          auth.users, admin_users, and original site_settings.
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL.
-- ============================================================================

BEGIN;

-- 0016 Rollback
DROP TRIGGER IF EXISTS trg_audit_fund_collections ON public.fund_collections;
DROP TRIGGER IF EXISTS trg_audit_party_members ON public.party_members;
DROP FUNCTION IF EXISTS public.fn_log_sensitive_security_event();
DROP TRIGGER IF EXISTS trg_prevent_audit_mutation ON public.security_audit_events;
DROP FUNCTION IF EXISTS public.fn_prevent_audit_mutation();
DROP TABLE IF EXISTS public.security_audit_events;

-- 0012 RPCs Rollback
DROP FUNCTION IF EXISTS public.admin_update_fund_status(uuid, text);
DROP FUNCTION IF EXISTS public.admin_manage_party_member(uuid, uuid, text, boolean, text);
DROP FUNCTION IF EXISTS public.review_org_submission(uuid, text, text);
DROP FUNCTION IF EXISTS public.submit_member_feedback(text, text, text, text, text);
DROP FUNCTION IF EXISTS public.get_hierarchy_analytics(uuid, text);

-- 0011 Rollback
DROP TRIGGER IF EXISTS trg_submissions_reject_disabled_levels ON public.org_approval_submissions;
DROP TRIGGER IF EXISTS trg_offices_reject_disabled_levels ON public.party_offices;
DROP TRIGGER IF EXISTS trg_leadership_reject_disabled_levels ON public.leadership_directory;
DROP FUNCTION IF EXISTS public.fn_reject_disabled_org_levels();
DROP TABLE IF EXISTS public.org_approval_submissions;
DROP TRIGGER IF EXISTS trg_party_offices_updated_at ON public.party_offices;
DROP TABLE IF EXISTS public.party_offices;
ALTER TABLE public.leadership_directory
  DROP CONSTRAINT IF EXISTS chk_leadership_org_level,
  DROP COLUMN IF EXISTS source,
  DROP COLUMN IF EXISTS geo_assignment,
  DROP COLUMN IF EXISTS org_unit_id,
  DROP COLUMN IF EXISTS org_level;

-- 0010 Rollback
DROP TABLE IF EXISTS public.feedback_replies;
DROP TRIGGER IF EXISTS trg_member_feedback_updated_at ON public.member_feedback;
DROP TABLE IF EXISTS public.member_feedback;

-- 0009 Rollback
DROP TRIGGER IF EXISTS trg_prevent_protected_fund_deletion ON public.fund_collections;
DROP FUNCTION IF EXISTS public.fn_prevent_protected_fund_deletion();
DROP TRIGGER IF EXISTS trg_protect_verified_fund_collection ON public.fund_collections;
DROP FUNCTION IF EXISTS public.fn_protect_verified_fund_collection();
DROP TABLE IF EXISTS public.fund_collections;
DROP TRIGGER IF EXISTS trg_party_members_updated_at ON public.party_members;
DROP TRIGGER IF EXISTS trg_normalize_party_member_fields ON public.party_members;
DROP FUNCTION IF EXISTS public.fn_normalize_party_member_fields();
DROP TABLE IF EXISTS public.party_members;

-- 0008 Rollback
DROP TRIGGER IF EXISTS trg_validate_org_unit_hierarchy ON public.org_units;
DROP FUNCTION IF EXISTS public.fn_validate_org_unit_hierarchy();
DROP TABLE IF EXISTS public.org_units;

-- 0007 Rollback
DELETE FROM public.site_settings WHERE key = 'feedback_auto_reply';
ALTER TABLE public.hero_banners
  DROP CONSTRAINT IF EXISTS chk_hero_banners_placement,
  DROP COLUMN IF EXISTS placement;

COMMIT;

