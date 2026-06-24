# Settings

**Route:** `/settings`  
**Source:** `apps/mobile/lib/features/profile/screens/settings_screen.dart`

---

## Purpose & user goals

- Control which in-app banners appear
- Control push notification categories

---

## Access

Authenticated only. Guest redirected to `/login`.

Opened from Profile. Bottom nav: Profile tab highlighted.

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: Settings            │
├─────────────────────────────┤
│ Banner settings             │  titleMedium
│   Useful banners      [ON]  │
│   Best price banners  [ON]  │
│   Savings banners     [ON]  │
│   Achievement banners [ON]  │
│ ─────────────────────────── │
│ Notification settings       │
│   Price changed       [ON]  │
│   Price confirmed     [ON]  │
│   Price rejected      [ON]  │
│   Achievements        [ON]  │
└─────────────────────────────┘
```

8× `SwitchListTile`. Divider between sections.

---

## Components

| Switch | API key | Default |
|--------|---------|---------|
| Useful banners | `usefulBanners` | true |
| Best price banners | `bestPriceBanners` | true |
| Savings banners | `savingsBanners` | true |
| Achievement banners | `achievementBanners` | true |
| Price changed | `priceChanged` | true |
| Price confirmed | `priceConfirmed` | true |
| Price rejected | `priceRejected` | true |
| Achievements | `achievement` | true |

Toggle → immediate PATCH + local state update.

---

## Data & API

| Call | Endpoint |
|------|----------|
| Load | `GET /users/me` → `bannerSettings`, `notificationSettings` |
| Banner patch | `PATCH /banners/settings` |
| Notification patch | `PATCH /notification-settings` |

---

## User actions

- Flip any switch (instant save, no confirm)

---

## States

| State | UI |
|-------|-----|
| **Loading** | AppBar + center spinner |
| **Load error** | Switches show defaults (all true) |
| **Ready** | Full list |

PATCH errors not surfaced to user.

---

## Icons

None.

---

## Theme tokens

- Section headers: `titleMedium`
- Switches: Material 3 default (primary thumb when on)

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `settings` | Settings |
| `bannerSettings` | Banner settings |
| `usefulBanners` | Useful banners |
| `bestPriceBanners` | Best price banners |
| `savingsBanners` | Savings banners |
| `achievementBanners` | Achievement banners |
| `notificationSettings` | Notification settings |
| `priceChanged` | Price changed |
| `priceConfirmed` | Price confirmed |
| `priceRejected` | Price rejected |
| `achievement` | Achievements |

---

## Design opportunities

- Section cards with icons per category
- Master toggle for all banners / all notifications
- Link to system notification permissions (OS settings)
- Language picker (not implemented)
- Theme toggle light/dark (follows system today)
- Success toast on save failure retry
