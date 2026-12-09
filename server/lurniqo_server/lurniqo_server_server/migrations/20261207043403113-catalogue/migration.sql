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
CREATE TABLE "catalogue_item_versions" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "itemId" uuid NOT NULL,
    "version" bigint NOT NULL,
    "title" text NOT NULL,
    "summary" text NOT NULL,
    "description" text NOT NULL,
    "board" text NOT NULL,
    "qualification" text NOT NULL,
    "classLevel" bigint NOT NULL,
    "stream" text,
    "subject" text NOT NULL,
    "academicYear" text,
    "syllabusVersion" text,
    "chapter" text,
    "topic" text,
    "resourceType" text NOT NULL,
    "language" text NOT NULL,
    "pricePaise" bigint NOT NULL,
    "currency" text NOT NULL,
    "createdBy" uuid,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "catalogue_item_versions_item_version_unique" ON "catalogue_item_versions" USING btree ("itemId", "version");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "catalogue_items" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "ownerUserId" uuid,
    "title" text NOT NULL,
    "summary" text NOT NULL,
    "description" text NOT NULL,
    "board" text NOT NULL,
    "qualification" text NOT NULL,
    "classLevel" bigint NOT NULL,
    "stream" text,
    "subject" text NOT NULL,
    "academicYear" text,
    "syllabusVersion" text,
    "chapter" text,
    "topic" text,
    "resourceType" text NOT NULL,
    "language" text NOT NULL,
    "status" text NOT NULL,
    "pricePaise" bigint NOT NULL,
    "currency" text NOT NULL,
    "version" bigint NOT NULL,
    "submittedAt" timestamp without time zone,
    "publishedAt" timestamp without time zone,
    "reviewNote" text,
    "reviewedAt" timestamp without time zone,
    "reviewedBy" uuid,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "catalogue_items_status" ON "catalogue_items" USING btree ("status");
CREATE INDEX "catalogue_items_owner" ON "catalogue_items" USING btree ("ownerUserId");
CREATE INDEX "catalogue_items_board_class" ON "catalogue_items" USING btree ("board", "classLevel");
CREATE INDEX "catalogue_items_subject" ON "catalogue_items" USING btree ("subject");
CREATE INDEX "catalogue_items_published_at" ON "catalogue_items" USING btree ("publishedAt");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "catalogue_item_versions"
    ADD CONSTRAINT "catalogue_item_versions_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "catalogue_items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "catalogue_items"
    ADD CONSTRAINT "catalogue_items_fk_0"
    FOREIGN KEY("ownerUserId")
    REFERENCES "app_users"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lurniqo_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lurniqo_server', '20261207043403113-catalogue', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261207043403113-catalogue', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
