-- Close the Supabase advisor finding rls_disabled_in_public.
-- With RLS enabled and no policies, the Supabase API roles (anon, authenticated) can read and write no rows.
-- The backend connects over JDBC as the table owner, which bypasses RLS, so the application is unaffected.
-- Safe to run more than once.
ALTER TABLE audit_entry ENABLE ROW LEVEL SECURITY;
ALTER TABLE evidence_submission ENABLE ROW LEVEL SECURITY;
ALTER TABLE review_item ENABLE ROW LEVEL SECURITY;
ALTER TABLE flyway_schema_history ENABLE ROW LEVEL SECURITY;

-- Defence in depth: also remove table privileges from the Supabase API roles when they exist.
-- Plain PostgreSQL (local, CI) has no such roles, so each step is guarded.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
        REVOKE ALL ON TABLE audit_entry, evidence_submission, review_item, flyway_schema_history FROM anon;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
        REVOKE ALL ON TABLE audit_entry, evidence_submission, review_item, flyway_schema_history FROM authenticated;
    END IF;
END
$$;
