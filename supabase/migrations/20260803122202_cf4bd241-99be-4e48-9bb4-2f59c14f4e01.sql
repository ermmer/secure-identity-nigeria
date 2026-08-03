CREATE TYPE public.applicant_type AS ENUM ('citizen','legal_migrant');
CREATE TYPE public.application_status AS ENUM ('draft','submitted','under_review','returned_for_correction','approved','rejected','number_issued');
CREATE TYPE public.record_status AS ENUM ('active','suspended','deceased','under_investigation','archived','revoked','duplicate');
CREATE TYPE public.risk_band AS ENUM ('low','moderate','high','confirmed_duplicate');
CREATE TYPE public.review_decision AS ENUM ('approved','rejected','returned');
CREATE TYPE public.correction_status AS ENUM ('pending','approved','rejected');

CREATE TABLE public.persons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  first_name TEXT NOT NULL,
  middle_name TEXT,
  surname TEXT NOT NULL,
  previous_name TEXT,
  date_of_birth DATE NOT NULL,
  gender TEXT NOT NULL,
  marital_status TEXT,
  nationality TEXT NOT NULL DEFAULT 'Nigerian',
  applicant_type public.applicant_type NOT NULL DEFAULT 'citizen',
  citizenship_status TEXT,
  place_of_birth TEXT,
  country_of_birth TEXT DEFAULT 'Nigeria',
  state_of_origin TEXT,
  lga_of_origin TEXT,
  residential_status TEXT,
  photo_path TEXT,
  status public.record_status NOT NULL DEFAULT 'active',
  record_hash TEXT,
  previous_record_hash TEXT,
  version INTEGER NOT NULL DEFAULT 1,
  deleted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_by UUID,
  updated_by UUID
);
CREATE INDEX idx_persons_names ON public.persons (surname, first_name);
CREATE INDEX idx_persons_dob ON public.persons (date_of_birth);
CREATE INDEX idx_persons_user ON public.persons (user_id);

CREATE TABLE public.contact_information (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES public.persons(id) ON DELETE CASCADE,
  residential_address TEXT,
  state_of_residence TEXT,
  lga_of_residence TEXT,
  city TEXT,
  postal_address TEXT,
  phone TEXT,
  alternative_phone TEXT,
  email TEXT,
  version INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_contact_phone ON public.contact_information (phone);
CREATE INDEX idx_contact_email ON public.contact_information (email);

CREATE TABLE public.family_information (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES public.persons(id) ON DELETE CASCADE,
  father_name TEXT,
  mother_name TEXT,
  next_of_kin_name TEXT,
  next_of_kin_relationship TEXT,
  next_of_kin_phone TEXT,
  next_of_kin_address TEXT,
  version INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.migrant_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL UNIQUE REFERENCES public.persons(id) ON DELETE CASCADE,
  country_of_origin TEXT,
  passport_number_masked TEXT,
  passport_expiry DATE,
  visa_type TEXT,
  visa_number_masked TEXT,
  visa_expiry DATE,
  residence_permit_masked TEXT,
  residence_permit_expiry DATE,
  work_permit_masked TEXT,
  work_permit_expiry DATE,
  immigration_status TEXT,
  date_of_entry DATE,
  sponsor_organisation TEXT,
  version INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.identification_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES public.persons(id) ON DELETE CASCADE,
  doc_type TEXT NOT NULL,
  number_encrypted TEXT NOT NULL,
  number_masked TEXT NOT NULL,
  number_hash TEXT NOT NULL,
  issue_date DATE,
  expiry_date DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX idx_ident_hash_unique ON public.identification_documents (doc_type, number_hash);

CREATE TABLE public.uploaded_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES public.persons(id) ON DELETE CASCADE,
  doc_type TEXT NOT NULL,
  storage_path TEXT NOT NULL,
  file_name TEXT NOT NULL,
  file_size INTEGER,
  mime_type TEXT,
  sha256 TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT false,
  uploaded_by UUID,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.biometric_references (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL UNIQUE REFERENCES public.persons(id) ON DELETE CASCADE,
  fingerprint_status TEXT NOT NULL DEFAULT 'not_captured',
  facial_status TEXT NOT NULL DEFAULT 'not_captured',
  iris_status TEXT NOT NULL DEFAULT 'not_captured',
  template_reference TEXT,
  template_hash TEXT,
  device_identifier TEXT,
  quality_score INTEGER,
  captured_by UUID,
  captured_at TIMESTAMPTZ,
  is_simulated BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.registration_applications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reference_number TEXT NOT NULL UNIQUE,
  person_id UUID NOT NULL REFERENCES public.persons(id) ON DELETE CASCADE,
  applicant_type public.applicant_type NOT NULL DEFAULT 'citizen',
  centre_id UUID REFERENCES public.registration_centres(id) ON DELETE SET NULL,
  status public.application_status NOT NULL DEFAULT 'draft',
  submitted_by UUID,
  submitted_at TIMESTAMPTZ,
  reviewed_by UUID,
  reviewed_at TIMESTAMPTZ,
  duplicate_risk_score NUMERIC(5,2) NOT NULL DEFAULT 0,
  duplicate_risk_band public.risk_band NOT NULL DEFAULT 'low',
  consent_acknowledged BOOLEAN NOT NULL DEFAULT false,
  notes TEXT,
  version INTEGER NOT NULL DEFAULT 1,
  deleted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_by UUID,
  updated_by UUID
);
CREATE INDEX idx_apps_status ON public.registration_applications (status);
CREATE INDEX idx_apps_centre ON public.registration_applications (centre_id);

CREATE TABLE public.social_security_numbers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES public.persons(id) ON DELETE CASCADE,
  application_id UUID REFERENCES public.registration_applications(id) ON DELETE SET NULL,
  nssn TEXT NOT NULL UNIQUE,
  check_digit TEXT NOT NULL,
  region_code TEXT NOT NULL,
  issued_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  issued_by UUID,
  issuing_centre_id UUID REFERENCES public.registration_centres(id) ON DELETE SET NULL,
  generation_process TEXT NOT NULL DEFAULT 'csprng_v1',
  is_active BOOLEAN NOT NULL DEFAULT true,
  card_issued_at TIMESTAMPTZ,
  card_expires_at TIMESTAMPTZ,
  verification_token TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX idx_one_active_nssn ON public.social_security_numbers (person_id) WHERE is_active;
CREATE UNIQUE INDEX idx_nssn_token ON public.social_security_numbers (verification_token);

CREATE TABLE public.verification_reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  application_id UUID NOT NULL REFERENCES public.registration_applications(id) ON DELETE CASCADE,
  reviewer_id UUID NOT NULL,
  decision public.review_decision NOT NULL,
  reason TEXT,
  evidence_checked JSONB,
  mfa_confirmed BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.duplicate_matches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  application_id UUID NOT NULL REFERENCES public.registration_applications(id) ON DELETE CASCADE,
  matched_person_id UUID REFERENCES public.persons(id) ON DELETE SET NULL,
  score NUMERIC(5,2) NOT NULL DEFAULT 0,
  band public.risk_band NOT NULL DEFAULT 'low',
  matched_attributes JSONB NOT NULL DEFAULT '[]'::jsonb,
  resolved BOOLEAN NOT NULL DEFAULT false,
  resolved_by UUID,
  resolution_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.correction_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID NOT NULL REFERENCES public.persons(id) ON DELETE CASCADE,
  requested_by UUID,
  field_name TEXT NOT NULL,
  current_value TEXT,
  requested_value TEXT NOT NULL,
  reason TEXT NOT NULL,
  evidence_path TEXT,
  status public.correction_status NOT NULL DEFAULT 'pending',
  reviewed_by UUID,
  review_note TEXT,
  reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.identity_verifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id UUID REFERENCES public.persons(id) ON DELETE SET NULL,
  performed_by UUID,
  organisation TEXT,
  purpose TEXT NOT NULL,
  search_method TEXT NOT NULL,
  search_value_masked TEXT,
  result TEXT NOT NULL,
  ip_address TEXT,
  device_info TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_verif_person ON public.identity_verifications (person_id, created_at DESC);

CREATE TABLE public.record_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  entity_table TEXT NOT NULL,
  entity_id UUID NOT NULL,
  version INTEGER NOT NULL,
  previous_values JSONB,
  new_values JSONB,
  record_hash TEXT,
  previous_hash TEXT,
  changed_by UUID,
  change_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.data_access_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  requested_by UUID,
  person_id UUID REFERENCES public.persons(id) ON DELETE SET NULL,
  request_type TEXT NOT NULL,
  justification TEXT,
  status TEXT NOT NULL DEFAULT 'pending',
  decided_by UUID,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- updated_at triggers
CREATE TRIGGER trg_persons_updated BEFORE UPDATE ON public.persons FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_contact_updated BEFORE UPDATE ON public.contact_information FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_family_updated BEFORE UPDATE ON public.family_information FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_migrant_updated BEFORE UPDATE ON public.migrant_profiles FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_apps_updated BEFORE UPDATE ON public.registration_applications FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_corrections_updated BEFORE UPDATE ON public.correction_requests FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- issued numbers are immutable through the app
CREATE OR REPLACE FUNCTION public.block_nssn_mutation()
RETURNS TRIGGER LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
  RAISE EXCEPTION 'Issued social security numbers cannot be modified or deleted';
END; $$;
REVOKE ALL ON FUNCTION public.block_nssn_mutation() FROM PUBLIC, anon, authenticated;
CREATE TRIGGER trg_nssn_immutable BEFORE DELETE ON public.social_security_numbers FOR EACH ROW EXECUTE FUNCTION public.block_nssn_mutation();

-- ============ GRANTS ============
GRANT SELECT, INSERT, UPDATE ON public.persons TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.contact_information TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.family_information TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.migrant_profiles TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.identification_documents TO authenticated;
GRANT SELECT, INSERT ON public.uploaded_documents TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.biometric_references TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.registration_applications TO authenticated;
GRANT SELECT ON public.social_security_numbers TO authenticated;
GRANT SELECT, INSERT ON public.verification_reviews TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.duplicate_matches TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.correction_requests TO authenticated;
GRANT SELECT, INSERT ON public.identity_verifications TO authenticated;
GRANT SELECT ON public.record_history TO authenticated;
GRANT SELECT, INSERT ON public.data_access_requests TO authenticated;
GRANT ALL ON public.persons, public.contact_information, public.family_information, public.migrant_profiles,
  public.identification_documents, public.uploaded_documents, public.biometric_references,
  public.registration_applications, public.social_security_numbers, public.verification_reviews,
  public.duplicate_matches, public.correction_requests, public.identity_verifications,
  public.record_history, public.data_access_requests TO service_role;

-- ============ RLS ============
ALTER TABLE public.persons ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read persons" ON public.persons FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own person" ON public.persons FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY "reg officers create persons" ON public.persons FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));
CREATE POLICY "reg officers update persons" ON public.persons FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin')
         OR public.has_role(auth.uid(),'verification_officer'))
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin')
         OR public.has_role(auth.uid(),'verification_officer'));

ALTER TABLE public.contact_information ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read contact" ON public.contact_information FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own contact" ON public.contact_information FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.persons p WHERE p.id = person_id AND p.user_id = auth.uid()));
CREATE POLICY "reg officers write contact" ON public.contact_information FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));
CREATE POLICY "reg officers edit contact" ON public.contact_information FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'))
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.family_information ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read family" ON public.family_information FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own family" ON public.family_information FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.persons p WHERE p.id = person_id AND p.user_id = auth.uid()));
CREATE POLICY "reg officers write family" ON public.family_information FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));
CREATE POLICY "reg officers edit family" ON public.family_information FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'))
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.migrant_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read migrant" ON public.migrant_profiles FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own migrant" ON public.migrant_profiles FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.persons p WHERE p.id = person_id AND p.user_id = auth.uid()));
CREATE POLICY "reg officers write migrant" ON public.migrant_profiles FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));
CREATE POLICY "reg officers edit migrant" ON public.migrant_profiles FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'))
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.identification_documents ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read idents" ON public.identification_documents FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own idents" ON public.identification_documents FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.persons p WHERE p.id = person_id AND p.user_id = auth.uid()));
CREATE POLICY "reg officers write idents" ON public.identification_documents FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));
CREATE POLICY "reg officers edit idents" ON public.identification_documents FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'))
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.uploaded_documents ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read uploads" ON public.uploaded_documents FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own uploads" ON public.uploaded_documents FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.persons p WHERE p.id = person_id AND p.user_id = auth.uid()));
CREATE POLICY "reg officers upload docs" ON public.uploaded_documents FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.biometric_references ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read biometrics" ON public.biometric_references FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "reg officers write biometrics" ON public.biometric_references FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));
CREATE POLICY "reg officers edit biometrics" ON public.biometric_references FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'))
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.registration_applications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read applications" ON public.registration_applications FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own application" ON public.registration_applications FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.persons p WHERE p.id = person_id AND p.user_id = auth.uid()));
CREATE POLICY "reg officers create applications" ON public.registration_applications FOR INSERT TO authenticated
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'super_admin'));
CREATE POLICY "officers update applications" ON public.registration_applications FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'verification_officer') OR public.has_role(auth.uid(),'super_admin'))
  WITH CHECK (public.has_role(auth.uid(),'registration_officer') OR public.has_role(auth.uid(),'verification_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.social_security_numbers ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read nssn" ON public.social_security_numbers FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own nssn" ON public.social_security_numbers FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.persons p WHERE p.id = person_id AND p.user_id = auth.uid()));

ALTER TABLE public.verification_reviews ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read reviews" ON public.verification_reviews FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "verification officers add reviews" ON public.verification_reviews FOR INSERT TO authenticated
  WITH CHECK (reviewer_id = auth.uid() AND (public.has_role(auth.uid(),'verification_officer') OR public.has_role(auth.uid(),'super_admin')));

ALTER TABLE public.duplicate_matches ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read duplicates" ON public.duplicate_matches FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "officers write duplicates" ON public.duplicate_matches FOR INSERT TO authenticated
  WITH CHECK (public.is_staff(auth.uid()));
CREATE POLICY "verifiers resolve duplicates" ON public.duplicate_matches FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'verification_officer') OR public.has_role(auth.uid(),'super_admin'))
  WITH CHECK (public.has_role(auth.uid(),'verification_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.correction_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read corrections" ON public.correction_requests FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own corrections" ON public.correction_requests FOR SELECT TO authenticated USING (requested_by = auth.uid());
CREATE POLICY "citizen creates corrections" ON public.correction_requests FOR INSERT TO authenticated
  WITH CHECK (requested_by = auth.uid());
CREATE POLICY "officers review corrections" ON public.correction_requests FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'verification_officer') OR public.has_role(auth.uid(),'super_admin'))
  WITH CHECK (public.has_role(auth.uid(),'verification_officer') OR public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.identity_verifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read verifications" ON public.identity_verifications FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "citizen reads own verifications" ON public.identity_verifications FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.persons p WHERE p.id = person_id AND p.user_id = auth.uid()));
CREATE POLICY "staff log verifications" ON public.identity_verifications FOR INSERT TO authenticated
  WITH CHECK (performed_by = auth.uid() AND public.is_staff(auth.uid()));

ALTER TABLE public.record_history ENABLE ROW LEVEL SECURITY;
CREATE POLICY "auditors and admins read history" ON public.record_history FOR SELECT TO authenticated
  USING (public.can_read_audit(auth.uid()) OR public.has_role(auth.uid(),'verification_officer'));

ALTER TABLE public.data_access_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read access requests" ON public.data_access_requests FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "staff create access requests" ON public.data_access_requests FOR INSERT TO authenticated
  WITH CHECK (requested_by = auth.uid() AND public.is_staff(auth.uid()));