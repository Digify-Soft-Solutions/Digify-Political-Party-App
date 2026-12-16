-- ============================================================================
-- RPP Akhand Bharat — Consolidated Phase 2 Migrations (0010 through 0017)
-- Covers:
--   0010 — Member feedback & replies
--   0011 — Leadership extensions, party offices & org approval submissions
--   0012 — Secure database functions & RPCs
--   0013 — Constraints & performance indexes
--   0014 — Deny-by-default RLS policies & grants
--   0015 — Storage bucket hardening
--   0016 — Append-only security audit events
--   0017 — Post-COMMIT consolidated read-only verification
--
-- Preconditions: Migrations 0007, 0008, and 0009 must already be applied.
-- Preserves: Existing auth.users, admin_users (Super Admin), and site_settings.
-- Zero Digify ERP dependencies. Zero demonstration data.
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- PRECONDITION CHECKS (Aborts entire transaction if 0007, 0008, or 0009 missing)
-- ----------------------------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'hero_banners'
      AND column_name = 'placement'
  ) THEN
    RAISE EXCEPTION 'Precondition failed: Migration 0007 (hero_banners.placement) is not applied.';
  END IF;

  IF to_regclass('public.org_units') IS NULL THEN
    RAISE EXCEPTION 'Precondition failed: Migration 0008 (public.org_units) is not applied.';
  END IF;

  IF to_regclass('public.party_members') IS NULL
     OR to_regclass('public.fund_collections') IS NULL THEN
    RAISE EXCEPTION 'Precondition failed: Migration 0009 (public.party_members / public.fund_collections) is not applied.';
  END IF;
END $$;

-- ----------------------------------------------------------------------------
-- 0010 — Member Feedback & Replies
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.member_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  member_id uuid REFERENCES public.party_members(id) ON DELETE SET NULL,
  auth_user_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  category text NOT NULL CHECK (category IN ('general', 'suggestion', 'membership', 'application', 'organization', 'other')),
  sender_name text NOT NULL CHECK (char_length(trim(sender_name)) >= 2),
  sender_contact text,
  subject text NOT NULL CHECK (char_length(trim(subject)) >= 3),
  message text NOT NULL CHECK (char_length(trim(message)) BETWEEN 10 AND 1000),
  status text NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'under_review', 'replied', 'resolved')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.member_feedback ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.member_feedback FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_member_feedback_updated_at ON public.member_feedback;
CREATE TRIGGER trg_member_feedback_updated_at
  BEFORE UPDATE ON public.member_feedback
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.feedback_replies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  feedback_id uuid NOT NULL REFERENCES public.member_feedback(id) ON DELETE CASCADE,
  author_admin_id uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  author_label text NOT NULL,
  is_automated boolean NOT NULL DEFAULT false,
  message text NOT NULL CHECK (char_length(trim(message)) >= 2),
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.feedback_replies ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.feedback_replies FROM PUBLIC, anon, authenticated;

-- ----------------------------------------------------------------------------
-- 0011 — Leadership Extensions, Party Offices & Approval Submissions
-- ----------------------------------------------------------------------------
ALTER TABLE public.leadership_directory
  ADD COLUMN IF NOT EXISTS org_level text NOT NULL DEFAULT 'national',
  ADD COLUMN IF NOT EXISTS org_unit_id uuid REFERENCES public.org_units(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS geo_assignment text NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS source text NOT NULL DEFAULT 'admin' CHECK (source IN ('admin', 'mobile_submission'));

ALTER TABLE public.leadership_directory
  DROP CONSTRAINT IF EXISTS chk_leadership_org_level;

ALTER TABLE public.leadership_directory
  ADD CONSTRAINT chk_leadership_org_level
  CHECK (org_level IN ('national', 'zone', 'state', 'division', 'district', 'block', 'gram_panchayat', 'tehsil', 'booth'));

CREATE TABLE IF NOT EXISTS public.party_offices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  office_name text NOT NULL CHECK (char_length(trim(office_name)) >= 3),
  office_type text NOT NULL,
  org_level text NOT NULL CHECK (org_level IN ('national', 'zone', 'state', 'division', 'district', 'block', 'gram_panchayat', 'tehsil', 'booth')),
  org_unit_id uuid REFERENCES public.org_units(id) ON DELETE SET NULL,
  state_name text NOT NULL,
  address text NOT NULL CHECK (char_length(trim(address)) >= 5),
  contact_info text,
  is_active boolean NOT NULL DEFAULT true,
  is_published boolean NOT NULL DEFAULT false,
  source text NOT NULL DEFAULT 'admin' CHECK (source IN ('admin', 'mobile_submission')),
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.party_offices ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.party_offices FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_party_offices_updated_at ON public.party_offices;
CREATE TRIGGER trg_party_offices_updated_at
  BEFORE UPDATE ON public.party_offices
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.org_approval_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_type text NOT NULL CHECK (submission_type IN ('leadership', 'office')),
  submitted_by_auth_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  submitted_by_name text NOT NULL,
  org_unit_id uuid REFERENCES public.org_units(id) ON DELETE SET NULL,
  payload_json jsonb NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'returned', 'rejected')),
  review_note text NOT NULL DEFAULT '',
  reviewed_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.org_approval_submissions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.org_approval_submissions FROM PUBLIC, anon, authenticated;

-- ----------------------------------------------------------------------------
-- 0012 — Database Functions & Secure RPCs
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_hierarchy_analytics(
  p_unit_id uuid DEFAULT NULL,
  p_gender text DEFAULT 'all'
)
RETURNS TABLE (
  members_count bigint,
  office_bearers_count bigint,
  funds_collected_inr numeric
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF NOT public.is_super_admin() THEN
    RAISE EXCEPTION 'Only active Super Admins may access aggregate analytics.' USING ERRCODE = '42501';
  END IF;

  IF p_gender NOT IN ('all', 'male', 'female') THEN
    RAISE EXCEPTION 'Invalid gender filter.' USING ERRCODE = '22023';
  END IF;

  RETURN QUERY
  WITH RECURSIVE subtree AS (
    SELECT id FROM public.org_units
    WHERE (p_unit_id IS NOT NULL AND id = p_unit_id)
       OR (p_unit_id IS NULL AND level = 'national')
    UNION ALL
    SELECT u.id FROM public.org_units u
    JOIN subtree s ON u.parent_id = s.id
  )
  SELECT
    (SELECT count(*) FROM public.party_members m
     WHERE m.org_unit_id IN (SELECT id FROM subtree)
       AND m.status = 'active'
       AND (p_gender = 'all' OR m.gender = p_gender)) AS members_count,
    (SELECT count(*) FROM public.party_members m
     WHERE m.org_unit_id IN (SELECT id FROM subtree)
       AND m.status = 'active' AND m.is_office_bearer = true
       AND (p_gender = 'all' OR m.gender = p_gender)) AS office_bearers_count,
    (SELECT COALESCE(sum(f.amount_inr), 0) FROM public.fund_collections f
     LEFT JOIN public.party_members m ON m.id = f.member_id
     WHERE f.org_unit_id IN (SELECT id FROM subtree)
       AND f.payment_status = 'verified'
       AND (p_gender = 'all' OR m.gender = p_gender)) AS funds_collected_inr;
END;
$$;

REVOKE ALL ON FUNCTION public.get_hierarchy_analytics(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_hierarchy_analytics(uuid, text) TO authenticated;

CREATE OR REPLACE FUNCTION public.submit_member_feedback(
  p_category text,
  p_sender_name text,
  p_sender_contact text,
  p_subject text,
  p_message text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_member_id uuid;
  v_fb_id uuid;
  v_ack text;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required.' USING ERRCODE = '42501';
  END IF;

  SELECT id INTO v_member_id FROM public.party_members WHERE auth_user_id = v_uid LIMIT 1;

  INSERT INTO public.member_feedback (member_id, auth_user_id, category, sender_name, sender_contact, subject, message)
  VALUES (v_member_id, v_uid, p_category, p_sender_name, p_sender_contact, p_subject, p_message)
  RETURNING id INTO v_fb_id;

  SELECT value_json->>'message' INTO v_ack
  FROM public.site_settings
  WHERE key = 'feedback_auto_reply';

  INSERT INTO public.feedback_replies (feedback_id, author_label, is_automated, message)
  VALUES (
    v_fb_id,
    'Automated Acknowledgement',
    true,
    COALESCE(v_ack, 'Thank you for sharing your feedback with Rashtriya Parivartan Party (Akhand Bharat).')
  );

  RETURN v_fb_id;
END;
$$;

REVOKE ALL ON FUNCTION public.submit_member_feedback(text, text, text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_member_feedback(text, text, text, text, text) TO authenticated;

CREATE OR REPLACE FUNCTION public.review_org_submission(
  p_submission_id uuid,
  p_decision text,
  p_review_note text DEFAULT ''
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  IF NOT public.has_admin_role(ARRAY['super_admin', 'content_editor']) THEN
    RAISE EXCEPTION 'Unauthorized submission review.' USING ERRCODE = '42501';
  END IF;

  IF p_decision NOT IN ('approved', 'returned', 'rejected') THEN
    RAISE EXCEPTION 'Invalid review decision.' USING ERRCODE = '22023';
  END IF;

  UPDATE public.org_approval_submissions
  SET status = p_decision,
      review_note = COALESCE(p_review_note, ''),
      reviewed_by = v_uid,
      reviewed_at = now()
  WHERE id = p_submission_id AND status = 'pending';

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Pending submission not found.' USING ERRCODE = 'P0002';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.review_org_submission(uuid, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.review_org_submission(uuid, text, text) TO authenticated;

-- ----------------------------------------------------------------------------
-- 0013 — Constraints & Performance Indexes (Pagination & RLS)
-- ----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_admin_users_rls_lookup
  ON public.admin_users (id, role, is_active);

CREATE INDEX IF NOT EXISTS idx_hero_banners_placement_order
  ON public.hero_banners (placement, is_active, sort_order ASC, id ASC);

CREATE INDEX IF NOT EXISTS idx_org_units_level_parent
  ON public.org_units (level, parent_id, is_active);

CREATE INDEX IF NOT EXISTS idx_party_members_unit_gender_status
  ON public.party_members (org_unit_id, gender, status);

CREATE INDEX IF NOT EXISTS idx_party_members_cursor
  ON public.party_members (created_at DESC, id DESC);

CREATE INDEX IF NOT EXISTS idx_fund_collections_unit_status_date
  ON public.fund_collections (org_unit_id, payment_status, collected_at DESC, id DESC);

CREATE INDEX IF NOT EXISTS idx_member_feedback_status_cursor
  ON public.member_feedback (status, created_at DESC, id DESC);

CREATE INDEX IF NOT EXISTS idx_member_feedback_owner
  ON public.member_feedback (auth_user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_feedback_replies_parent
  ON public.feedback_replies (feedback_id, created_at ASC, id ASC);

CREATE INDEX IF NOT EXISTS idx_party_offices_pub_state
  ON public.party_offices (is_published, is_active, state_name ASC, id ASC);

CREATE INDEX IF NOT EXISTS idx_org_submissions_status_cursor
  ON public.org_approval_submissions (status, created_at DESC, id DESC);

-- ----------------------------------------------------------------------------
-- 0014 — Deny-by-Default RLS Policies & Grants
-- ----------------------------------------------------------------------------
-- org_units: public read active columns; authenticated admin full read/write
GRANT SELECT (id, code, name_en, name_hi, level, parent_id) ON public.org_units TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.org_units TO authenticated;

DROP POLICY IF EXISTS org_units_public_read ON public.org_units;
CREATE POLICY org_units_public_read ON public.org_units
  FOR SELECT TO anon, authenticated USING (is_active = true);

DROP POLICY IF EXISTS org_units_super_write ON public.org_units;
CREATE POLICY org_units_super_write ON public.org_units
  FOR ALL TO authenticated USING (public.is_super_admin()) WITH CHECK (public.is_super_admin());

-- party_members: zero anon access; own read; column-scoped own update; super_admin & support_admin read
GRANT SELECT, INSERT ON public.party_members TO authenticated;
GRANT UPDATE (full_name, mobile_number) ON public.party_members TO authenticated;

DROP POLICY IF EXISTS party_members_own_read ON public.party_members;
CREATE POLICY party_members_own_read ON public.party_members
  FOR SELECT TO authenticated USING (auth_user_id = auth.uid());

DROP POLICY IF EXISTS party_members_own_update ON public.party_members;
CREATE POLICY party_members_own_update ON public.party_members
  FOR UPDATE TO authenticated USING (auth_user_id = auth.uid()) WITH CHECK (auth_user_id = auth.uid());

DROP POLICY IF EXISTS party_members_admin_read ON public.party_members;
CREATE POLICY party_members_admin_read ON public.party_members
  FOR SELECT TO authenticated USING (public.has_admin_role(ARRAY['super_admin', 'support_admin']));

DROP POLICY IF EXISTS party_members_super_write ON public.party_members;
CREATE POLICY party_members_super_write ON public.party_members
  FOR ALL TO authenticated USING (public.is_super_admin()) WITH CHECK (public.is_super_admin());

-- fund_collections: zero anon access; zero client DELETE; own receipts + super_admin
GRANT SELECT, INSERT, UPDATE ON public.fund_collections TO authenticated;

DROP POLICY IF EXISTS fund_collections_own_read ON public.fund_collections;
CREATE POLICY fund_collections_own_read ON public.fund_collections
  FOR SELECT TO authenticated USING (
    EXISTS (SELECT 1 FROM public.party_members m WHERE m.id = member_id AND m.auth_user_id = auth.uid())
  );

DROP POLICY IF EXISTS fund_collections_super_all ON public.fund_collections;
CREATE POLICY fund_collections_super_all ON public.fund_collections
  FOR ALL TO authenticated USING (public.is_super_admin()) WITH CHECK (public.is_super_admin());

-- member_feedback & feedback_replies
GRANT SELECT, INSERT, UPDATE ON public.member_feedback TO authenticated;
GRANT SELECT, INSERT ON public.feedback_replies TO authenticated;

DROP POLICY IF EXISTS member_feedback_own_read ON public.member_feedback;
CREATE POLICY member_feedback_own_read ON public.member_feedback
  FOR SELECT TO authenticated USING (auth_user_id = auth.uid());

DROP POLICY IF EXISTS member_feedback_own_insert ON public.member_feedback;
CREATE POLICY member_feedback_own_insert ON public.member_feedback
  FOR INSERT TO authenticated WITH CHECK (auth_user_id = auth.uid());

DROP POLICY IF EXISTS member_feedback_admin_all ON public.member_feedback;
CREATE POLICY member_feedback_admin_all ON public.member_feedback
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'support_admin']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'support_admin']));

DROP POLICY IF EXISTS feedback_replies_own_read ON public.feedback_replies;
CREATE POLICY feedback_replies_own_read ON public.feedback_replies
  FOR SELECT TO authenticated USING (
    EXISTS (SELECT 1 FROM public.member_feedback f WHERE f.id = feedback_id AND f.auth_user_id = auth.uid())
  );

DROP POLICY IF EXISTS feedback_replies_admin_all ON public.feedback_replies;
CREATE POLICY feedback_replies_admin_all ON public.feedback_replies
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'support_admin']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'support_admin']));

-- party_offices & org_approval_submissions
GRANT SELECT (id, office_name, office_type, org_level, state_name, address, contact_info, is_active, is_published)
  ON public.party_offices TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.party_offices TO authenticated;

DROP POLICY IF EXISTS party_offices_public_read ON public.party_offices;
CREATE POLICY party_offices_public_read ON public.party_offices
  FOR SELECT TO anon, authenticated USING (is_published = true AND is_active = true);

DROP POLICY IF EXISTS party_offices_editor_write ON public.party_offices;
CREATE POLICY party_offices_editor_write ON public.party_offices
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

GRANT SELECT, INSERT, UPDATE ON public.org_approval_submissions TO authenticated;

DROP POLICY IF EXISTS org_submissions_bearer_insert ON public.org_approval_submissions;
CREATE POLICY org_submissions_bearer_insert ON public.org_approval_submissions
  FOR INSERT TO authenticated WITH CHECK (
    submitted_by_auth_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.party_members m
      WHERE m.auth_user_id = auth.uid() AND m.is_office_bearer = true AND m.status = 'active'
    )
  );

DROP POLICY IF EXISTS org_submissions_own_read ON public.org_approval_submissions;
CREATE POLICY org_submissions_own_read ON public.org_approval_submissions
  FOR SELECT TO authenticated USING (submitted_by_auth_id = auth.uid());

DROP POLICY IF EXISTS org_submissions_admin_review ON public.org_approval_submissions;
CREATE POLICY org_submissions_admin_review ON public.org_approval_submissions
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

-- ----------------------------------------------------------------------------
-- 0015 — Storage Bucket Hardening (Portraits, Banners & PDFs)
-- ----------------------------------------------------------------------------
UPDATE storage.buckets
SET file_size_limit = 5242880,
    allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp']
WHERE id IN ('public-media', 'private-media-drafts');

UPDATE storage.buckets
SET file_size_limit = 10485760,
    allowed_mime_types = ARRAY['application/pdf']
WHERE id IN ('public-docs', 'private-docs-drafts');

-- ----------------------------------------------------------------------------
-- 0016 — Append-Only Security Audit Events
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.security_audit_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_auth_id uuid,
  actor_role text,
  event_type text NOT NULL,
  entity_table text NOT NULL,
  entity_id text,
  summary text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.security_audit_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.security_audit_events FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.security_audit_events TO authenticated;

DROP POLICY IF EXISTS security_audit_events_super_read ON public.security_audit_events;
CREATE POLICY security_audit_events_super_read ON public.security_audit_events
  FOR SELECT TO authenticated USING (public.is_super_admin());

CREATE INDEX IF NOT EXISTS idx_security_audit_cursor
  ON public.security_audit_events (created_at DESC, id DESC);

CREATE OR REPLACE FUNCTION public.fn_log_sensitive_security_event()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  INSERT INTO public.security_audit_events (actor_auth_id, event_type, entity_table, entity_id, summary)
  VALUES (
    auth.uid(),
    TG_OP,
    TG_TABLE_NAME,
    COALESCE(NEW.id::text, OLD.id::text),
    TG_OP || ' on ' || TG_TABLE_NAME
  );
  RETURN COALESCE(NEW, OLD);
END;
$$;

REVOKE ALL ON FUNCTION public.fn_log_sensitive_security_event() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_audit_party_members ON public.party_members;
CREATE TRIGGER trg_audit_party_members
  AFTER INSERT OR UPDATE ON public.party_members
  FOR EACH ROW EXECUTE FUNCTION public.fn_log_sensitive_security_event();

DROP TRIGGER IF EXISTS trg_audit_fund_collections ON public.fund_collections;
CREATE TRIGGER trg_audit_fund_collections
  AFTER INSERT OR UPDATE ON public.fund_collections
  FOR EACH ROW EXECUTE FUNCTION public.fn_log_sensitive_security_event();

COMMIT;

-- ============================================================================
-- 0017 — Post-COMMIT Consolidated Read-Only Verification
-- Runs AFTER COMMIT so migration errors are strictly separated from verification.
-- Does not expose passwords, tokens, or private credentials.
-- ============================================================================
SELECT 'rls_table' AS check_type, tablename AS object_name, rowsecurity::text AS detail
FROM pg_tables
WHERE schemaname = 'public'
UNION ALL
SELECT 'policy', tablename || '.' || policyname, cmd || ' TO ' || array_to_string(roles, ',')
FROM pg_policies
WHERE schemaname = 'public'
UNION ALL
SELECT 'grant', table_name || ' -> ' || grantee, string_agg(privilege_type, ', ' ORDER BY privilege_type)
FROM information_schema.table_privileges
WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated')
GROUP BY table_name, grantee
UNION ALL
SELECT 'index', tablename || '.' || indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
UNION ALL
SELECT 'trigger', tgrelid::regclass::text || '.' || tgname, 'enabled'
FROM pg_trigger
WHERE tgrelid IN (
  'public.org_units'::regclass,
  'public.party_members'::regclass,
  'public.fund_collections'::regclass,
  'public.member_feedback'::regclass,
  'public.party_offices'::regclass
) AND NOT tgisinternal
UNION ALL
SELECT 'function', routine_name, security_type
FROM information_schema.routines
WHERE routine_schema = 'public'
  AND routine_name IN (
    'get_hierarchy_analytics',
    'submit_member_feedback',
    'review_org_submission',
    'fn_validate_org_unit_hierarchy',
    'fn_normalize_party_member_fields',
    'fn_protect_verified_fund_collection',
    'fn_prevent_protected_fund_deletion',
    'fn_log_sensitive_security_event'
  )
UNION ALL
SELECT 'storage_bucket', id, 'public=' || public::text || ', max_bytes=' || COALESCE(file_size_limit::text, 'null')
FROM storage.buckets
UNION ALL
SELECT 'row_count', 'admin_users', count(*)::text FROM public.admin_users
UNION ALL
SELECT 'row_count', 'site_settings', count(*)::text FROM public.site_settings
UNION ALL
SELECT 'row_count', 'org_units', count(*)::text FROM public.org_units
UNION ALL
SELECT 'row_count', 'party_members', count(*)::text FROM public.party_members
UNION ALL
SELECT 'row_count', 'fund_collections', count(*)::text FROM public.fund_collections
UNION ALL
SELECT 'row_count', 'member_feedback', count(*)::text FROM public.member_feedback
UNION ALL
SELECT 'row_count', 'feedback_replies', count(*)::text FROM public.feedback_replies
UNION ALL
SELECT 'row_count', 'party_offices', count(*)::text FROM public.party_offices
UNION ALL
SELECT 'row_count', 'org_approval_submissions', count(*)::text FROM public.org_approval_submissions
UNION ALL
SELECT 'row_count', 'security_audit_events', count(*)::text FROM public.security_audit_events
UNION ALL
SELECT 'super_admin_preserved', email, 'role=' || role || ', is_active=' || is_active::text
FROM public.admin_users
WHERE role = 'super_admin'
ORDER BY check_type, object_name;

