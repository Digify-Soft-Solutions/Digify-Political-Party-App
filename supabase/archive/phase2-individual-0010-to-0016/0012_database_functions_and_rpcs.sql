-- ============================================================================
-- Proposed Migration 0012: Database Functions & Secure RPCs
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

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

COMMIT;

