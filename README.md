# Secure Identity Nigeria

Act as a senior full-stack software engineer, database architect, cybersecurity specialist, UI/UX designer, and systems analyst. Design and develop a secure, modern, responsive web application titled:

DEVELOPMENT OF A NATIONAL SOCIAL SECURITY NUMBERING SYSTEM

The system is intended to provide a unified platform for registering and uniquely identifying bona-fide Nigerian citizens and legally documented migrants. It must securely manage personally identifiable information while preventing identity falsification, duplicate registration, unauthorized access, and manipulation of records.

The application should be developed as an academic prototype and must not claim to be an official Nigerian government system.

PROJECT OBJECTIVES

The system must achieve the following objectives:

Develop a software system for national social security numbering that uniquely identifies every registered Nigerian citizen and legal migrant and securely stores their personally identifiable information in a centralized database.

Develop strong security measures that make it extremely difficult to falsify, duplicate, alter, or impersonate another person’s personal identifiable information.

Provide a unified and centralized database management system for the National Social Security Numbering Project of the Federal Republic of Nigeria.

RECOMMENDED TECHNOLOGY STACK

Use the following technologies:

Frontend: React with TypeScript

Build Tool: Vite

Styling: Tailwind CSS

UI Components: Shadcn/UI

Icons: Lucide React

Backend: FastAPI or Node.js with Express

Database: PostgreSQL

Authentication: JWT with secure HTTP-only cookies

Password Security: Argon2 or bcrypt password hashing

Validation: Zod on the frontend and backend validation on the server

File Storage: Secure private storage for documents and profile photographs

API Documentation: Swagger or OpenAPI

Deployment: Docker-compatible architecture

Use a modular, scalable, and maintainable folder structure.

USER ROLES

Create role-based access control for the following users:

1. Super Administrator

The Super Administrator should be able to:

Create, activate, suspend, and delete authorized staff accounts

Assign roles and permissions

View system-wide statistics

Manage registration centres

View audit logs

Review security incidents

Configure system settings

Approve sensitive administrative actions

Generate national and regional reports

Back up and restore system data

2. Registration Officer

The Registration Officer should be able to:

Register citizens and legal migrants

Capture personal and demographic information

Upload supporting documents

Capture a profile photograph

Record biometric-reference information through a simulated biometric module

Search for existing records before creating a new record

Submit registrations for verification

Print or download registration acknowledgement slips

3. Verification Officer

The Verification Officer should be able to:

Review submitted registrations

Compare personal information with uploaded evidence

Approve, reject, or return applications for correction

Record reasons for rejection

Flag suspicious or potentially duplicate records

Verify a person using their social security number

4. Security Auditor

The Security Auditor should be able to:

View immutable audit logs

Review login attempts and failed verification attempts

Monitor suspicious activity

Review changes made to sensitive records

Generate security and compliance reports

View alerts without directly editing citizen records

5. Registered Citizen or Legal Migrant

The registered individual should be able to:

Log in securely

View limited personal profile information

View registration status

Download or print a digital social security card

Submit a request to correct inaccurate information

Report a lost or compromised social security number

View the date and purpose of authorized identity verification activities where permitted

CORE SYSTEM MODULES

1. Authentication and Authorization Module

Implement:

Secure login and logout

Role-based access control

Strong password requirements

Password reset

Account activation and suspension

Multi-factor authentication for administrators and verification officers

Session expiration

Failed-login tracking

Temporary account lockout after repeated failed attempts

Device and login history

Secure token handling

Protection against brute-force attacks

Do not store plain-text passwords.

2. Citizen and Legal Migrant Registration Module

Create a detailed registration form divided into clear steps.

Step One: Personal Information

Capture:

First name

Middle name

Surname

Previous or maiden name

Date of birth

Gender

Marital status

Nationality

Citizenship status

Place of birth

State of origin

Local government area

Country of birth

Residential status

Step Two: Contact Information

Capture:

Residential address

State of residence

Local government area of residence

City or town

Postal address

Phone number

Alternative phone number

Email address

Step Three: Family and Next-of-Kin Information

Capture:

Father’s full name

Mother’s full name

Next-of-kin name

Relationship to next of kin

Next-of-kin phone number

Next-of-kin address

Step Four: Identification Information

Capture available identifiers such as:

National Identification Number

International passport number

Birth certificate number

Voter identification number

Driver’s licence number

Immigration or residence permit number

Work permit number

Previous social security number, where applicable

The system must not require every identifier. It should allow officers to record the available documents.

Step Five: Legal Migrant Information

Display this section only when the applicant is a legal migrant.

Capture:

Country of origin

Passport number

Passport expiry date

Visa type

Visa number

Visa expiry date

Residence permit number

Residence permit expiry date

Work permit details

Immigration status

Date of entry into Nigeria

Sponsoring organization or employer

Step Six: Supporting Documents

Allow secure upload of:

Birth certificate

International passport

National identity document

Residence permit

Work permit

Proof of address

Passport photograph

Other approved documents

Validate file type, file size, and file integrity. Store files privately and prevent public access through predictable URLs.

Step Seven: Simulated Biometric Information

Because this is an academic web prototype, do not claim to capture real government-grade biometrics. Create a simulated biometric-reference module containing:

Fingerprint enrolment status

Facial image capture status

Iris capture status

Biometric template reference

Device identifier

Capture date

Capture officer

Biometric quality score

Do not store raw biometric images as publicly accessible files. Clearly label this feature as a simulation or integration-ready module.

3. Unique Social Security Number Generation

Generate a unique National Social Security Number only after a registration has been verified and approved.

Use a format such as:

NSSN-YYYY-RR-XXXXXXXX-C

Where:

NSSN represents National Social Security Number

YYYY represents the registration year

RR represents a region or registration-centre code

XXXXXXXX represents a cryptographically secure random sequence

C represents a check digit

Requirements:

The number must not be generated from the person’s date of birth, phone number, name, or other easily guessed personal information.

Use a cryptographically secure random generator.

Add a database uniqueness constraint.

Add a check-digit validation algorithm.

Prevent reissuance of an existing number.

Record the date, officer, centre, and system process that generated the number.

Do not allow ordinary users to manually edit the number.

Display only a masked version where full disclosure is unnecessary.

4. Duplicate Identity Detection Module

Before accepting a new registration, check for possible duplicates using:

National Identification Number

Passport number

Birth certificate number

Residence permit number

Phone number

Email address

Full name

Date of birth

Place of birth

Parent information

Biometric-reference hash

Facial-image similarity placeholder

Existing document hashes

Create a duplicate-risk score using weighted matching.

Classify results as:

Low duplicate risk

Moderate duplicate risk

High duplicate risk

Confirmed duplicate

High-risk registrations must be placed in a manual review queue.

Do not automatically merge citizen records.

5. Identity Verification Module

Allow authorized users to verify an individual using:

Full social security number

QR code

Verification reference number

Approved identity document

Simulated biometric reference

The verification result should display only the minimum necessary information, such as:

Record found or not found

Full name

Masked social security number

Profile photograph

Citizenship or legal migrant status

Account status

Verification status

Date of registration

Do not expose full personal records to ordinary verification users.

Every verification request must record:

Officer or organization performing the verification

Date and time

Verification purpose

Search method

Result

IP address

Device information

6. Record Verification and Approval Workflow

Use the following workflow:

Draft → Submitted → Under Review → Returned for Correction → Approved → Social Security Number Issued

Other possible statuses should include:

Rejected

Suspended

Deceased

Under Investigation

Archived

Revoked

Duplicate Record

Only authorized verification officers should approve registrations.

Sensitive approval actions should require:

Re-authentication

Multi-factor authentication

A reason or approval note

An audit-log entry

7. Record Correction Module

Citizens should not directly edit verified identity information.

Create a correction-request workflow that allows them to request changes to:

Name

Date of birth

Address

Phone number

Email

Marital status

Next-of-kin information

Immigration status

Each request must include:

Current information

Requested change

Reason for correction

Supporting evidence

Submission date

Review status

Reviewing officer

Approval or rejection note

Retain the previous information in a secure record-history table.

8. Social Security Card Module

Generate a secure digital social security card containing:

Full name

Profile photograph

Social security number

Registration date

Citizenship or migrant status

Card issue date

Card expiry date, where applicable

QR code

Digital verification reference

Official prototype watermark

The QR code must not contain raw personal information. It should contain only a secure verification token or reference.

Allow authorized printing and PDF download.

Clearly label the card as an academic prototype and not an official Nigerian government identity card.

9. Centralized Database Management Module

Create a normalized PostgreSQL database containing tables such as:

users

roles

permissions

user_roles

registration_centres

persons

citizen_profiles

migrant_profiles

contact_information

addresses

family_information

identification_documents

uploaded_documents

biometric_references

social_security_numbers

registration_applications

verification_reviews

duplicate_matches

correction_requests

identity_verifications

security_alerts

login_attempts

audit_logs

notifications

system_settings

record_history

data_access_requests

Use:

Primary keys

Foreign keys

Unique constraints

Indexes

Transaction management

Referential integrity

Soft deletion where appropriate

Created-at and updated-at timestamps

Created-by and updated-by fields

Record-version numbers

Do not use the social security number as the database primary key. Use UUIDs internally.

10. Search and Record Management Module

Allow authorized staff to search by:

Social security number

Full name

Phone number

Email address

National Identification Number

Passport number

Residence permit number

Registration reference

State

Local government area

Registration centre

Application status

Provide:

Advanced filters

Pagination

Sorting

Export controls

Masking of sensitive results

Search audit logs

Permission-based record visibility

11. Dashboard and Reporting Module

Create modern dashboards showing:

Total registered citizens

Total registered legal migrants

Approved registrations

Pending registrations

Rejected registrations

Suspended records

Duplicate alerts

Correction requests

Registrations by state

Registrations by local government area

Registrations by gender

Registrations by age group

Registrations by citizenship status

Registrations by date

Active registration centres

Recent security alerts

Recent administrative activity

Include:

Summary cards

Bar charts

Line charts

Pie or doughnut charts

Filterable tables

Date-range filters

Printable reports

CSV and PDF export

Reports must respect role permissions and data-minimization requirements.

SECURITY REQUIREMENTS

Implement defence-in-depth security.

Data Protection

Encrypt sensitive data in transit using HTTPS.

Encrypt highly sensitive fields at rest.

Use field-level encryption for identification numbers and selected PII.

Store document hashes for integrity checking.

Mask sensitive information in the user interface.

Never expose database credentials in frontend code.

Use environment variables for secrets.

Rotate sensitive keys through a configurable key-management approach.

Avoid placing PII in application logs.

Application Security

Protect the application against:

SQL injection

Cross-site scripting

Cross-site request forgery

Broken access control

Session hijacking

Insecure direct-object references

Brute-force attacks

Malicious file uploads

API abuse

Mass assignment

Privilege escalation

Sensitive-data exposure

Implement:

Parameterized database queries

Input validation

Output encoding

Content Security Policy

Secure cookie settings

CORS restrictions

Rate limiting

Request-size limits

File-signature validation

Antivirus integration placeholder

API authorization middleware

Centralized error handling

Generic public error messages

Security headers

Tamper Detection

For each approved record, generate:

A canonical record hash

Document hashes

Record-version number

Timestamp

Approving officer reference

Previous-version hash

Create a tamper-evident chain of record changes using cryptographic hashes.

Do not describe the system as completely impossible to hack or falsify. State that the system is designed to significantly reduce identity fraud and detect unauthorized modification.

Audit Logging

Create append-only audit logs for:

Login and logout

Failed login attempts

Record creation

Record viewing

Record updates

Registration submission

Approval and rejection

Social security number generation

Document upload and deletion

Correction requests

Permission changes

Data export

Identity verification

Suspicious activity

Each audit entry should contain:

Event type

User ID

User role

Date and time

IP address

Device information

Affected record ID

Previous values, where appropriate

New values, where appropriate

Reason for the action

Event hash

Audit logs must not be editable by ordinary administrators.

Privacy and Ethical Requirements

Follow privacy-by-design principles.

Implement:

Data minimization

Purpose limitation

Role-based data visibility

Consent acknowledgement

Privacy notice

Retention controls

Correction-request procedures

Account-access history

Controlled data export

Secure deletion workflow

Data-breach response placeholder

Display a clear privacy notice explaining:

What information is collected

Why it is collected

Who may access it

How it is protected

How correction requests are handled

How long records may be retained

The prototype should reference applicable Nigerian data-protection principles without claiming legal certification or government approval.

MAIN APPLICATION PAGES

Create the following pages:

Landing page

About the system page

Privacy and data-protection page

Secure login page

Forgot-password page

Multi-factor authentication page

Administrator dashboard

Registration officer dashboard

Verification officer dashboard

Security auditor dashboard

Citizen portal dashboard

New citizen registration page

New legal migrant registration page

Document upload page

Simulated biometric capture page

Application review page

Duplicate-detection review page

Social security number issuance page

Identity verification page

Citizen record page

Record correction request page

Social security card page

Registration-centre management page

Staff and role management page

Audit-log page

Security-alert page

Reports and analytics page

System-settings page

Access-denied page

Error and not-found pages

UI AND DESIGN REQUIREMENTS

Use a clean, modern, professional government-service design.

Use:

Green, white, dark navy, and neutral grey tones

A responsive sidebar dashboard

Clear typography

Accessible form labels

Multi-step registration forms

Progress indicators

Searchable data tables

Status badges

Confirmation modals

Loading states

Empty states

Success and error notifications

Mobile, tablet, and desktop responsiveness

Accessible contrast

Keyboard navigation

Screen-reader-friendly components

Do not use the official Nigerian government coat of arms or impersonate an existing government agency. Use a simple placeholder emblem and clearly mark the application as a prototype.

BACKEND API REQUIREMENTS

Create secure REST API endpoints for:

Authentication

User management

Role and permission management

Registration-centre management

Citizen registration

Legal migrant registration

Document upload

Simulated biometric registration

Application submission

Verification review

Duplicate checking

Social security number generation

Identity verification

Correction requests

Citizen portal

Audit logs

Security alerts

Dashboard statistics

Reports

Social security card generation

Use:

Request and response schemas

Authentication middleware

Role authorization middleware

Pagination

Filtering

Validation

Transaction handling

Standard HTTP status codes

Secure error handling

OpenAPI documentation

API versioning

BUSINESS RULES

Apply the following rules:

A person cannot receive more than one active social security number.

A social security number can only be generated after successful verification and approval.

An approved social security number cannot be manually modified.

Sensitive personal information must be masked unless the user has specific permission to view it.

Duplicate-risk alerts must be reviewed before approval.

Legal migrants must have valid immigration documentation.

Expired immigration documents must trigger an alert.

Changes to verified identity information must pass through the correction-request workflow.

Deleting a user account must not automatically delete national identity records.

Every sensitive action must create an audit-log entry.

Data exports must require authorization and must be logged.

Social security numbers must never be derived directly from personal information.

QR codes must contain secure references rather than raw PII.

The system must prevent an officer from approving their own registration submission where separation of duties is required.

SAMPLE DATA

Create realistic but fictional Nigerian sample records.

Include:

Nigerian citizens from different states

Legal migrants with fictional passport and permit numbers

Registration officers

Verification officers

Administrators

Registration centres

Approved applications

Pending applications

Rejected applications

Duplicate-risk alerts

Correction requests

Audit-log entries

Clearly label all data as fictional demonstration data.

Do not use real people’s National Identification Numbers, passport numbers, phone numbers, addresses, or other sensitive information.

TESTING REQUIREMENTS

Include tests for:

Authentication

Role-based access control

Registration validation

Duplicate detection

Social security number generation

Check-digit validation

Record approval

Correction requests

Identity verification

File-upload validation

Audit-log creation

Unauthorized access

Rate limiting

Search permissions

Database constraints

Provide:

Unit tests

Integration tests

API tests

Security test cases

User-acceptance test scenarios

EXPECTED OUTPUT

Generate:

Complete frontend source code

Complete backend source code

PostgreSQL database schema

Database migrations

Seed data

REST API routes

Authentication and authorization system

Social security number generation algorithm

Duplicate-detection logic

Tamper-evident record-hashing logic

Audit-log system

Responsive user interface

Dashboard and reports

Setup instructions

Environment-variable template

Docker configuration

API documentation

System architecture documentation

Database entity-relationship description

Testing instructions

DEVELOPMENT APPROACH

Build the application in phases.

Phase One: Foundation

Set up the project structure.

Configure the database.

Create authentication.

Create roles and permissions.

Build the dashboard layout.

Phase Two: Registration

Build citizen registration.

Build legal migrant registration.

Add document uploads.

Add simulated biometric registration.

Add form validation.

Phase Three: Verification

Add application review.

Add duplicate checking.

Add approval and rejection.

Add social security number generation.

Phase Four: Security

Add encryption.

Add audit logs.

Add record hashing.

Add rate limiting.

Add multi-factor authentication.

Add security monitoring.

Phase Five: Citizen Services

Add citizen portal.

Add digital social security card.

Add correction requests.

Add identity-verification history.

Phase Six: Reporting and Testing

Add dashboards and reports.

Add exports.

Add automated tests.

Add documentation.

Conduct a final security review.

Begin by presenting:

The proposed system architecture

The database entities and relationships

The user roles and permissions

The page structure

The API structure

The security architecture

The implementation phases

After presenting the plan, generate the application module by module. Do not use insecure placeholder authentication or expose sensitive data in frontend code. Ensure that the final prototype is functional, secure, responsive, professionally designed, and suitable for an undergraduate or postgraduate computer science project demonstration.

This project was built with [Lovable](https://lovable.dev).

## Build with Lovable

Continue developing this project in the [Lovable editor](https://lovable.dev/projects/daf291a5-4541-4ed7-9880-cb6d46ffce12).

- **Ship faster**: describe what you want to build and Lovable handles the code.
- **Stay in sync**: every change made in Lovable is committed straight to this repository.
- **Full ownership**: this code is yours. Push to `main` on GitHub and your changes sync back into Lovable, ready for your next prompt.

## Development

Prefer working locally? You need Node.js and npm — [install with nvm](https://github.com/nvm-sh/nvm#installing-and-updating).

```sh
git clone <this-repository-url>
cd <repository-name>
npm i
npm run dev
```
