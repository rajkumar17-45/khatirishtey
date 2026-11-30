# Khati Rishtey

A parent-only matrimonial Flutter application. The foundation intentionally excludes chat and includes discovery, interests, notifications and family/profile management.

## Run

```sh
flutter pub get
flutter run
```

Override the API endpoint at build time:

```sh
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

## Structure

- `lib/app` — configuration, routing and theme
- `lib/core` — API, storage, notification and reusable widget services
- `lib/features` — parent-facing feature screens
- `assets` — images and icons
