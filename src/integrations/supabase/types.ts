export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.15"
  }
  public: {
    Tables: {
      audit_logs: {
        Row: {
          actor_email: string | null
          actor_id: string | null
          actor_role: string | null
          created_at: string
          device_info: string | null
          entity_id: string | null
          entity_table: string | null
          event_hash: string
          event_type: string
          id: string
          ip_address: string | null
          new_values: Json | null
          previous_hash: string | null
          previous_values: Json | null
          reason: string | null
        }
        Insert: {
          actor_email?: string | null
          actor_id?: string | null
          actor_role?: string | null
          created_at?: string
          device_info?: string | null
          entity_id?: string | null
          entity_table?: string | null
          event_hash?: string
          event_type: string
          id?: string
          ip_address?: string | null
          new_values?: Json | null
          previous_hash?: string | null
          previous_values?: Json | null
          reason?: string | null
        }
        Update: {
          actor_email?: string | null
          actor_id?: string | null
          actor_role?: string | null
          created_at?: string
          device_info?: string | null
          entity_id?: string | null
          entity_table?: string | null
          event_hash?: string
          event_type?: string
          id?: string
          ip_address?: string | null
          new_values?: Json | null
          previous_hash?: string | null
          previous_values?: Json | null
          reason?: string | null
        }
        Relationships: []
      }
      biometric_references: {
        Row: {
          captured_at: string | null
          captured_by: string | null
          created_at: string
          device_identifier: string | null
          facial_status: string
          fingerprint_status: string
          id: string
          iris_status: string
          is_simulated: boolean
          person_id: string
          quality_score: number | null
          template_hash: string | null
          template_reference: string | null
          updated_at: string
        }
        Insert: {
          captured_at?: string | null
          captured_by?: string | null
          created_at?: string
          device_identifier?: string | null
          facial_status?: string
          fingerprint_status?: string
          id?: string
          iris_status?: string
          is_simulated?: boolean
          person_id: string
          quality_score?: number | null
          template_hash?: string | null
          template_reference?: string | null
          updated_at?: string
        }
        Update: {
          captured_at?: string | null
          captured_by?: string | null
          created_at?: string
          device_identifier?: string | null
          facial_status?: string
          fingerprint_status?: string
          id?: string
          iris_status?: string
          is_simulated?: boolean
          person_id?: string
          quality_score?: number | null
          template_hash?: string | null
          template_reference?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "biometric_references_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: true
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      contact_information: {
        Row: {
          alternative_phone: string | null
          city: string | null
          created_at: string
          email: string | null
          id: string
          lga_of_residence: string | null
          person_id: string
          phone: string | null
          postal_address: string | null
          residential_address: string | null
          state_of_residence: string | null
          updated_at: string
          version: number
        }
        Insert: {
          alternative_phone?: string | null
          city?: string | null
          created_at?: string
          email?: string | null
          id?: string
          lga_of_residence?: string | null
          person_id: string
          phone?: string | null
          postal_address?: string | null
          residential_address?: string | null
          state_of_residence?: string | null
          updated_at?: string
          version?: number
        }
        Update: {
          alternative_phone?: string | null
          city?: string | null
          created_at?: string
          email?: string | null
          id?: string
          lga_of_residence?: string | null
          person_id?: string
          phone?: string | null
          postal_address?: string | null
          residential_address?: string | null
          state_of_residence?: string | null
          updated_at?: string
          version?: number
        }
        Relationships: [
          {
            foreignKeyName: "contact_information_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      correction_requests: {
        Row: {
          created_at: string
          current_value: string | null
          evidence_path: string | null
          field_name: string
          id: string
          person_id: string
          reason: string
          requested_by: string | null
          requested_value: string
          review_note: string | null
          reviewed_at: string | null
          reviewed_by: string | null
          status: Database["public"]["Enums"]["correction_status"]
          updated_at: string
        }
        Insert: {
          created_at?: string
          current_value?: string | null
          evidence_path?: string | null
          field_name: string
          id?: string
          person_id: string
          reason: string
          requested_by?: string | null
          requested_value: string
          review_note?: string | null
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: Database["public"]["Enums"]["correction_status"]
          updated_at?: string
        }
        Update: {
          created_at?: string
          current_value?: string | null
          evidence_path?: string | null
          field_name?: string
          id?: string
          person_id?: string
          reason?: string
          requested_by?: string | null
          requested_value?: string
          review_note?: string | null
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: Database["public"]["Enums"]["correction_status"]
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "correction_requests_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      data_access_requests: {
        Row: {
          created_at: string
          decided_by: string | null
          id: string
          justification: string | null
          person_id: string | null
          request_type: string
          requested_by: string | null
          status: string
        }
        Insert: {
          created_at?: string
          decided_by?: string | null
          id?: string
          justification?: string | null
          person_id?: string | null
          request_type: string
          requested_by?: string | null
          status?: string
        }
        Update: {
          created_at?: string
          decided_by?: string | null
          id?: string
          justification?: string | null
          person_id?: string | null
          request_type?: string
          requested_by?: string | null
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "data_access_requests_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      duplicate_matches: {
        Row: {
          application_id: string
          band: Database["public"]["Enums"]["risk_band"]
          created_at: string
          id: string
          matched_attributes: Json
          matched_person_id: string | null
          resolution_note: string | null
          resolved: boolean
          resolved_by: string | null
          score: number
        }
        Insert: {
          application_id: string
          band?: Database["public"]["Enums"]["risk_band"]
          created_at?: string
          id?: string
          matched_attributes?: Json
          matched_person_id?: string | null
          resolution_note?: string | null
          resolved?: boolean
          resolved_by?: string | null
          score?: number
        }
        Update: {
          application_id?: string
          band?: Database["public"]["Enums"]["risk_band"]
          created_at?: string
          id?: string
          matched_attributes?: Json
          matched_person_id?: string | null
          resolution_note?: string | null
          resolved?: boolean
          resolved_by?: string | null
          score?: number
        }
        Relationships: [
          {
            foreignKeyName: "duplicate_matches_application_id_fkey"
            columns: ["application_id"]
            isOneToOne: false
            referencedRelation: "registration_applications"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "duplicate_matches_matched_person_id_fkey"
            columns: ["matched_person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      family_information: {
        Row: {
          created_at: string
          father_name: string | null
          id: string
          mother_name: string | null
          next_of_kin_address: string | null
          next_of_kin_name: string | null
          next_of_kin_phone: string | null
          next_of_kin_relationship: string | null
          person_id: string
          updated_at: string
          version: number
        }
        Insert: {
          created_at?: string
          father_name?: string | null
          id?: string
          mother_name?: string | null
          next_of_kin_address?: string | null
          next_of_kin_name?: string | null
          next_of_kin_phone?: string | null
          next_of_kin_relationship?: string | null
          person_id: string
          updated_at?: string
          version?: number
        }
        Update: {
          created_at?: string
          father_name?: string | null
          id?: string
          mother_name?: string | null
          next_of_kin_address?: string | null
          next_of_kin_name?: string | null
          next_of_kin_phone?: string | null
          next_of_kin_relationship?: string | null
          person_id?: string
          updated_at?: string
          version?: number
        }
        Relationships: [
          {
            foreignKeyName: "family_information_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      identification_documents: {
        Row: {
          created_at: string
          doc_type: string
          expiry_date: string | null
          id: string
          issue_date: string | null
          number_encrypted: string
          number_hash: string
          number_masked: string
          person_id: string
          updated_at: string
        }
        Insert: {
          created_at?: string
          doc_type: string
          expiry_date?: string | null
          id?: string
          issue_date?: string | null
          number_encrypted: string
          number_hash: string
          number_masked: string
          person_id: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          doc_type?: string
          expiry_date?: string | null
          id?: string
          issue_date?: string | null
          number_encrypted?: string
          number_hash?: string
          number_masked?: string
          person_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "identification_documents_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      identity_verifications: {
        Row: {
          created_at: string
          device_info: string | null
          id: string
          ip_address: string | null
          organisation: string | null
          performed_by: string | null
          person_id: string | null
          purpose: string
          result: string
          search_method: string
          search_value_masked: string | null
        }
        Insert: {
          created_at?: string
          device_info?: string | null
          id?: string
          ip_address?: string | null
          organisation?: string | null
          performed_by?: string | null
          person_id?: string | null
          purpose: string
          result: string
          search_method: string
          search_value_masked?: string | null
        }
        Update: {
          created_at?: string
          device_info?: string | null
          id?: string
          ip_address?: string | null
          organisation?: string | null
          performed_by?: string | null
          person_id?: string | null
          purpose?: string
          result?: string
          search_method?: string
          search_value_masked?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "identity_verifications_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      login_attempts: {
        Row: {
          created_at: string
          device_info: string | null
          email_attempted: string | null
          failure_reason: string | null
          id: string
          ip_address: string | null
          successful: boolean
          user_id: string | null
        }
        Insert: {
          created_at?: string
          device_info?: string | null
          email_attempted?: string | null
          failure_reason?: string | null
          id?: string
          ip_address?: string | null
          successful?: boolean
          user_id?: string | null
        }
        Update: {
          created_at?: string
          device_info?: string | null
          email_attempted?: string | null
          failure_reason?: string | null
          id?: string
          ip_address?: string | null
          successful?: boolean
          user_id?: string | null
        }
        Relationships: []
      }
      migrant_profiles: {
        Row: {
          country_of_origin: string | null
          created_at: string
          date_of_entry: string | null
          id: string
          immigration_status: string | null
          passport_expiry: string | null
          passport_number_masked: string | null
          person_id: string
          residence_permit_expiry: string | null
          residence_permit_masked: string | null
          sponsor_organisation: string | null
          updated_at: string
          version: number
          visa_expiry: string | null
          visa_number_masked: string | null
          visa_type: string | null
          work_permit_expiry: string | null
          work_permit_masked: string | null
        }
        Insert: {
          country_of_origin?: string | null
          created_at?: string
          date_of_entry?: string | null
          id?: string
          immigration_status?: string | null
          passport_expiry?: string | null
          passport_number_masked?: string | null
          person_id: string
          residence_permit_expiry?: string | null
          residence_permit_masked?: string | null
          sponsor_organisation?: string | null
          updated_at?: string
          version?: number
          visa_expiry?: string | null
          visa_number_masked?: string | null
          visa_type?: string | null
          work_permit_expiry?: string | null
          work_permit_masked?: string | null
        }
        Update: {
          country_of_origin?: string | null
          created_at?: string
          date_of_entry?: string | null
          id?: string
          immigration_status?: string | null
          passport_expiry?: string | null
          passport_number_masked?: string | null
          person_id?: string
          residence_permit_expiry?: string | null
          residence_permit_masked?: string | null
          sponsor_organisation?: string | null
          updated_at?: string
          version?: number
          visa_expiry?: string | null
          visa_number_masked?: string | null
          visa_type?: string | null
          work_permit_expiry?: string | null
          work_permit_masked?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "migrant_profiles_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: true
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      notifications: {
        Row: {
          created_at: string
          id: string
          is_read: boolean
          link: string | null
          message: string | null
          title: string
          user_id: string
        }
        Insert: {
          created_at?: string
          id?: string
          is_read?: boolean
          link?: string | null
          message?: string | null
          title: string
          user_id: string
        }
        Update: {
          created_at?: string
          id?: string
          is_read?: boolean
          link?: string | null
          message?: string | null
          title?: string
          user_id?: string
        }
        Relationships: []
      }
      persons: {
        Row: {
          applicant_type: Database["public"]["Enums"]["applicant_type"]
          citizenship_status: string | null
          country_of_birth: string | null
          created_at: string
          created_by: string | null
          date_of_birth: string
          deleted_at: string | null
          first_name: string
          gender: string
          id: string
          lga_of_origin: string | null
          marital_status: string | null
          middle_name: string | null
          nationality: string
          photo_path: string | null
          place_of_birth: string | null
          previous_name: string | null
          previous_record_hash: string | null
          record_hash: string | null
          residential_status: string | null
          state_of_origin: string | null
          status: Database["public"]["Enums"]["record_status"]
          surname: string
          updated_at: string
          updated_by: string | null
          user_id: string | null
          version: number
        }
        Insert: {
          applicant_type?: Database["public"]["Enums"]["applicant_type"]
          citizenship_status?: string | null
          country_of_birth?: string | null
          created_at?: string
          created_by?: string | null
          date_of_birth: string
          deleted_at?: string | null
          first_name: string
          gender: string
          id?: string
          lga_of_origin?: string | null
          marital_status?: string | null
          middle_name?: string | null
          nationality?: string
          photo_path?: string | null
          place_of_birth?: string | null
          previous_name?: string | null
          previous_record_hash?: string | null
          record_hash?: string | null
          residential_status?: string | null
          state_of_origin?: string | null
          status?: Database["public"]["Enums"]["record_status"]
          surname: string
          updated_at?: string
          updated_by?: string | null
          user_id?: string | null
          version?: number
        }
        Update: {
          applicant_type?: Database["public"]["Enums"]["applicant_type"]
          citizenship_status?: string | null
          country_of_birth?: string | null
          created_at?: string
          created_by?: string | null
          date_of_birth?: string
          deleted_at?: string | null
          first_name?: string
          gender?: string
          id?: string
          lga_of_origin?: string | null
          marital_status?: string | null
          middle_name?: string | null
          nationality?: string
          photo_path?: string | null
          place_of_birth?: string | null
          previous_name?: string | null
          previous_record_hash?: string | null
          record_hash?: string | null
          residential_status?: string | null
          state_of_origin?: string | null
          status?: Database["public"]["Enums"]["record_status"]
          surname?: string
          updated_at?: string
          updated_by?: string | null
          user_id?: string | null
          version?: number
        }
        Relationships: []
      }
      profiles: {
        Row: {
          centre_id: string | null
          created_at: string
          created_by: string | null
          deleted_at: string | null
          failed_login_count: number
          full_name: string
          id: string
          last_login_at: string | null
          locked_until: string | null
          mfa_enabled: boolean
          official_email: string | null
          phone: string | null
          staff_number: string | null
          status: Database["public"]["Enums"]["account_status"]
          suspension_reason: string | null
          updated_at: string
          updated_by: string | null
          version: number
        }
        Insert: {
          centre_id?: string | null
          created_at?: string
          created_by?: string | null
          deleted_at?: string | null
          failed_login_count?: number
          full_name?: string
          id: string
          last_login_at?: string | null
          locked_until?: string | null
          mfa_enabled?: boolean
          official_email?: string | null
          phone?: string | null
          staff_number?: string | null
          status?: Database["public"]["Enums"]["account_status"]
          suspension_reason?: string | null
          updated_at?: string
          updated_by?: string | null
          version?: number
        }
        Update: {
          centre_id?: string | null
          created_at?: string
          created_by?: string | null
          deleted_at?: string | null
          failed_login_count?: number
          full_name?: string
          id?: string
          last_login_at?: string | null
          locked_until?: string | null
          mfa_enabled?: boolean
          official_email?: string | null
          phone?: string | null
          staff_number?: string | null
          status?: Database["public"]["Enums"]["account_status"]
          suspension_reason?: string | null
          updated_at?: string
          updated_by?: string | null
          version?: number
        }
        Relationships: [
          {
            foreignKeyName: "profiles_centre_fk"
            columns: ["centre_id"]
            isOneToOne: false
            referencedRelation: "registration_centres"
            referencedColumns: ["id"]
          },
        ]
      }
      record_history: {
        Row: {
          change_reason: string | null
          changed_by: string | null
          created_at: string
          entity_id: string
          entity_table: string
          id: string
          new_values: Json | null
          previous_hash: string | null
          previous_values: Json | null
          record_hash: string | null
          version: number
        }
        Insert: {
          change_reason?: string | null
          changed_by?: string | null
          created_at?: string
          entity_id: string
          entity_table: string
          id?: string
          new_values?: Json | null
          previous_hash?: string | null
          previous_values?: Json | null
          record_hash?: string | null
          version: number
        }
        Update: {
          change_reason?: string | null
          changed_by?: string | null
          created_at?: string
          entity_id?: string
          entity_table?: string
          id?: string
          new_values?: Json | null
          previous_hash?: string | null
          previous_values?: Json | null
          record_hash?: string | null
          version?: number
        }
        Relationships: []
      }
      registration_applications: {
        Row: {
          applicant_type: Database["public"]["Enums"]["applicant_type"]
          centre_id: string | null
          consent_acknowledged: boolean
          created_at: string
          created_by: string | null
          deleted_at: string | null
          duplicate_risk_band: Database["public"]["Enums"]["risk_band"]
          duplicate_risk_score: number
          id: string
          notes: string | null
          person_id: string
          reference_number: string
          reviewed_at: string | null
          reviewed_by: string | null
          status: Database["public"]["Enums"]["application_status"]
          submitted_at: string | null
          submitted_by: string | null
          updated_at: string
          updated_by: string | null
          version: number
        }
        Insert: {
          applicant_type?: Database["public"]["Enums"]["applicant_type"]
          centre_id?: string | null
          consent_acknowledged?: boolean
          created_at?: string
          created_by?: string | null
          deleted_at?: string | null
          duplicate_risk_band?: Database["public"]["Enums"]["risk_band"]
          duplicate_risk_score?: number
          id?: string
          notes?: string | null
          person_id: string
          reference_number: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: Database["public"]["Enums"]["application_status"]
          submitted_at?: string | null
          submitted_by?: string | null
          updated_at?: string
          updated_by?: string | null
          version?: number
        }
        Update: {
          applicant_type?: Database["public"]["Enums"]["applicant_type"]
          centre_id?: string | null
          consent_acknowledged?: boolean
          created_at?: string
          created_by?: string | null
          deleted_at?: string | null
          duplicate_risk_band?: Database["public"]["Enums"]["risk_band"]
          duplicate_risk_score?: number
          id?: string
          notes?: string | null
          person_id?: string
          reference_number?: string
          reviewed_at?: string | null
          reviewed_by?: string | null
          status?: Database["public"]["Enums"]["application_status"]
          submitted_at?: string | null
          submitted_by?: string | null
          updated_at?: string
          updated_by?: string | null
          version?: number
        }
        Relationships: [
          {
            foreignKeyName: "registration_applications_centre_id_fkey"
            columns: ["centre_id"]
            isOneToOne: false
            referencedRelation: "registration_centres"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "registration_applications_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      registration_centres: {
        Row: {
          address: string | null
          code: string
          contact_phone: string | null
          created_at: string
          created_by: string | null
          deleted_at: string | null
          id: string
          is_active: boolean
          lga: string
          name: string
          region_code: string
          state: string
          updated_at: string
          updated_by: string | null
          version: number
        }
        Insert: {
          address?: string | null
          code: string
          contact_phone?: string | null
          created_at?: string
          created_by?: string | null
          deleted_at?: string | null
          id?: string
          is_active?: boolean
          lga: string
          name: string
          region_code: string
          state: string
          updated_at?: string
          updated_by?: string | null
          version?: number
        }
        Update: {
          address?: string | null
          code?: string
          contact_phone?: string | null
          created_at?: string
          created_by?: string | null
          deleted_at?: string | null
          id?: string
          is_active?: boolean
          lga?: string
          name?: string
          region_code?: string
          state?: string
          updated_at?: string
          updated_by?: string | null
          version?: number
        }
        Relationships: []
      }
      security_alerts: {
        Row: {
          alert_type: string
          created_at: string
          description: string | null
          entity_id: string | null
          entity_table: string | null
          id: string
          raised_by: string | null
          resolution_note: string | null
          resolved_by: string | null
          severity: Database["public"]["Enums"]["alert_severity"]
          status: Database["public"]["Enums"]["alert_status"]
          title: string
          updated_at: string
        }
        Insert: {
          alert_type: string
          created_at?: string
          description?: string | null
          entity_id?: string | null
          entity_table?: string | null
          id?: string
          raised_by?: string | null
          resolution_note?: string | null
          resolved_by?: string | null
          severity?: Database["public"]["Enums"]["alert_severity"]
          status?: Database["public"]["Enums"]["alert_status"]
          title: string
          updated_at?: string
        }
        Update: {
          alert_type?: string
          created_at?: string
          description?: string | null
          entity_id?: string | null
          entity_table?: string | null
          id?: string
          raised_by?: string | null
          resolution_note?: string | null
          resolved_by?: string | null
          severity?: Database["public"]["Enums"]["alert_severity"]
          status?: Database["public"]["Enums"]["alert_status"]
          title?: string
          updated_at?: string
        }
        Relationships: []
      }
      social_security_numbers: {
        Row: {
          application_id: string | null
          card_expires_at: string | null
          card_issued_at: string | null
          check_digit: string
          created_at: string
          generation_process: string
          id: string
          is_active: boolean
          issued_at: string
          issued_by: string | null
          issuing_centre_id: string | null
          nssn: string
          person_id: string
          region_code: string
          verification_token: string
        }
        Insert: {
          application_id?: string | null
          card_expires_at?: string | null
          card_issued_at?: string | null
          check_digit: string
          created_at?: string
          generation_process?: string
          id?: string
          is_active?: boolean
          issued_at?: string
          issued_by?: string | null
          issuing_centre_id?: string | null
          nssn: string
          person_id: string
          region_code: string
          verification_token: string
        }
        Update: {
          application_id?: string | null
          card_expires_at?: string | null
          card_issued_at?: string | null
          check_digit?: string
          created_at?: string
          generation_process?: string
          id?: string
          is_active?: boolean
          issued_at?: string
          issued_by?: string | null
          issuing_centre_id?: string | null
          nssn?: string
          person_id?: string
          region_code?: string
          verification_token?: string
        }
        Relationships: [
          {
            foreignKeyName: "social_security_numbers_application_id_fkey"
            columns: ["application_id"]
            isOneToOne: false
            referencedRelation: "registration_applications"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "social_security_numbers_issuing_centre_id_fkey"
            columns: ["issuing_centre_id"]
            isOneToOne: false
            referencedRelation: "registration_centres"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "social_security_numbers_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      system_settings: {
        Row: {
          description: string | null
          key: string
          updated_at: string
          updated_by: string | null
          value: Json
        }
        Insert: {
          description?: string | null
          key: string
          updated_at?: string
          updated_by?: string | null
          value: Json
        }
        Update: {
          description?: string | null
          key?: string
          updated_at?: string
          updated_by?: string | null
          value?: Json
        }
        Relationships: []
      }
      uploaded_documents: {
        Row: {
          created_at: string
          doc_type: string
          file_name: string
          file_size: number | null
          id: string
          is_verified: boolean
          mime_type: string | null
          person_id: string
          sha256: string | null
          storage_path: string
          uploaded_by: string | null
        }
        Insert: {
          created_at?: string
          doc_type: string
          file_name: string
          file_size?: number | null
          id?: string
          is_verified?: boolean
          mime_type?: string | null
          person_id: string
          sha256?: string | null
          storage_path: string
          uploaded_by?: string | null
        }
        Update: {
          created_at?: string
          doc_type?: string
          file_name?: string
          file_size?: number | null
          id?: string
          is_verified?: boolean
          mime_type?: string | null
          person_id?: string
          sha256?: string | null
          storage_path?: string
          uploaded_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "uploaded_documents_person_id_fkey"
            columns: ["person_id"]
            isOneToOne: false
            referencedRelation: "persons"
            referencedColumns: ["id"]
          },
        ]
      }
      user_roles: {
        Row: {
          assigned_by: string | null
          created_at: string
          id: string
          role: Database["public"]["Enums"]["app_role"]
          user_id: string
        }
        Insert: {
          assigned_by?: string | null
          created_at?: string
          id?: string
          role: Database["public"]["Enums"]["app_role"]
          user_id: string
        }
        Update: {
          assigned_by?: string | null
          created_at?: string
          id?: string
          role?: Database["public"]["Enums"]["app_role"]
          user_id?: string
        }
        Relationships: []
      }
      verification_reviews: {
        Row: {
          application_id: string
          created_at: string
          decision: Database["public"]["Enums"]["review_decision"]
          evidence_checked: Json | null
          id: string
          mfa_confirmed: boolean
          reason: string | null
          reviewer_id: string
        }
        Insert: {
          application_id: string
          created_at?: string
          decision: Database["public"]["Enums"]["review_decision"]
          evidence_checked?: Json | null
          id?: string
          mfa_confirmed?: boolean
          reason?: string | null
          reviewer_id: string
        }
        Update: {
          application_id?: string
          created_at?: string
          decision?: Database["public"]["Enums"]["review_decision"]
          evidence_checked?: Json | null
          id?: string
          mfa_confirmed?: boolean
          reason?: string | null
          reviewer_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "verification_reviews_application_id_fkey"
            columns: ["application_id"]
            isOneToOne: false
            referencedRelation: "registration_applications"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      can_read_audit: { Args: { _user_id: string }; Returns: boolean }
      generate_nssn: { Args: { _region_code: string }; Returns: string }
      has_role: {
        Args: {
          _role: Database["public"]["Enums"]["app_role"]
          _user_id: string
        }
        Returns: boolean
      }
      is_staff: { Args: { _user_id: string }; Returns: boolean }
      issue_nssn: {
        Args: { _application_id: string }
        Returns: {
          application_id: string | null
          card_expires_at: string | null
          card_issued_at: string | null
          check_digit: string
          created_at: string
          generation_process: string
          id: string
          is_active: boolean
          issued_at: string
          issued_by: string | null
          issuing_centre_id: string | null
          nssn: string
          person_id: string
          region_code: string
          verification_token: string
        }
        SetofOptions: {
          from: "*"
          to: "social_security_numbers"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      nssn_check_digit: { Args: { _body: string }; Returns: string }
      nssn_is_valid: { Args: { _nssn: string }; Returns: boolean }
      review_application: {
        Args: {
          _application_id: string
          _decision: Database["public"]["Enums"]["review_decision"]
          _mfa_confirmed: boolean
          _reason: string
        }
        Returns: {
          applicant_type: Database["public"]["Enums"]["applicant_type"]
          centre_id: string | null
          consent_acknowledged: boolean
          created_at: string
          created_by: string | null
          deleted_at: string | null
          duplicate_risk_band: Database["public"]["Enums"]["risk_band"]
          duplicate_risk_score: number
          id: string
          notes: string | null
          person_id: string
          reference_number: string
          reviewed_at: string | null
          reviewed_by: string | null
          status: Database["public"]["Enums"]["application_status"]
          submitted_at: string | null
          submitted_by: string | null
          updated_at: string
          updated_by: string | null
          version: number
        }
        SetofOptions: {
          from: "*"
          to: "registration_applications"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      score_duplicates: {
        Args: { _application_id: string }
        Returns: {
          band: Database["public"]["Enums"]["risk_band"]
          matched_attributes: Json
          matched_person_id: string
          score: number
        }[]
      }
    }
    Enums: {
      account_status: "pending" | "active" | "suspended" | "locked" | "deleted"
      alert_severity: "low" | "medium" | "high" | "critical"
      alert_status: "open" | "investigating" | "resolved" | "dismissed"
      app_role:
        | "super_admin"
        | "registration_officer"
        | "verification_officer"
        | "security_auditor"
        | "citizen"
      applicant_type: "citizen" | "legal_migrant"
      application_status:
        | "draft"
        | "submitted"
        | "under_review"
        | "returned_for_correction"
        | "approved"
        | "rejected"
        | "number_issued"
      correction_status: "pending" | "approved" | "rejected"
      record_status:
        | "active"
        | "suspended"
        | "deceased"
        | "under_investigation"
        | "archived"
        | "revoked"
        | "duplicate"
      review_decision: "approved" | "rejected" | "returned"
      risk_band: "low" | "moderate" | "high" | "confirmed_duplicate"
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {
      account_status: ["pending", "active", "suspended", "locked", "deleted"],
      alert_severity: ["low", "medium", "high", "critical"],
      alert_status: ["open", "investigating", "resolved", "dismissed"],
      app_role: [
        "super_admin",
        "registration_officer",
        "verification_officer",
        "security_auditor",
        "citizen",
      ],
      applicant_type: ["citizen", "legal_migrant"],
      application_status: [
        "draft",
        "submitted",
        "under_review",
        "returned_for_correction",
        "approved",
        "rejected",
        "number_issued",
      ],
      correction_status: ["pending", "approved", "rejected"],
      record_status: [
        "active",
        "suspended",
        "deceased",
        "under_investigation",
        "archived",
        "revoked",
        "duplicate",
      ],
      review_decision: ["approved", "rejected", "returned"],
      risk_band: ["low", "moderate", "high", "confirmed_duplicate"],
    },
  },
} as const
