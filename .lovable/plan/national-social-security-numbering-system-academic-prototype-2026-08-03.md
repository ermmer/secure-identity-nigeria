# National Social Security Numbering System (Academic Prototype)

A unified registration and identity-verification platform for Nigerian citizens and legally documented migrants. Every screen is watermarked as a prototype — no government emblems, no claim of official status, all data fictional.

## Stack note (one adjustment)

You asked for FastAPI/Express + PostgreSQL. This platform runs React + TypeScript + Vite + Tailwind + shadcn/UI + Lucide (exactly as requested) on TanStack Start, with the backend as typed server functions and REST routes on **Lovable Cloud** (managed PostgreSQL, JWT auth with secure token handling, private file storage, row-level security). That replaces a separate FastAPI/Express container but keeps every security property: server-side validation, hashed passwords (managed), parameterised queries, private buckets, rate limits, audit logging. Docker/Swagger artifacts are not applicable to this hosting model; I'll ship equivalent API docs as markdown instead.

## 1. System architecture

```text
React SPA/SSR (TanStack Router)
  role-gated dashboards, multi-step forms, reports
        |  typed server functions (validated, auth+role middleware)
Lovable Cloud backend
  Auth (JWT, MFA, lockout)  |  PostgreSQL + RLS  |  Private storage
  audit + hash chain triggers | verification & duplicate services
```

Data-minimisation is enforced server-side: each role's queries project only permitted columns; masking is applied before data leaves the server.

## 2. Database entities (UUID PKs, never the SSN)

- Identity & access: `profiles`, `roles` (enum), `user_roles`, `permissions`, `role_permissions`, `registration_centres`, `login_attempts`, `device_sessions`
- Person data: `persons`, `citizen_profiles`, `migrant_profiles`, `contact_information`, `addresses`, `family_information`, `identification_documents`, `uploaded_documents`, `biometric_references`
- Lifecycle: `registration_applications`, `verification_reviews`, `duplicate_matches`, `social_security_numbers`, `correction_requests`, `record_history`
- Assurance: `identity_verifications`, `audit_logs` (append-only, event hash chain), `security_alerts`, `notifications`, `system_settings`, `data_access_requests`

Relationships: one `person` → 0..1 citizen/migrant profile, 1..n documents, 0..1 active SSN (partial unique index), 1..n applications; each application → n reviews, n duplicate matches. All tables carry `created_at/updated_at`, `created_by/updated_by`, `version`, soft-delete flag. Identification numbers are stored as encrypted values plus a blind index hash for duplicate lookup.

## 3. Roles and permissions

| Role | Core capability |
|---|---|
| Super Administrator | staff accounts, roles, centres, settings, system reports, backups, incident review |
| Registration Officer | pre-search, register citizens/migrants, upload docs, simulated biometrics, submit |
| Verification Officer | review, approve/reject/return, flag duplicates, verify by SSN (MFA + re-auth on approval) |
| Security Auditor | read-only audit logs, login attempts, alerts, compliance reports |
| Citizen / Legal Migrant | own masked profile, status, digital card, correction requests, verification history |

Separation of duties: the officer who submitted an application cannot approve it; role checks live in a `has_role` security-definer function used by every policy.

## 4. Pages

Public: landing, about, privacy & data protection, login, forgot/reset password, MFA challenge, access denied, 404/error.
Staff: admin / registration / verification / auditor dashboards, citizen registration wizard, migrant registration wizard, document upload, simulated biometric capture, application review, duplicate review queue, SSN issuance, identity verification, citizen record, correction requests, centres, staff & roles, audit logs, security alerts, reports & analytics, settings.
Citizen portal: dashboard, profile, status, digital SSN card, correction request, verification history, report lost/compromised number.

## 5. API structure

Typed server functions grouped by domain (`auth`, `staff`, `registrations`, `documents`, `biometrics`, `verification`, `duplicates`, `ssn`, `corrections`, `portal`, `audit`, `alerts`, `reports`) — each with a Zod schema, auth + role middleware, pagination/filtering, transactional writes, generic error messages, and an audit entry on every sensitive action. Public REST routes only where an external caller needs one (QR verification token lookup), signature/rate-limit protected.

## 6. Security architecture

- Auth: managed JWT sessions, strong password policy, leaked-password check, MFA for admins/verifiers, failed-login tracking with temporary lockout, session expiry, device/login history.
- Data: TLS in transit, field-level encryption for identification numbers and selected PII, document SHA-256 hashes, private storage with signed short-lived URLs, UI masking, secrets in environment variables only.
- App: server-side Zod validation, parameterised queries via the data layer, RLS on every table, rate limiting, request-size and file-signature checks, CSP and security headers, output encoding, centralised error handling.
- Tamper evidence: on approval, a canonical record hash chains to the previous version hash with timestamp and approving officer; audit rows carry an event hash chain. Framing throughout: significantly reduces fraud and detects tampering — not "unhackable".
- SSN: `NSSN-YYYY-RR-XXXXXXXX-C`, CSPRNG body, check digit, DB uniqueness, issued only post-approval, immutable, masked by default, issuance provenance recorded.
- Duplicates: weighted match across NIN/passport/permit/phone/email/name/DOB/place of birth/parents/biometric hash/document hashes → low / moderate / high / confirmed; high risk blocks approval until manual review; never auto-merges.

## 7. Implementation phases

1. Foundation — design system (green / white / dark navy / neutral grey), sidebar shell, backend enable, schema + RLS + seed of fictional data, auth, roles, dashboards.
2. Registration — 7-step citizen and migrant wizards, uploads, simulated biometrics, validation.
3. Verification — review queue, duplicate detection, approve/reject/return, SSN issuance.
4. Security — encryption, audit log + hash chain, rate limiting, MFA, monitoring, alerts.
5. Citizen services — portal, digital card with QR token, correction requests, verification history.
6. Reporting & testing — dashboards, charts, CSV/PDF export, automated tests, docs (architecture, ERD, API, setup, env template, testing).

## Deliverable per turn

I build module by module in the phase order above, so you can review each phase before the next. Phase 1 lands first: design system, dashboard shell, database, auth, roles, seed data.
