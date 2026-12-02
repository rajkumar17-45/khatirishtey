# Khati Rishtey

A parent-only matrimonial Flutter application. The foundation intentionally excludes chat and includes discovery, interests, notifications and family/profile management.

## Run

```sh
flutter pub get
flutter run
```

Provide the configured backend URL and approved fee through `API_BASE_URL` and
`REGISTRATION_FEE_PAISE`. Neither has a default. API requests and payment fail
closed until configured. No example host or fee is listed because neither is
available in this project.

Static sample data is opt-in for local UI development:

```sh
flutter run --dart-define=USE_STATIC_DATA=true
```

Static mode provides local-only demo login. Use the displayed development OTP
`123456`; no SMS is sent and no identity is verified. Discovery uses sample
profiles, and interest, profile and onboarding changes stay in memory for the
current app session. They reset when the app closes. Payment, Aadhaar
verification and profile registration are not simulated and cannot be
completed until their real integrations are configured.

## Structure

- `lib/app` — configuration, routing and theme
- `lib/core` — API, storage, notification and reusable widget services
- `lib/features` — parent-facing feature screens
- `assets` — images and icons
