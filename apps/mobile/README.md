# FuelMate Mobile

Flutter app for fuel stations, price updates, fuel journal, and statistics.

## Prerequisites

- Flutter SDK 3.5+
- Android SDK (API 26+)
- Running FuelMate API at `http://10.0.2.2:3005/api/v1` (Android emulator)

## Quick start

```powershell
cd apps/mobile
flutter pub get
flutter run -d emulator-5554
```

From repo root, start infrastructure and API first:

```powershell
docker compose -f infra/docker/docker-compose.yml up -d postgres redis minio
npm run api:dev
```

## Test accounts (seed)

| Role | Email | Password |
|------|-------|----------|
| User | user@test.com | User123456 |
| Admin | admin@test.com | Admin123456 |

## Keys and full test guide

See [docs/testing-setup.md](../../docs/testing-setup.md) for test accounts, Yandex MapKit key, and Firebase FCM setup.

## Android configuration

Copy `android/local.properties.example` to `android/local.properties` and set:

```properties
sdk.dir=C:\\path\\to\\Android\\sdk
yandex.mapkit.api.key=YOUR_YANDEX_MAPKIT_KEY
```

MapKit key: https://developer.tech.yandex.ru/services/ → MapKit Mobile SDK

After changing MapKit config or native code, run a full rebuild (`flutter run`), not hot reload.

## Firebase / FCM (closed beta)

Push notifications require Firebase setup. See [docs/testing-setup.md](../../docs/testing-setup.md).

Summary:

1. Firebase Console → Android app `com.fuelmate.fuelmate_mobile`
2. Save `google-services.json` to `android/app/` (Gradle plugin auto-applies when file exists)
3. Set `FCM_SERVER_KEY` in `apps/api/.env`

Without Firebase config, FCM init is skipped in debug; token registration runs after login when Firebase is configured.

## Guest vs authenticated

- App starts in guest mode (map and station list work without login)
- Profile → Login for full features
- Protected routes (cars, journal, statistics, favorites, settings) redirect to login

## Tests

```powershell
flutter analyze
flutter test
```

Perf targets for closed beta are tracked via `lib/core/perf/perf_tracker.dart`.
