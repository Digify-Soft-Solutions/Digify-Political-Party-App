-- ============================================================================
-- Migration 0006: Add Optional Mobile Number to public.admin_users
-- Project: Digify-Political-Party-App
-- Safe additive forward migration. Do not execute without review.
-- ============================================================================

BEGIN;

ALTER TABLE public.admin_users
  ADD COLUMN IF NOT EXISTS mobile_number text NULL;

ALTER TABLE public.admin_users
  DROP CONSTRAINT IF EXISTS admin_users_mobile_number_check;

ALTER TABLE public.admin_users
  ADD CONSTRAINT admin_users_mobile_number_check
  CHECK (
    mobile_number IS NULL
    OR char_length(trim(mobile_number)) BETWEEN 7 AND 20
  );

COMMIT;

