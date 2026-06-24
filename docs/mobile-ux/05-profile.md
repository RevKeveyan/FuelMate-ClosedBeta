# Profile

**Route:** `/profile`  
**Source:** `apps/mobile/lib/features/profile/screens/profile_screen.dart`

---

## Purpose & user goals

- Hub for account features (journal, cars, stats, etc.)
- Guest: prompt to log in
- View profile banners (achievements, trust)

---

## Access

| User | Content |
|------|---------|
| Guest | Guest label + Login tile |
| Authenticated | Full menu + banners |

Bottom nav: **Profile** tab selected (index 1).

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: Profile             │
├─────────────────────────────┤
│ [ Profile banners optional ]│
├─────────────────────────────┤
│ GUEST:                      │
│   Guest mode                │
│   → Login                   │
│                             │
│ USER:                       │
│   Fuel Journal              │
│   My Car                    │
│   Statistics                │
│   Activity Center           │
│   Favorites                 │
│   Settings                  │
│   Logout                    │
└─────────────────────────────┘
```

`ListView` of `ListTile` items. Banners padded 12px.

---

## Components

| Tile | Route / action |
|------|----------------|
| Fuel Journal | `/fuel-journal` |
| My Car | `/cars` |
| Statistics | `/statistics` |
| Activity Center | `/activity` |
| Favorites | `/favorites` |
| Settings | `/settings` |
| Login (guest) | `/login` |
| Logout | `auth.logout()` → `/login` |

`BannerList` with dismiss (session only).

---

## Data & API

| Call | Endpoint | When |
|------|----------|------|
| Profile banners | `GET /banners/profile` | Authenticated |
| Logout | `POST /auth/logout` | Logout |

Banner types: achievements, trust score messaging.

---

## User actions

- Navigate to sub-screens
- Dismiss banners
- Logout
- Guest → login

---

## States

| State | UI |
|-------|-----|
| Banners loading | No indicator (empty until loaded) |
| Banners error | Silent |
| Guest | 2 tiles + divider |
| User | Menu list |

---

## Icons

| Icon | Use |
|------|-----|
| `person_outline` | Guest mode trailing |
| `login` | Login tile leading |

---

## Theme tokens

- Standard list tiles on `surface`
- Banner dismiss: see design system

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `profile` | Profile |
| `guestMode` | Continue as Guest |
| `login` | Login |
| `fuelJournal` | Fuel Journal |
| `myCar` | My Car |
| `statistics` | Statistics |
| `activityCenter` | Activity Center |
| `favorites` | Favorites |
| `settings` | Settings |
| `logout` | Logout |
| `dismissBanner` | Close |

---

## Design opportunities

- User avatar + display name + trust score header
- Quick stats row (refuels, savings) above menu
- Grouped menu sections (Driving, Account, Preferences)
- Logout as destructive text at bottom
- Show app version in footer
- Localized achievement banner titles (currently `titleEn` from API)
