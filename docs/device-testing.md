# Device testing (after API keys)

Use this guide **after** Stage 15 is complete and you have added external keys (Yandex MapKit, Google OAuth, Firebase FCM).

Key setup: [HOW_TO_GET_API_KEYS.md](HOW_TO_GET_API_KEYS.md) | Project config: [API_KEYS_SETUP.md](API_KEYS_SETUP.md)

## Prerequisites

| Service | Required for |
|---------|----------------|
| Local API on :3005 | All flows |
| Yandex MapKit key | Map tiles |
| `GOOGLE_CLIENT_ID` (dart-define + API `.env`) | Google Sign-In button |
| `google-services.json` + `FCM_SERVER_KEY` | Push notifications |

```powershell
docker compose -f infra/docker/docker-compose.yml up -d postgres redis minio
npm run api:dev
npm run admin:dev
```

## Test accounts

| Role | Email | Password |
|------|-------|----------|
| User | user@test.com | User123456 |
| Moderator | moderator@test.com | Moderator123456 |
| Admin | admin@test.com | Admin123456 |
| Second user | newuser@test.com | User123456 |

## Automated tests

```powershell
npm run test
cd apps/mobile
flutter analyze
flutter test
```

Stage 15: `apps/api/test/stages/stage-15-closed-beta.e2e-spec.ts`, `apps/mobile/test/stages/stage_15_beta_test.dart`

## Device E2E (after keys)

```powershell
cd apps/mobile
flutter test integration_test/app_test.dart -d <device_id>
```

Enable tests in `integration_test/app_test.dart` after keys are configured (remove `skip: true`).

## Google Sign-In on device

```powershell
flutter run -d <device_id> --dart-define=GOOGLE_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

Set the same `GOOGLE_CLIENT_ID` in `apps/api/.env`.

## Manual checklist (9 beta scenarios)

1. Register / login (email)
2. Map loads + nearby stations list
3. Station card: prices, rating, reviews
4. Update price + confirm with second user
5. Submit review
6. Add car + fuel journal entry
7. Statistics screen
8. Push: login → FCM token registered (check API logs or notification)
9. Admin: moderator approves pending price at http://localhost:3001

See also [closed-beta.md](closed-beta.md) for performance targets and feedback template.
