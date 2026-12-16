-- ============================================================================
-- Proposed Migration 0011: Leadership Extensions, Party Offices & Approvals
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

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

COMMIT;

