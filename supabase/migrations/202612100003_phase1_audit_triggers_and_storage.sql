-- ============================================================================
-- Migration 0003: Server-Side Audit Triggers & Segregated Storage Buckets
-- ============================================================================

-- 1. Trusted Server-Side Audit Trigger Function (Tamper-Resistant)
CREATE OR REPLACE FUNCTION public.fn_record_admin_audit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor_id uuid := auth.uid();
  v_actor_email text;
  v_entity_id text;
  v_summary text;
  v_meta jsonb := '{}'::jsonb;
BEGIN
  IF v_actor_id IS NOT NULL THEN
    SELECT email INTO v_actor_email FROM public.admin_users WHERE id = v_actor_id;
  END IF;

  IF TG_TABLE_NAME = 'site_settings' THEN
    v_entity_id := COALESCE(NEW.key, OLD.key);
    -- Never log private setting payloads in audit metadata
    v_meta := jsonb_build_object(
      'key', v_entity_id,
      'is_public', COALESCE(NEW.is_public, OLD.is_public)
    );
  ELSE
    v_entity_id := COALESCE(NEW.id::text, OLD.id::text);
    IF TG_OP = 'UPDATE' AND TG_TABLE_NAME = 'admin_users' THEN
      v_meta := jsonb_build_object(
        'old_role', OLD.role,
        'new_role', NEW.role,
        'old_active', OLD.is_active,
        'new_active', NEW.is_active
      );
    END IF;
  END IF;

  v_summary := TG_OP || ' on ' || TG_TABLE_NAME || ' (' || v_entity_id || ')';

  INSERT INTO public.admin_audit_logs (
    actor_id, actor_email, action, entity_table, entity_id, summary, metadata
  ) VALUES (
    v_actor_id, v_actor_email, TG_OP, TG_TABLE_NAME, v_entity_id, v_summary, v_meta
  );

  RETURN COALESCE(NEW, OLD);
END;
$$;

REVOKE ALL ON FUNCTION public.fn_record_admin_audit() FROM PUBLIC, anon, authenticated;

-- Attach audit triggers to all administrative & content tables
CREATE TRIGGER trg_audit_admin_users
  AFTER INSERT OR UPDATE OR DELETE ON public.admin_users
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

CREATE TRIGGER trg_audit_site_settings
  AFTER INSERT OR UPDATE OR DELETE ON public.site_settings
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

CREATE TRIGGER trg_audit_announcements
  AFTER INSERT OR UPDATE OR DELETE ON public.announcements
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

CREATE TRIGGER trg_audit_hero_banners
  AFTER INSERT OR UPDATE OR DELETE ON public.hero_banners
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

CREATE TRIGGER trg_audit_official_documents
  AFTER INSERT OR UPDATE OR DELETE ON public.official_documents
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

CREATE TRIGGER trg_audit_constitution_articles
  AFTER INSERT OR UPDATE OR DELETE ON public.constitution_articles
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

CREATE TRIGGER trg_audit_leadership_directory
  AFTER INSERT OR UPDATE OR DELETE ON public.leadership_directory
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

CREATE TRIGGER trg_audit_media_items
  AFTER INSERT OR UPDATE OR DELETE ON public.media_items
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

CREATE TRIGGER trg_audit_technical_issues
  AFTER INSERT OR UPDATE OR DELETE ON public.technical_issues
  FOR EACH ROW EXECUTE FUNCTION public.fn_record_admin_audit();

-- 2. Segregated Storage Buckets (Public Approved vs Private Drafts)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('public-media', 'public-media', true, 2097152, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('private-media-drafts', 'private-media-drafts', false, 2097152, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('public-docs', 'public-docs', true, 10485760, ARRAY['application/pdf']),
  ('private-docs-drafts', 'private-docs-drafts', false, 10485760, ARRAY['application/pdf'])
ON CONFLICT (id) DO NOTHING;

-- Storage RLS Policies (Prefixed rpp_ to avoid colliding with other project policies)
CREATE POLICY rpp_public_buckets_read ON storage.objects
  FOR SELECT TO anon, authenticated
  USING (bucket_id IN ('public-media', 'public-docs'));

CREATE POLICY rpp_private_draft_buckets_admin_read ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id IN ('private-media-drafts', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  );

CREATE POLICY rpp_storage_admin_insert ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id IN ('public-media', 'private-media-drafts', 'public-docs', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  );

CREATE POLICY rpp_storage_admin_update ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    bucket_id IN ('public-media', 'private-media-drafts', 'public-docs', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  )
  WITH CHECK (
    bucket_id IN ('public-media', 'private-media-drafts', 'public-docs', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  );

CREATE POLICY rpp_storage_admin_delete ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id IN ('public-media', 'private-media-drafts', 'public-docs', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  );

