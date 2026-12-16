-- ============================================================================
-- Proposed Migration 0008: Organizational Hierarchy Units (Finalized)
-- Active Levels: national -> zone -> state -> division -> district -> block -> gram_panchayat
-- Optional Levels (tehsil, booth): Disabled at trigger level until confirmed
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

CREATE TABLE IF NOT EXISTS public.org_units (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE CHECK (char_length(trim(code)) >= 2),
  name_en text NOT NULL CHECK (char_length(trim(name_en)) >= 2),
  name_hi text NOT NULL CHECK (char_length(trim(name_hi)) >= 1),
  level text NOT NULL CHECK (
    level IN (
      'national', 'zone', 'state', 'division',
      'district', 'block', 'gram_panchayat', 'tehsil', 'booth'
    )
  ),
  parent_id uuid REFERENCES public.org_units(id) ON DELETE RESTRICT,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT chk_org_units_no_self_parent
    CHECK (parent_id IS NULL OR parent_id <> id),

  CONSTRAINT chk_org_units_root_parent
    CHECK (
      (level = 'national' AND parent_id IS NULL)
      OR (level <> 'national' AND parent_id IS NOT NULL)
    )
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_org_units_single_national
  ON public.org_units ((level))
  WHERE level = 'national';

CREATE INDEX IF NOT EXISTS idx_org_units_parent_level_active
  ON public.org_units (parent_id, level, is_active, name_en);

CREATE OR REPLACE FUNCTION public.fn_validate_org_unit_hierarchy()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_parent_level text;
  v_cursor uuid;
  v_depth integer := 0;
BEGIN
  -- Enforce immutability of organizational level after creation
  IF TG_OP = 'UPDATE' AND NEW.level IS DISTINCT FROM OLD.level THEN
    RAISE EXCEPTION 'org_unit level is immutable after creation (cannot change % to %)', OLD.level, NEW.level;
  END IF;

  IF NEW.level = 'national' THEN
    RETURN NEW;
  END IF;

  -- Serialize hierarchy writes to prevent concurrent cycle / parent-level races
  PERFORM pg_advisory_xact_lock(hashtext('rpp_org_units_hierarchy_lock'));

  SELECT level INTO v_parent_level
  FROM public.org_units
  WHERE id = NEW.parent_id
  FOR SHARE;

  IF v_parent_level IS NULL THEN
    RAISE EXCEPTION 'Parent org_unit (%) does not exist', NEW.parent_id;
  END IF;

  CASE NEW.level
    WHEN 'zone' THEN
      IF v_parent_level <> 'national' THEN
        RAISE EXCEPTION 'zone must have a national parent (got %)', v_parent_level;
      END IF;
    WHEN 'state' THEN
      IF v_parent_level <> 'zone' THEN
        RAISE EXCEPTION 'state must have a zone parent (got %)', v_parent_level;
      END IF;
    WHEN 'division' THEN
      IF v_parent_level <> 'state' THEN
        RAISE EXCEPTION 'division must have a state parent (got %)', v_parent_level;
      END IF;
    WHEN 'district' THEN
      IF v_parent_level <> 'division' THEN
        RAISE EXCEPTION 'district must have a division parent (got %)', v_parent_level;
      END IF;
    WHEN 'block' THEN
      IF v_parent_level <> 'district' THEN
        RAISE EXCEPTION 'block must have a district parent (got %)', v_parent_level;
      END IF;
    WHEN 'gram_panchayat' THEN
      IF v_parent_level <> 'block' THEN
        RAISE EXCEPTION 'gram_panchayat must have a block parent (got %)', v_parent_level;
      END IF;
    WHEN 'tehsil', 'booth' THEN
      RAISE EXCEPTION 'Optional level "%" is currently disabled until organizational placement is confirmed', NEW.level;
    ELSE
      RAISE EXCEPTION 'Unsupported org_unit level: %', NEW.level;
  END CASE;

  v_cursor := NEW.parent_id;
  WHILE v_cursor IS NOT NULL LOOP
    IF v_cursor = NEW.id THEN
      RAISE EXCEPTION 'Circular parent-child relationship detected for org_unit %', NEW.id;
    END IF;
    v_depth := v_depth + 1;
    IF v_depth > 20 THEN
      RAISE EXCEPTION 'Hierarchy depth exceeded maximum limit (20)';
    END IF;
    SELECT parent_id INTO v_cursor
    FROM public.org_units
    WHERE id = v_cursor;
  END LOOP;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.fn_validate_org_unit_hierarchy() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_validate_org_unit_hierarchy ON public.org_units;
CREATE TRIGGER trg_validate_org_unit_hierarchy
  BEFORE INSERT OR UPDATE OF parent_id, level ON public.org_units
  FOR EACH ROW
  EXECUTE FUNCTION public.fn_validate_org_unit_hierarchy();

ALTER TABLE public.org_units ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.org_units FROM PUBLIC, anon, authenticated;

COMMIT;
