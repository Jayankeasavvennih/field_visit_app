# Field Visit App

An offline-first Flutter app for field agents to record shop visits. Visits are written to local SQLite storage before any synchronization attempt, so an unavailable network or failed fake API request does not remove the record.

## Features

- Today's visit list with shop, outcome, notes, time, and sync state.
- Visit form with required shop name and outcome.
- SQLite persistence and UUID identifiers.
- Fake remote synchronization with pending, synced, and failed states.
- Automatic foreground retry on startup and a manual retry control.
- In-flight ID guard to avoid concurrent duplicate attempts.

## Technology

Flutter/Dart, Material 3, `sqflite`, `provider`, and `uuid`.

## Structure

```text
lib/
  main.dart
  models/visit.dart
  database/database_helper.dart
  repositories/visit_repository.dart
  repositories/sqlite_visit_repository.dart
  services/sync_service.dart
  providers/visit_provider.dart
  screens/today_visits_screen.dart
  screens/log_visit_screen.dart
  widgets/visit_card.dart
test/
  sync_service_test.dart
```

## Run

Requires Flutter and a supported mobile or desktop toolchain with SQLite support.

```sh
flutter pub get
flutter run
```

Run automated tests and static analysis with:

```sh
flutter test
flutter analyze
```

## Offline storage and synchronization

The app inserts each visit into the `visits` SQLite table immediately with `pending` status. It then simulates a remote request after a short delay. The default fake API succeeds about 75% of attempts; failure leaves the visit stored as `failed`, increments its retry count, and records the attempt time. Startup and the manual sync control retry all pending and failed records. A successful fake response is required before a visit becomes `synced`.

The sync outcome is injectable in code, allowing deterministic success and failure/retry tests. There is no actual server, authentication, connectivity listener, or background scheduler. The database implementation targets platforms supported by `sqflite` (mobile and desktop with the appropriate plugin setup); Flutter web is not supported by this storage layer.

## Known limitations and future improvements

- Fake synchronization does not upload data to a backend.
- Retries happen in the foreground only.
- Could add connectivity-aware retry, server idempotency keys, database migrations, richer error reporting, and device-level integration testing.

## Publish to GitHub

From the project directory, create an empty public repository on GitHub, then run:

```sh
git init
git add .
git commit -m "Build offline-first field visit app"
git branch -M main
git remote add origin https://github.com/<your-username>/<repository-name>.git
git push -u origin main
```
