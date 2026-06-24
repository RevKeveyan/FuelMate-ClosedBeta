# Statistics

**Route:** `/statistics`  
**Source:** `apps/mobile/lib/features/statistics/screens/statistics_screen.dart`

---

## Purpose & user goals

- View spending and driving stats for **active car**
- Switch period month vs year
- See expenses line chart

---

## Access

Authenticated only. From Profile. Profile tab in bottom nav.

---

## Layout

```
┌─────────────────────────────┐
│ AppBar: Statistics    [⋮]   │  Month / Year menu
├─────────────────────────────┤
│ Total spent      45000 AMD  │
│ Refuel count            12  │
│ Total distance       840 km │
│ Avg consumption   9.50 L/100km│
│ Cost per km        53.57 AMD│
│                             │
│ Expenses chart              │
│ ┌─────────────────────────┐ │
│ │    LineChart 200px      │ │
│ └─────────────────────────┘ │
└─────────────────────────────┘
```

5× `_StatCard` (Card + ListTile). Chart via `fl_chart` `LineChart`.

---

## Components

| Element | Behavior |
|---------|----------|
| Period menu | `PopupMenuButton`: month, year |
| Stat cards | Label + bold value |
| Chart | Expenses over time; minimal axes (hidden) |

Uses first active car from `GET /cars`, else first car.

---

## Data & API

| Call | Endpoint | Params |
|------|----------|--------|
| Cars | `GET /cars` | — |
| Stats | `GET /cars/:carId/statistics` | `period=month\|year` |
| Chart | `GET /cars/:carId/statistics/chart` | `type=expenses` |

### Stats fields

`totalSpent`, `refuelCount`, `totalDistance`, `avgConsumption`, `avgCostPerKm`

### Chart points

`{ value: number }` per index on X axis

---

## User actions

- Change period → reload stats + chart
- Scroll cards + chart

---

## States

| State | UI |
|-------|-----|
| **Loading** | Spinner (init + period change) |
| **No cars** | `noCars` |
| **Stats null** | `noCars` (error masked) |
| **Empty chart** | `noEntries` in chart area |
| **Success** | Cards + chart |

---

## Icons

None in UI (PopupMenu text only).

---

## Theme tokens

- Chart line: default `LineChart` primary blue — **should use `primary`**
- Stat values: bold default text
- Section title: `titleMedium`

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `statistics` | Statistics |
| `totalSpent` | Total spent |
| `refuelCount` | Refuel count |
| `totalDistance` | Total distance |
| `avgConsumption` | Avg consumption |
| `costPerKm` | Cost per km |
| `expensesChart` | Expenses chart |
| `noCars` | Add a car first |
| `noEntries` | No fuel entries yet |

Period menu: "Month" / "Year" hardcoded EN.

---

## Design opportunities

- Car selector if multiple vehicles
- Chart axes labels, tooltips on touch
- Bar chart alternative
- Comparison vs previous period
- Export / share summary
- Color-coded stat cards with icons
- Skeleton loading for cards
- Localize period picker
