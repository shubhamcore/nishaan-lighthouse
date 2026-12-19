BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "discovery_task" (
    "id" bigserial PRIMARY KEY,
    "taskKey" text NOT NULL,
    "accessHash" text NOT NULL,
    "area" text NOT NULL,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL,
    "radiusMeters" bigint NOT NULL,
    "goal" text NOT NULL,
    "mode" text NOT NULL,
    "status" text NOT NULL,
    "planJson" text NOT NULL,
    "eventsJson" text NOT NULL,
    "resultsJson" text NOT NULL,
    "modelJson" text NOT NULL,
    "simulateFailure" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "discovery_task_key_idx" ON "discovery_task" USING btree ("taskKey");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "story_record" (
    "id" bigserial PRIMARY KEY,
    "storyKey" text NOT NULL,
    "taskKey" text NOT NULL,
    "title" text NOT NULL,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL,
    "text" text NOT NULL,
    "sourceUrl" text NOT NULL,
    "sourceLabel" text NOT NULL,
    "sourceKind" text NOT NULL,
    "reviewStatus" text NOT NULL,
    "consent" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "story_record_key_idx" ON "story_record" USING btree ("storyKey");


--
-- MIGRATION VERSION FOR nishaan
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('nishaan', '20261219193921692-nishaan', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219193921692-nishaan', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
