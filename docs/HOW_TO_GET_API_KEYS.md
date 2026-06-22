# How to Get API Keys (Registration Guide)

This guide covers **only** how to register on external services and obtain credentials. It does not explain how to configure FuelMate.

After you have your keys, see [API_KEYS_SETUP.md](API_KEYS_SETUP.md) for where to put them in the project.

For local development, **you do not need any of the services below**. Docker and seed test accounts are enough to run the API, admin panel, and most mobile flows. Register only when you need maps, social login, push notifications, or production file storage.

---

## What you do not need to register for

These are handled locally — no external website signup:

| Item | Notes |
|------|-------|
| PostgreSQL + PostGIS | Runs in Docker |
| Redis | Runs in Docker |
| MinIO (local) | Runs in Docker with default credentials |
| JWT secret | You generate a random string yourself |
| Admin / mobile API URL | Localhost addresses, not third-party keys |

---

## Overview

| Service | Portal | What you copy | Paid account? | Needed for local dev? |
|---------|--------|---------------|---------------|------------------------|
| Yandex MapKit | https://developer.tech.yandex.ru/ | MapKit Mobile SDK API key | Free tier available | Optional (map tiles) |
| Google Sign-In | https://console.cloud.google.com/ | OAuth 2.0 Client IDs (Web + Android) | Free | Optional |
| Apple Sign In | https://developer.apple.com/ | App ID + Services ID | Yes ($99/year) | Optional |
| Firebase FCM | https://console.firebase.google.com/ | Server key or service account JSON | Free tier available | Optional |
| AWS S3 | https://aws.amazon.com/ | Access Key ID + Secret Access Key | Pay per use | No (production only) |

**App package name** (use when a portal asks to restrict the key): `com.fuelmate.fuelmate_mobile`

---

## 1. Yandex MapKit Mobile SDK

Used for the map screen in the mobile app.

### Register

1. Open https://developer.tech.yandex.ru/
2. Sign in with an existing Yandex account, or click **Register** and create one (email or phone).

### Get the API key

1. After login, go to **Services** (or **My services**).
2. Find **MapKit Mobile SDK** and open it. If it is not enabled, click **Connect** or **Enable**.
3. Open the **API keys** section.
4. Click **Create API key** (or **Get key**).
5. Enter a name for the key (e.g. `FuelMate Android dev`).
6. Under restrictions, set the Android package name: `com.fuelmate.fuelmate_mobile`
7. When iOS is added later, also restrict to your iOS bundle identifier.
8. Confirm and create the key.
9. **Copy the API key** from the key list. Store it securely — some portals show the full key only once.

### What to save

- **MapKit API key** — a long alphanumeric string.

### Notes

- Usage limits and pricing follow [Yandex MapKit terms](https://yandex.com/dev/maps/mapkit/).
- The app builds without a key; map tiles require a valid key.

---

## 2. Google Sign-In (OAuth)

Used for Google login on the API (mobile UI not wired yet).

### Register

1. Open https://console.cloud.google.com/
2. Sign in with your Google account.
3. Accept the terms if prompted.

### Create a project

1. Click the project dropdown at the top (next to "Google Cloud").
2. Click **New Project**.
3. Enter a name (e.g. `FuelMate`) and click **Create**.
4. Wait until the project is created, then select it from the dropdown.

### Configure OAuth consent screen

1. In the left menu: **APIs & Services** → **OAuth consent screen**.
2. Choose **External** (unless you use Google Workspace internal apps only).
3. Click **Create**.
4. Fill in **App name**, **User support email**, and **Developer contact email**.
5. Click **Save and Continue**.
6. On **Scopes**, click **Add or remove scopes** and include: `email`, `profile`, `openid`. Save.
7. On **Test users**, add your Google email if the app is in **Testing** mode. Save.
8. Review and return to the dashboard.

### Create OAuth credentials — Web client (for API)

1. **APIs & Services** → **Credentials**.
2. Click **+ Create credentials** → **OAuth client ID**.
3. Application type: **Web application**.
4. Name: e.g. `FuelMate API`.
5. Click **Create**.
6. **Copy the Client ID** (format: `123456789-xxxx.apps.googleusercontent.com`). You do not need the Client Secret for ID token verification on the backend.

### Create OAuth credentials — Android client (for future mobile)

1. **Credentials** → **+ Create credentials** → **OAuth client ID**.
2. Application type: **Android**.
3. Name: e.g. `FuelMate Android`.
4. Package name: `com.fuelmate.fuelmate_mobile`
5. **SHA-1 certificate fingerprint**: obtain from your machine:
   - Open a terminal in the Android project folder.
   - Run `gradlew signingReport` (Windows: `gradlew.bat signingReport`).
   - Under `Variant: debug`, copy the **SHA-1** value.
6. Click **Create**.
7. **Copy the Android Client ID** if shown.

### What to save

- **Web Client ID** — for backend Google token verification.
- **Android Client ID** — for future mobile Google Sign-In.

---

## 3. Apple Sign In

Used for Apple login on the API (mobile UI not wired yet).

### Register

1. You need an [Apple Developer Program](https://developer.apple.com/programs/) membership ($99/year).
2. Enroll at https://developer.apple.com/programs/enroll/
3. Sign in at https://developer.apple.com/account/ with your Apple ID.

### Enable Sign in with Apple on App ID

1. Go to **Certificates, Identifiers & Profiles**.
2. Click **Identifiers** in the sidebar.
3. Click **+** to add a new identifier.
4. Select **App IDs** → **Continue**.
5. Select **App** → **Continue**.
6. Description: e.g. `FuelMate`.
7. Bundle ID: **Explicit** → `com.fuelmate.fuelmate_mobile` (or your chosen bundle ID).
8. Under **Capabilities**, check **Sign in with Apple**.
9. Click **Continue** → **Register**.

If the App ID already exists, open it and enable **Sign in with Apple**, then save.

### Create a Services ID (for backend / web flow)

1. **Identifiers** → **+**.
2. Select **Services IDs** → **Continue**.
3. Description: e.g. `FuelMate Sign In`.
4. Identifier: e.g. `com.fuelmate.fuelmate.signin` (this is often your **Client ID** for the API).
5. Click **Continue** → **Register**.
6. Open the new Services ID → enable **Sign in with Apple** → **Configure**.
7. Select your App ID as the primary App ID.
8. Add **Domains and Return URLs** if you use a web redirect flow.
9. Save.

### What to save

- **Services ID** (e.g. `com.fuelmate.fuelmate.signin`) — commonly used as Apple Client ID on the backend.
- Or your **bundle ID**, depending on your Sign in with Apple configuration.

### Notes

- Full production token verification requires additional Apple keys (private key, Key ID, Team ID). That is beyond basic credential acquisition and is required before production launch.

---

## 4. Firebase Cloud Messaging (push notifications)

Used to send push notifications from the API to mobile devices.

### Register

1. Open https://console.firebase.google.com/
2. Sign in with your Google account.

### Create a project

1. Click **Add project** (or **Create a project**).
2. Enter a project name (e.g. `FuelMate`).
3. Optionally disable Google Analytics for a minimal setup.
4. Click **Create project** and wait until it is ready.

### Register the Android app

1. On the project overview, click the **Android** icon (**Add app**).
2. Android package name: `com.fuelmate.fuelmate_mobile`
3. App nickname: optional (e.g. `FuelMate Android`).
4. Click **Register app**.
5. Download **google-services.json** — keep this file; Firebase uses it to link the app to the project. (Project setup doc explains where to place it.)
6. Click through the remaining wizard steps (**Next** → **Continue to console**).

### Get the server key (Legacy API)

1. Click the **gear icon** next to **Project overview** → **Project settings**.
2. Open the **Cloud Messaging** tab.
3. If **Cloud Messaging API (Legacy)** is enabled, copy the **Server key**.

**Important:** New Firebase projects often have the Legacy API disabled. If you do not see a Server key, use HTTP v1 (below).

### Get credentials for HTTP v1 (recommended for new projects)

1. **Project settings** → **Service accounts** tab.
2. Click **Generate new private key**.
3. Confirm → download the **JSON file** (service account key).
4. Store this file securely; it grants access to send messages via FCM HTTP v1.

### What to save

- **Server key** (Legacy), **or**
- **Service account JSON file** (HTTP v1).

---

## 5. AWS S3 (production file storage, optional)

Used only if you deploy file storage to AWS instead of local MinIO. Any S3-compatible provider (Cloudflare R2, hosted MinIO, etc.) follows the same pattern: create a bucket and generate access/secret keys in that provider's console.

### Register

1. Open https://aws.amazon.com/
2. Click **Create an AWS Account** and complete registration (credit card may be required).

### Create access keys

1. Sign in to the [AWS Management Console](https://console.aws.amazon.com/).
2. Open **IAM** (search "IAM" in the top bar).
3. In the sidebar: **Users** → **Create user**.
4. User name: e.g. `fuelmate-s3`.
5. Click **Next**.
6. **Attach policies directly** → select a policy that allows S3 access (e.g. create a custom policy scoped to one bucket, or use `AmazonS3FullAccess` only for testing).
7. Create the user.
8. Open the user → **Security credentials** tab.
9. Scroll to **Access keys** → **Create access key**.
10. Choose use case (e.g. **Application running outside AWS**) → confirm.
11. **Copy the Access key ID and Secret access key**. The secret is shown only once.

### Create a bucket (in S3 console)

1. Open **S3** in the AWS Console.
2. **Create bucket** → choose a unique name (e.g. `fuelmate-uploads-prod`) and region.
3. Note the bucket name and region for later configuration.

### What to save

- **Access Key ID**
- **Secret Access Key**
- **Bucket name** and **region/endpoint**

### Other S3-compatible providers

- **Cloudflare R2**: Dashboard → R2 → Create bucket → **Manage R2 API tokens** → Create API token.
- **Hosted MinIO**: Provider dashboard → create bucket → generate access key and secret key.

---

## Security checklist

- Never commit API keys, server keys, or service account JSON files to git.
- Use separate credentials for development, staging, and production.
- Restrict keys by package name, bundle ID, or IP where the provider allows it.
- Rotate keys if they are exposed.
- For Apple and Google, keep test users on the OAuth consent screen while the app is in testing mode.

---

## Next step

See [API_KEYS_SETUP.md](API_KEYS_SETUP.md) to configure credentials inside the FuelMate repository.
