# FuelMate — keys and test accounts

## Test accounts (seed)

Run seed if login fails: `cd apps/api && npx prisma db seed`

| Role | Email | Password | Use for |
|------|-------|----------|---------|
| User | user@test.com | User123456 | Mobile app login |
| Moderator | moderator@test.com | Moderator123456 | Admin moderation |
| Admin | admin@test.com | Admin123456 | Admin dashboard |
| Second user | newuser@test.com | User123456 | Confirm price (cannot confirm own price) |

## Local setup (no external keys)

```powershell
docker compose -f infra/docker/docker-compose.yml up -d postgres redis minio
npm run api:dev
cd apps/mobile && flutter run -d emulator-5554
```

- API health: http://localhost:3005/api/v1/health
- Admin: http://localhost:3001 (after `npm run admin:dev`)
- Windows: set `REDIS_URL=redis://localhost:6380` in `apps/api/.env`

App starts without Yandex key; map shows a message and station list still works.

## External keys

### 1. Yandex MapKit (map tiles)

Required only for map tiles on Map screen. Station list works without it.

1. https://developer.tech.yandex.ru/services/ → create project → **MapKit Mobile SDK** (Android)
2. Copy key to `apps/mobile/android/local.properties`:

```properties
yandex.mapkit.api.key=YOUR_KEY_HERE
```

3. Full rebuild: `flutter run` (not hot reload)

### 2. Firebase FCM (push notifications)

Required for real push delivery (beta scenario #8).

**Mobile:**

1. https://console.firebase.google.com/ → new project → Add Android app
2. Package name: `com.fuelmate.fuelmate_mobile`
3. Download `google-services.json` → `apps/mobile/android/app/google-services.json`
4. Rebuild app (Gradle plugin applies automatically when file exists)

**Backend:**

Add to `apps/api/.env`:

```env
FCM_SERVER_KEY=your_firebase_server_key
```

Firebase Console → Project Settings → Cloud Messaging → Server key (legacy).

Without FCM: app works; API logs `FCM mock: <token> -> <title>`.

### 3. Google Sign-In (optional)

Enable mobile button after keys:

```powershell
flutter run --dart-define=GOOGLE_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

Set `GOOGLE_CLIENT_ID` in `apps/api/.env` as well.

## Mobile test checklist

1. Guest → Map (station list)
2. Profile → Login → user@test.com / User123456
3. Tap station → prices, favorite, review
4. Update price → submit
5. Confirm price → price from newuser@test.com first
6. Cars → Fuel Journal → Statistics
7. Activity, Settings, Favorites
8. Logout

Full device guide: [device-testing.md](device-testing.md)

## Admin test checklist

1. Login as moderator@test.com at http://localhost:3001
2. Moderation → approve/reject pending price
3. Login as admin@test.com for full admin dashboard

## Not needed for local MVP

| Key | Reason |
|-----|--------|
| APPLE_CLIENT_ID | Apple Sign-In not wired in mobile UI yet |
| MinIO credentials | Photo upload not in mobile yet |
