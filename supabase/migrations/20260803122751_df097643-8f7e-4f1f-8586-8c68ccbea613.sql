CREATE OR REPLACE FUNCTION public.audit_chain_hash()
RETURNS TRIGGER LANGUAGE plpgsql SET search_path = public, extensions AS $$
DECLARE prev TEXT;
BEGIN
  SELECT event_hash INTO prev FROM public.audit_logs ORDER BY created_at DESC, id DESC LIMIT 1;
  NEW.previous_hash = COALESCE(prev,'GENESIS');
  NEW.event_hash = encode(digest(
    COALESCE(prev,'GENESIS') || '|' || NEW.event_type || '|' || COALESCE(NEW.actor_id::text,'') || '|' ||
    COALESCE(NEW.entity_id::text,'') || '|' || COALESCE(NEW.new_values::text,'') || '|' || now()::text,
    'sha256'), 'hex');
  RETURN NEW;
END; $$;
REVOKE ALL ON FUNCTION public.audit_chain_hash() FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.nssn_check_digit(_body TEXT)
RETURNS TEXT LANGUAGE plpgsql IMMUTABLE SET search_path = public AS $$
DECLARE digits TEXT; total INTEGER := 0; i INTEGER; w INTEGER; r INTEGER;
BEGIN
  digits := regexp_replace(_body, '[^0-9]', '', 'g');
  FOR i IN 1..length(digits) LOOP
    w := ((i - 1) % 6) + 2;
    total := total + (substr(digits, i, 1))::int * w;
  END LOOP;
  r := 11 - (total % 11);
  IF r = 11 THEN RETURN '0'; ELSIF r = 10 THEN RETURN 'X'; ELSE RETURN r::text; END IF;
END; $$;

CREATE OR REPLACE FUNCTION public.nssn_is_valid(_nssn TEXT)
RETURNS BOOLEAN LANGUAGE plpgsql IMMUTABLE SET search_path = public AS $$
DECLARE parts TEXT[];
BEGIN
  parts := string_to_array(_nssn, '-');
  IF array_length(parts,1) <> 5 OR parts[1] <> 'NSSN' THEN RETURN false; END IF;
  RETURN public.nssn_check_digit(parts[2] || parts[3] || parts[4]) = parts[5];
END; $$;

CREATE OR REPLACE FUNCTION public.generate_nssn(_region_code TEXT)
RETURNS TEXT LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE yr TEXT := to_char(now(),'YYYY'); seq TEXT; candidate TEXT; tries INTEGER := 0;
BEGIN
  LOOP
    tries := tries + 1;
    seq := lpad((('x' || encode(gen_random_bytes(4),'hex'))::bit(32)::bigint % 100000000)::text, 8, '0');
    candidate := 'NSSN-' || yr || '-' || _region_code || '-' || seq || '-' ||
                 public.nssn_check_digit(yr || _region_code || seq);
    EXIT WHEN NOT EXISTS (SELECT 1 FROM public.social_security_numbers WHERE nssn = candidate);
    IF tries > 50 THEN RAISE EXCEPTION 'Could not allocate a unique number'; END IF;
  END LOOP;
  RETURN candidate;
END; $$;
REVOKE ALL ON FUNCTION public.generate_nssn(TEXT) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.score_duplicates(_application_id UUID)
RETURNS TABLE (matched_person_id UUID, score NUMERIC, band public.risk_band, matched_attributes JSONB)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE p RECORD; c RECORD; f RECORD;
BEGIN
  SELECT pe.* INTO p FROM public.registration_applications a JOIN public.persons pe ON pe.id = a.person_id WHERE a.id = _application_id;
  IF p.id IS NULL THEN RETURN; END IF;
  SELECT * INTO c FROM public.contact_information WHERE person_id = p.id LIMIT 1;
  SELECT * INTO f FROM public.family_information WHERE person_id = p.id LIMIT 1;

  RETURN QUERY
  WITH candidates AS (
    SELECT o.id,
      (CASE WHEN EXISTS (
         SELECT 1 FROM public.identification_documents d1
         JOIN public.identification_documents d2 ON d1.doc_type = d2.doc_type AND d1.number_hash = d2.number_hash
         WHERE d1.person_id = p.id AND d2.person_id = o.id) THEN 40 ELSE 0 END) AS s_ident,
      (CASE WHEN c.phone IS NOT NULL AND EXISTS (
         SELECT 1 FROM public.contact_information oc WHERE oc.person_id = o.id AND oc.phone = c.phone) THEN 15 ELSE 0 END) AS s_phone,
      (CASE WHEN c.email IS NOT NULL AND EXISTS (
         SELECT 1 FROM public.contact_information oc WHERE oc.person_id = o.id AND lower(oc.email) = lower(c.email)) THEN 10 ELSE 0 END) AS s_email,
      (CASE WHEN lower(o.first_name) = lower(p.first_name) AND lower(o.surname) = lower(p.surname) THEN 15 ELSE 0 END) AS s_name,
      (CASE WHEN o.date_of_birth = p.date_of_birth THEN 12 ELSE 0 END) AS s_dob,
      (CASE WHEN o.place_of_birth IS NOT NULL AND lower(coalesce(o.place_of_birth,'')) = lower(coalesce(p.place_of_birth,'')) THEN 5 ELSE 0 END) AS s_pob,
      (CASE WHEN f.mother_name IS NOT NULL AND EXISTS (
         SELECT 1 FROM public.family_information ofam WHERE ofam.person_id = o.id
           AND lower(coalesce(ofam.mother_name,'')) = lower(f.mother_name)) THEN 8 ELSE 0 END) AS s_parent,
      (CASE WHEN EXISTS (
         SELECT 1 FROM public.biometric_references b1 JOIN public.biometric_references b2
           ON b1.template_hash = b2.template_hash AND b1.template_hash IS NOT NULL
         WHERE b1.person_id = p.id AND b2.person_id = o.id) THEN 35 ELSE 0 END) AS s_bio
    FROM public.persons o
    WHERE o.id <> p.id AND o.deleted_at IS NULL
  )
  SELECT id,
    (s_ident + s_phone + s_email + s_name + s_dob + s_pob + s_parent + s_bio)::numeric AS total,
    (CASE
      WHEN (s_ident + s_bio) >= 40 AND (s_name + s_dob) >= 27 THEN 'confirmed_duplicate'::public.risk_band
      WHEN (s_ident + s_phone + s_email + s_name + s_dob + s_pob + s_parent + s_bio) >= 55 THEN 'high'::public.risk_band
      WHEN (s_ident + s_phone + s_email + s_name + s_dob + s_pob + s_parent + s_bio) >= 25 THEN 'moderate'::public.risk_band
      ELSE 'low'::public.risk_band END),
    jsonb_build_object('identity_number',s_ident>0,'phone',s_phone>0,'email',s_email>0,'name',s_name>0,
      'date_of_birth',s_dob>0,'place_of_birth',s_pob>0,'parents',s_parent>0,'biometric_reference',s_bio>0)
  FROM candidates
  WHERE (s_ident + s_phone + s_email + s_name + s_dob + s_pob + s_parent + s_bio) >= 25
  ORDER BY 2 DESC LIMIT 20;
END; $$;
REVOKE ALL ON FUNCTION public.score_duplicates(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.score_duplicates(UUID) TO authenticated;

CREATE OR REPLACE FUNCTION public.review_application(_application_id UUID, _decision public.review_decision, _reason TEXT, _mfa_confirmed BOOLEAN)
RETURNS public.registration_applications LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE app public.registration_applications; uid UUID := auth.uid(); newhash TEXT; unresolved INTEGER;
BEGIN
  IF uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;
  IF NOT (public.has_role(uid,'verification_officer') OR public.has_role(uid,'super_admin')) THEN
    RAISE EXCEPTION 'Only verification officers may review registrations';
  END IF;
  SELECT * INTO app FROM public.registration_applications WHERE id = _application_id FOR UPDATE;
  IF app.id IS NULL THEN RAISE EXCEPTION 'Application not found'; END IF;
  IF app.submitted_by = uid THEN RAISE EXCEPTION 'Separation of duties: you cannot review a registration you submitted'; END IF;
  IF app.status NOT IN ('submitted','under_review') THEN RAISE EXCEPTION 'Application is not awaiting review'; END IF;
  IF _reason IS NULL OR length(trim(_reason)) < 5 THEN RAISE EXCEPTION 'A review note of at least 5 characters is required'; END IF;
  IF NOT _mfa_confirmed THEN RAISE EXCEPTION 'Step-up authentication is required for this action'; END IF;

  IF _decision = 'approved' THEN
    SELECT count(*) INTO unresolved FROM public.duplicate_matches
      WHERE application_id = _application_id AND resolved = false AND band IN ('high','confirmed_duplicate');
    IF unresolved > 0 THEN RAISE EXCEPTION 'Unresolved high duplicate-risk matches must be reviewed before approval'; END IF;
  END IF;

  INSERT INTO public.verification_reviews (application_id, reviewer_id, decision, reason, mfa_confirmed)
  VALUES (_application_id, uid, _decision, _reason, _mfa_confirmed);

  UPDATE public.registration_applications
    SET status = CASE _decision WHEN 'approved' THEN 'approved'::public.application_status
                                WHEN 'rejected' THEN 'rejected'::public.application_status
                                ELSE 'returned_for_correction'::public.application_status END,
        reviewed_by = uid, reviewed_at = now(), updated_by = uid
    WHERE id = _application_id RETURNING * INTO app;

  IF _decision = 'approved' THEN
    SELECT encode(digest(coalesce(pr.previous_record_hash,'GENESIS') || '|' || pr.id::text || '|' || pr.first_name || '|' ||
      pr.surname || '|' || pr.date_of_birth::text || '|' || pr.version::text || '|' || uid::text || '|' || now()::text,'sha256'),'hex')
      INTO newhash FROM public.persons pr WHERE pr.id = app.person_id;
    UPDATE public.persons SET previous_record_hash = record_hash, record_hash = newhash, updated_by = uid WHERE id = app.person_id;
    INSERT INTO public.record_history (entity_table, entity_id, version, new_values, record_hash, changed_by, change_reason)
    SELECT 'persons', id, version, jsonb_build_object('status',status,'approved_by',uid), newhash, uid, _reason FROM public.persons WHERE id = app.person_id;
  END IF;

  INSERT INTO public.audit_logs (event_type, actor_id, actor_role, entity_table, entity_id, new_values, reason)
  VALUES ('application_' || _decision::text, uid, 'verification_officer', 'registration_applications', _application_id,
          jsonb_build_object('status', app.status), _reason);
  RETURN app;
END; $$;
REVOKE ALL ON FUNCTION public.review_application(UUID, public.review_decision, TEXT, BOOLEAN) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.review_application(UUID, public.review_decision, TEXT, BOOLEAN) TO authenticated;

CREATE OR REPLACE FUNCTION public.issue_nssn(_application_id UUID)
RETURNS public.social_security_numbers LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE app public.registration_applications; uid UUID := auth.uid(); rc TEXT; num TEXT; rec public.social_security_numbers;
BEGIN
  IF uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;
  IF NOT (public.has_role(uid,'verification_officer') OR public.has_role(uid,'super_admin')) THEN
    RAISE EXCEPTION 'Only verification officers may issue a number';
  END IF;
  SELECT * INTO app FROM public.registration_applications WHERE id = _application_id FOR UPDATE;
  IF app.id IS NULL THEN RAISE EXCEPTION 'Application not found'; END IF;
  IF app.status <> 'approved' THEN RAISE EXCEPTION 'A number can only be issued after approval'; END IF;
  IF EXISTS (SELECT 1 FROM public.social_security_numbers WHERE person_id = app.person_id AND is_active) THEN
    RAISE EXCEPTION 'This person already holds an active social security number';
  END IF;

  SELECT coalesce(rcn.region_code,'00') INTO rc FROM public.registration_centres rcn WHERE rcn.id = app.centre_id;
  rc := coalesce(rc,'00');
  num := public.generate_nssn(rc);

  INSERT INTO public.social_security_numbers (person_id, application_id, nssn, check_digit, region_code, issued_by,
    issuing_centre_id, card_issued_at, card_expires_at, verification_token)
  VALUES (app.person_id, _application_id, num, right(num,1), rc, uid, app.centre_id, now(), now() + interval '10 years',
    encode(gen_random_bytes(24),'hex'))
  RETURNING * INTO rec;

  UPDATE public.registration_applications SET status = 'number_issued', updated_by = uid WHERE id = _application_id;

  INSERT INTO public.audit_logs (event_type, actor_id, actor_role, entity_table, entity_id, new_values, reason)
  VALUES ('nssn_issued', uid, 'verification_officer', 'social_security_numbers', rec.id,
          jsonb_build_object('masked', 'NSSN-****-' || right(num,5)), 'Issued after successful verification');
  RETURN rec;
END; $$;
REVOKE ALL ON FUNCTION public.issue_nssn(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.issue_nssn(UUID) TO authenticated;

-- ===== SEED (fictional demonstration data) =====
INSERT INTO public.registration_centres (name, code, region_code, state, lga, address, contact_phone) VALUES
 ('Abuja Central Registration Centre','RC-ABJ-01','11','Federal Capital Territory','Abuja Municipal','Plot 14 Demo Way, Garki','+234 900 000 0001'),
 ('Lagos Island Registration Centre','RC-LAG-01','21','Lagos','Lagos Island','7 Prototype Street, Marina','+234 900 000 0002'),
 ('Kano Metropolitan Centre','RC-KAN-01','31','Kano','Kano Municipal','22 Sample Road, Sabon Gari','+234 900 000 0003'),
 ('Port Harcourt Centre','RC-PHC-01','41','Rivers','Port Harcourt','5 Example Close, GRA','+234 900 000 0004'),
 ('Enugu Regional Centre','RC-ENU-01','51','Enugu','Enugu North','12 Fictional Avenue, Independence Layout','+234 900 000 0005'),
 ('Kaduna Northern Centre','RC-KAD-01','61','Kaduna','Kaduna North','9 Demo Crescent, Barnawa','+234 900 000 0006');

INSERT INTO public.system_settings (key, value, description) VALUES
 ('prototype_notice', '"Academic prototype. Not an official system of the Federal Republic of Nigeria."', 'Banner text shown across the application'),
 ('max_failed_logins', '5', 'Failed attempts before temporary lockout'),
 ('lockout_minutes', '15', 'Temporary lockout duration in minutes'),
 ('session_timeout_minutes', '30', 'Idle session expiry'),
 ('retention_years', '10', 'Retention period for identity records'),
 ('mfa_required_roles', '["super_admin","verification_officer"]', 'Roles that must complete step-up authentication');

DO $seed$
DECLARE
  centres UUID[]; pid UUID; aid UUID; i INTEGER;
  fnames TEXT[] := ARRAY['Adaeze','Chinedu','Fatima','Emeka','Aisha','Tunde','Ngozi','Ibrahim','Blessing','Yusuf'];
  snames TEXT[] := ARRAY['Okonkwo','Balogun','Abubakar','Nwosu','Suleiman','Adeyemi','Eze','Danjuma','Ogunleye','Bello'];
  states TEXT[] := ARRAY['Anambra','Lagos','Kano','Imo','Sokoto','Oyo','Enugu','Adamawa','Ogun','Bauchi'];
  lgas TEXT[] := ARRAY['Onitsha North','Ikeja','Kano Municipal','Owerri West','Sokoto South','Ibadan North','Enugu North','Yola South','Abeokuta South','Bauchi'];
  statuses public.application_status[] := ARRAY['number_issued','number_issued','number_issued','number_issued','approved','submitted','submitted','under_review','returned_for_correction','rejected'];
  mothers TEXT[] := ARRAY['Grace Okonkwo','Halima Balogun','Zainab Abubakar','Chioma Nwosu','Maryam Suleiman','Folake Adeyemi','Amaka Eze','Hauwa Danjuma','Bukola Ogunleye','Rakiya Bello'];
  mcountry TEXT[] := ARRAY['Ghana','Republic of Benin','Cameroon','Niger'];
  mfirst TEXT[] := ARRAY['Kwame','Sylvain','Pascal','Aminata'];
  mlast TEXT[] := ARRAY['Mensah','Dossou','Ngassa','Diallo'];
BEGIN
  SELECT array_agg(id ORDER BY code) INTO centres FROM public.registration_centres;

  FOR i IN 1..10 LOOP
    INSERT INTO public.persons (first_name, middle_name, surname, date_of_birth, gender, marital_status, nationality,
      applicant_type, citizenship_status, place_of_birth, state_of_origin, lga_of_origin, residential_status, status)
    VALUES (fnames[i], 'Demo', snames[i], (DATE '1980-01-01' + (i*537))::date,
      CASE WHEN i % 2 = 0 THEN 'Male' ELSE 'Female' END,
      CASE WHEN i % 3 = 0 THEN 'Married' ELSE 'Single' END, 'Nigerian', 'citizen'::public.applicant_type, 'citizenship_by_birth',
      lgas[i] || ', ' || states[i], states[i], lgas[i], 'resident', 'active'::public.record_status)
    RETURNING id INTO pid;

    INSERT INTO public.contact_information (person_id, residential_address, state_of_residence, lga_of_residence, city, postal_address, phone, email)
    VALUES (pid, i || ' Demonstration Street', states[i], lgas[i], lgas[i], 'P.M.B. 100' || i,
      '+234 700 000 ' || lpad(i::text,4,'0'), lower(fnames[i]) || '.' || lower(snames[i]) || '@example.test');

    INSERT INTO public.family_information (person_id, father_name, mother_name, next_of_kin_name, next_of_kin_relationship, next_of_kin_phone, next_of_kin_address)
    VALUES (pid, 'Samuel ' || snames[i], mothers[i], 'Joy ' || snames[i], 'Sibling', '+234 701 000 ' || lpad(i::text,4,'0'), i || ' Demonstration Street');

    INSERT INTO public.identification_documents (person_id, doc_type, number_encrypted, number_masked, number_hash)
    VALUES (pid, 'national_identification_number', 'enc:demo:' || md5('nin' || i), '******' || lpad((1000+i)::text,4,'0'),
      encode(digest('nin-demo-' || i,'sha256'),'hex'));

    INSERT INTO public.biometric_references (person_id, fingerprint_status, facial_status, iris_status, template_reference,
      template_hash, device_identifier, quality_score, captured_at)
    VALUES (pid, 'enrolled', 'captured', CASE WHEN i % 4 = 0 THEN 'not_captured' ELSE 'captured' END,
      'SIMREF-' || upper(substr(md5('bio' || i),1,10)), encode(digest('bio-demo-' || i,'sha256'),'hex'),
      'SIM-DEVICE-0' || ((i % 3) + 1), 70 + (i % 30), now() - (i || ' days')::interval);

    INSERT INTO public.registration_applications (reference_number, person_id, applicant_type, centre_id, status,
      submitted_at, duplicate_risk_score, duplicate_risk_band, consent_acknowledged, notes)
    VALUES ('REG-2026-' || lpad(i::text,6,'0'), pid, 'citizen'::public.applicant_type, centres[((i-1) % 6) + 1], statuses[i],
      now() - (i || ' days')::interval, CASE WHEN i = 9 THEN 58 WHEN i = 8 THEN 32 ELSE 8 END,
      (CASE WHEN i = 9 THEN 'high' WHEN i = 8 THEN 'moderate' ELSE 'low' END)::public.risk_band, true,
      'Fictional demonstration record')
    RETURNING id INTO aid;

    IF statuses[i] = 'number_issued' THEN
      INSERT INTO public.social_security_numbers (person_id, application_id, nssn, check_digit, region_code,
        issuing_centre_id, card_issued_at, card_expires_at, verification_token)
      SELECT pid, aid, public.generate_nssn(rc.region_code), '0', rc.region_code, rc.id, now(), now() + interval '10 years',
        encode(digest('token-demo-' || i,'sha256'),'hex')
      FROM public.registration_centres rc WHERE rc.id = centres[((i-1) % 6) + 1];
      UPDATE public.social_security_numbers SET check_digit = right(nssn,1) WHERE application_id = aid;
    END IF;

    IF i IN (8,9) THEN
      INSERT INTO public.duplicate_matches (application_id, matched_person_id, score, band, matched_attributes)
      VALUES (aid, pid, CASE WHEN i = 9 THEN 58 ELSE 32 END,
        (CASE WHEN i = 9 THEN 'high' ELSE 'moderate' END)::public.risk_band,
        jsonb_build_object('name',true,'date_of_birth',i=9,'phone',false,'identity_number',i=9));
    END IF;
  END LOOP;

  FOR i IN 1..4 LOOP
    INSERT INTO public.persons (first_name, surname, date_of_birth, gender, marital_status, nationality, applicant_type,
      citizenship_status, place_of_birth, country_of_birth, residential_status, status)
    VALUES (mfirst[i], mlast[i], (DATE '1988-03-04' + (i*211))::date, CASE WHEN i % 2 = 0 THEN 'Female' ELSE 'Male' END,
      'Single', mcountry[i], 'legal_migrant'::public.applicant_type, 'legal_migrant', 'Demo City', mcountry[i],
      'temporary_resident', 'active'::public.record_status)
    RETURNING id INTO pid;

    INSERT INTO public.contact_information (person_id, residential_address, state_of_residence, lga_of_residence, city, phone, email)
    VALUES (pid, (10+i) || ' Prototype Road', 'Lagos', 'Eti-Osa', 'Lekki', '+234 702 000 ' || lpad(i::text,4,'0'),
      lower(mfirst[i]) || '.' || lower(mlast[i]) || '@example.test');

    INSERT INTO public.migrant_profiles (person_id, country_of_origin, passport_number_masked, passport_expiry, visa_type,
      visa_number_masked, visa_expiry, residence_permit_masked, residence_permit_expiry, work_permit_masked,
      work_permit_expiry, immigration_status, date_of_entry, sponsor_organisation)
    VALUES (pid, mcountry[i], '****' || lpad((5000+i)::text,4,'0'),
      CASE WHEN i = 3 THEN (now() - interval '20 days')::date ELSE (now() + interval '3 years')::date END,
      'Subject to Regularisation', '****' || lpad((7000+i)::text,4,'0'), (now() + interval '2 years')::date,
      'RP-****' || (100+i), (now() + interval '1 year')::date, 'WP-****' || (200+i), (now() + interval '1 year')::date,
      CASE WHEN i = 3 THEN 'documents_expired' ELSE 'valid' END, (now() - ((i*180) || ' days')::interval)::date,
      'Demo Sponsors Limited');

    INSERT INTO public.biometric_references (person_id, fingerprint_status, facial_status, iris_status, template_reference,
      template_hash, device_identifier, quality_score, captured_at)
    VALUES (pid, 'enrolled', 'captured', 'captured', 'SIMREF-M' || upper(substr(md5('mbio' || i),1,9)),
      encode(digest('mbio-demo-' || i,'sha256'),'hex'), 'SIM-DEVICE-02', 75 + i, now() - (i || ' days')::interval);

    INSERT INTO public.registration_applications (reference_number, person_id, applicant_type, centre_id, status,
      submitted_at, duplicate_risk_score, duplicate_risk_band, consent_acknowledged, notes)
    VALUES ('REG-2026-9' || lpad(i::text,5,'0'), pid, 'legal_migrant'::public.applicant_type, centres[2],
      (CASE WHEN i <= 2 THEN 'number_issued' ELSE 'submitted' END)::public.application_status,
      now() - (i || ' days')::interval, 5, 'low'::public.risk_band, true, 'Fictional migrant demonstration record')
    RETURNING id INTO aid;

    IF i <= 2 THEN
      INSERT INTO public.social_security_numbers (person_id, application_id, nssn, check_digit, region_code,
        issuing_centre_id, card_issued_at, card_expires_at, verification_token)
      SELECT pid, aid, public.generate_nssn('21'), '0', '21', centres[2], now(), now() + interval '5 years',
        encode(digest('mtoken-demo-' || i,'sha256'),'hex');
      UPDATE public.social_security_numbers SET check_digit = right(nssn,1) WHERE application_id = aid;
    END IF;

    IF i = 3 THEN
      INSERT INTO public.security_alerts (alert_type, severity, title, description, entity_table, entity_id)
      VALUES ('expired_immigration_document','high'::public.alert_severity,'Expired immigration document detected',
        'A legal migrant record has a passport that expired. Verification is blocked until valid documentation is supplied.',
        'persons', pid);
    END IF;
  END LOOP;

  INSERT INTO public.correction_requests (person_id, field_name, current_value, requested_value, reason, status)
  SELECT p.id, 'residential_address', '1 Demonstration Street', '18 New Demonstration Street',
    'Relocated to a new address in the same LGA', 'pending'::public.correction_status
  FROM public.persons p ORDER BY p.created_at LIMIT 1;

  INSERT INTO public.correction_requests (person_id, field_name, current_value, requested_value, reason, status, review_note, reviewed_at)
  SELECT p.id, 'marital_status', 'Single', 'Married', 'Recently married; marriage certificate uploaded',
    'approved'::public.correction_status, 'Evidence verified against uploaded certificate', now()
  FROM public.persons p ORDER BY p.created_at OFFSET 2 LIMIT 1;
END $seed$;

INSERT INTO public.security_alerts (alert_type, severity, title, description) VALUES
 ('repeated_failed_logins','medium'::public.alert_severity,'Repeated failed sign-in attempts','Five consecutive failed attempts were recorded for a staff account from a single address.'),
 ('duplicate_risk','high'::public.alert_severity,'High duplicate-risk registration queued','A submitted registration scored in the high duplicate-risk band and is awaiting manual review.'),
 ('after_hours_export','low'::public.alert_severity,'Data export outside working hours','A report export was performed outside configured working hours.');

INSERT INTO public.login_attempts (email_attempted, successful, ip_address, device_info, failure_reason)
SELECT 'demo.officer' || g || '@example.test', (g % 3 <> 0), '203.0.113.' || g,
  'Chrome on Windows (demonstration entry)', CASE WHEN g % 3 = 0 THEN 'invalid_credentials' ELSE NULL END
FROM generate_series(1,12) g;