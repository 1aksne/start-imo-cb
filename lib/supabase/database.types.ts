export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[];

export type Database = {
  public: {
    Tables: {
      audit_logs: {
        Row: {
          action: string;
          actor_id: string | null;
          changes: Json | null;
          created_at: string;
          entity_id: string | null;
          entity_type: string;
          id: number;
          metadata: Json | null;
          organization_id: string;
        };
        ComputedFields: never;
        Insert: {
          action: string;
          actor_id?: string | null;
          changes?: Json | null;
          created_at?: string;
          entity_id?: string | null;
          entity_type: string;
          id?: never;
          metadata?: Json | null;
          organization_id: string;
        };
        Update: {
          action?: string;
          actor_id?: string | null;
          changes?: Json | null;
          created_at?: string;
          entity_id?: string | null;
          entity_type?: string;
          id?: never;
          metadata?: Json | null;
          organization_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "audit_logs_organization_id_fkey";
            columns: ["organization_id"];
            isOneToOne: false;
            referencedRelation: "organizations";
            referencedColumns: ["id"];
          },
        ];
      };
      conversation_participants: {
        Row: {
          conversation_id: string;
          joined_at: string;
          last_read_at: string | null;
          organization_id: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          conversation_id: string;
          joined_at?: string;
          last_read_at?: string | null;
          organization_id: string;
          user_id: string;
        };
        Update: {
          conversation_id?: string;
          joined_at?: string;
          last_read_at?: string | null;
          organization_id?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "conversation_participants_conversation_id_organization_id_fkey";
            columns: ["conversation_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "conversations";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "conversation_participants_organization_id_user_id_fkey";
            columns: ["organization_id", "user_id"];
            isOneToOne: false;
            referencedRelation: "memberships";
            referencedColumns: ["organization_id", "user_id"];
          },
        ];
      };
      conversations: {
        Row: {
          created_at: string;
          created_by: string | null;
          id: string;
          last_message_at: string | null;
          lease_id: string | null;
          organization_id: string;
          subject: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          created_by?: string | null;
          id?: string;
          last_message_at?: string | null;
          lease_id?: string | null;
          organization_id: string;
          subject: string;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          created_by?: string | null;
          id?: string;
          last_message_at?: string | null;
          lease_id?: string | null;
          organization_id?: string;
          subject?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "conversations_created_by_fkey";
            columns: ["created_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "conversations_lease_id_organization_id_fkey";
            columns: ["lease_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "leases";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "conversations_organization_id_fkey";
            columns: ["organization_id"];
            isOneToOne: false;
            referencedRelation: "organizations";
            referencedColumns: ["id"];
          },
        ];
      };
      documents: {
        Row: {
          created_at: string;
          file_name: string;
          id: string;
          lease_id: string | null;
          maintenance_request_id: string | null;
          mime_type: string;
          organization_id: string;
          property_id: string | null;
          size_bytes: number;
          storage_path: string;
          tenant_profile_id: string | null;
          title: string;
          type: Database["public"]["Enums"]["document_type"];
          unit_id: string | null;
          updated_at: string;
          uploaded_by: string | null;
          visible_to_tenant: boolean;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          file_name: string;
          id?: string;
          lease_id?: string | null;
          maintenance_request_id?: string | null;
          mime_type: string;
          organization_id: string;
          property_id?: string | null;
          size_bytes: number;
          storage_path: string;
          tenant_profile_id?: string | null;
          title: string;
          type: Database["public"]["Enums"]["document_type"];
          unit_id?: string | null;
          updated_at?: string;
          uploaded_by?: string | null;
          visible_to_tenant?: boolean;
        };
        Update: {
          created_at?: string;
          file_name?: string;
          id?: string;
          lease_id?: string | null;
          maintenance_request_id?: string | null;
          mime_type?: string;
          organization_id?: string;
          property_id?: string | null;
          size_bytes?: number;
          storage_path?: string;
          tenant_profile_id?: string | null;
          title?: string;
          type?: Database["public"]["Enums"]["document_type"];
          unit_id?: string | null;
          updated_at?: string;
          uploaded_by?: string | null;
          visible_to_tenant?: boolean;
        };
        Relationships: [
          {
            foreignKeyName: "documents_lease_id_organization_id_fkey";
            columns: ["lease_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "leases";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "documents_maintenance_request_id_organization_id_fkey";
            columns: ["maintenance_request_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "maintenance_requests";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "documents_organization_id_fkey";
            columns: ["organization_id"];
            isOneToOne: false;
            referencedRelation: "organizations";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "documents_property_id_organization_id_fkey";
            columns: ["property_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "properties";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "documents_tenant_profile_id_organization_id_fkey";
            columns: ["tenant_profile_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "tenant_profiles";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "documents_unit_id_organization_id_fkey";
            columns: ["unit_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "units";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "documents_uploaded_by_fkey";
            columns: ["uploaded_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      expenses: {
        Row: {
          amount_cents: number;
          category: Database["public"]["Enums"]["expense_category"];
          created_at: string;
          id: string;
          is_recoverable: boolean;
          label: string;
          notes: string | null;
          organization_id: string;
          property_id: string | null;
          recorded_by: string | null;
          spent_on: string;
          supplier: string | null;
          unit_id: string | null;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          amount_cents: number;
          category: Database["public"]["Enums"]["expense_category"];
          created_at?: string;
          id?: string;
          is_recoverable?: boolean;
          label: string;
          notes?: string | null;
          organization_id: string;
          property_id?: string | null;
          recorded_by?: string | null;
          spent_on: string;
          supplier?: string | null;
          unit_id?: string | null;
          updated_at?: string;
        };
        Update: {
          amount_cents?: number;
          category?: Database["public"]["Enums"]["expense_category"];
          created_at?: string;
          id?: string;
          is_recoverable?: boolean;
          label?: string;
          notes?: string | null;
          organization_id?: string;
          property_id?: string | null;
          recorded_by?: string | null;
          spent_on?: string;
          supplier?: string | null;
          unit_id?: string | null;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "expenses_organization_id_fkey";
            columns: ["organization_id"];
            isOneToOne: false;
            referencedRelation: "organizations";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "expenses_property_id_organization_id_fkey";
            columns: ["property_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "properties";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "expenses_recorded_by_fkey";
            columns: ["recorded_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "expenses_unit_id_organization_id_fkey";
            columns: ["unit_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "units";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "expenses_unit_id_property_id_fkey";
            columns: ["unit_id", "property_id"];
            isOneToOne: false;
            referencedRelation: "units";
            referencedColumns: ["id", "property_id"];
          },
        ];
      };
      lease_tenants: {
        Row: {
          created_at: string;
          is_primary: boolean;
          lease_id: string;
          organization_id: string;
          tenant_profile_id: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          is_primary?: boolean;
          lease_id: string;
          organization_id: string;
          tenant_profile_id: string;
        };
        Update: {
          created_at?: string;
          is_primary?: boolean;
          lease_id?: string;
          organization_id?: string;
          tenant_profile_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "lease_tenants_lease_id_organization_id_fkey";
            columns: ["lease_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "leases";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "lease_tenants_tenant_profile_id_organization_id_fkey";
            columns: ["tenant_profile_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "tenant_profiles";
            referencedColumns: ["id", "organization_id"];
          },
        ];
      };
      leases: {
        Row: {
          charges_cents: number;
          created_at: string;
          deposit_cents: number;
          end_date: string | null;
          id: string;
          notes: string | null;
          organization_id: string;
          payment_day: number;
          rent_cents: number;
          start_date: string;
          status: Database["public"]["Enums"]["lease_status"];
          type: Database["public"]["Enums"]["lease_type"];
          unit_id: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          charges_cents?: number;
          created_at?: string;
          deposit_cents?: number;
          end_date?: string | null;
          id?: string;
          notes?: string | null;
          organization_id: string;
          payment_day?: number;
          rent_cents: number;
          start_date: string;
          status?: Database["public"]["Enums"]["lease_status"];
          type: Database["public"]["Enums"]["lease_type"];
          unit_id: string;
          updated_at?: string;
        };
        Update: {
          charges_cents?: number;
          created_at?: string;
          deposit_cents?: number;
          end_date?: string | null;
          id?: string;
          notes?: string | null;
          organization_id?: string;
          payment_day?: number;
          rent_cents?: number;
          start_date?: string;
          status?: Database["public"]["Enums"]["lease_status"];
          type?: Database["public"]["Enums"]["lease_type"];
          unit_id?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "leases_unit_id_organization_id_fkey";
            columns: ["unit_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "units";
            referencedColumns: ["id", "organization_id"];
          },
        ];
      };
      maintenance_requests: {
        Row: {
          conversation_id: string | null;
          created_at: string;
          description: string | null;
          id: string;
          lease_id: string | null;
          organization_id: string;
          priority: Database["public"]["Enums"]["maintenance_priority"];
          reported_by: string | null;
          resolved_at: string | null;
          status: Database["public"]["Enums"]["maintenance_status"];
          title: string;
          unit_id: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          conversation_id?: string | null;
          created_at?: string;
          description?: string | null;
          id?: string;
          lease_id?: string | null;
          organization_id: string;
          priority?: Database["public"]["Enums"]["maintenance_priority"];
          reported_by?: string | null;
          resolved_at?: string | null;
          status?: Database["public"]["Enums"]["maintenance_status"];
          title: string;
          unit_id: string;
          updated_at?: string;
        };
        Update: {
          conversation_id?: string | null;
          created_at?: string;
          description?: string | null;
          id?: string;
          lease_id?: string | null;
          organization_id?: string;
          priority?: Database["public"]["Enums"]["maintenance_priority"];
          reported_by?: string | null;
          resolved_at?: string | null;
          status?: Database["public"]["Enums"]["maintenance_status"];
          title?: string;
          unit_id?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "maintenance_requests_conversation_id_organization_id_fkey";
            columns: ["conversation_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "conversations";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "maintenance_requests_lease_id_organization_id_fkey";
            columns: ["lease_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "leases";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "maintenance_requests_reported_by_fkey";
            columns: ["reported_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "maintenance_requests_unit_id_organization_id_fkey";
            columns: ["unit_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "units";
            referencedColumns: ["id", "organization_id"];
          },
        ];
      };
      memberships: {
        Row: {
          created_at: string;
          id: string;
          organization_id: string;
          role: Database["public"]["Enums"]["member_role"];
          updated_at: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          id?: string;
          organization_id: string;
          role: Database["public"]["Enums"]["member_role"];
          updated_at?: string;
          user_id: string;
        };
        Update: {
          created_at?: string;
          id?: string;
          organization_id?: string;
          role?: Database["public"]["Enums"]["member_role"];
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "memberships_organization_id_fkey";
            columns: ["organization_id"];
            isOneToOne: false;
            referencedRelation: "organizations";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "memberships_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      messages: {
        Row: {
          body: string;
          conversation_id: string;
          created_at: string;
          edited_at: string | null;
          id: string;
          organization_id: string;
          sender_id: string | null;
        };
        ComputedFields: never;
        Insert: {
          body: string;
          conversation_id: string;
          created_at?: string;
          edited_at?: string | null;
          id?: string;
          organization_id: string;
          sender_id?: string | null;
        };
        Update: {
          body?: string;
          conversation_id?: string;
          created_at?: string;
          edited_at?: string | null;
          id?: string;
          organization_id?: string;
          sender_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "messages_conversation_id_organization_id_fkey";
            columns: ["conversation_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "conversations";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "messages_sender_id_fkey";
            columns: ["sender_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      notifications: {
        Row: {
          body: string | null;
          created_at: string;
          emailed_at: string | null;
          id: string;
          link: string | null;
          organization_id: string;
          read_at: string | null;
          title: string;
          type: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          body?: string | null;
          created_at?: string;
          emailed_at?: string | null;
          id?: string;
          link?: string | null;
          organization_id: string;
          read_at?: string | null;
          title: string;
          type: string;
          user_id: string;
        };
        Update: {
          body?: string | null;
          created_at?: string;
          emailed_at?: string | null;
          id?: string;
          link?: string | null;
          organization_id?: string;
          read_at?: string | null;
          title?: string;
          type?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "notifications_organization_id_user_id_fkey";
            columns: ["organization_id", "user_id"];
            isOneToOne: false;
            referencedRelation: "memberships";
            referencedColumns: ["organization_id", "user_id"];
          },
        ];
      };
      organizations: {
        Row: {
          created_at: string;
          id: string;
          name: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          id?: string;
          name: string;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          id?: string;
          name?: string;
          updated_at?: string;
        };
        Relationships: [];
      };
      payment_allocations: {
        Row: {
          amount_cents: number;
          created_at: string;
          id: string;
          organization_id: string;
          payment_id: string;
          rent_charge_id: string;
        };
        ComputedFields: never;
        Insert: {
          amount_cents: number;
          created_at?: string;
          id?: string;
          organization_id: string;
          payment_id: string;
          rent_charge_id: string;
        };
        Update: {
          amount_cents?: number;
          created_at?: string;
          id?: string;
          organization_id?: string;
          payment_id?: string;
          rent_charge_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "payment_allocations_payment_id_organization_id_fkey";
            columns: ["payment_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "payments";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "payment_allocations_rent_charge_id_organization_id_fkey";
            columns: ["rent_charge_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "rent_charge_balances";
            referencedColumns: ["rent_charge_id", "organization_id"];
          },
          {
            foreignKeyName: "payment_allocations_rent_charge_id_organization_id_fkey";
            columns: ["rent_charge_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "rent_charges";
            referencedColumns: ["id", "organization_id"];
          },
        ];
      };
      payments: {
        Row: {
          amount_cents: number;
          created_at: string;
          external_id: string | null;
          id: string;
          lease_id: string;
          method: Database["public"]["Enums"]["payment_method"];
          notes: string | null;
          organization_id: string;
          paid_on: string;
          recorded_by: string | null;
          reference: string | null;
          source: Database["public"]["Enums"]["payment_source"];
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          amount_cents: number;
          created_at?: string;
          external_id?: string | null;
          id?: string;
          lease_id: string;
          method: Database["public"]["Enums"]["payment_method"];
          notes?: string | null;
          organization_id: string;
          paid_on: string;
          recorded_by?: string | null;
          reference?: string | null;
          source?: Database["public"]["Enums"]["payment_source"];
          updated_at?: string;
        };
        Update: {
          amount_cents?: number;
          created_at?: string;
          external_id?: string | null;
          id?: string;
          lease_id?: string;
          method?: Database["public"]["Enums"]["payment_method"];
          notes?: string | null;
          organization_id?: string;
          paid_on?: string;
          recorded_by?: string | null;
          reference?: string | null;
          source?: Database["public"]["Enums"]["payment_source"];
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "payments_lease_id_organization_id_fkey";
            columns: ["lease_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "leases";
            referencedColumns: ["id", "organization_id"];
          },
          {
            foreignKeyName: "payments_recorded_by_fkey";
            columns: ["recorded_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      profiles: {
        Row: {
          created_at: string;
          full_name: string | null;
          id: string;
          phone: string | null;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          full_name?: string | null;
          id: string;
          phone?: string | null;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          full_name?: string | null;
          id?: string;
          phone?: string | null;
          updated_at?: string;
        };
        Relationships: [];
      };
      properties: {
        Row: {
          address_line1: string;
          address_line2: string | null;
          city: string;
          country: string;
          created_at: string;
          id: string;
          name: string;
          notes: string | null;
          organization_id: string;
          postal_code: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          address_line1: string;
          address_line2?: string | null;
          city: string;
          country?: string;
          created_at?: string;
          id?: string;
          name: string;
          notes?: string | null;
          organization_id: string;
          postal_code: string;
          updated_at?: string;
        };
        Update: {
          address_line1?: string;
          address_line2?: string | null;
          city?: string;
          country?: string;
          created_at?: string;
          id?: string;
          name?: string;
          notes?: string | null;
          organization_id?: string;
          postal_code?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "properties_organization_id_fkey";
            columns: ["organization_id"];
            isOneToOne: false;
            referencedRelation: "organizations";
            referencedColumns: ["id"];
          },
        ];
      };
      rent_charges: {
        Row: {
          cancelled_at: string | null;
          charges_cents: number;
          created_at: string;
          due_date: string;
          id: string;
          lease_id: string;
          organization_id: string;
          period_end: string;
          period_start: string;
          rent_cents: number;
          total_cents: number | null;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          cancelled_at?: string | null;
          charges_cents?: number;
          created_at?: string;
          due_date: string;
          id?: string;
          lease_id: string;
          organization_id: string;
          period_end: string;
          period_start: string;
          rent_cents: number;
          total_cents?: never;
          updated_at?: string;
        };
        Update: {
          cancelled_at?: string | null;
          charges_cents?: number;
          created_at?: string;
          due_date?: string;
          id?: string;
          lease_id?: string;
          organization_id?: string;
          period_end?: string;
          period_start?: string;
          rent_cents?: number;
          total_cents?: never;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "rent_charges_lease_id_organization_id_fkey";
            columns: ["lease_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "leases";
            referencedColumns: ["id", "organization_id"];
          },
        ];
      };
      tenant_profiles: {
        Row: {
          birth_date: string | null;
          created_at: string;
          email: string | null;
          first_name: string;
          id: string;
          last_name: string;
          notes: string | null;
          organization_id: string;
          phone: string | null;
          updated_at: string;
          user_id: string | null;
        };
        ComputedFields: never;
        Insert: {
          birth_date?: string | null;
          created_at?: string;
          email?: string | null;
          first_name: string;
          id?: string;
          last_name: string;
          notes?: string | null;
          organization_id: string;
          phone?: string | null;
          updated_at?: string;
          user_id?: string | null;
        };
        Update: {
          birth_date?: string | null;
          created_at?: string;
          email?: string | null;
          first_name?: string;
          id?: string;
          last_name?: string;
          notes?: string | null;
          organization_id?: string;
          phone?: string | null;
          updated_at?: string;
          user_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "tenant_profiles_organization_id_fkey";
            columns: ["organization_id"];
            isOneToOne: false;
            referencedRelation: "organizations";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "tenant_profiles_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      units: {
        Row: {
          created_at: string;
          description: string | null;
          floor: number | null;
          id: string;
          label: string;
          organization_id: string;
          property_id: string;
          rooms: number | null;
          surface_m2: number | null;
          type: Database["public"]["Enums"]["unit_type"];
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          description?: string | null;
          floor?: number | null;
          id?: string;
          label: string;
          organization_id: string;
          property_id: string;
          rooms?: number | null;
          surface_m2?: number | null;
          type: Database["public"]["Enums"]["unit_type"];
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          description?: string | null;
          floor?: number | null;
          id?: string;
          label?: string;
          organization_id?: string;
          property_id?: string;
          rooms?: number | null;
          surface_m2?: number | null;
          type?: Database["public"]["Enums"]["unit_type"];
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "units_property_id_organization_id_fkey";
            columns: ["property_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "properties";
            referencedColumns: ["id", "organization_id"];
          },
        ];
      };
    };
    Views: {
      rent_charge_balances: {
        Row: {
          balance_cents: number | null;
          due_date: string;
          lease_id: string;
          organization_id: string;
          paid_cents: number | null;
          rent_charge_id: string;
          status: string | null;
          total_cents: number | null;
        };
        ComputedFields: never;
        Relationships: [
          {
            foreignKeyName: "rent_charges_lease_id_organization_id_fkey";
            columns: ["lease_id", "organization_id"];
            isOneToOne: false;
            referencedRelation: "leases";
            referencedColumns: ["id", "organization_id"];
          },
        ];
      };
    };
    Functions: {
      [_ in never]: never;
    };
    Enums: {
      document_type:
        | "lease"
        | "rent_receipt"
        | "rent_notice"
        | "inventory"
        | "insurance"
        | "identity"
        | "invoice"
        | "other";
      expense_category:
        | "works"
        | "maintenance"
        | "insurance"
        | "property_tax"
        | "condo_fees"
        | "utilities"
        | "management_fees"
        | "loan_interest"
        | "other";
      lease_status: "draft" | "active" | "ended";
      lease_type: "unfurnished" | "furnished" | "commercial" | "parking" | "other";
      maintenance_priority: "low" | "normal" | "urgent";
      maintenance_status: "open" | "in_progress" | "resolved" | "cancelled";
      member_role: "admin" | "tenant";
      payment_method: "bank_transfer" | "direct_debit" | "check" | "cash" | "card" | "other";
      payment_source: "manual" | "bank_import";
      unit_type: "apartment" | "house" | "commercial" | "parking" | "storage" | "other";
    };
    CompositeTypes: {
      [_ in never]: never;
    };
  };
};

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">;

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">];

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R;
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] & DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R;
      }
      ? R
      : never
    : never;

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    keyof DefaultSchema["Tables"] | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I;
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I;
      }
      ? I
      : never
    : never;

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    keyof DefaultSchema["Tables"] | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U;
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U;
      }
      ? U
      : never
    : never;

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    keyof DefaultSchema["Enums"] | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never;

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    keyof DefaultSchema["CompositeTypes"] | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never;

export const Constants = {
  public: {
    Enums: {
      document_type: [
        "lease",
        "rent_receipt",
        "rent_notice",
        "inventory",
        "insurance",
        "identity",
        "invoice",
        "other",
      ],
      expense_category: [
        "works",
        "maintenance",
        "insurance",
        "property_tax",
        "condo_fees",
        "utilities",
        "management_fees",
        "loan_interest",
        "other",
      ],
      lease_status: ["draft", "active", "ended"],
      lease_type: ["unfurnished", "furnished", "commercial", "parking", "other"],
      maintenance_priority: ["low", "normal", "urgent"],
      maintenance_status: ["open", "in_progress", "resolved", "cancelled"],
      member_role: ["admin", "tenant"],
      payment_method: ["bank_transfer", "direct_debit", "check", "cash", "card", "other"],
      payment_source: ["manual", "bank_import"],
      unit_type: ["apartment", "house", "commercial", "parking", "storage", "other"],
    },
  },
} as const;
