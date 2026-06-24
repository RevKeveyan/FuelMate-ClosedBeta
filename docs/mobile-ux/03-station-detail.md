# Station Detail

**Route:** `/stations/:id`  
**Source:** `apps/mobile/lib/features/stations/screens/station_detail_screen.dart`

---

## Purpose & user goals

- View station name, address, aggregate rating
- See current prices per fuel type with trust status
- Confirm someone else's price (crowdsourced trust)
- Update price, add review, toggle favorite

---

## Access

| User | View | Favorite | Confirm price | Update / Review |
|------|------|----------|---------------|-----------------|
| Guest | Yes | No | No | No |
| Authenticated | Yes | Yes | Yes | Yes |

Reached from map list (info/long-press) or favorites. Bottom nav: Map tab unless opened from Profile flow.

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: Station name  [♥]   │
├─────────────────────────────┤
│ Address                     │
│ ★ 4.2 (12)                  │
│                             │
│ Prices                      │
│ ┌─ AI-95 ─── 475 AMD ─────┐ │
│ │ status | trust    [Confirm]│
│ └──────────────────────────┘│
│ [ Update Price    Filled  ] │
│ [ Add Review      Outlined] │
│                             │
│ Reviews                     │
│ ┌─ User ─────────── 4/5 ──┐ │
│ │ review text              │
│ └──────────────────────────┘│
└─────────────────────────────┘
```

Padding: 16px. Scrollable `ListView`.

---

## Components

| Component | Behavior |
|-----------|----------|
| Favorite `IconButton` | Auth only; red when active |
| Price `ListTile` | fuel code, status, trustStatus, AMD price |
| Confirm `TextButton` | Per price row; auth only |
| Update Price `FilledButton` | Push update-price screen |
| Add Review `OutlinedButton` | Opens review dialog |
| Review `ListTile` | displayName, text, overall/5 |

### Review dialog

- 6 dropdowns (1–5): quality, service, speed, cleanliness, price, overall
- Comment field (optional)
- Cancel / Submit (hardcoded EN labels in dialog)

---

## Data & API

| Call | Endpoint |
|------|----------|
| Load station | `GET /stations/:id` |
| Favorites check | `GET /favorites/stations` |
| Toggle favorite | `POST` / `DELETE /favorites/stations/:id` |
| Confirm price | `POST /prices/:priceId/confirm` |
| Submit review | `POST /stations/:id/reviews` |

### Station response highlights

`name`, `address`, `avgRating`, `reviewCount`, `currentPrices[]`, `reviews[]`, `brand`, `fuels`

### Price row

`id`, `fuelType.code`, `price`, `status`, `trustStatus`, `reportedAt`, `confirmationsCount`

---

## User actions

- Toggle favorite
- Confirm price (not own price — server enforced)
- Update price → returns and reloads if success
- Add review via dialog
- Scroll reviews

SnackBar on confirm: `priceConfirmedMsg`.

---

## States

| State | UI |
|-------|-----|
| **Loading** | AppBar + center spinner |
| **Error** | AppBar + `error` text |
| **Empty reviews** | `noReviews` |
| **No prices** | Prices section empty (no dedicated empty copy) |

---

## Icons

| Icon | Use |
|------|-----|
| `favorite` / `favorite_border` | AppBar favorite |
| `star` | Rating (amber, size 20) |

---

## Theme tokens

- Section titles: `titleMedium`
- Address: `bodyLarge`
- Favorite active: `Colors.red` (not theme token)
- Star: `Colors.amber`

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `prices` | Prices |
| `reviews` | Reviews |
| `confirmPrice` | Confirm Price |
| `updatePrice` | Update Price |
| `addReview` | Add review |
| `noReviews` | No reviews yet |
| `priceConfirmedMsg` | Price confirmed |
| `error` | Something went wrong |
| `buildRoute` | Build Route (**in l10n, not wired in UI**) |

---

## Design opportunities

- Hero header with brand logo, open hours, fuels available chips
- Map preview / directions (`buildRoute` integration)
- Price trust badges (verified, pending, stale) with color system
- Review dialog: star pickers instead of dropdowns; localized dimension labels
- Photo upload on price update entry point
- Share station deep link
- Sticky bottom bar: Favorite | Route | Update price
