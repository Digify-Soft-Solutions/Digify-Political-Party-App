-- ============================================================================
-- Proposed Migration 0007: Compatibility & Banner Placement
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

ALTER TABLE public.hero_banners
  ADD COLUMN IF NOT EXISTS placement text NOT NULL DEFAULT 'home_top_carousel';

ALTER TABLE public.hero_banners
  DROP CONSTRAINT IF EXISTS chk_hero_banners_placement;

ALTER TABLE public.hero_banners
  ADD CONSTRAINT chk_hero_banners_placement
  CHECK (placement IN ('home_top_carousel', 'home_middle_section', 'membership_page', 'announcements_page'));

INSERT INTO public.site_settings (key, value_json, is_public)
VALUES (
  'feedback_auto_reply',
  '{"message": "Thank you for sharing your feedback with Rashtriya Parivartan Party (Akhand Bharat). Your feedback has been received and will be reviewed by the concerned team."}'::jsonb,
  false
)
ON CONFLICT (key) DO NOTHING;

COMMIT;

