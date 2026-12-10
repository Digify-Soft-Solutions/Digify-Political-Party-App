-- ============================================================================
-- Migration 0001: Phase 1 Foundation Schema
-- Project: Digify-Political-Party-App (Dev — ap-northeast-1)
-- Note: Do NOT execute automatically. Review & apply manually after approval.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Shared updated_at trigger function (hardened search_path)
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

-- 1. Administrative Accounts
CREATE TABLE IF NOT EXISTS public.admin_users (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text NOT NULL UNIQUE CHECK (char_length(trim(email)) > 3),
  full_name text NOT NULL CHECK (char_length(trim(full_name)) >= 2),
  role text NOT NULL CHECK (role IN ('super_admin', 'content_editor', 'support_admin')),
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_admin_users_updated_at
  BEFORE UPDATE ON public.admin_users
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 2. Institutional & Privacy Settings
CREATE TABLE IF NOT EXISTS public.site_settings (
  key text PRIMARY KEY CHECK (char_length(trim(key)) >= 2),
  value_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  is_public boolean NOT NULL DEFAULT false,
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_site_settings_updated_at
  BEFORE UPDATE ON public.site_settings
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 3. Announcements & Press Releases
CREATE TABLE IF NOT EXISTS public.announcements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title_hi text NOT NULL CHECK (char_length(trim(title_hi)) >= 2),
  title_en text NOT NULL CHECK (char_length(trim(title_en)) >= 2),
  summary_hi text NOT NULL,
  summary_en text NOT NULL,
  tag_hi text NOT NULL DEFAULT 'सूचना',
  tag_en text NOT NULL DEFAULT 'Notice',
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  published_at timestamptz,
  created_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_announcements_status_pub
  ON public.announcements (status, published_at DESC NULLS LAST);

CREATE TRIGGER trg_announcements_updated_at
  BEFORE UPDATE ON public.announcements
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 4. Hero Banners
CREATE TABLE IF NOT EXISTS public.hero_banners (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tag_hi text NOT NULL,
  tag_en text NOT NULL,
  title_hi text NOT NULL,
  title_en text NOT NULL,
  subtitle_hi text NOT NULL DEFAULT '',
  subtitle_en text NOT NULL DEFAULT '',
  image_bucket text NOT NULL DEFAULT 'private-media-drafts'
    CHECK (image_bucket IN ('public-media', 'private-media-drafts')),
  image_path text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  is_active boolean NOT NULL DEFAULT false,
  created_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_active_banner_must_use_public_bucket
    CHECK (NOT is_active OR image_bucket = 'public-media')
);

CREATE INDEX IF NOT EXISTS idx_hero_banners_active_order
  ON public.hero_banners (is_active, sort_order ASC);

CREATE TRIGGER trg_hero_banners_updated_at
  BEFORE UPDATE ON public.hero_banners
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 5. Official Documents
CREATE TABLE IF NOT EXISTS public.official_documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title_hi text NOT NULL,
  title_en text NOT NULL,
  category text NOT NULL DEFAULT 'general',
  doc_status text NOT NULL DEFAULT 'registration_draft'
    CHECK (doc_status IN ('registration_draft', 'approved', 'archived')),
  storage_bucket text NOT NULL DEFAULT 'private-docs-drafts'
    CHECK (storage_bucket IN ('public-docs', 'private-docs-drafts')),
  storage_path text NOT NULL,
  file_size_bytes bigint NOT NULL CHECK (file_size_bytes > 0 AND file_size_bytes <= 10485760),
  is_published boolean NOT NULL DEFAULT false,
  created_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_published_doc_must_use_public_bucket
    CHECK (NOT is_published OR storage_bucket = 'public-docs')
);

CREATE INDEX IF NOT EXISTS idx_official_documents_pub
  ON public.official_documents (is_published, updated_at DESC);

CREATE TRIGGER trg_official_documents_updated_at
  BEFORE UPDATE ON public.official_documents
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 6. Party Constitution Articles (14 Chapters, 0..31)
CREATE TABLE IF NOT EXISTS public.constitution_articles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  chapter_number integer NOT NULL CHECK (chapter_number BETWEEN 1 AND 14),
  chapter_title_hi text NOT NULL,
  chapter_title_en text NOT NULL,
  article_number integer NOT NULL UNIQUE CHECK (article_number BETWEEN 0 AND 31),
  title_hi text NOT NULL,
  title_en text NOT NULL,
  body_hi text NOT NULL,
  body_en text NOT NULL,
  is_complete_from_source boolean NOT NULL DEFAULT false,
  is_published boolean NOT NULL DEFAULT false,
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_constitution_chapter_article
  ON public.constitution_articles (chapter_number ASC, article_number ASC);

CREATE TRIGGER trg_constitution_articles_updated_at
  BEFORE UPDATE ON public.constitution_articles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 7. Leadership Directory
CREATE TABLE IF NOT EXISTS public.leadership_directory (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vertical text NOT NULL CHECK (vertical IN ('national', 'mens', 'womens')),
  designation_hi text NOT NULL,
  designation_en text NOT NULL,
  holder_name_hi text,
  holder_name_en text,
  appointment_status text NOT NULL DEFAULT 'vacant'
    CHECK (appointment_status IN ('confirmed', 'vacant')),
  portrait_path text,
  sort_order integer NOT NULL DEFAULT 0,
  is_published boolean NOT NULL DEFAULT true,
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_leadership_vertical_order
  ON public.leadership_directory (is_published, vertical, sort_order ASC);

CREATE TRIGGER trg_leadership_directory_updated_at
  BEFORE UPDATE ON public.leadership_directory
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 8. Media Items (Videos & Gallery)
CREATE TABLE IF NOT EXISTS public.media_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  media_type text NOT NULL CHECK (media_type IN ('video', 'photo')),
  category text NOT NULL DEFAULT 'General',
  title_hi text NOT NULL,
  title_en text NOT NULL,
  external_url text NOT NULL,
  thumbnail_path text,
  duration_label text,
  is_published boolean NOT NULL DEFAULT false,
  published_at timestamptz,
  created_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_media_items_pub
  ON public.media_items (is_published, media_type, published_at DESC NULLS LAST);

CREATE TRIGGER trg_media_items_updated_at
  BEFORE UPDATE ON public.media_items
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 9. Administrative Audit Logs (Append-Only via Server Trigger)
CREATE TABLE IF NOT EXISTS public.admin_audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  actor_email text,
  action text NOT NULL CHECK (action IN ('INSERT', 'UPDATE', 'DELETE')),
  entity_table text NOT NULL,
  entity_id text NOT NULL,
  summary text NOT NULL,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_admin_audit_logs_created
  ON public.admin_audit_logs (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_admin_audit_logs_entity
  ON public.admin_audit_logs (entity_table, created_at DESC);

-- 10. Technical Issues & Support Tracker
CREATE TABLE IF NOT EXISTS public.technical_issues (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL CHECK (char_length(trim(title)) >= 3),
  platform text NOT NULL CHECK (platform IN ('mobile_android', 'mobile_ios', 'admin_web', 'website', 'backend')),
  severity text NOT NULL DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'resolved', 'closed')),
  description text NOT NULL,
  assigned_note text,
  reported_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  updated_by uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_technical_issues_status
  ON public.technical_issues (status, severity, created_at DESC);

CREATE TRIGGER trg_technical_issues_updated_at
  BEFORE UPDATE ON public.technical_issues
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

