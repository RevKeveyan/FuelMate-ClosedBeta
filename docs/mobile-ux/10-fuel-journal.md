# Fuel Journal

**Route:** `/fuel-journal`  
**Source:** `apps/mobile/lib/features/fuel_journal/screens/fuel_journal_screen.dart`

---

## Purpose & user goals

- Log refueling events
- Track quantity, cost, odometer, consumption
- Delete incorrect entries

---

## Access

Authenticated only. From Profile. Profile tab in bottom nav.

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: Fuel Journal   [+]  │
├─────────────────────────────┤
│ 40.0 L — 20000 AMD      🗑  │
│ Odometer: 120420 | 9.5 L/100km│
│ ─────────────────────────── │
└─────────────────────────────┘
```

### Add entry dialog

| Field | Notes |
|-------|--------|
| Car | Read-only active car label |
| Fuel type | Dropdown |
| Odometer | Integer |
| Quantity | Liters |
| Price per unit | AMD |
| Total amount | AMD |

Requires at least one car; else SnackBar `noCars`.

---

## Components

| Action | Behavior |
|--------|----------|
| Add | `+` → dialog → `POST /fuel-entries` |
| Delete | Per-row `delete_outline` |

`filledAt` set to current UTC ISO time on create.

---

## Data & API

| Call | Endpoint |
|------|----------|
| List | `GET /fuel-entries` |
| Create | `POST /fuel-entries` |
| Delete | `DELETE /fuel-entries/:id` |
| Cars (form) | `GET /cars` |
| Fuel types | `GET /fuel-types` |

Entry fields shown: `quantity`, `totalAmount`, `odometer`, `consumptionPer100`.

---

## User actions

- Add entry (blocked without car)
- Delete entry
- Scroll list

---

## States

| State | UI |
|-------|-----|
| **Loading** | Spinner |
| **Error** | Empty list |
| **Empty** | `noEntries` |
| **No car on add** | SnackBar `noCars` |

---

## Icons

| Icon | Use |
|------|-----|
| `add` | AppBar |
| `delete_outline` | Row delete |

---

## Theme tokens

- Standard list on `surface`
- SnackBar for errors

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `fuelJournal` | Fuel Journal |
| `noEntries` | No fuel entries yet |
| `noCars` | Add a car first |

Dialog title "Add fuel entry" hardcoded EN.

---

## Design opportunities

- Date picker for `filledAt` (currently auto now)
- Edit existing entry
- Group by month
- Summary header (total spent this month)
- Fuel station link optional field
- Receipt photo attach
- FAB instead of AppBar add
- Consumption trend indicator (↑↓)
