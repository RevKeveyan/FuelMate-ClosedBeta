# CarSpace Mobile — Design System

Handoff reference for UI/UX. Source: `apps/mobile/lib/core/theme/`, `app_router.dart`, `l10n/*.arb`.

---

## Brand & color kit

### App name

**CarSpace** (display). Package: `carspace_mobile`, bundle ID: `com.carspace.mobile`.

### Core tokens (light / dark)

| Token | Light | Dark |
|-------|-------|------|
| app | `#F4F6F2` | `#0C1421` |
| ink | `#15244C` | `#E8EEF5` |
| primary | `#1B7F5C` | `#34BE86` |
| accent | `#1F6FB5` | `#54A8E2` |
| stale | `#C2410C` | `#F0824A` |
| fav | `#D8453A` | `#F0726A` |

Full palette: `lib/core/theme/carspace_colors.dart`.

### Typography

- **Manrope** — UI text
- **Space Grotesk** — prices, keypad
- **Material Symbols Rounded** — icons (`material_symbols_icons`)

---

## Navigation shell

Bottom **CsBottomNav** (2 tabs) — shown on `/profile` and `/favorites` only:

| Tab | Icon | Route |
|-----|------|-------|
| Map | `map` | `/home` |
| Profile | `person` | `/profile` |

Stack routes: `/login`, `/stations/:id`, `/settings`, `/activity`, etc.

---

## Screens (CarSpace redesign)

8 pixel-perfect screens from `docs/mobile-ux/pages/`:

1. Map Home — `/home`
2. Login — `/login`
3. Station Detail — `/stations/:id`
4. Update Price — `/stations/:id/update-price`
5. Profile — `/profile`
6. Settings — `/settings`
7. Activity — `/activity`
8. Favorites — `/favorites`

Secondary screens (Fuel Journal, Cars, Statistics) use the same design system without separate HTML mocks.

### Semantic roles (use these in designs)

| Role | Design intent |
|------|----------------|
| `primary` | Main CTAs (FilledButton), active chips, key accents |
| `onPrimary` | Text/icons on primary buttons |
| `primaryContainer` | Selected list rows (brand filter highlight), soft highlights |
| `onPrimaryContainer` | Text on primaryContainer |
| `surface` | Cards, sheets, list backgrounds |
| `onSurface` | Primary body text |
| `onSurfaceVariant` | Secondary text (address, metadata) |
| `error` | Validation errors, stale price labels |
| `errorContainer` | Banner dismiss swipe background (35% alpha) |
| `onErrorContainer` | Dismiss icon on banner swipe |

### Hardcoded colors in app (candidates for tokenization)

| Color | Where | Suggestion |
|-------|--------|------------|
| `Colors.red` | Favorite icon (active) | Use `colorScheme.error` or dedicated `favorite` token |
| `Colors.amber` | Star rating icon | Use `colorScheme.tertiary` or `rating` token |

### Light / dark

- `AppTheme.light` — default
- `AppTheme.dark` — system-driven via `MaterialApp.darkTheme`
- AppBar: centered title (`centerTitle: true`)
- No custom typography scale — **Material 3 defaults** (`headlineLarge`, `titleMedium`, `bodyLarge`, `labelSmall`, etc.)

### Recommended typography scale for redesign

| Style | Suggested use |
|-------|----------------|
| Display / H1 | App title on login |
| Title Large | AppBar titles |
| Title Medium | Section headers (Prices, Reviews, Statistics) |
| Title Small | Station name in list |
| Body Large | Address |
| Body Small | Distance, review count |
| Label Small | Stale badge, hours ago |

### Spacing rhythm (current)

- Screen padding: **16–24px**
- Section gap: **8–16px**
- List item bottom margin (banners): **8px**
- Card internal padding: Material defaults

---

## Navigation shell

Bottom **NavigationBar** (2 tabs) — `MainShell` in `app_router.dart`:

| Tab | Icon | Label | Route |
|-----|------|-------|-------|
| 0 | `Icons.map` | Map | `/home` |
| 1 | `Icons.person` | Profile | `/profile` |

Profile tab stays selected for: `/profile`, `/fuel-journal`, `/activity`, `/settings`, `/favorites`, `/cars`, `/statistics`.

Stack routes (no tab change): `/stations/:id`, `/stations/:id/update-price`, `/login`.

```mermaid
flowchart TB
  login["/login"]
  shell[MainShell]
  home["/home Map"]
  profile["/profile"]
  sub["Sub-screens push stack"]
  login -->|auth or guest| shell
  shell --> home
  shell --> profile
  profile --> sub
  home --> sub
```

---

## Icon inventory

Material Icons in use. Consider a cohesive custom icon set for redesign.

| Icon | Context |
|------|---------|
| `map` | Bottom nav — Map |
| `person` | Bottom nav — Profile |
| `view_sidebar` / `view_sidebar_outlined` | Toggle station list panel |
| `campaign_outlined` | Banner leading icon |
| `close` | Dismiss banner (button + swipe background) |
| `favorite` / `favorite_border` | Station detail favorite; favorites list remove |
| `star` | Rating display (amber) |
| `info_outline` | Open station detail from list |
| `edit_outlined` | Update price CTA in list |
| `login` | Google sign-in button |
| `person_outline` | Guest mode on profile |
| `add` | Add car / add fuel entry |
| `edit` | Edit car |
| `delete_outline` | Delete car / fuel entry |
| `check_circle_outline` | Set active car |
| `emoji_events` | Achievement cards |

---

## Localization

| Locale | Code | Market |
|--------|------|--------|
| English | `en` | Default handoff |
| Russian | `ru` | |
| Armenian | `hy` | Primary market (Armenia) |

### Regional formats

| Field | Format |
|-------|--------|
| Currency | AMD (integer display common) |
| Distance | km (1 decimal in list) |
| Fuel volume | L (liter), m³ (methane/CNG), kWh (EV) |
| Consumption | L/100km |
| Price freshness | Relative hours (`{hours}h ago`) or **Stale** badge |

---

## Auth modes

| Mode | Map | Station detail | Banners | Protected screens |
|------|-----|----------------|---------|-------------------|
| **Guest** | Yes | View only | No | Redirect to `/login` |
| **Authenticated** | Yes | Full actions | Yes | Yes |

Protected routes: `/fuel-journal`, `/cars`, `/statistics`, `/activity`, `/favorites`, `/settings`, `/stations/:id/update-price`.

---

## Price trust UX (API policy)

Prices on map list include trust metadata from `GET /stations`:

| `trustStatus` | UI |
|---------------|-----|
| `fresh` | Show price + `{hours}h ago` |
| `stale` | Show price + **Stale** label (`error` color) |
| missing | **No price** + update icon if fuel selected |

Freshness window: **8 hours**. Users submit updates when stale/missing; duplicate submit blocked server-side if fresh.

---

## Shared components

### BannerList

- Session dismiss: X button, horizontal swipe, swipe up
- Used on: Map (home), Profile

### StationListTile

- Brand badge chip, rating, review count, conditional price
- Tap → toggle brand filter; long-press → detail; info icon → detail; edit → update price

---

## Design opportunities (global)

- Define explicit **favorite** and **rating** colors instead of raw red/amber
- Empty states: illustration + primary action (currently text-only)
- Loading: skeleton placeholders on map list and statistics
- Motion: panel slide for station list; banner dismiss animation polish
- Haptics on dismiss, favorite toggle, chip selection
- Map markers: price labels when fuel type selected (future)
- `buildRoute` exists in l10n but **not wired** on station detail — design placeholder OK

---

## Screen index

| Doc | Route |
|-----|-------|
| [01-login.md](01-login.md) | `/login` |
| [02-map-home.md](02-map-home.md) | `/home` |
| [03-station-detail.md](03-station-detail.md) | `/stations/:id` |
| [04-update-price.md](04-update-price.md) | `/stations/:id/update-price` |
| [05-profile.md](05-profile.md) | `/profile` |
| [06-settings.md](06-settings.md) | `/settings` |
| [07-activity.md](07-activity.md) | `/activity` |
| [08-favorites.md](08-favorites.md) | `/favorites` |
| [09-cars.md](09-cars.md) | `/cars` |
| [10-fuel-journal.md](10-fuel-journal.md) | `/fuel-journal` |
| [11-statistics.md](11-statistics.md) | `/statistics` |
