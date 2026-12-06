


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


CREATE SCHEMA IF NOT EXISTS "public";


ALTER SCHEMA "public" OWNER TO "pg_database_owner";


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE OR REPLACE FUNCTION "public"."create_household"("_name" "text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
DECLARE
    _household_id uuid;
    _user_id uuid;
BEGIN
    _user_id := auth.uid();

    IF _user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;

    IF _name IS NULL OR length(trim(_name)) = 0
       OR length(trim(_name)) > 80 THEN
        RAISE EXCEPTION 'Invalid household name';
    END IF;

    INSERT INTO public.households (name)
    VALUES (trim(_name))
    RETURNING id INTO _household_id;

    INSERT INTO public.household_members (
        household_id,
        user_id,
        role
    )
    VALUES (
        _household_id,
        _user_id,
        'owner'
    );

    RETURN _household_id;
END;
$$;


ALTER FUNCTION "public"."create_household"("_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."create_household_invite"("_household_id" "uuid") RETURNS "text"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
DECLARE
    _user_id uuid;
    _code text;
    _alphabet text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    _random bytea;
    _i integer;
BEGIN
    _user_id := auth.uid();

    IF _user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.household_members
        WHERE household_id = _household_id
          AND user_id = _user_id
          AND role = 'owner'
    ) THEN
        RAISE EXCEPTION 'Only household owner can create invites';
    END IF;

    _random := extensions.gen_random_bytes(8);
    _code := '';

    FOR _i IN 0..7 LOOP
        _code := _code || substr(
            _alphabet,
            1 + (get_byte(_random, _i) % length(_alphabet)),
            1
        );
    END LOOP;

    INSERT INTO public.household_invites (
        household_id,
        code_hash,
        created_by,
        expires_at
    )
    VALUES (
        _household_id,
        encode(extensions.digest(_code, 'sha256'), 'hex'),
        _user_id,
        now() + interval '24 hours'
    );

    RETURN _code;
END;
$$;


ALTER FUNCTION "public"."create_household_invite"("_household_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_household_profiles"("_household_id" "uuid") RETURNS TABLE("user_id" "uuid", "display_name" "text", "gender" "text", "member_role" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
  select
    p.id,
    p.display_name,
    p.gender,
    hm.role
  from public.household_members hm
  join public.profiles p on p.id = hm.user_id
  where hm.household_id = _household_id
    and public.is_household_member(_household_id)
  order by hm.created_at;
$$;


ALTER FUNCTION "public"."get_household_profiles"("_household_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_households"() RETURNS TABLE("household_id" "uuid", "household_name" "text", "member_role" "text")
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
    SELECT
        h.id,
        h.name,
        m.role
    FROM public.household_members m
    JOIN public.households h
        ON h.id = m.household_id
    WHERE m.user_id = (SELECT auth.uid())
    ORDER BY h.created_at;
$$;


ALTER FUNCTION "public"."get_my_households"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."handle_new_user"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;

  return new;
end;
$$;


ALTER FUNCTION "public"."handle_new_user"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_household_member"("_household_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.household_members m
        WHERE m.household_id = _household_id
          AND m.user_id = (SELECT auth.uid())
    );
$$;


ALTER FUNCTION "public"."is_household_member"("_household_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."join_household"("_code" "text") RETURNS "uuid"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
DECLARE
    _user_id uuid;
    _invite public.household_invites%ROWTYPE;
BEGIN
    _user_id := auth.uid();

    IF _user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;

    IF _code IS NULL OR length(trim(_code)) <> 8 THEN
        RAISE EXCEPTION 'Invalid invite code';
    END IF;

    SELECT *
    INTO _invite
    FROM public.household_invites
    WHERE code_hash = encode(
        extensions.digest(upper(trim(_code)), 'sha256'),
        'hex'
    )
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Invalid invite code';
    END IF;

    IF _invite.used_at IS NOT NULL THEN
        RAISE EXCEPTION 'Invite already used';
    END IF;

    IF _invite.expires_at <= now() THEN
        RAISE EXCEPTION 'Invite expired';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.household_members
        WHERE household_id = _invite.household_id
          AND user_id = _user_id
    ) THEN
        RAISE EXCEPTION 'Already a household member';
    END IF;

    UPDATE public.household_invites
    SET used_at = now(),
        used_by = _user_id
    WHERE id = _invite.id;

    INSERT INTO public.household_members (
        household_id,
        user_id,
        role
    )
    VALUES (
        _invite.household_id,
        _user_id,
        'member'
    );

    RETURN _invite.household_id;
END;
$$;


ALTER FUNCTION "public"."join_household"("_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rls_auto_enable"() RETURNS "event_trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog'
    AS $$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$$;


ALTER FUNCTION "public"."rls_auto_enable"() OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."device_tokens" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "household_id" "uuid" NOT NULL,
    "firebase_installation_id" "text" NOT NULL,
    "platform" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_seen_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "device_tokens_platform_check" CHECK (("platform" = ANY (ARRAY['android'::"text", 'ios'::"text"])))
);


ALTER TABLE "public"."device_tokens" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."household_invites" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "household_id" "uuid" NOT NULL,
    "code_hash" "text" NOT NULL,
    "created_by" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone NOT NULL,
    "used_at" timestamp with time zone,
    "used_by" "uuid",
    CONSTRAINT "household_invites_expiry_check" CHECK (("expires_at" > "created_at"))
);


ALTER TABLE "public"."household_invites" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."household_members" (
    "household_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "role" "text" DEFAULT 'member'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "household_members_role_check" CHECK (("role" = ANY (ARRAY['owner'::"text", 'member'::"text"])))
);


ALTER TABLE "public"."household_members" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."households" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."households" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."operations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "household_id" "uuid" NOT NULL,
    "created_by" "uuid" NOT NULL,
    "type" "text" NOT NULL,
    "title" "text" NOT NULL,
    "category" "text",
    "amount" numeric(14,2) NOT NULL,
    "owner" "text" NOT NULL,
    "operation_date" "date" DEFAULT CURRENT_DATE NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone,
    "owner_id" "uuid",
    CONSTRAINT "operations_amount_check" CHECK (("amount" > (0)::numeric)),
    CONSTRAINT "operations_owner_check" CHECK (("owner" = ANY (ARRAY['Я'::"text", 'Девушка'::"text"]))),
    CONSTRAINT "operations_type_check" CHECK (("type" = ANY (ARRAY['expense'::"text", 'income'::"text"])))
);


ALTER TABLE "public"."operations" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."profiles" (
    "id" "uuid" NOT NULL,
    "display_name" "text" DEFAULT 'Участник'::"text" NOT NULL,
    "gender" "text" DEFAULT 'Не указан'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "profiles_gender_check" CHECK (("gender" = ANY (ARRAY['Мужской'::"text", 'Женский'::"text", 'Не указан'::"text"])))
);


ALTER TABLE "public"."profiles" OWNER TO "postgres";


ALTER TABLE ONLY "public"."device_tokens"
    ADD CONSTRAINT "device_tokens_fcm_token_key" UNIQUE ("firebase_installation_id");



ALTER TABLE ONLY "public"."device_tokens"
    ADD CONSTRAINT "device_tokens_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."household_invites"
    ADD CONSTRAINT "household_invites_code_hash_key" UNIQUE ("code_hash");



ALTER TABLE ONLY "public"."household_invites"
    ADD CONSTRAINT "household_invites_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."household_members"
    ADD CONSTRAINT "household_members_pkey" PRIMARY KEY ("household_id", "user_id");



ALTER TABLE ONLY "public"."households"
    ADD CONSTRAINT "households_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."operations"
    ADD CONSTRAINT "operations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("id");



CREATE INDEX "device_tokens_household_id_idx" ON "public"."device_tokens" USING "btree" ("household_id");



CREATE INDEX "operations_household_date_idx" ON "public"."operations" USING "btree" ("household_id", "operation_date" DESC);



ALTER TABLE ONLY "public"."device_tokens"
    ADD CONSTRAINT "device_tokens_household_id_fkey" FOREIGN KEY ("household_id") REFERENCES "public"."households"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."device_tokens"
    ADD CONSTRAINT "device_tokens_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."household_invites"
    ADD CONSTRAINT "household_invites_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."household_invites"
    ADD CONSTRAINT "household_invites_household_id_fkey" FOREIGN KEY ("household_id") REFERENCES "public"."households"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."household_invites"
    ADD CONSTRAINT "household_invites_used_by_fkey" FOREIGN KEY ("used_by") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."household_members"
    ADD CONSTRAINT "household_members_household_id_fkey" FOREIGN KEY ("household_id") REFERENCES "public"."households"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."household_members"
    ADD CONSTRAINT "household_members_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."operations"
    ADD CONSTRAINT "operations_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "auth"."users"("id");



ALTER TABLE ONLY "public"."operations"
    ADD CONSTRAINT "operations_household_id_fkey" FOREIGN KEY ("household_id") REFERENCES "public"."households"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."operations"
    ADD CONSTRAINT "operations_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "auth"."users"("id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY ("id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



CREATE POLICY "Members can add operations" ON "public"."operations" FOR INSERT TO "authenticated" WITH CHECK ((("created_by" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."is_household_member"("household_id")));



CREATE POLICY "Members can delete operations" ON "public"."operations" FOR DELETE TO "authenticated" USING ("public"."is_household_member"("household_id"));



CREATE POLICY "Members can edit operations" ON "public"."operations" FOR UPDATE TO "authenticated" USING ("public"."is_household_member"("household_id")) WITH CHECK ("public"."is_household_member"("household_id"));



CREATE POLICY "Members can view household membership" ON "public"."household_members" FOR SELECT TO "authenticated" USING ("public"."is_household_member"("household_id"));



CREATE POLICY "Members can view operations" ON "public"."operations" FOR SELECT TO "authenticated" USING ("public"."is_household_member"("household_id"));



CREATE POLICY "Members can view their households" ON "public"."households" FOR SELECT TO "authenticated" USING ("public"."is_household_member"("id"));



CREATE POLICY "Users can delete own device tokens" ON "public"."device_tokens" FOR DELETE TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "Users can insert own profile" ON "public"."profiles" FOR INSERT TO "authenticated" WITH CHECK (("id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "Users can register own device tokens" ON "public"."device_tokens" FOR INSERT TO "authenticated" WITH CHECK ((("user_id" = "auth"."uid"()) AND (EXISTS ( SELECT 1
   FROM "public"."household_members" "hm"
  WHERE (("hm"."household_id" = "device_tokens"."household_id") AND ("hm"."user_id" = "auth"."uid"()))))));



CREATE POLICY "Users can update own device tokens" ON "public"."device_tokens" FOR UPDATE TO "authenticated" USING (("user_id" = "auth"."uid"())) WITH CHECK ((("user_id" = "auth"."uid"()) AND (EXISTS ( SELECT 1
   FROM "public"."household_members" "hm"
  WHERE (("hm"."household_id" = "device_tokens"."household_id") AND ("hm"."user_id" = "auth"."uid"()))))));



CREATE POLICY "Users can update own profile" ON "public"."profiles" FOR UPDATE TO "authenticated" USING (("id" = ( SELECT "auth"."uid"() AS "uid"))) WITH CHECK (("id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "Users can view household profiles" ON "public"."profiles" FOR SELECT TO "authenticated" USING ((("id" = ( SELECT "auth"."uid"() AS "uid")) OR (EXISTS ( SELECT 1
   FROM "public"."household_members" "hm"
  WHERE (("hm"."user_id" = "profiles"."id") AND "public"."is_household_member"("hm"."household_id"))))));



CREATE POLICY "Users can view own device tokens" ON "public"."device_tokens" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



ALTER TABLE "public"."device_tokens" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."household_invites" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."household_members" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."households" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."operations" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;


GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";



REVOKE ALL ON FUNCTION "public"."create_household"("_name" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."create_household"("_name" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."create_household"("_name" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."create_household_invite"("_household_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."create_household_invite"("_household_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."create_household_invite"("_household_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_household_profiles"("_household_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."get_household_profiles"("_household_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_household_profiles"("_household_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_households"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_households"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_households"() TO "service_role";



GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "anon";
GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_household_member"("_household_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_household_member"("_household_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."is_household_member"("_household_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_household_member"("_household_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."join_household"("_code" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."join_household"("_code" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."join_household"("_code" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "anon";
GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "service_role";



GRANT ALL ON TABLE "public"."device_tokens" TO "anon";
GRANT ALL ON TABLE "public"."device_tokens" TO "authenticated";
GRANT ALL ON TABLE "public"."device_tokens" TO "service_role";



GRANT ALL ON TABLE "public"."household_invites" TO "service_role";



GRANT ALL ON TABLE "public"."household_members" TO "anon";
GRANT ALL ON TABLE "public"."household_members" TO "authenticated";
GRANT ALL ON TABLE "public"."household_members" TO "service_role";



GRANT ALL ON TABLE "public"."households" TO "anon";
GRANT ALL ON TABLE "public"."households" TO "authenticated";
GRANT ALL ON TABLE "public"."households" TO "service_role";



GRANT ALL ON TABLE "public"."operations" TO "anon";
GRANT ALL ON TABLE "public"."operations" TO "authenticated";
GRANT ALL ON TABLE "public"."operations" TO "service_role";



GRANT ALL ON TABLE "public"."profiles" TO "anon";
GRANT ALL ON TABLE "public"."profiles" TO "authenticated";
GRANT ALL ON TABLE "public"."profiles" TO "service_role";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";
