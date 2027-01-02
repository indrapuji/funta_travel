# funta

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## First time

flutter create --platforms=android,ios,web .
flutter pub get
flutter build ios --config-only
dart run flutter_launcher_icons
flutter devices
flutter run

## Endpoint `POST /api/v1/auth/login`

- Menerima JSON body `{"email": "...", "password": "..."}`.
- Sediakan 2 akun uji coba yang membedakan kondisi data user di balik layar:
  - **Akun 1 (Sudah punya My Trips):** `indra@funta.id` / password `123456` → mengembalikan HTTP 200 beserta `token: "mock_token_with_trips"` dan data user.
  - **Akun 2 (Belum punya My Trips / user baru):** `baru@funta.id` / password `123456` → mengembalikan HTTP 200 beserta `token: "mock_token_empty_trips"` dan data user.
  - Kredensial selain di atas → mengembalikan HTTP 401 `{"status": "error", "message": "Email atau password salah"}`.

## Test

### Jalankan seluruh unit & widget test sekaligus (jalankan sekali di folder proyek Flutter):

flutter test

### Jalankan satu file test tertentu saja (misalnya khusus service atau My Trips):

flutter test test/saved_trips_api_sync_test.dart
flutter test test/active_trip_progress_service_test.dart
flutter test test/my_trips_screen_test.dart
flutter test test/itinerary_share_and_clean_screens_test.dart
flutter test test/api_resilience_and_auth_test.dart
flutter test test/register_screen_test.dart
flutter test test/api_contract_sync_test.dart

### Filter test berdasarkan nama (--name):

flutter test --name "offline delete queues"
flutter test test/my_trips_screen_test.dart --name "city filter"

### Menjalankan dengan output rinci atau membuat laporan code coverage:

flutter test -r expanded
flutter test --coverage
