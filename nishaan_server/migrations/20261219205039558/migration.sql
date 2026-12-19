BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "story_record" ADD COLUMN "audioPath" text;
ALTER TABLE "story_record" ADD COLUMN "audioTranscript" text;

--
-- MIGRATION VERSION FOR nishaan
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('nishaan', '20261219205039558', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219205039558', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
