# FuelMate Mobile — UX Specs Index

English design handoff for the FuelMate Flutter app (Armenia fuel stations, price crowdsourcing, fuel journal).

**Audience:** UI/UX designers, product.  
**Codebase:** `apps/mobile/`  
**Do not implement from these docs alone** — they describe **current behavior** plus redesign hints.

---

## Start here

1. **[00-design-system.md](00-design-system.md)** — Color kit (`#1B7F5C` seed), typography, icons, navigation shell, locales, auth modes, price trust rules.

---

## One file per screen

| # | Screen | Route | Auth |
|---|--------|-------|------|
| 01 | [Login](01-login.md) | `/login` | Public |
| 02 | [Map (Home)](02-map-home.md) | `/home` | Guest + User |
| 03 | [Station Detail](03-station-detail.md) | `/stations/:id` | Guest view / User actions |
| 04 | [Update Price](04-update-price.md) | `/stations/:id/update-price` | User |
| 05 | [Profile](05-profile.md) | `/profile` | Guest + User |
| 06 | [Settings](06-settings.md) | `/settings` | User |
| 07 | [Activity Center](07-activity.md) | `/activity` | User |
| 08 | [Favorites](08-favorites.md) | `/favorites` | User |
| 09 | [My Car](09-cars.md) | `/cars` | User |
| 10 | [Fuel Journal](10-fuel-journal.md) | `/fuel-journal` | User |
| 11 | [Statistics](11-statistics.md) | `/statistics` | User |

---

## Route coverage

All routes from `apps/mobile/lib/core/router/app_router.dart` are documented:

- `/login` → 01  
- `/home` → 02  
- `/stations/:id` → 03  
- `/stations/:id/update-price` → 04  
- `/profile` → 05  
- `/settings` → 06  
- `/activity` → 07  
- `/favorites` → 08  
- `/cars` → 09  
- `/fuel-journal` → 10  
- `/statistics` → 11  

`MainShell` bottom navigation (Map / Profile) is described in **00-design-system.md**.

---

## Test accounts (local seed)

| Role | Email | Password |
|------|-------|----------|
| User | user@test.com | User123456 |

---

## Related project docs

- [README.md](../../README.md) — run instructions  
- [testing-setup.md](../testing-setup.md) — MapKit key, device testing  
- [API_KEYS_SETUP.md](../API_KEYS_SETUP.md) — credentials
