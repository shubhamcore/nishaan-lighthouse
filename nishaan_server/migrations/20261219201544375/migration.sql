BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "story_record" ADD COLUMN "mediaPath" text;
ALTER TABLE "story_record" ADD COLUMN "mediaAlt" text;

--
-- MIGRATION VERSION FOR nishaan
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('nishaan', '20261219201544375', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219201544375', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
