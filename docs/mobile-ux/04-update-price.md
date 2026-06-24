# Update Price

**Route:** `/stations/:id/update-price`  
**Source:** `apps/mobile/lib/features/stations/screens/update_price_screen.dart`

---

## Purpose & user goals

- Submit a new fuel price for a station
- Optional comment for moderators/context

---

## Access

| User | Access |
|------|--------|
| Guest | Redirect to `/login` |
| Authenticated | Full form |

Opened from station detail or map list edit icon. Pops with `true` on success.

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: Update Price        │
├─────────────────────────────┤
│ Fuel type    [dropdown ▼]   │
│ Price (AMD)  [___________]  │
│ Comment      [___________]  │
│              [___________]  │
│ (error text)                │
│ [ Submit          Filled  ] │
└─────────────────────────────┘
```

Padding: 16px.

---

## Components

| Field | Type | Validation |
|-------|------|------------|
| Fuel type | `DropdownButtonFormField` | Required; from API |
| Price | `TextField` numeric | > 0 |
| Comment | `TextField` 2 lines | Optional |
| Submit | `FilledButton` | Disabled while submitting |

Default fuel: first item in list.

---

## Data & API

| Call | Endpoint |
|------|----------|
| Fuel types | `GET /fuel-types` |
| Submit | `POST /stations/:stationId/prices` |

Body: `fuelTypeId`, `price`, `comment?`

Server rules: blocked if fresh price exists (`409 price_recently_updated`); trust engine may publish or pending review.

---

## User actions

- Select fuel type
- Enter price and comment
- Submit → pop back on success

---

## States

| State | UI |
|-------|-----|
| Fuel types loading | Center spinner |
| Fuel types error | `error` centered |
| Submitting | Small spinner in button |
| Validation error | `Invalid input` (hardcoded EN) |
| API error | Exception string in `error` color |

---

## Icons

None.

---

## Theme tokens

- Error text: `colorScheme.error`
- Submit: `FilledButton` (primary)

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `updatePrice` | Update Price |
| `fuelType` | Fuel type |
| `priceAmd` | Price (AMD) |
| `comment` | Comment |
| `submit` | Submit |
| `error` | Something went wrong |

---

## Design opportunities

- Show current price + stale indicator for selected fuel
- Camera / photo attach (`photoUrl` supported by API)
- "Correct outdated price" toggle (`correctOutdated` API field)
- Friendly 409 message with retry countdown (`retryAfter`)
- Large numeric keypad for price entry
- Station name in AppBar subtitle
