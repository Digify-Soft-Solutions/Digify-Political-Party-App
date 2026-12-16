BEGIN;

CREATE TABLE IF NOT EXISTS public.party_members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_user_id uuid UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL,
  membership_code text NOT NULL UNIQUE CHECK (char_length(trim(membership_code)) >= 3),
  full_name text NOT NULL CHECK (char_length(trim(full_name)) >= 2),
  gender text NOT NULL CHECK (gender IN ('male', 'female', 'other')),
  mobile_number text NOT NULL CHECK (char_length(trim(mobile_number)) BETWEEN 7 AND 20),
  org_unit_id uuid NOT NULL REFERENCES public.org_units(id) ON DELETE RESTRICT,
  membership_tier text NOT NULL CHECK (membership_tier IN ('primary', 'active', 'lifetime')),
  is_office_bearer boolean NOT NULL DEFAULT false,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('pending', 'active', 'suspended')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_party_members_code_upper
  ON public.party_members (upper(trim(membership_code)));

CREATE UNIQUE INDEX IF NOT EXISTS uq_party_members_mobile_normalized
  ON public.party_members (regexp_replace(trim(mobile_number), '[^0-9+]', '', 'g'));

CREATE INDEX IF NOT EXISTS idx_party_members_org_status_created
  ON public.party_members (org_unit_id, status, created_at DESC);

CREATE OR REPLACE FUNCTION public.fn_normalize_party_member_fields()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  NEW.membership_code := upper(trim(NEW.membership_code));
  NEW.mobile_number := regexp_replace(trim(NEW.mobile_number), '\s+', '', 'g');
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.fn_normalize_party_member_fields() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_normalize_party_member_fields ON public.party_members;
CREATE TRIGGER trg_normalize_party_member_fields
  BEFORE INSERT OR UPDATE OF membership_code, mobile_number ON public.party_members
  FOR EACH ROW EXECUTE FUNCTION public.fn_normalize_party_member_fields();

ALTER TABLE public.party_members ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.party_members FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_party_members_updated_at ON public.party_members;
CREATE TRIGGER trg_party_members_updated_at
  BEFORE UPDATE ON public.party_members
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.fund_collections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  member_id uuid REFERENCES public.party_members(id) ON DELETE RESTRICT,
  org_unit_id uuid NOT NULL REFERENCES public.org_units(id) ON DELETE RESTRICT,
  amount_inr numeric(12, 2) NOT NULL CHECK (amount_inr > 0 AND amount_inr <= 100000000.00),
  purpose text NOT NULL CHECK (purpose IN ('membership_fee', 'voluntary_contribution', 'event_support')),
  payment_status text NOT NULL DEFAULT 'pending' CHECK (payment_status IN ('pending', 'verified', 'failed', 'refunded')),
  receipt_number text NOT NULL UNIQUE CHECK (char_length(trim(receipt_number)) >= 3),
  collected_at timestamptz NOT NULL DEFAULT now(),
  recorded_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_fund_collections_receipt_upper
  ON public.fund_collections (upper(trim(receipt_number)));

CREATE INDEX IF NOT EXISTS idx_fund_collections_org_status_collected
  ON public.fund_collections (org_unit_id, payment_status, collected_at DESC);

CREATE OR REPLACE FUNCTION public.fn_protect_verified_fund_collection()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF OLD.payment_status IN ('verified', 'refunded') THEN
    IF NEW.amount_inr IS DISTINCT FROM OLD.amount_inr
       OR NEW.receipt_number IS DISTINCT FROM OLD.receipt_number
       OR NEW.org_unit_id IS DISTINCT FROM OLD.org_unit_id
       OR NEW.member_id IS DISTINCT FROM OLD.member_id
       OR NEW.purpose IS DISTINCT FROM OLD.purpose
       OR NEW.collected_at IS DISTINCT FROM OLD.collected_at THEN
      RAISE EXCEPTION 'Protected fund_collections record (%) cannot have financial fields altered', OLD.id;
    END IF;

    IF OLD.payment_status = 'verified' AND NEW.payment_status NOT IN ('verified', 'refunded') THEN
      RAISE EXCEPTION 'Verified fund_collections record (%) can only transition to refunded', OLD.id;
    END IF;

    IF OLD.payment_status = 'refunded' AND NEW.payment_status IS DISTINCT FROM 'refunded' THEN
      RAISE EXCEPTION 'Refunded fund_collections record (%) is terminal and cannot transition to %', OLD.id, NEW.payment_status;
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.fn_protect_verified_fund_collection() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_protect_verified_fund_collection ON public.fund_collections;
CREATE TRIGGER trg_protect_verified_fund_collection
  BEFORE UPDATE ON public.fund_collections
  FOR EACH ROW EXECUTE FUNCTION public.fn_protect_verified_fund_collection();

CREATE OR REPLACE FUNCTION public.fn_prevent_protected_fund_deletion()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF OLD.payment_status IN ('verified', 'refunded') THEN
    RAISE EXCEPTION 'Cannot delete % fund_collections record (%)', OLD.payment_status, OLD.id;
  END IF;
  RETURN OLD;
END;
$$;

REVOKE ALL ON FUNCTION public.fn_prevent_protected_fund_deletion() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_prevent_protected_fund_deletion ON public.fund_collections;
CREATE TRIGGER trg_prevent_protected_fund_deletion
  BEFORE DELETE ON public.fund_collections
  FOR EACH ROW EXECUTE FUNCTION public.fn_prevent_protected_fund_deletion();

ALTER TABLE public.fund_collections ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.fund_collections FROM PUBLIC, anon, authenticated;

COMMIT;
