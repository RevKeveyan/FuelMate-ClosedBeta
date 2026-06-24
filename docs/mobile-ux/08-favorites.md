# Favorites

**Route:** `/favorites`  
**Source:** `apps/mobile/lib/features/favorites/screens/favorites_screen.dart`

---

## Purpose & user goals

- Quick access to saved stations
- Remove from favorites
- Open station detail

---

## Access

Authenticated only. From Profile. Profile tab in bottom nav.

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: Favorites           │
├─────────────────────────────┤
│ Station Name            ♥   │
│ Address                     │
│ ─────────────────────────── │
│ ...                         │
└─────────────────────────────┘
```

Standard `ListTile` per favorite.

---

## Components

| Element | Behavior |
|---------|----------|
| Title | Station `name` |
| Subtitle | Station `address` |
| Tap row | `push /stations/:id` |
| Trailing heart | `DELETE /favorites/stations/:id` |

---

## Data & API

| Call | Endpoint |
|------|----------|
| List | `GET /favorites/stations` |
| Remove | `DELETE /favorites/stations/:stationId` |

Item shape: `station` nested object or flat `stationId`.

---

## User actions

- Open station
- Remove favorite (no confirmation dialog)

---

## States

| State | UI |
|-------|-----|
| **Loading** | Center spinner |
| **Error** | Empty list → shows `noFavorites` |
| **Empty** | `noFavorites` centered |
| **Data** | List |

---

## Icons

| Icon | Use |
|------|-----|
| `favorite` | Trailing remove (red) |

---

## Theme tokens

- Favorite icon: `Colors.red` (candidate for `favorite` token)

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `favorites` | Favorites |
| `noFavorites` | No favorite stations |

---

## Design opportunities

- Swipe-to-delete with undo snackbar
- Station thumbnail / brand logo in row
- Sort by distance or last visited
- Empty state: explore map CTA
- Confirm before remove
- Show last known price per favorite fuel type
