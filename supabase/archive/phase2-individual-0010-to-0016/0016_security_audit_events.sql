-- ============================================================================
-- Proposed Migration 0016: Append-Only Security Audit Events
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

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

CREATE TRIGGER trg_audit_party_members
  AFTER INSERT OR UPDATE ON public.party_members
  FOR EACH ROW EXECUTE FUNCTION public.fn_log_sensitive_security_event();

CREATE TRIGGER trg_audit_fund_collections
  AFTER INSERT OR UPDATE ON public.fund_collections
  FOR EACH ROW EXECUTE FUNCTION public.fn_log_sensitive_security_event();

COMMIT;

