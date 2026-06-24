# Activity Center

**Route:** `/activity`  
**Source:** `apps/mobile/lib/features/profile/screens/activity_screen.dart`

---

## Purpose & user goals

- View trust score and contribution stats
- See recently unlocked achievements

---

## Access

Authenticated only. From Profile menu. Profile tab in bottom nav.

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: Activity Center     │
├─────────────────────────────┤
│ ┌ Trust score          85 ┐ │
│ ┌ Price updates        12 ┐ │
│ ┌ Fuel entries          7 ┐ │
│ ┌ Reviews               3 ┐ │
│ ┌ 🏆 Achievement title  ┐ │
│ │   description         │ │
│ └───────────────────────┘ │
└─────────────────────────────┘
```

Cards with `ListTile`. Padding 16px.

---

## Components

| Card | Data path |
|------|-----------|
| Trust score | `trustScore` |
| Price updates | `stats.priceUpdates` |
| Fuel entries | `stats.fuelEntries` |
| Reviews | `stats.reviews` |
| Achievement | `recentAchievements[]` → `achievement.titleEn`, `descriptionEn` |

Read-only — no taps except scroll.

---

## Data & API

| Call | Endpoint |
|------|----------|
| Load | `GET /activity/center` |

---

## User actions

- Scroll only

---

## States

| State | UI |
|-------|-----|
| **Loading** | `_data == null` → infinite spinner |
| **Error** | Same as loading (no error UI) |
| **Empty achievements** | Only stat cards shown |
| **Success** | Stats + achievement cards |

---

## Icons

| Icon | Use |
|------|-----|
| `emoji_events` | Achievement leading |

---

## Theme tokens

- Cards on `surface`
- Consider `primaryContainer` for trust score highlight

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `activityCenter` | Activity Center |
| `trustScore` | Trust score |
| `priceUpdates` | Price updates |
| `fuelEntries` | Fuel entries |
| `reviews` | Reviews |

Achievement text from API (`titleEn` / `descriptionEn`) — not from l10n.

---

## Design opportunities

- Trust score gauge / progress ring
- Gamification: levels, next achievement hint
- Tap achievement → detail modal
- Error + retry state
- Localized achievement titles (hy/ru from API)
- Timeline of recent contributions
- Empty achievements illustration
