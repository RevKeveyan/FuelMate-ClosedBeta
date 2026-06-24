# Login

**Route:** `/login`  
**Source:** `apps/mobile/lib/features/auth/screens/login_screen.dart`

---

## Purpose & user goals

- Sign in with email/password
- Register a new account
- Sign in with Google (when configured)
- Continue as guest without account

---

## Access

| User | Access |
|------|--------|
| Unauthenticated | Entry screen |
| Authenticated / Guest | Redirected to `/home` on app start |

No AppBar. Full-screen form inside `SafeArea`.

---

## Layout

```
┌─────────────────────────────┐
│         (48px top)          │
│         FuelMate            │  headlineLarge, centered
│         (48px gap)          │
│  [ Email field            ] │
│  [ Password field         ] │
│  (error text if any)        │  colorScheme.error
│  [ Login        Filled    ] │
│  [ Register     Outlined  ] │
│  [ Google       Outlined  ] │  optional
│  [ Continue as Guest Text ] │
└─────────────────────────────┘
```

Padding: 24px all sides.

---

## Components

| Component | Behavior |
|-----------|----------|
| Email `TextField` | `keyboardType: emailAddress` |
| Password `TextField` | `obscureText: true` |
| Login `FilledButton` | `POST /auth/login` |
| Register `OutlinedButton` | `POST /auth/register` |
| Google `OutlinedButton.icon` | Shown if `AuthConfig.googleSignInEnabled` |
| Guest `TextButton` | Sets guest mode, `go('/home')` |

---

## API

| Action | Endpoint |
|--------|----------|
| Login | `POST /auth/login` |
| Register | `POST /auth/register` |
| Google | `POST /auth/google` |

---

## User actions

- Submit login / register
- Tap Google (if visible)
- Tap guest → map without auth

---

## States

| State | UI |
|-------|-----|
| **Loading** | Buttons disabled; Login shows `CircularProgressIndicator` |
| **Error** | Red text below fields (`_error` exception message) |
| **Default** | All fields enabled |

---

## Icons

| Icon | Use |
|------|-----|
| `Icons.login` | Google button leading |

---

## Theme tokens

- Title: `textTheme.headlineLarge`
- Error: `colorScheme.error`
- Primary CTA: `FilledButton` (primary)

---

## Copy (l10n)

| Key | EN | RU | HY |
|-----|----|----|-----|
| `appTitle` | FuelMate | FuelMate | FuelMate |
| `email` | Email | Email | Email |
| `password` | Password | Пароль | Գաղտնաբառ |
| `login` | Login | Вход | Մուտք |
| `register` | Register | Регистрация | Գրանցում |
| `signInWithGoogle` | Sign in with Google | Войти через Google | Մուտք Google-ով |
| `guestMode` | Continue as Guest | Продолжить как гость | Շարունակել որպես հյուր |

---

## Design opportunities

- Brand logo above title
- Password visibility toggle
- Forgot password flow (not implemented)
- Social proof / value props for Armenia fuel app
- Separate loading state on Register vs Login
- Form validation inline (not only on submit)
