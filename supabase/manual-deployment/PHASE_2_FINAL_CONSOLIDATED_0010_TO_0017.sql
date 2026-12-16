-- ============================================================================
-- RPP Akhand Bharat — Final Hardened Phase 2 Consolidated SQL (0010 to 0017)
-- Single-transaction execution for 0010-0016, followed by 0017 verification.
-- Preconditions: Migrations 0007, 0008, and 0009 must already be applied.
-- Preserves: Existing auth.users, admin_users (Super Admin), and 3 site_settings.
-- Zero Digify ERP dependencies. Zero demonstration data.
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- PRECONDITION CHECKS (Aborts entire transaction if 0007-0009 or Phase 1 missing)
-- ----------------------------------------------------------------------------
DO $$
DECLARE
  v_default_status text;
BEGIN
  IF to_regprocedure('public.set_updated_at()') IS NULL
     OR to_regprocedure('public.is_super_admin()') IS NULL
     OR to_regprocedure('public.has_admin_role(text[])') IS NULL THEN
    RAISE EXCEPTION 'Precondition failed: Phase 1 helper functions missing.';
  END IF;

  IF to_regclass('public.admin_users') IS NULL
     OR to_regclass('public.site_settings') IS NULL
     OR to_regclass('public.leadership_directory') IS NULL THEN
    RAISE EXCEPTION 'Precondition failed: Phase 1 core tables missing.';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'hero_banners'
      AND column_name = 'placement'
  ) THEN
    RAISE EXCEPTION 'Precondition failed: Migration 0007 (hero_banners.placement) is not applied.';
  END IF;

  IF to_regclass('public.org_units') IS NULL
     OR NOT EXISTS (
       SELECT 1 FROM pg_trigger
       WHERE tgrelid = 'public.org_units'::regclass
         AND tgname = 'trg_validate_org_unit_hierarchy'
         AND NOT tgisinternal
     ) THEN
    RAISE EXCEPTION 'Precondition failed: Migration 0008 (public.org_units + hierarchy trigger) is not applied.';
  END IF;

  IF to_regclass('public.party_members') IS NULL
     OR to_regclass('public.fund_collections') IS NULL THEN
    RAISE EXCEPTION 'Precondition failed: Migration 0009 (public.party_members / public.fund_collections) is not applied.';
  END IF;

  SELECT column_default INTO v_default_status
  FROM information_schema.columns
  WHERE table_schema = 'public'
    AND table_name = 'fund_collections'
    AND column_name = 'payment_status';

  IF COALESCE(v_default_status, '') NOT LIKE '%pending%' THEN
    RAISE EXCEPTION 'Precondition failed: Migration 0009 default payment_status must be pending (got %).', v_default_status;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgrelid = 'public.fund_collections'::regclass
      AND tgname = 'trg_protect_verified_fund_collection'
      AND NOT tgisinternal
  ) OR NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgrelid = 'public.fund_collections'::regclass
      AND tgname = 'trg_prevent_protected_fund_deletion'
      AND NOT tgisinternal
  ) OR NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgrelid = 'public.party_members'::regclass
      AND tgname = 'trg_normalize_party_member_fields'
      AND NOT tgisinternal
  ) THEN
    RAISE EXCEPTION 'Precondition failed: Migration 0009 integrity triggers are missing.';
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
  org_unit_id uuid NOT NULL REFERENCES public.org_units(id) ON DELETE RESTRICT,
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
  submitted_by_name text NOT NULL CHECK (char_length(trim(submitted_by_name)) >= 2),
  org_unit_id uuid NOT NULL REFERENCES public.org_units(id) ON DELETE RESTRICT,
  payload_json jsonb NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'returned', 'rejected')),
  review_note text NOT NULL DEFAULT '',
  reviewed_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.org_approval_submissions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.org_approval_submissions FROM PUBLIC, anon, authenticated;

-- Consistently enforce disabled optional levels (tehsil, booth) across leadership, offices & submissions
CREATE OR REPLACE FUNCTION public.fn_reject_disabled_org_levels()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_level text;
BEGIN
  IF TG_TABLE_NAME IN ('leadership_directory', 'party_offices') THEN
    v_level := NEW.org_level;
  ELSIF TG_TABLE_NAME = 'org_approval_submissions' THEN
    v_level := COALESCE(NEW.payload_json->>'org_level', '');
  END IF;

  IF v_level IN ('tehsil', 'booth') THEN
    RAISE EXCEPTION 'Optional level "%" is currently disabled until organizational placement is confirmed.', v_level
      USING ERRCODE = '22023';
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.fn_reject_disabled_org_levels() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_leadership_reject_disabled_levels ON public.leadership_directory;
CREATE TRIGGER trg_leadership_reject_disabled_levels
  BEFORE INSERT OR UPDATE OF org_level ON public.leadership_directory
  FOR EACH ROW EXECUTE FUNCTION public.fn_reject_disabled_org_levels();

DROP TRIGGER IF EXISTS trg_offices_reject_disabled_levels ON public.party_offices;
CREATE TRIGGER trg_offices_reject_disabled_levels
  BEFORE INSERT OR UPDATE OF org_level ON public.party_offices
  FOR EACH ROW EXECUTE FUNCTION public.fn_reject_disabled_org_levels();

DROP TRIGGER IF EXISTS trg_submissions_reject_disabled_levels ON public.org_approval_submissions;
CREATE TRIGGER trg_submissions_reject_disabled_levels
  BEFORE INSERT OR UPDATE OF payload_json ON public.org_approval_submissions
  FOR EACH ROW EXECUTE FUNCTION public.fn_reject_disabled_org_levels();

-- ----------------------------------------------------------------------------
-- 0012 — Database Functions & Secure RPCs (Fail-Closed SECURITY DEFINER)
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
  IF COALESCE(public.is_super_admin(), false) IS NOT TRUE THEN
    RAISE EXCEPTION 'Only active Super Admins may access aggregate analytics.' USING ERRCODE = '42501';
  END IF;

  IF p_gender IS NULL OR p_gender NOT IN ('all', 'male', 'female', 'other') THEN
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

  INSERT INTO public.member_feedback (member_id, auth_user_id, category, sender_name, sender_contact, subject, message, status)
  VALUES (v_member_id, v_uid, p_category, p_sender_name, p_sender_contact, p_subject, p_message, 'new')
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
  IF v_uid IS NULL OR COALESCE(public.has_admin_role(ARRAY['super_admin', 'content_editor']), false) IS NOT TRUE THEN
    RAISE EXCEPTION 'Unauthorized submission review.' USING ERRCODE = '42501';
  END IF;

  IF p_decision IS NULL OR p_decision NOT IN ('approved', 'returned', 'rejected') THEN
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

-- Secure Super Admin RPC for managing party_members without expanding member UPDATE grants
CREATE OR REPLACE FUNCTION public.admin_manage_party_member(
  p_member_id uuid,
  p_org_unit_id uuid DEFAULT NULL,
  p_membership_tier text DEFAULT NULL,
  p_is_office_bearer boolean DEFAULT NULL,
  p_status text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF COALESCE(public.is_super_admin(), false) IS NOT TRUE THEN
    RAISE EXCEPTION 'Only active Super Admins may modify member status or organizational assignment.' USING ERRCODE = '42501';
  END IF;

  UPDATE public.party_members
  SET org_unit_id = COALESCE(p_org_unit_id, org_unit_id),
      membership_tier = COALESCE(p_membership_tier, membership_tier),
      is_office_bearer = COALESCE(p_is_office_bearer, is_office_bearer),
      status = COALESCE(p_status, status)
  WHERE id = p_member_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Party member not found.' USING ERRCODE = 'P0002';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.admin_manage_party_member(uuid, uuid, text, boolean, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_manage_party_member(uuid, uuid, text, boolean, text) TO authenticated;

-- Secure Super Admin RPC for payment verification & refunds (no direct client UPDATE on fund_collections)
CREATE OR REPLACE FUNCTION public.admin_update_fund_status(
  p_fund_id uuid,
  p_new_status text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_current_status text;
BEGIN
  IF COALESCE(public.is_super_admin(), false) IS NOT TRUE THEN
    RAISE EXCEPTION 'Only active Super Admins may verify, fail, or refund fund collections.' USING ERRCODE = '42501';
  END IF;

  IF p_new_status IS NULL OR p_new_status NOT IN ('verified', 'failed', 'refunded') THEN
    RAISE EXCEPTION 'Invalid target payment status.' USING ERRCODE = '22023';
  END IF;

  SELECT payment_status INTO v_current_status
  FROM public.fund_collections
  WHERE id = p_fund_id
  FOR UPDATE;

  IF v_current_status IS NULL THEN
    RAISE EXCEPTION 'Fund collection record not found.' USING ERRCODE = 'P0002';
  END IF;

  IF v_current_status = 'pending' AND p_new_status NOT IN ('verified', 'failed') THEN
    RAISE EXCEPTION 'Pending fund record can only transition to verified or failed.' USING ERRCODE = '22023';
  ELSIF v_current_status = 'verified' AND p_new_status <> 'refunded' THEN
    RAISE EXCEPTION 'Verified fund record can only transition to refunded.' USING ERRCODE = '22023';
  ELSIF v_current_status IN ('failed', 'refunded') THEN
    RAISE EXCEPTION 'Fund record in status % is terminal.', v_current_status USING ERRCODE = '22023';
  END IF;

  UPDATE public.fund_collections
  SET payment_status = p_new_status
  WHERE id = p_fund_id;
END;
$$;

REVOKE ALL ON FUNCTION public.admin_update_fund_status(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_update_fund_status(uuid, text) TO authenticated;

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
-- org_units: anon gets active public columns only; authenticated gets full SELECT, super_admin writes
GRANT SELECT (id, code, name_en, name_hi, level, parent_id) ON public.org_units TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.org_units TO authenticated;

DROP POLICY IF EXISTS org_units_public_read ON public.org_units;
CREATE POLICY org_units_public_read ON public.org_units
  FOR SELECT TO anon, authenticated USING (is_active = true);

DROP POLICY IF EXISTS org_units_super_write ON public.org_units;
CREATE POLICY org_units_super_write ON public.org_units
  FOR ALL TO authenticated
  USING (COALESCE(public.is_super_admin(), false))
  WITH CHECK (COALESCE(public.is_super_admin(), false));

-- party_members: zero anon access; members can read own row & update only (full_name, mobile_number);
-- Super Admins insert/delete via RLS or update status/tier/org_unit via admin_manage_party_member RPC
GRANT SELECT, INSERT, DELETE ON public.party_members TO authenticated;
GRANT UPDATE (full_name, mobile_number) ON public.party_members TO authenticated;

DROP POLICY IF EXISTS party_members_own_read ON public.party_members;
CREATE POLICY party_members_own_read ON public.party_members
  FOR SELECT TO authenticated USING (auth_user_id = auth.uid());

DROP POLICY IF EXISTS party_members_own_update ON public.party_members;
CREATE POLICY party_members_own_update ON public.party_members
  FOR UPDATE TO authenticated
  USING (auth_user_id = auth.uid())
  WITH CHECK (auth_user_id = auth.uid());

DROP POLICY IF EXISTS party_members_admin_read ON public.party_members;
CREATE POLICY party_members_admin_read ON public.party_members
  FOR SELECT TO authenticated
  USING (COALESCE(public.has_admin_role(ARRAY['super_admin', 'support_admin']), false));

DROP POLICY IF EXISTS party_members_super_insert ON public.party_members;
CREATE POLICY party_members_super_insert ON public.party_members
  FOR INSERT TO authenticated
  WITH CHECK (COALESCE(public.is_super_admin(), false));

DROP POLICY IF EXISTS party_members_super_delete ON public.party_members;
CREATE POLICY party_members_super_delete ON public.party_members
  FOR DELETE TO authenticated
  USING (COALESCE(public.is_super_admin(), false));

-- fund_collections: zero anon access; zero client UPDATE/DELETE (status changes must use admin_update_fund_status RPC);
-- inserts must start at payment_status = 'pending' and require Super Admin
GRANT SELECT, INSERT ON public.fund_collections TO authenticated;

DROP POLICY IF EXISTS fund_collections_own_read ON public.fund_collections;
CREATE POLICY fund_collections_own_read ON public.fund_collections
  FOR SELECT TO authenticated USING (
    EXISTS (SELECT 1 FROM public.party_members m WHERE m.id = member_id AND m.auth_user_id = auth.uid())
  );

DROP POLICY IF EXISTS fund_collections_super_select ON public.fund_collections;
CREATE POLICY fund_collections_super_select ON public.fund_collections
  FOR SELECT TO authenticated
  USING (COALESCE(public.is_super_admin(), false));

DROP POLICY IF EXISTS fund_collections_super_insert ON public.fund_collections;
CREATE POLICY fund_collections_super_insert ON public.fund_collections
  FOR INSERT TO authenticated
  WITH CHECK (COALESCE(public.is_super_admin(), false) AND payment_status = 'pending');

-- member_feedback & feedback_replies: zero direct member INSERT (must use submit_member_feedback RPC)
GRANT SELECT ON public.member_feedback TO authenticated;
GRANT UPDATE (status) ON public.member_feedback TO authenticated;
GRANT SELECT, INSERT ON public.feedback_replies TO authenticated;

DROP POLICY IF EXISTS member_feedback_own_read ON public.member_feedback;
CREATE POLICY member_feedback_own_read ON public.member_feedback
  FOR SELECT TO authenticated USING (auth_user_id = auth.uid());

DROP POLICY IF EXISTS member_feedback_admin_read ON public.member_feedback;
CREATE POLICY member_feedback_admin_read ON public.member_feedback
  FOR SELECT TO authenticated
  USING (COALESCE(public.has_admin_role(ARRAY['super_admin', 'support_admin']), false));

DROP POLICY IF EXISTS member_feedback_admin_update ON public.member_feedback;
CREATE POLICY member_feedback_admin_update ON public.member_feedback
  FOR UPDATE TO authenticated
  USING (COALESCE(public.has_admin_role(ARRAY['super_admin', 'support_admin']), false))
  WITH CHECK (COALESCE(public.has_admin_role(ARRAY['super_admin', 'support_admin']), false));

DROP POLICY IF EXISTS feedback_replies_own_read ON public.feedback_replies;
CREATE POLICY feedback_replies_own_read ON public.feedback_replies
  FOR SELECT TO authenticated USING (
    EXISTS (SELECT 1 FROM public.member_feedback f WHERE f.id = feedback_id AND f.auth_user_id = auth.uid())
  );

DROP POLICY IF EXISTS feedback_replies_admin_all ON public.feedback_replies;
CREATE POLICY feedback_replies_admin_all ON public.feedback_replies
  FOR ALL TO authenticated
  USING (COALESCE(public.has_admin_role(ARRAY['super_admin', 'support_admin']), false))
  WITH CHECK (COALESCE(public.has_admin_role(ARRAY['super_admin', 'support_admin']), false));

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
  USING (COALESCE(public.has_admin_role(ARRAY['super_admin', 'content_editor']), false))
  WITH CHECK (COALESCE(public.has_admin_role(ARRAY['super_admin', 'content_editor']), false));

-- org_approval_submissions: zero direct client UPDATE/DELETE (reviews must use review_org_submission RPC)
GRANT SELECT, INSERT ON public.org_approval_submissions TO authenticated;

DROP POLICY IF EXISTS org_submissions_bearer_insert ON public.org_approval_submissions;
CREATE POLICY org_submissions_bearer_insert ON public.org_approval_submissions
  FOR INSERT TO authenticated WITH CHECK (
    submitted_by_auth_id = auth.uid()
    AND status = 'pending'
    AND review_note = ''
    AND reviewed_by IS NULL
    AND reviewed_at IS NULL
    AND EXISTS (
      SELECT 1 FROM public.party_members m
      WHERE m.auth_user_id = auth.uid()
        AND m.is_office_bearer = true
        AND m.status = 'active'
        AND org_approval_submissions.org_unit_id IS NOT NULL
        AND (
          org_approval_submissions.org_unit_id = m.org_unit_id
          OR EXISTS (
            WITH RECURSIVE scope_tree AS (
              SELECT id FROM public.org_units WHERE id = m.org_unit_id
              UNION ALL
              SELECT u.id FROM public.org_units u JOIN scope_tree st ON u.parent_id = st.id
            )
            SELECT 1 FROM scope_tree WHERE id = org_approval_submissions.org_unit_id
          )
        )
    )
  );

DROP POLICY IF EXISTS org_submissions_own_read ON public.org_approval_submissions;
CREATE POLICY org_submissions_own_read ON public.org_approval_submissions
  FOR SELECT TO authenticated USING (submitted_by_auth_id = auth.uid());

DROP POLICY IF EXISTS org_submissions_admin_read ON public.org_approval_submissions;
CREATE POLICY org_submissions_admin_read ON public.org_approval_submissions
  FOR SELECT TO authenticated
  USING (COALESCE(public.has_admin_role(ARRAY['super_admin', 'content_editor']), false));

-- ----------------------------------------------------------------------------
-- 0015 — Storage Bucket Verification & Hardening (Portraits, Banners & PDFs)
-- ----------------------------------------------------------------------------
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('public-media', 'public-media', true, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('private-media-drafts', 'private-media-drafts', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('public-docs', 'public-docs', true, 10485760, ARRAY['application/pdf']),
  ('private-docs-drafts', 'private-docs-drafts', false, 10485760, ARRAY['application/pdf'])
ON CONFLICT (id) DO UPDATE
SET public = EXCLUDED.public,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

-- ----------------------------------------------------------------------------
-- 0016 — Append-Only Security Audit Events (No PII in summary)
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
  FOR SELECT TO authenticated USING (COALESCE(public.is_super_admin(), false));

CREATE INDEX IF NOT EXISTS idx_security_audit_cursor
  ON public.security_audit_events (created_at DESC, id DESC);

-- Prevent UPDATE or DELETE on security_audit_events (append-only immutability)
CREATE OR REPLACE FUNCTION public.fn_prevent_audit_mutation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  RAISE EXCEPTION 'security_audit_events is append-only and cannot be modified or deleted.' USING ERRCODE = '42501';
END;
$$;

REVOKE ALL ON FUNCTION public.fn_prevent_audit_mutation() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_prevent_audit_mutation ON public.security_audit_events;
CREATE TRIGGER trg_prevent_audit_mutation
  BEFORE UPDATE OR DELETE ON public.security_audit_events
  FOR EACH ROW EXECUTE FUNCTION public.fn_prevent_audit_mutation();

CREATE OR REPLACE FUNCTION public.fn_log_sensitive_security_event()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_role text;
BEGIN
  SELECT role INTO v_role FROM public.admin_users WHERE id = v_uid AND is_active = true LIMIT 1;
  IF v_role IS NULL AND v_uid IS NOT NULL THEN
    v_role := 'authenticated';
  ELSIF v_role IS NULL THEN
    v_role := 'system';
  END IF;

  INSERT INTO public.security_audit_events (actor_auth_id, actor_role, event_type, entity_table, entity_id, summary)
  VALUES (
    v_uid,
    v_role,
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
  AFTER INSERT OR UPDATE OR DELETE ON public.party_members
  FOR EACH ROW EXECUTE FUNCTION public.fn_log_sensitive_security_event();

DROP TRIGGER IF EXISTS trg_audit_fund_collections ON public.fund_collections;
CREATE TRIGGER trg_audit_fund_collections
  AFTER INSERT OR UPDATE OR DELETE ON public.fund_collections
  FOR EACH ROW EXECUTE FUNCTION public.fn_log_sensitive_security_event();

-- ----------------------------------------------------------------------------
-- PRE-COMMIT SECURITY ASSERTIONS (Aborts and rolls back entire transaction on fail)
-- ----------------------------------------------------------------------------
DO $$
DECLARE
  v_unprotected_table text;
  v_anon_write_table text;
  v_storage_rls boolean;
  v_storage_anon_write text;
  v_super_admin_count bigint;
  v_settings_count bigint;
BEGIN
  -- 1. Every table in public schema must have RLS enabled
  SELECT tablename INTO v_unprotected_table
  FROM pg_tables
  WHERE schemaname = 'public' AND rowsecurity = false
  LIMIT 1;
  IF v_unprotected_table IS NOT NULL THEN
    RAISE EXCEPTION 'Security assertion failed: RLS is disabled on public.%', v_unprotected_table;
  END IF;

  -- 2. Zero anon write privileges on any public table
  SELECT table_name INTO v_anon_write_table
  FROM information_schema.table_privileges
  WHERE table_schema = 'public'
    AND grantee = 'anon'
    AND privilege_type IN ('INSERT', 'UPDATE', 'DELETE', 'TRUNCATE')
  LIMIT 1;
  IF v_anon_write_table IS NOT NULL THEN
    RAISE EXCEPTION 'Security assertion failed: anon has write privilege on public.%', v_anon_write_table;
  END IF;

  -- 3. Direct client bypasses must remain revoked
  IF EXISTS (
    SELECT 1 FROM information_schema.table_privileges
    WHERE table_schema = 'public' AND grantee = 'authenticated'
      AND table_name IN ('member_feedback', 'security_audit_events')
      AND privilege_type = 'INSERT'
  ) THEN
    RAISE EXCEPTION 'Security assertion failed: authenticated must not have direct INSERT on member_feedback or security_audit_events';
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.table_privileges
    WHERE table_schema = 'public' AND grantee = 'authenticated'
      AND table_name IN ('fund_collections', 'org_approval_submissions', 'security_audit_events')
      AND privilege_type IN ('UPDATE', 'DELETE')
  ) THEN
    RAISE EXCEPTION 'Security assertion failed: authenticated must not have direct UPDATE/DELETE on fund_collections, org_approval_submissions, or security_audit_events';
  END IF;

  -- 4. Critical triggers must exist and be enabled
  IF (
    SELECT count(*) FROM pg_trigger
    WHERE tgname IN (
      'trg_prevent_audit_mutation',
      'trg_audit_party_members',
      'trg_audit_fund_collections',
      'trg_leadership_reject_disabled_levels',
      'trg_offices_reject_disabled_levels',
      'trg_submissions_reject_disabled_levels'
    )
    AND NOT tgisinternal
    AND tgenabled <> 'D'
  ) < 6 THEN
    RAISE EXCEPTION 'Security assertion failed: one or more critical triggers are missing or disabled';
  END IF;

  -- 5. All 5 SECURITY DEFINER RPCs must exist
  IF (
    SELECT count(*) FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'
      AND p.prosecdef = true
      AND p.proname IN (
        'get_hierarchy_analytics',
        'submit_member_feedback',
        'review_org_submission',
        'admin_manage_party_member',
        'admin_update_fund_status'
      )
  ) < 5 THEN
    RAISE EXCEPTION 'Security assertion failed: one or more SECURITY DEFINER RPCs are missing';
  END IF;

  -- 6. Storage RLS must be enabled and anon must have zero write policies on storage.objects
  SELECT relrowsecurity INTO v_storage_rls
  FROM pg_class c
  JOIN pg_namespace n ON n.oid = c.relnamespace
  WHERE n.nspname = 'storage' AND c.relname = 'objects';

  IF v_storage_rls IS NOT TRUE THEN
    RAISE EXCEPTION 'Security assertion failed: RLS is disabled on storage.objects';
  END IF;

  SELECT policyname INTO v_storage_anon_write
  FROM pg_policies
  WHERE schemaname = 'storage'
    AND tablename = 'objects'
    AND 'anon' = ANY(roles)
    AND cmd IN ('INSERT', 'UPDATE', 'DELETE', 'ALL')
  LIMIT 1;
  IF v_storage_anon_write IS NOT NULL THEN
    RAISE EXCEPTION 'Security assertion failed: anon write policy (%) found on storage.objects', v_storage_anon_write;
  END IF;

  -- 7. Existing active Super Admin and 3 site_settings records must remain intact
  SELECT count(*) INTO v_super_admin_count
  FROM public.admin_users
  WHERE role = 'super_admin' AND is_active = true;
  IF v_super_admin_count < 1 THEN
    RAISE EXCEPTION 'Security assertion failed: no active super_admin found in public.admin_users';
  END IF;

  SELECT count(*) INTO v_settings_count
  FROM public.site_settings
  WHERE key IN ('contact_config', 'feedback_auto_reply', 'privacy_policy_summary');
  IF v_settings_count < 3 THEN
    RAISE EXCEPTION 'Security assertion failed: expected 3 site_settings keys, found %', v_settings_count;
  END IF;
END $$;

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
SELECT 'storage_policy', tablename || '.' || policyname, cmd || ' TO ' || array_to_string(roles, ',')
FROM pg_policies
WHERE schemaname = 'storage' AND tablename = 'objects'
UNION ALL
SELECT 'table_grant', table_name || ' -> ' || grantee, string_agg(privilege_type, ', ' ORDER BY privilege_type)
FROM information_schema.table_privileges
WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated')
GROUP BY table_name, grantee
UNION ALL
SELECT 'column_grant', table_name || '.' || column_name || ' -> ' || grantee, string_agg(privilege_type, ', ' ORDER BY privilege_type)
FROM information_schema.column_privileges
WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated')
GROUP BY table_name, column_name, grantee
UNION ALL
SELECT 'function_priv', p.proname, 'secdef=' || p.prosecdef::text || ', acl=' || COALESCE(array_to_string(p.proacl, '; '), 'default')
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.proname IN (
    'get_hierarchy_analytics',
    'submit_member_feedback',
    'review_org_submission',
    'admin_manage_party_member',
    'admin_update_fund_status',
    'fn_reject_disabled_org_levels',
    'fn_prevent_audit_mutation',
    'fn_log_sensitive_security_event'
  )
UNION ALL
SELECT 'trigger', tgrelid::regclass::text || '.' || tgname, 'tgenabled=' || tgenabled::text
FROM pg_trigger
WHERE tgrelid IN (
  'public.org_units'::regclass,
  'public.party_members'::regclass,
  'public.fund_collections'::regclass,
  'public.member_feedback'::regclass,
  'public.party_offices'::regclass,
  'public.leadership_directory'::regclass,
  'public.org_approval_submissions'::regclass,
  'public.security_audit_events'::regclass
) AND NOT tgisinternal
UNION ALL
SELECT 'index', tablename || '.' || indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
UNION ALL
SELECT 'storage_bucket', id, 'public=' || public::text || ', max_bytes=' || COALESCE(file_size_limit::text, 'null') || ', mimes=' || COALESCE(array_to_string(allowed_mime_types, ','), 'any')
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
SELECT 'site_settings_preserved', key, 'is_public=' || is_public::text
FROM public.site_settings
UNION ALL
SELECT 'super_admin_preserved', email, 'role=' || role || ', is_active=' || is_active::text
FROM public.admin_users
WHERE role = 'super_admin'
ORDER BY check_type, object_name;

