# Map (Home)

**Route:** `/home`  
**Source:** `apps/mobile/lib/features/stations/screens/map_screen.dart`

---

## Purpose & user goals

- Find nearby fuel stations on a map
- Filter by fuel type and brand (GazMap-style)
- Browse station list with ratings, prices, freshness
- See personalized banners (authenticated)
- Open station details or update stale prices

---

## Access

| User | Map & list | Banners | Update price |
|------|------------|---------|--------------|
| Guest | Yes | No | Redirect to login |
| Authenticated | Yes | Yes | Yes |

Bottom nav: **Map** tab selected (index 0).

---

## Layout

```mermaid
flowchart TB
  subgraph mapHome [Map Home Screen]
    appBar["AppBar: Map + list toggle"]
    banners["BannerList optional auth"]
    body["Expanded: map + list panel"]
    chips["Fuel FilterChips row"]
  end
  appBar --> banners --> body --> chips
```

### Wide layout (width ≥ 700px)

```
┌──────────────────────────────────────────────┐
│ AppBar [≡]                              Map  │
├──────────────────────────────────────────────┤
│ [ Banner cards — dismissible ]               │
├───────────────────────┬──────────────────────┤
│                       │ Brand chips          │
│   Yandex Map          │ Station list         │
│   (flex 3)            │ (flex 2, toggle)     │
├───────────────────────┴──────────────────────┤
│ [All] [LPG] [AI-95] [DIESEL] ...             │
└──────────────────────────────────────────────┘
```

### Narrow layout

- Map full width; list **overlay** right 42% width when panel open
- Same fuel chips at bottom

---

## Components

| Zone | Component | Behavior |
|------|-----------|----------|
| AppBar | List toggle | `view_sidebar` / `view_sidebar_outlined`; shows/hides panel |
| Top | `BannerList` | Auth only; dismiss X / swipe |
| Map | `YandexMap` | Placemarks per station; needs MapKit API key |
| Map fallback | Text | `mapkitKeyRequired` when no key |
| List header | `FilterChip` | All brands + active brand chip (deletable) |
| List | `StationListTile` | See below |
| List | `RefreshIndicator` | Reload stations |
| Bottom | `FilterChip` row | From `GET /fuel-types`; **All** clears fuel filter |

### StationListTile

| Row | Content |
|-----|---------|
| 1 | Name + brand chip |
| 2 | Address · distance km |
| 3 | ★ rating · N reviews |
| Trailing | Price (if fuel selected), stale badge, hours ago, edit, info |

| Action | Result |
|--------|--------|
| Tap row | Toggle brand filter (tap same brand → clear) |
| Long press | Navigate `/stations/:id` |
| Info icon | Navigate `/stations/:id` |
| Edit icon | `/stations/:id/update-price` (if stale/missing + fuel selected) |

Brand-selected row: `primaryContainer` @ 35% alpha background.

---

## Data & API

| Data | Endpoint | Query params |
|------|----------|--------------|
| Stations | `GET /stations` | `lat`, `lng`, `radius`, `fuelType?`, `brand?` |
| Fuel types | `GET /fuel-types` | — |
| Home banners | `GET /banners/home` | `lat`, `lng` (auth only) |

### Station list item fields

`id`, `name`, `address`, `latitude`, `longitude`, `distanceM`, `avgRating`, `reviewCount`, `brand`, `prices[]`

### Price object (when fuel selected)

`fuelCode`, `price`, `isStale`, `reportedAt`, `freshUntil`, `trustStatus`

---

## User actions

- Toggle list panel
- Select fuel chip (null = All, hides prices in list)
- Tap station → brand filter
- Pull-to-refresh list
- Dismiss banners
- Navigate to detail / update price

Location: `LocationService.getCurrentOrFallback()` on init.

---

## States

| State | UI |
|-------|-----|
| MapKit checking | Center `CircularProgressIndicator` |
| MapKit missing | Center message; **list still works** |
| Stations loading | Spinner in list if empty |
| Stations error | Error + Retry button |
| No stations | `noStations` centered in list |
| Fuel types loading | Spinner in chip row |
| Banners fail | Silent (no banners) |

---

## Icons

| Icon | Use |
|------|-----|
| `view_sidebar` / `outlined` | List panel toggle |
| `campaign_outlined` | Banner |
| `close` | Dismiss banner |
| `info_outline` | Station detail |
| `edit_outlined` | Update price |

---

## Theme tokens

- Brand filter highlight: `primaryContainer`
- Stale price: `error` on label
- Secondary metadata: `onSurfaceVariant`
- Banner dismiss bg: `errorContainer` 35%

---

## Copy (l10n)

| Key | EN |
|-----|-----|
| `map` | Map |
| `showStationList` / `hideStationList` | Show / Hide station list |
| `allFuels` | All |
| `allBrands` | All brands |
| `reviewsCount` | {count} reviews |
| `noPrice` | No price |
| `stalePrice` | Stale |
| `hoursAgo` | {hours}h ago |
| `noStations` | No stations nearby |
| `error` / `retry` | Error + Retry |
| `mapkitKeyRequired` | MapKit key message |
| `dismissBanner` | Close |
| `updatePrice` | Update Price |
| `stations` | Stations (info tooltip) |

---

## Design opportunities

- Map marker clusters + price on pin when fuel selected
- Floating search / “center on me” button
- Animated panel slide (split vs overlay)
- Empty map state with CTA to widen radius
- Guest CTA to login for banners and price updates
- Fuel chip icons per type (LPG, EV, etc.)
- Skeleton list while loading
- Haptic on brand filter toggle
