-- ============================================================================
-- Proposed Migration 0013: Constraints & Performance Indexes (Pagination & RLS)
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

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

COMMIT;

