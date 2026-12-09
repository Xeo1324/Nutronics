-- Enable Row Level Security (RLS) on all tables in the public schema and
-- restrict direct PostgREST access to the backend service_role only.
-- Apply once in the Supabase Dashboard -> SQL Editor.

BEGIN;

-- 1. Revoke direct table and sequence access from untrusted browser roles.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
  REVOKE ALL ON TABLES FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  REVOKE ALL ON SEQUENCES FROM anon, authenticated;

-- 2. Enable RLS on every public table and allow only service_role (Express API).
DO $$
DECLARE
  tbl RECORD;
BEGIN
  FOR tbl IN
    SELECT tablename
    FROM pg_tables
    WHERE schemaname = 'public'
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', tbl.tablename);
    EXECUTE format('DROP POLICY IF EXISTS "service_role_only" ON public.%I;', tbl.tablename);
    EXECUTE format(
      'CREATE POLICY "service_role_only" ON public.%I FOR ALL TO service_role USING (true) WITH CHECK (true);',
      tbl.tablename
    );
  END LOOP;
END
$$;

-- 3. Lock down Storage objects: allow public reads only for dish-images;
-- restrict all writes and all patient-records access to service_role.
DO $$
BEGIN
  DROP POLICY IF EXISTS "dish_images_public_read" ON storage.objects;
  CREATE POLICY "dish_images_public_read"
    ON storage.objects
    FOR SELECT
    TO anon, authenticated
    USING (bucket_id = 'dish-images');

  DROP POLICY IF EXISTS "storage_service_role_all" ON storage.objects;
  CREATE POLICY "storage_service_role_all"
    ON storage.objects
    FOR ALL
    TO service_role
    USING (true)
    WITH CHECK (true);
EXCEPTION
  WHEN insufficient_privilege THEN
    RAISE NOTICE 'Skipped storage.objects policy updates due to role privileges; verify Storage policies in Supabase Dashboard.';
END
$$;

COMMIT;
