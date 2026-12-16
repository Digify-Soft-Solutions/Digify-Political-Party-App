-- ============================================================================
-- Proposed Migration 0014: Deny-by-Default RLS Policies & Grants
-- DO NOT EXECUTE WITHOUT EXPLICIT APPROVAL
-- ============================================================================
BEGIN;

-- org_units: public read active units; super_admin writes
GRANT SELECT (id, code, name_en, name_hi, level, parent_id) ON public.org_units TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.org_units TO authenticated;

CREATE POLICY org_units_public_read ON public.org_units
  FOR SELECT TO anon, authenticated USING (is_active = true);
CREATE POLICY org_units_super_write ON public.org_units
  FOR ALL TO authenticated USING (public.is_super_admin()) WITH CHECK (public.is_super_admin());

-- party_members: zero anon access; own read; column-scoped own update; super_admin & support_admin read
GRANT SELECT, INSERT ON public.party_members TO authenticated;
GRANT UPDATE (full_name, mobile_number) ON public.party_members TO authenticated;

CREATE POLICY party_members_own_read ON public.party_members
  FOR SELECT TO authenticated USING (auth_user_id = auth.uid());
CREATE POLICY party_members_own_update ON public.party_members
  FOR UPDATE TO authenticated USING (auth_user_id = auth.uid()) WITH CHECK (auth_user_id = auth.uid());
CREATE POLICY party_members_admin_read ON public.party_members
  FOR SELECT TO authenticated USING (public.has_admin_role(ARRAY['super_admin', 'support_admin']));
CREATE POLICY party_members_super_write ON public.party_members
  FOR ALL TO authenticated USING (public.is_super_admin()) WITH CHECK (public.is_super_admin());

-- fund_collections: zero anon access; zero client DELETE; own receipts + super_admin
GRANT SELECT, INSERT, UPDATE ON public.fund_collections TO authenticated;

CREATE POLICY fund_collections_own_read ON public.fund_collections
  FOR SELECT TO authenticated USING (
    EXISTS (SELECT 1 FROM public.party_members m WHERE m.id = member_id AND m.auth_user_id = auth.uid())
  );
CREATE POLICY fund_collections_super_all ON public.fund_collections
  FOR ALL TO authenticated USING (public.is_super_admin()) WITH CHECK (public.is_super_admin());

-- member_feedback & feedback_replies
GRANT SELECT, INSERT, UPDATE ON public.member_feedback TO authenticated;
GRANT SELECT, INSERT ON public.feedback_replies TO authenticated;

CREATE POLICY member_feedback_own_read ON public.member_feedback
  FOR SELECT TO authenticated USING (auth_user_id = auth.uid());
CREATE POLICY member_feedback_own_insert ON public.member_feedback
  FOR INSERT TO authenticated WITH CHECK (auth_user_id = auth.uid());
CREATE POLICY member_feedback_admin_all ON public.member_feedback
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'support_admin']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'support_admin']));

CREATE POLICY feedback_replies_own_read ON public.feedback_replies
  FOR SELECT TO authenticated USING (
    EXISTS (SELECT 1 FROM public.member_feedback f WHERE f.id = feedback_id AND f.auth_user_id = auth.uid())
  );
CREATE POLICY feedback_replies_admin_all ON public.feedback_replies
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'support_admin']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'support_admin']));

-- party_offices & org_approval_submissions
GRANT SELECT (id, office_name, office_type, org_level, state_name, address, contact_info, is_active, is_published)
  ON public.party_offices TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.party_offices TO authenticated;

CREATE POLICY party_offices_public_read ON public.party_offices
  FOR SELECT TO anon, authenticated USING (is_published = true AND is_active = true);
CREATE POLICY party_offices_editor_write ON public.party_offices
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

GRANT SELECT, INSERT, UPDATE ON public.org_approval_submissions TO authenticated;

CREATE POLICY org_submissions_bearer_insert ON public.org_approval_submissions
  FOR INSERT TO authenticated WITH CHECK (
    submitted_by_auth_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.party_members m
      WHERE m.auth_user_id = auth.uid() AND m.is_office_bearer = true AND m.status = 'active'
    )
  );
CREATE POLICY org_submissions_own_read ON public.org_approval_submissions
  FOR SELECT TO authenticated USING (submitted_by_auth_id = auth.uid());
CREATE POLICY org_submissions_admin_review ON public.org_approval_submissions
  FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'content_editor']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin', 'content_editor']));

COMMIT;

