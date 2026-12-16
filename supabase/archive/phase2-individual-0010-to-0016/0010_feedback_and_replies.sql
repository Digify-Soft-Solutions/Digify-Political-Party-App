-- ============================================================================
-- Proposed Migration 0010: Member Feedback & Replies
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

CREATE TABLE IF NOT EXISTS public.member_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  member_id uuid REFERENCES public.party_members(id) ON DELETE SET NULL,
  auth_user_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  category text NOT NULL CHECK (category IN ('general', 'suggestion', 'membership', 'application', 'organization', 'other')),
  sender_name text NOT NULL CHECK (char_length(trim(sender_name)) >= 2),
  sender_contact text,
  subject text NOT NULL CHECK (char_length(trim(subject)) >= 3),
  message text NOT NULL CHECK (char_length(trim(message)) BETWEEN 10 AND 1000),
  status text NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'under_review', 'replied', 'resolved')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.member_feedback ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.member_feedback FROM PUBLIC, anon, authenticated;

CREATE TRIGGER trg_member_feedback_updated_at
  BEFORE UPDATE ON public.member_feedback
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.feedback_replies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  feedback_id uuid NOT NULL REFERENCES public.member_feedback(id) ON DELETE CASCADE,
  author_admin_id uuid REFERENCES public.admin_users(id) ON DELETE SET NULL,
  author_label text NOT NULL,
  is_automated boolean NOT NULL DEFAULT false,
  message text NOT NULL CHECK (char_length(trim(message)) >= 2),
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.feedback_replies ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.feedback_replies FROM PUBLIC, anon, authenticated;

COMMIT;

