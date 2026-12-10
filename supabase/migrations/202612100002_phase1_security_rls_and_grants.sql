-- ============================================================================
-- Migration 0002: Explicit RLS, Separated Anon/Admin Policies & Column Grants
-- Note: Anon policies NEVER call SECURITY DEFINER helper functions.
--       Anon only receives column-level SELECT on safe public columns.
-- ============================================================================

BEGIN;

-- 1. Revoke default privileges ONLY on Phase 1 tables & helper functions
REVOKE ALL ON TABLE
  public.admin_users,
  public.site_settings,
  public.announcements,
  public.hero_banners,
  public.official_documents,
  public.constitution_articles,
  public.leadership_directory,
  public.media_items,
  public.admin_audit_logs,
  public.technical_issues
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.set_updated_at() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.fn_enforce_actor_columns() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.fn_guard_admin_lifecycle() FROM PUBLIC, anon, authenticated;

-- 2. Ensure RLS is enabled on EVERY exposed table
ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.site_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hero_banners ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.official_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.constitution_articles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leadership_directory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.media_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.technical_issues ENABLE ROW LEVEL SECURITY;

-- 3. Hardened SECURITY DEFINER authorization helpers (authenticated only)
CREATE OR REPLACE FUNCTION public.is_active_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.admin_users au
    WHERE au.id = auth.uid()
      AND au.is_active = true
  );
$$;

CREATE OR REPLACE FUNCTION public.has_admin_role(allowed_roles text[])
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.admin_users au
    WHERE au.id = auth.uid()
      AND au.is_active = true
      AND au.role = ANY(allowed_roles)
  );
$$;

CREATE OR REPLACE FUNCTION public.is_super_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT public.has_admin_role(ARRAY['super_admin']);
$$;

REVOKE ALL ON FUNCTION public.is_active_admin() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.has_admin_role(text[]) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.is_super_admin() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_active_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION public.has_admin_role(text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_super_admin() TO authenticated;

-- 4. Explicit Column-Level Grants for anon (excludes created_by, updated_by, internal draft metadata)
GRANT SELECT (key, value_json, updated_at) ON public.site_settings TO anon;
GRANT SELECT (id, title_hi, title_en, summary_hi, summary_en, tag_hi, tag_en, status, published_at, updated_at)
  ON public.announcements TO anon;
GRANT SELECT (id, tag_hi, tag_en, title_hi, title_en, subtitle_hi, subtitle_en, image_bucket, image_path, sort_order, is_active, updated_at)
  ON public.hero_banners TO anon;
GRANT SELECT (id, title_hi, title_en, category, storage_bucket, storage_path, file_size_bytes, is_published, published_at, updated_at)
  ON public.official_documents TO anon;
GRANT SELECT (id, chapter_number, chapter_title_hi, chapter_title_en, article_number, title_hi, title_en, body_hi, body_en, is_complete_from_source, is_published, updated_at)
  ON public.constitution_articles TO anon;
GRANT SELECT (id, vertical, designation_hi, designation_en, holder_name_hi, holder_name_en, appointment_status, portrait_path, sort_order, is_published, updated_at)
  ON public.leadership_directory TO anon;
GRANT SELECT (id, media_type, category, title_hi, title_en, external_url, thumbnail_path, duration_label, is_published, published_at, updated_at)
  ON public.media_items TO anon;

-- Authenticated: column-level SELECT excluding internal created_by/updated_by UUIDs
-- (Active admins view actor attribution in admin_audit_logs)
GRANT SELECT, INSERT, UPDATE, DELETE ON public.admin_users TO authenticated;
GRANT SELECT (key, value_json, is_public, updated_at), INSERT, UPDATE, DELETE ON public.site_settings TO authenticated;
GRANT SELECT (id, title_hi, title_en, summary_hi, summary_en, tag_hi, tag_en, status, published_at, created_at, updated_at),
  INSERT, UPDATE, DELETE ON public.announcements TO authenticated;
GRANT SELECT (id, tag_hi, tag_en, title_hi, title_en, subtitle_hi, subtitle_en, image_bucket, image_path, sort_order, is_active, created_at, updated_at),
  INSERT, UPDATE, DELETE ON public.hero_banners TO authenticated;
GRANT SELECT (id, title_hi, title_en, category, doc_status, storage_bucket, storage_path, file_size_bytes, is_published, published_at, created_at, updated_at),
  INSERT, UPDATE, DELETE ON public.official_documents TO authenticated;
GRANT SELECT (id, chapter_number, chapter_title_hi, chapter_title_en, article_number, title_hi, title_en, body_hi, body_en, is_complete_from_source, is_published, created_at, updated_at),
  INSERT, UPDATE, DELETE ON public.constitution_articles TO authenticated;
GRANT SELECT (id, vertical, designation_hi, designation_en, holder_name_hi, holder_name_en, appointment_status, portrait_path, sort_order, is_published, created_at, updated_at),
  INSERT, UPDATE, DELETE ON public.leadership_directory TO authenticated;
GRANT SELECT (id, media_type, category, title_hi, title_en, external_url, thumbnail_path, duration_label, is_published, published_at, created_at, updated_at),
  INSERT, UPDATE, DELETE ON public.media_items TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.technical_issues TO authenticated;

-- Audit logs: SELECT only for active admins; NO client INSERT/UPDATE/DELETE grants
GRANT SELECT ON public.admin_audit_logs TO authenticated;

-- 5. RLS Policies (Strict separation: TO anon vs TO authenticated)

-- admin_users: active own row read OR active super_admin full management
CREATE POLICY admin_users_select_policy ON public.admin_users
  FOR SELECT TO authenticated
  USING ((id = auth.uid() AND is_active = true) OR public.is_super_admin());

CREATE POLICY admin_users_insert_super ON public.admin_users
  FOR INSERT TO authenticated
  WITH CHECK (public.is_super_admin());

CREATE POLICY admin_users_update_super ON public.admin_users
  FOR UPDATE TO authenticated
  USING (public.is_super_admin())
  WITH CHECK (public.is_super_admin());

CREATE POLICY admin_users_delete_super ON public.admin_users
  FOR DELETE TO authenticated
  USING (public.is_super_admin() AND id <> auth.uid());

-- site_settings
CREATE POLICY site_settings_anon_read ON public.site_settings
  FOR SELECT TO anon
  USING (is_public = true);

CREATE POLICY site_settings_auth_read ON public.site_settings
  FOR SELECT TO authenticated
  USING (is_public = true OR public.is_active_admin());

CREATE POLICY site_settings_super_write ON public.site_settings
  FOR ALL TO authenticated
  USING (public.is_super_admin())
  WITH CHECK (public.is_super_admin());

-- announcements
CREATE POLICY announcements_anon_read ON public.announcements
  FOR SELECT TO anon
  USING (status = 'published');

CREATE POLICY announcements_auth_read ON public.announcements
  FOR SELECT TO authenticated
  USING (status = 'published' OR public.is_active_admin());

CREATE POLICY announcements_editor_write ON public.announcements
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

-- hero_banners
CREATE POLICY hero_banners_anon_read ON public.hero_banners
  FOR SELECT TO anon
  USING (is_active = true AND image_bucket = 'public-media');

CREATE POLICY hero_banners_auth_read ON public.hero_banners
  FOR SELECT TO authenticated
  USING ((is_active = true AND image_bucket = 'public-media') OR public.is_active_admin());

CREATE POLICY hero_banners_editor_write ON public.hero_banners
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

-- official_documents
CREATE POLICY official_documents_anon_read ON public.official_documents
  FOR SELECT TO anon
  USING (is_published = true AND doc_status = 'approved' AND storage_bucket = 'public-docs');

CREATE POLICY official_documents_auth_read ON public.official_documents
  FOR SELECT TO authenticated
  USING ((is_published = true AND doc_status = 'approved' AND storage_bucket = 'public-docs') OR public.is_active_admin());

CREATE POLICY official_documents_editor_write ON public.official_documents
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

-- constitution_articles
CREATE POLICY constitution_articles_anon_read ON public.constitution_articles
  FOR SELECT TO anon
  USING (is_published = true AND is_complete_from_source = true);

CREATE POLICY constitution_articles_auth_read ON public.constitution_articles
  FOR SELECT TO authenticated
  USING ((is_published = true AND is_complete_from_source = true) OR public.is_active_admin());

CREATE POLICY constitution_articles_editor_write ON public.constitution_articles
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

-- leadership_directory
CREATE POLICY leadership_directory_anon_read ON public.leadership_directory
  FOR SELECT TO anon
  USING (is_published = true);

CREATE POLICY leadership_directory_auth_read ON public.leadership_directory
  FOR SELECT TO authenticated
  USING (is_published = true OR public.is_active_admin());

CREATE POLICY leadership_directory_editor_write ON public.leadership_directory
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

-- media_items
CREATE POLICY media_items_anon_read ON public.media_items
  FOR SELECT TO anon
  USING (is_published = true);

CREATE POLICY media_items_auth_read ON public.media_items
  FOR SELECT TO authenticated
  USING (is_published = true OR public.is_active_admin());

CREATE POLICY media_items_editor_write ON public.media_items
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

-- technical_issues (all active admins can view/report; super_admin & support_admin can update; super_admin can delete)
CREATE POLICY technical_issues_read ON public.technical_issues
  FOR SELECT TO authenticated
  USING (public.is_active_admin());

CREATE POLICY technical_issues_insert ON public.technical_issues
  FOR INSERT TO authenticated
  WITH CHECK (public.is_active_admin());

CREATE POLICY technical_issues_update ON public.technical_issues
  FOR UPDATE TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'support_admin']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'support_admin']));

CREATE POLICY technical_issues_delete ON public.technical_issues
  FOR DELETE TO authenticated
  USING (public.is_super_admin());

-- admin_audit_logs (read-only for active admins; no client INSERT/UPDATE/DELETE)
CREATE POLICY admin_audit_logs_read ON public.admin_audit_logs
  FOR SELECT TO authenticated
  USING (public.is_active_admin());

COMMIT;
