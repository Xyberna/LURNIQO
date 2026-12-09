BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_roles" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "code" text NOT NULL,
    "name" text NOT NULL,
    "description" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "app_roles_code_unique" ON "app_roles" USING btree ("code");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_user_roles" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "userId" uuid NOT NULL,
    "roleId" uuid NOT NULL,
    "grantedAt" timestamp without time zone NOT NULL,
    "grantedBy" uuid
);

-- Indexes
CREATE UNIQUE INDEX "app_user_roles_user_role_unique" ON "app_user_roles" USING btree ("userId", "roleId");
CREATE INDEX "app_user_roles_user" ON "app_user_roles" USING btree ("userId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_users" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "xyberSubject" text NOT NULL,
    "email" text,
    "emailVerified" boolean NOT NULL,
    "displayName" text,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL,
    "lastSeenAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "app_users_xyber_subject_unique" ON "app_users" USING btree ("xyberSubject");
CREATE INDEX "app_users_status" ON "app_users" USING btree ("status");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "audit_logs" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "actorUserId" uuid,
    "action" text NOT NULL,
    "targetType" text,
    "targetId" text,
    "metadata" text,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "audit_logs_created_at" ON "audit_logs" USING btree ("createdAt");
CREATE INDEX "audit_logs_actor" ON "audit_logs" USING btree ("actorUserId");
CREATE INDEX "audit_logs_action" ON "audit_logs" USING btree ("action");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_user_roles"
    ADD CONSTRAINT "app_user_roles_fk_0"
    FOREIGN KEY("userId")
    REFERENCES "app_users"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_user_roles"
    ADD CONSTRAINT "app_user_roles_fk_1"
    FOREIGN KEY("roleId")
    REFERENCES "app_roles"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lurniqo_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lurniqo_server', '20261207035156865', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261207035156865', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
