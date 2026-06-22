# FuelMate Closed Beta (Stage 15)

## Test group

- 10–30 users
- 2–3 moderators
- 1 administrator

## Scenarios to validate

| # | Scenario | Automated |
|---|----------|-----------|
| 1 | Registration and login (email) | API stage-15 |
| 2 | Map load and nearby stations list | API + mobile (list fallback without key) |
| 3 | Station card open (prices, rating, reviews) | API stage-15 |
| 4 | Price update and confirmation | API stage-15 |
| 5 | Review submission | API stage-15 |
| 6 | Add car and fuel journal entry | API stage-15 |
| 7 | Consumption and statistics calculations | API stage-15 |
| 8 | Push notification delivery (FCM token registered) | API stage-15 (mock token) |
| 9 | Admin price moderation flow | API stage-15 |

Manual + device testing after keys: [device-testing.md](device-testing.md)

## Performance targets

| Metric | Target | Tracked by |
|--------|--------|------------|
| App start | < 2 s | `PerfTracker` (`app_start`) |
| Map open | < 3 s | `PerfTracker` (`map_open`) |
| Station card | < 1 s | `PerfTracker` (`station_card_open`) |
| Price submit | < 2 s | Manual / network tab |
| Statistics open | < 1 s | Manual |
| Crash-free sessions | > 99% | Firebase Crashlytics (optional) |

## Mobile perf metrics

The Flutter app records timings via `apps/mobile/lib/core/perf/perf_tracker.dart`.
In debug builds, inspect `PerfTracker.metrics` after key flows.

Targets map to `PerfTracker.meetsTarget(event, maxMs)`.

## Pre-beta checklist

- [x] Stage 15 API e2e (`stage-15-closed-beta.e2e-spec.ts`)
- [x] Stage 15 mobile tests (`stage_15_beta_test.dart`)
- [ ] All stage e2e tests pass (`npm run test`)
- [ ] Admin Playwright tests pass
- [ ] Flutter analyze and tests pass
- [ ] Docker stack runs (`npm run docker:up`)
- [ ] Seed accounts work (user/moderator/admin)
- [ ] FCM configured (`FCM_SERVER_KEY`) or mock logging verified
- [ ] BullMQ queue running (Redis connected, not `DISABLE_BULLMQ=true`)
- [ ] External keys added (Yandex, Google, Firebase) — see [device-testing.md](device-testing.md)

## Beta feedback template

```
User:
Scenario:
Expected:
Actual:
Device/OS:
Screenshots:
Severity: blocker / major / minor
```

## Go / no-go

Continue to public launch only if:

- All blocker bugs resolved
- Performance targets met on mid-range Android and iOS devices
- Moderation workflow handles real price submissions without manual DB access
