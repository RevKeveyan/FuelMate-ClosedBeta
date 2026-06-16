CREATE EXTENSION IF NOT EXISTS postgis;
ALTER TABLE "stations" ADD COLUMN IF NOT EXISTS "location" geography(Point, 4326);
CREATE INDEX IF NOT EXISTS "stations_location_idx" ON "stations" USING GIST ("location");
