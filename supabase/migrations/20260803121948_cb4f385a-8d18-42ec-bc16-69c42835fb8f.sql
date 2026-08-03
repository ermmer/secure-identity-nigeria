-- ============ ENUMS ============
CREATE TYPE public.app_role AS ENUM ('super_admin','registration_officer','verification_officer','security_auditor','citizen');
CREATE TYPE public.account_status AS ENUM ('pending','active','suspended','locked','deleted');
CREATE TYPE public.alert_severity AS ENUM ('low','medium','high','critical');
CREATE TYPE public.alert_status AS ENUM ('open','investigating','resolved','dismissed');

-- ============ PROFILES ============
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL DEFAULT '',
  official_email TEXT,
  phone TEXT,
  staff_number TEXT UNIQUE,
  centre_id UUID,
  status public.account_status NOT NULL DEFAULT 'active',
  mfa_enabled BOOLEAN NOT NULL DEFAULT false,
  suspension_reason TEXT,
  last_login_at TIMESTAMPTZ,
  failed_login_count INTEGER NOT NULL DEFAULT 0,
  locked_until TIMESTAMPTZ,
  version INTEGER NOT NULL DEFAULT 1,
  deleted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_by UUID,
  updated_by UUID
);

CREATE TABLE public.user_roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role public.app_role NOT NULL,
  assigned_by UUID,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, role)
);

-- ============ REGISTRATION CENTRES ============
CREATE TABLE public.registration_centres (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  code TEXT NOT NULL UNIQUE,
  region_code TEXT NOT NULL,
  state TEXT NOT NULL,
  lga TEXT NOT NULL,
  address TEXT,
  contact_phone TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  version INTEGER NOT NULL DEFAULT 1,
  deleted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_by UUID,
  updated_by UUID
);

ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_centre_fk FOREIGN KEY (centre_id) REFERENCES public.registration_centres(id) ON DELETE SET NULL;

-- ============ AUDIT / SECURITY ============
CREATE TABLE public.audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type TEXT NOT NULL,
  actor_id UUID,
  actor_role TEXT,
  actor_email TEXT,
  ip_address TEXT,
  device_info TEXT,
  entity_table TEXT,
  entity_id UUID,
  previous_values JSONB,
  new_values JSONB,
  reason TEXT,
  previous_hash TEXT,
  event_hash TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_audit_logs_created_at ON public.audit_logs (created_at DESC);
CREATE INDEX idx_audit_logs_event_type ON public.audit_logs (event_type);
CREATE INDEX idx_audit_logs_entity ON public.audit_logs (entity_table, entity_id);

CREATE TABLE public.login_attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email_attempted TEXT,
  user_id UUID,
  successful BOOLEAN NOT NULL DEFAULT false,
  ip_address TEXT,
  device_info TEXT,
  failure_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_login_attempts_created_at ON public.login_attempts (created_at DESC);

CREATE TABLE public.security_alerts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  alert_type TEXT NOT NULL,
  severity public.alert_severity NOT NULL DEFAULT 'medium',
  title TEXT NOT NULL,
  description TEXT,
  status public.alert_status NOT NULL DEFAULT 'open',
  entity_table TEXT,
  entity_id UUID,
  raised_by UUID,
  resolved_by UUID,
  resolution_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_security_alerts_status ON public.security_alerts (status, severity);

CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT,
  is_read BOOLEAN NOT NULL DEFAULT false,
  link TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.system_settings (
  key TEXT PRIMARY KEY,
  value JSONB NOT NULL,
  description TEXT,
  updated_by UUID,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============ HELPERS ============
CREATE OR REPLACE FUNCTION public.has_role(_user_id UUID, _role public.app_role)
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = _user_id AND role = _role);
$$;

CREATE OR REPLACE FUNCTION public.is_staff(_user_id UUID)
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = _user_id
      AND role IN ('super_admin','registration_officer','verification_officer','security_auditor')
  );
$$;

CREATE OR REPLACE FUNCTION public.can_read_audit(_user_id UUID)
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT public.has_role(_user_id,'super_admin') OR public.has_role(_user_id,'security_auditor');
$$;

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
  NEW.updated_at = now();
  IF TG_OP = 'UPDATE' AND to_jsonb(NEW) ? 'version' THEN
    NEW.version = COALESCE(OLD.version,1) + 1;
  END IF;
  RETURN NEW;
END; $$;

CREATE TRIGGER trg_profiles_updated BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_centres_updated BEFORE UPDATE ON public.registration_centres FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Append-only audit: chain each entry to the previous hash
CREATE OR REPLACE FUNCTION public.audit_chain_hash()
RETURNS TRIGGER LANGUAGE plpgsql SET search_path = public AS $$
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

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TRIGGER trg_audit_hash BEFORE INSERT ON public.audit_logs FOR EACH ROW EXECUTE FUNCTION public.audit_chain_hash();

CREATE OR REPLACE FUNCTION public.block_audit_mutation()
RETURNS TRIGGER LANGUAGE plpgsql SET search_path = public AS $$
BEGIN
  RAISE EXCEPTION 'Audit logs are append-only and cannot be modified or deleted';
END; $$;
CREATE TRIGGER trg_audit_no_update BEFORE UPDATE OR DELETE ON public.audit_logs FOR EACH ROW EXECUTE FUNCTION public.block_audit_mutation();

-- First account bootstraps the super administrator; everyone else starts as a citizen.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE existing INTEGER;
BEGIN
  INSERT INTO public.profiles (id, full_name, official_email)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'full_name',''), NEW.email);

  SELECT count(*) INTO existing FROM public.user_roles;
  IF existing = 0 THEN
    INSERT INTO public.user_roles (user_id, role) VALUES (NEW.id, 'super_admin');
  ELSE
    INSERT INTO public.user_roles (user_id, role) VALUES (NEW.id, 'citizen');
  END IF;
  RETURN NEW;
END; $$;

CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============ GRANTS ============
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;
GRANT SELECT ON public.user_roles TO authenticated;
GRANT ALL ON public.user_roles TO service_role;
GRANT SELECT ON public.registration_centres TO authenticated;
GRANT ALL ON public.registration_centres TO service_role;
GRANT SELECT, INSERT ON public.audit_logs TO authenticated;
GRANT ALL ON public.audit_logs TO service_role;
GRANT SELECT ON public.login_attempts TO authenticated;
GRANT ALL ON public.login_attempts TO service_role;
GRANT SELECT, UPDATE ON public.security_alerts TO authenticated;
GRANT ALL ON public.security_alerts TO service_role;
GRANT SELECT, UPDATE ON public.notifications TO authenticated;
GRANT ALL ON public.notifications TO service_role;
GRANT SELECT ON public.system_settings TO authenticated;
GRANT ALL ON public.system_settings TO service_role;

-- ============ RLS ============
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own profile readable" ON public.profiles FOR SELECT TO authenticated USING (id = auth.uid());
CREATE POLICY "admins and auditors read profiles" ON public.profiles FOR SELECT TO authenticated
  USING (public.has_role(auth.uid(),'super_admin') OR public.has_role(auth.uid(),'security_auditor'));
CREATE POLICY "staff read profiles" ON public.profiles FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "own profile limited update" ON public.profiles FOR UPDATE TO authenticated USING (id = auth.uid()) WITH CHECK (id = auth.uid());
CREATE POLICY "admins update profiles" ON public.profiles FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'super_admin')) WITH CHECK (public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own roles readable" ON public.user_roles FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY "admins and auditors read roles" ON public.user_roles FOR SELECT TO authenticated
  USING (public.has_role(auth.uid(),'super_admin') OR public.has_role(auth.uid(),'security_auditor'));

ALTER TABLE public.registration_centres ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read centres" ON public.registration_centres FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));

ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "auditors read audit logs" ON public.audit_logs FOR SELECT TO authenticated USING (public.can_read_audit(auth.uid()));
CREATE POLICY "authenticated append audit logs" ON public.audit_logs FOR INSERT TO authenticated WITH CHECK (actor_id = auth.uid());

ALTER TABLE public.login_attempts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "auditors read login attempts" ON public.login_attempts FOR SELECT TO authenticated USING (public.can_read_audit(auth.uid()));

ALTER TABLE public.security_alerts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read alerts" ON public.security_alerts FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));
CREATE POLICY "admins update alerts" ON public.security_alerts FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'super_admin')) WITH CHECK (public.has_role(auth.uid(),'super_admin'));

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own notifications" ON public.notifications FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY "own notifications update" ON public.notifications FOR UPDATE TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

ALTER TABLE public.system_settings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "staff read settings" ON public.system_settings FOR SELECT TO authenticated USING (public.is_staff(auth.uid()));