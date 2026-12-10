-- ============================================================================
-- Migration 0004: Synthetic Development Seed Data (Dev Environment Only)
-- Zero real PII, zero passwords/tokens.
-- ============================================================================

INSERT INTO public.site_settings (key, value_json, is_public)
VALUES
  ('party_identity', '{"name_hi":"राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)","name_en":"Rashtriya Parivartan Party (Akhand Bharat)","motto_hi":"राष्ट्र प्रथम, जनहित सर्वोपरि","website":"www.rppakhandbharat.in"}', true),
  ('office_locations', '{"national_hq_en":"Lucknow, Uttar Pradesh, India","central_office_en":"Noida, Gautam Buddha Nagar, Uttar Pradesh, India","registered_office_en":"House No. 123, Ayodhya Villa, Tulsi Nagar Phase 1, Raebareli, Uttar Pradesh - 229001"}', true),
  ('privacy_policy_summary', '{"hi":"यह विकास/परीक्षण परिवेश है।","en":"Development environment privacy configuration."}', true)
ON CONFLICT (key) DO NOTHING;

INSERT INTO public.leadership_directory (vertical, designation_hi, designation_en, holder_name_hi, holder_name_en, appointment_status, sort_order, is_published)
VALUES
  ('national', 'संस्थापक एवं राष्ट्रीय अध्यक्ष', 'Founder & National President', 'श्री अनेन्द्र कुमार सिंह क्रांतिकारी', 'Shri Anendra Kumar Singh Krantikari', 'confirmed', 1, true),
  ('mens', 'राष्ट्रीय कार्यकारी अध्यक्ष', 'National Working President', NULL, NULL, 'vacant', 2, true),
  ('womens', 'राष्ट्रीय अध्यक्ष (महिला)', 'National President (Women)', NULL, NULL, 'vacant', 1, true)
ON CONFLICT DO NOTHING;

INSERT INTO public.technical_issues (title, platform, severity, status, description)
VALUES
  ('Dev Seed: Verify constitution article 1-4 full verbatim text', 'backend', 'low', 'open', 'Synthetic development tracking item for pending constitution source clauses.')
ON CONFLICT DO NOTHING;

