# FuelMate

Monorepo for FuelMate — fuel station finder, price updates, fuel journal, and analytics for Armenia.

## Structure

```
apps/
  api/      NestJS + Fastify + Prisma + PostgreSQL/PostGIS
  admin/    Next.js admin panel
  mobile/   Flutter app (ru/en/hy)
infra/
  docker/   Docker Compose (dev + prod)
  nginx/    Reverse proxy
packages/
  contracts/  API contracts
tests/
  load/     k6 load scenarios
docs/       Project documentation
```

## Prerequisites

- Node.js 20+
- Docker Desktop
- Flutter 3.5+ (for mobile, optional)
- k6 (optional, for load tests)

- [How to get API keys](docs/HOW_TO_GET_API_KEYS.md) — register on external services (no project setup)
- [API keys setup in the project](docs/API_KEYS_SETUP.md) — where to put credentials

## Run the app

### Option A: Full stack in Docker (fastest)

```bash
npm install
npm run docker:up
```

Services:

| Service    | URL |
|------------|-----|
| API        | http://localhost:3005/api/v1 |
| Health     | http://localhost:3005/api/v1/health |
| Swagger    | http://localhost:3005/api/docs |
| PostgreSQL | localhost:5432 |
| Redis      | localhost:6380 (host) / redis:6379 (inside Docker network) |
| MinIO      | http://localhost:9000 (console :9001) |

Check health:

```bash
curl http://localhost:3005/api/v1/health
```

Stop:

```bash
npm run docker:down
```

### Option B: Local development (hot reload)

**1. Infrastructure**

```bash
npm install
npm run docker:up
```

Or only databases:

```bash
docker compose -f infra/docker/docker-compose.yml up -d postgres redis minio
```

**2. API**

```bash
cp apps/api/.env.example apps/api/.env
```

For local API (outside Docker), set Redis to port **6380** in `apps/api/.env`:

```
REDIS_URL=redis://localhost:6380
```

Database setup:

```bash
cd apps/api
npx prisma generate
npx prisma migrate deploy
npx prisma db execute --schema prisma/schema.prisma --file prisma/postgis.sql
npx prisma db seed
npm run dev
```

From repo root: `npm run api:dev`

**3. Admin**

```bash
cp apps/admin/.env.example apps/admin/.env.local
npm run admin:dev
```

Admin: http://localhost:3001

**4. Mobile**

```bash
cd apps/mobile
flutter pub get
flutter run
```

**Android setup (Yandex MapKit):**

1. Copy `apps/mobile/android/local.properties.example` to `apps/mobile/android/local.properties`
2. Set `sdk.dir` to your Android SDK path (`flutter doctor -v`)
3. Get a [MapKit Mobile SDK](https://developer.tech.yandex.ru/services/) API key and set `yandex.mapkit.api.key=` in `local.properties`
4. `flutter clean && flutter pub get && flutter run`

Requires Android SDK 36+ (`compileSdk 36` is set in Gradle). minSdk is 26 (Yandex MapKit).

The app builds without a MapKit key; the map screen needs a valid key to render tiles.

Default API URL for Android emulator: `http://10.0.2.2:3005/api/v1`.

Physical device or iOS simulator:

```bash
flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_IP>:3005/api/v1
```

### Test accounts (seed)

| Role      | Email               | Password          |
|-----------|---------------------|-------------------|
| User      | user@test.com       | User123456        |
| Moderator | moderator@test.com  | Moderator123456   |
| Admin     | admin@test.com      | Admin123456       |

## Testing

### Prerequisites for tests

- PostgreSQL and Redis running (`npm run docker:up` or CI services)
- For API e2e: migrations + seed run automatically via `apps/api/test/setup/global-setup.ts`
- For Playwright: build API and admin first (or let Playwright config build them)

### API (unit + stage e2e)

```bash
npm install
cd apps/api
npx prisma generate

# unit only
npm run test:unit

# stage e2e (requires postgres + redis on localhost)
npm run test:e2e
```

From repo root:

```bash
npm run test              # unit + api e2e
npm run test:ci           # unit + api e2e + admin playwright
```

Stage e2e files: `apps/api/test/stages/stage-*.e2e-spec.ts` (stages 1–15).

**Stage 15** — closed beta readiness: API smoke for all 9 beta scenarios (`stage-15-closed-beta.e2e-spec.ts`) + mobile beta tests (`stage_15_beta_test.dart`). See [docs/closed-beta.md](docs/closed-beta.md) and [docs/device-testing.md](docs/device-testing.md).

### Admin (Playwright, stage 13)

Requires PostgreSQL, Redis, and a built API + admin:

```bash
npm run build --workspace=apps/api
npm run build --workspace=apps/admin
cd apps/admin
npx playwright install chromium
npm run test:e2e
```

Playwright starts API and admin via `webServer` in `playwright.config.ts`. Before running locally, build both apps:

```bash
npm run build --workspace=apps/api
npm run build --workspace=apps/admin
```

If `/fuel-types` returns 404 in Playwright, rebuild admin — `next start` serves the last production build.


### Mobile (Flutter)

```bash
cd apps/mobile
flutter pub get
flutter analyze
flutter test
```

Stage tests: `apps/mobile/test/stages/`.

### Load tests (k6, optional)

API must be running on port 3005:

```bash
npm run test:load
npm run test:load:all
```

Nightly load workflow: `.github/workflows/load.yml`.

### Stage gate report

After Jest/Playwright JSON reports are in `reports/`:

```bash
npm run test:stages:report
```

Output: `reports/stage-gate-report.md` and `.json`.

## CI

GitHub Actions (`.github/workflows/ci.yml`):

- Backend: unit + e2e + build
- Admin: Playwright e2e
- Mobile: `flutter analyze` + `flutter test`
- Docker: API image build

## Production deploy

```bash
./infra/docker/deploy.sh
```
