# My Car

**Route:** `/cars`  
**Source:** `apps/mobile/lib/features/cars/screens/cars_screen.dart`

---

## Purpose & user goals

- Manage one or more vehicles
- Set which car is active (for journal & statistics)
- Add, edit, delete cars

---

## Access

Authenticated only. From Profile. Profile tab in bottom nav.

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: My Car         [+]  │
├─────────────────────────────┤
│ Toyota Camry                │
│ Active                      │  or "Tap to activate"
│              [✓] [edit] [🗑]│
└─────────────────────────────┘
```

`ListTile` + trailing action icons.

### Add/Edit dialog

| Field | Type |
|-------|------|
| Make | Text |
| Model | Text |
| Year | Number |
| Tank volume | Number |
| Fuel type | Dropdown from API |

Title: "Add car" / "Edit car" (hardcoded EN). Actions: Cancel / Save.

---

## Components

| Action | Icon | API |
|--------|------|-----|
| Add | `add` in AppBar | `POST /cars` |
| Set active | `check_circle_outline` | `POST /cars/:id/set-active` |
| Edit | `edit` | `PATCH /cars/:id` |
| Delete | `delete_outline` | `DELETE /cars/:id` |

Only inactive cars show activate button.

---

## Data & API

| Call | Endpoint |
|------|----------|
| List | `GET /cars` |
| Create | `POST /cars` |
| Update | `PATCH /cars/:id` |
| Set active | `POST /cars/:id/set-active` |
| Delete | `DELETE /cars/:id` |
| Fuel types (form) | `GET /fuel-types` |

Fields: `make`, `model`, `year`, `tankVolume`, `fuelTypeId`, `isActive`.

---

## User actions

- Add car via dialog
- Edit car
- Activate car
- Delete car (no confirm)

---

## States

| State | UI |
|-------|-----|
| **Loading** | Spinner |
| **Error** | Empty → `noCars` |
| **Empty** | `noCars` |
| **List** | Cars with actions |

---

## Icons

| Icon | Use |
|------|-----|
| `add` | AppBar |
| `check_circle_outline` | Activate |
| `edit` | Edit |
| `delete_outline` | Delete |

---

## Theme tokens

- Active car: subtitle text "Active" (no distinct color)
- Consider `primary` badge for active car

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `myCar` | My Car |
| `noCars` | Add a car first |

Dialog labels partially hardcoded EN (Make, Model, Year, etc.).

---

## Design opportunities

- Car card with icon/illustration by body type
- Active car prominent card at top
- Delete confirmation
- Localize dialog strings
- Fuel type icon in list
- Link to statistics for active car
- VIN / plate optional fields
