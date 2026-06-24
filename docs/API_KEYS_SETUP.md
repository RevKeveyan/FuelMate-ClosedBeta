# API Keys and Credentials Setup Guide

This guide explains how to configure credentials inside the FuelMate project. For step-by-step instructions on **registering on external websites and obtaining keys** (no project setup), see [HOW_TO_GET_API_KEYS.md](HOW_TO_GET_API_KEYS.md).

For local development, **Docker and seed accounts are enough** to run the API, admin panel, and most mobile flows. External cloud services are needed for maps, social login, and push notifications.

## Overview

| Service | Required for local dev? | Used by | Config location |
|---------|-------------------------|---------|-----------------|
| PostgreSQL + PostGIS | Yes (Docker) | API | `DATABASE_URL` in `apps/api/.env` |
| Redis | Yes (Docker) | API | `REDIS_URL` in `apps/api/.env` |
| JWT secret | Yes (any string) | API | `JWT_SECRET` in `apps/api/.env` |
| MinIO | Optional (Docker defaults) | API (photos, future) | `MINIO_*` in `apps/api/.env` |
| Yandex MapKit | Optional (map UI) | Mobile Android/iOS | `yandex.mapkit.api.key` in `apps/mobile/android/local.properties` |
| Google OAuth | Optional | API + mobile (future UI) | `GOOGLE_CLIENT_ID` in `apps/api/.env` |
| Apple Sign In | Optional | API + mobile (future UI) | `APPLE_CLIENT_ID` in `apps/api/.env` |
| Firebase FCM | Optional (mock without key) | API + mobile (future) | `FCM_SERVER_KEY` in `apps/api/.env` |
| Admin API URL | Yes | Admin | `NEXT_PUBLIC_API_URL` in `apps/admin/.env.local` |
| Mobile API URL | Yes | Mobile | `API_BASE_URL` dart-define or default in `api_config.dart` |

---

## Local infrastructure (no external signup)

### PostgreSQL, Redis, MinIO

Start infrastructure with Docker:

```bash
npm run docker:up
```

Or only databases (without API container):

```bash
docker compose -f infra/docker/docker-compose.yml up -d postgres redis minio
```

Default values (from `apps/api/.env.example` and `infra/docker/docker-compose.yml`):

| Variable | Local value |
|----------|-------------|
| `DATABASE_URL` | `postgresql://fuelmate:fuelmate@localhost:5432/fuelmate?schema=public` |
| `REDIS_URL` | `redis://localhost:6380` (host) / `redis://redis:6379` (inside Docker) |
| `MINIO_ENDPOINT` | `localhost` |
| `MINIO_PORT` | `9000` |
| `MINIO_ACCESS_KEY` | `minioadmin` |
| `MINIO_SECRET_KEY` | `minioadmin` |
| `MINIO_BUCKET` | `fuelmate` |

MinIO console: http://localhost:9001 (login: `minioadmin` / `minioadmin`)

### JWT secret

Generate a random string for development:

```bash
openssl rand -hex 32
```

Set in `apps/api/.env`:

```env
JWT_SECRET=your-generated-secret-here
```

### API port

FuelMate API runs on **port 3005** locally (to avoid conflict with other apps on port 3000):

```env
PORT=3005
```

---

## Yandex MapKit Mobile SDK (maps)

Required for the map screen in the mobile app. The app **builds without a key**, but map tiles will not render until a valid key is configured.

### Steps

1. Register at https://developer.tech.yandex.ru/
2. Open **Services** → **MapKit Mobile SDK**
3. Create an API key
4. Restrict the key to your app package:
   - Android: `com.carspace.mobile`
   - iOS: `com.carspace.mobile` (when iOS is configured)
5. Copy `apps/mobile/android/local.properties.example` to `apps/mobile/android/local.properties`
6. Add your key:

```properties
sdk.dir=C\:\\Users\\YOUR_USER\\AppData\\Local\\Android\\sdk
yandex.mapkit.api.key=YOUR_KEY_HERE
```

7. Rebuild and run:

```bash
cd apps/mobile
flutter clean
flutter pub get
flutter run
```

### Troubleshooting: black map screen

If `local.properties` already contains a key but the emulator shows a **fully black screen** (no header, no station list), check logcat for `Invalid api key`.

Common cause after the FuelMate → CarSpace rebrand: the key is still restricted to the old Android package `com.fuelmate.fuelmate_mobile`, while the app now uses `com.carspace.mobile`. The same UUID in `local.properties` will not work until you add `com.carspace.mobile` in the Yandex Developer Console key restrictions.

The app also offers a **Map not loading? → Use list** banner and auto-falls back to the station list if MapKit fails to initialize.

If map fallback was enabled earlier, clear app storage on the device (Settings → Apps → CarSpace → Clear storage) to reset the `mapkit_render_blocked` flag.

### iOS (when configured)

Add the key in `ios/Runner/AppDelegate.swift` per [yandex_mapkit documentation](https://pub.dev/packages/yandex_mapkit):

```swift
YMKMapKit.setApiKey("YOUR_API_KEY")
```

---

## Google Sign-In

Optional. Backend endpoint `POST /api/v1/auth/google` is implemented. Mobile login UI is not wired yet.

### Steps

1. Go to https://console.cloud.google.com/ and create a project
2. **APIs & Services** → **OAuth consent screen** → configure app name and test users
3. **Credentials** → **Create credentials** → **OAuth 2.0 Client ID**
4. Create a **Web application** client (used by the API to verify ID tokens):
   - Copy the **Client ID** → set in `apps/api/.env`:

```env
GOOGLE_CLIENT_ID=123456789-xxxx.apps.googleusercontent.com
```

5. For future mobile Google Sign-In, also create an **Android** client:
   - Package name: `com.carspace.mobile`
   - SHA-1 fingerprint: run `cd apps/mobile/android && ./gradlew signingReport` (or `gradlew.bat signingReport` on Windows)

### API usage

```http
POST /api/v1/auth/google
Content-Type: application/json

{ "idToken": "<google-id-token>" }
```

---

## Apple Sign In

Optional. Backend endpoint `POST /api/v1/auth/apple` is implemented with basic JWT decoding. Mobile UI is not wired; production use requires full Apple token verification.

### Steps

1. Enroll in the [Apple Developer Program](https://developer.apple.com/programs/)
2. Go to https://developer.apple.com/account/ → **Certificates, Identifiers & Profiles**
3. **Identifiers** → create or edit your **App ID** → enable **Sign in with Apple**
4. Create a **Services ID** if using web/backend flow
5. Set in `apps/api/.env`:

```env
APPLE_CLIENT_ID=com.carspace.mobile
```

Use your Services ID or bundle identifier depending on your Apple configuration.

### API usage

```http
POST /api/v1/auth/apple
Content-Type: application/json

{ "idToken": "<apple-id-token>", "displayName": "Optional Name" }
```

---

## Firebase Cloud Messaging (push notifications)

Optional. Without `FCM_SERVER_KEY`, the API logs `FCM mock:` and does not crash. Mobile Firebase initialization is not yet added to `main.dart`.

### Steps — Firebase project

1. Go to https://console.firebase.google.com/
2. **Add project** → follow the wizard
3. **Add app** → Android:
   - Package name: `com.carspace.mobile`
   - Download `google-services.json`
   - Place it in `apps/mobile/android/app/google-services.json`

### Steps — server key (API)

1. In Firebase console: **Project settings** → **Cloud Messaging**
2. Copy the **Server key** (Legacy) or set up HTTP v1 with a service account
3. Set in `apps/api/.env`:

```env
FCM_SERVER_KEY=your-server-key-here
```

### Mobile (future)

Dependencies are already in `pubspec.yaml` (`firebase_core`, `firebase_messaging`). To enable push on device:

1. Add `google-services.json` (see above)
2. Initialize Firebase in `apps/mobile/lib/main.dart` before `runApp()`
3. Register FCM token via `POST /api/v1/devices/fcm-token`

---

## MinIO / S3 (file storage)

### Local development

Included in Docker Compose. No external signup. Defaults:

- API: http://localhost:9000
- Console: http://localhost:9001
- Credentials: `minioadmin` / `minioadmin`

### Production

Use any S3-compatible storage (AWS S3, Cloudflare R2, hosted MinIO, etc.):

```env
MINIO_ENDPOINT=s3.example.com
MINIO_PORT=443
MINIO_ACCESS_KEY=your-access-key
MINIO_SECRET_KEY=your-secret-key
MINIO_BUCKET=fuelmate
```

Note: the API accepts `photoUrl` as a string on price reports. A dedicated upload endpoint is not implemented yet.

---

## Admin and mobile API URLs

### Admin (`apps/admin/.env.local`)

```env
NEXT_PUBLIC_API_URL=http://localhost:3005/api/v1
```

Admin runs on http://localhost:3001

### Mobile

Default for Android emulator (in `apps/mobile/lib/core/config/api_config.dart`):

```
http://10.0.2.2:3005/api/v1
```

Physical device or custom host:

```bash
flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_IP>:3005/api/v1
```

Ensure the API is reachable from the device (same Wi‑Fi, firewall allows port 3005).

---

## Quick start checklist

Minimum steps to run everything locally:

- [ ] Docker Desktop running
- [ ] `npm install` in repo root
- [ ] `npm run docker:up` (or postgres + redis + minio only)
- [ ] Copy `apps/api/.env.example` → `apps/api/.env`
- [ ] `cd apps/api` → `npx prisma generate` → `npx prisma migrate deploy` → `npx prisma db seed`
- [ ] `npm run api:dev` (or `npm run api:dev` from root) → http://localhost:3005/api/v1/health
- [ ] Copy `apps/admin/.env.example` → `apps/admin/.env.local`
- [ ] `npm run admin:dev` → http://localhost:3001
- [ ] `cd apps/mobile` → `flutter pub get` → `flutter run`
- [ ] (Optional) Yandex MapKit key in `android/local.properties` for map tiles

```mermaid
flowchart TB
  subgraph required [Required local]
    docker[Docker Postgres Redis]
    jwt[JWT_SECRET in .env]
    apiPort[API port 3005]
  end
  subgraph optional [Optional cloud]
    yandex[Yandex MapKit]
    google[Google OAuth]
    apple[Apple Sign In]
    fcm[Firebase FCM]
  end
  docker --> api[NestJS API]
  jwt --> api
  apiPort --> admin[Admin 3001]
  apiPort --> mobile[Mobile emulator]
  yandex --> mobile
  google --> api
  apple --> api
  fcm --> api
```

---

## Test accounts (no signup required)

After `npx prisma db seed`, use these accounts:

| Role | Email | Password |
|------|-------|----------|
| User | `user@test.com` | `User123456` |
| Moderator | `moderator@test.com` | `Moderator123456` |
| Admin | `admin@test.com` | `Admin123456` |

See [README.md](../README.md) for full run and test instructions.
