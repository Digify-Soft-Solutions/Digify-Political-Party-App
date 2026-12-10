-- ============================================================================
-- Migration 0003: Server-Side Audit Triggers & Hardened Storage Publication
-- ============================================================================

BEGIN;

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
    -- Never log private setting payloads or credentials in audit metadata
    v_meta := jsonb_build_object(
      'key', v_entity_id,
      'is_public', COALESCE(NEW.is_public, OLD.is_public)
    );
  ELSE
    v_entity_id := COALESCE(NEW.id::text, OLD.id::text);
    IF TG_TABLE_NAME = 'admin_users' THEN
      IF TG_OP = 'UPDATE' THEN
        v_meta := jsonb_build_object(
          'old_role', OLD.role,
          'new_role', NEW.role,
          'old_active', OLD.is_active,
          'new_active', NEW.is_active
        );
      ELSIF TG_OP = 'DELETE' THEN
        -- Preserve target email snapshot if an admin account is deleted
        v_meta := jsonb_build_object(
          'deleted_admin_email', OLD.email,
          'deleted_role', OLD.role
        );
      END IF;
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

-- 3. Storage RLS Policies
-- Anon & authenticated can read approved public buckets
CREATE POLICY rpp_public_buckets_read ON storage.objects
  FOR SELECT TO anon, authenticated
  USING (bucket_id IN ('public-media', 'public-docs'));

-- Only active super_admin / content_editor can read private drafts
CREATE POLICY rpp_private_draft_buckets_admin_read ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id IN ('private-media-drafts', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  );

-- Direct uploads & updates are RESTRICTED to PRIVATE draft buckets only.
-- Direct client uploads or overwrites into public-media / public-docs are denied.
CREATE POLICY rpp_storage_draft_insert ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id IN ('private-media-drafts', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  );

CREATE POLICY rpp_storage_draft_update ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    bucket_id IN ('private-media-drafts', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  )
  WITH CHECK (
    bucket_id IN ('private-media-drafts', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  );

-- Draft deletion allowed for content_editor & super_admin; public bucket writes/deletes
-- restricted to super_admin via official Supabase Storage API (never direct SQL storage.objects writes)
CREATE POLICY rpp_storage_draft_delete ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id IN ('private-media-drafts', 'private-docs-drafts')
    AND public.has_admin_role(ARRAY['super_admin', 'content_editor'])
  );

CREATE POLICY rpp_storage_public_insert ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id IN ('public-media', 'public-docs')
    AND public.is_super_admin()
  );

CREATE POLICY rpp_storage_public_delete ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id IN ('public-media', 'public-docs')
    AND public.is_super_admin()
  );

-- 4. Auditable Storage Publication Logger (Storage API handles actual binary copy/delete)
CREATE OR REPLACE FUNCTION public.log_storage_publication(
  p_action text,
  p_public_bucket text,
  p_public_path text,
  p_draft_source text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, storage, pg_temp
AS $$
DECLARE
  v_actor_id uuid := auth.uid();
  v_actor_email text;
BEGIN
  IF NOT public.is_super_admin() THEN
    RAISE EXCEPTION 'Unauthorized: active super_admin required.';
  END IF;

  IF p_action NOT IN ('PUBLISH_ASSET', 'UNPUBLISH_ASSET') THEN
    RAISE EXCEPTION 'Invalid storage audit action: %', p_action;
  END IF;

  IF p_public_bucket NOT IN ('public-media', 'public-docs') THEN
    RAISE EXCEPTION 'Invalid public bucket: %', p_public_bucket;
  END IF;

  IF p_action = 'PUBLISH_ASSET' AND NOT EXISTS (
    SELECT 1 FROM storage.objects WHERE bucket_id = p_public_bucket AND name = p_public_path
  ) THEN
    RAISE EXCEPTION 'Public object must be uploaded via Storage API before logging publication.';
  END IF;

  SELECT email INTO v_actor_email FROM public.admin_users WHERE id = v_actor_id;

  INSERT INTO public.admin_audit_logs (
    actor_id, actor_email, action, entity_table, entity_id, summary, metadata
  ) VALUES (
    v_actor_id,
    v_actor_email,
    p_action,
    'storage.objects',
    p_public_bucket || '/' || p_public_path,
    p_action || ' on ' || p_public_bucket || '/' || p_public_path,
    jsonb_build_object(
      'public_bucket', p_public_bucket,
      'public_path', p_public_path,
      'draft_source', p_draft_source
    )
  );
END;
$$;

REVOKE ALL ON FUNCTION public.log_storage_publication(text, text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.log_storage_publication(text, text, text, text) TO authenticated;

COMMIT;
