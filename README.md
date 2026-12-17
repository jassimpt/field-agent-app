# Field Agent Logger

A Flutter app for recording shop visits when mobile coverage is unreliable. Each visit and its photo are saved on the phone before the app tries to upload them. Agents can keep logging visits while the server is unreachable.

- **Today’s visits** shows the local date, visit count and newest visits first. Each card includes the shop, time, outcome, note, photo and sync status.
- **Log a visit** requires a shop name, outcome and shop front photo. The note is optional. Take a photo or choose one from the gallery, then preview, replace or remove it before saving.

**Total development time** — 31 minutes (12:03 PM to 12:34 PM).

## Downloads and demo

| Resource | Download | Requirements |
| --- | --- | --- |
| Android 1.0.0 | [Download APK](downloads/field-agent-1.0.0.apk?raw=true) | Android 7.0 or later. Release build signed with a debug key for testing. |
| iOS 1.0.0 | [Download unsigned IPA](downloads/field-agent-1.0.0-unsigned.ipa?raw=true) | iOS 15 or later. [Install on an iPhone with iloader](#install-on-an-iphone-with-iloader). |
| Screen recording | Video pending | [Walk through offline recovery](#try-offline-recovery) |

Both builds save visits offline. They use the default local [mock server addresses](#run-locally). To sync on a physical phone, rebuild with a reachable `VISIT_API` endpoint. For an iOS simulator, [run from source](#ios-simulator).

### Install on an iPhone with iloader

The IPA is unsigned. [iloader](https://iloader.app/) signs it with your Apple Account and installs it on your iPhone.

1. Download the unsigned IPA from the table above and install the [official iloader desktop app](https://iloader.app/) on your computer.
2. Connect your unlocked iPhone by USB. If prompted, confirm that you trust your computer.
3. Open iloader, select your iPhone and sign in with your Apple Account.
4. Import `field-agent-1.0.0-unsigned.ipa` in iloader and follow the prompts to sign and install it.
5. Open **Field Agent Logger** on your iPhone.

## Run locally

The project was tested with Flutter 3.35.4 and Dart 3.9.2. Start an Android emulator or an iOS simulator. The iOS project targets iOS 15 or later and uses Xcode and CocoaPods. The debug simulator build targets Apple Silicon.

From the project root, install dependencies and start the mock server in one terminal.

```sh
flutter pub get
dart run tool/mock_api.dart
```

Leave the server running. In a second terminal, open the same project directory and launch the app.

```sh
flutter run
```

If Flutter lists several devices, select your simulator or emulator. On the iOS simulator, use **Gallery** to attach a photo.

| Target | Default visit endpoint |
| --- | --- |
| iOS simulator | `http://127.0.0.1:8787/visits` |
| Android emulator | `http://10.0.2.2:8787/visits` |

The mock server listens only on the development computer’s loopback interface. For a physical phone, supply a reachable endpoint that implements the same API. Replace the example URL with your own.

```sh
flutter run --dart-define=VISIT_API=https://your-server.example/visits
```

### Android APK

To reproduce the Android download, run the following from the project root.

```sh
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. To sync from a physical phone, add the `--dart-define=VISIT_API=...` argument shown above when building.

### iOS simulator

With the simulator open and the mock server running, list the available devices. Replace `SIMULATOR_ID` with the ID of your iPhone simulator.

```sh
flutter devices
flutter run -d SIMULATOR_ID
```

Installing on a physical iPhone requires a signed build.

## Try offline recovery

1. Save a visit with the server running. Its card should show **Synced**.
2. Stop the server with **Ctrl+C** in its terminal. This simulates an outage even when the simulator can still reach the host in airplane mode.
3. Save another visit with a photo. After the upload fails, the card should show **Saved on device · Will retry**.
4. Close and reopen the app with the server still stopped. Check that the visit and photo are still visible.
5. Restart the server with `dart run tool/mock_api.dart`. Wait for the next retry or tap **Retry now**. The card should change to **Synced**.

The mock server writes one JSON file per visit to `.mock_api/`, including the Base64-encoded photo. Git ignores this directory. Use sample data for local testing.

## How sync works

Hive stores visit details and the sync flag. Photos live in the app’s private storage, with the filename saved in the visit record. The app rebuilds the queue from all unconfirmed visits on startup, including visits from earlier days. The pending count covers the whole queue, even though the list only shows today.

The client sends `PUT /visits/{id}` using a stable ID derived from the visit timestamp and local Hive key. It marks a visit synced only after receiving HTTP 200 with the matching ID. If the response is lost, repeating the same request returns the existing record’s ID without creating a duplicate.

Each request has a 15-second timeout. Failed batches retry after 5, 10, 20, 40 and then 60 seconds, with the delay capped at one minute. The app also retries on resume. There is no background sync while the app is closed.

## Tests

Run these from the project root. The HTTP tests start their own temporary server.

```sh
flutter analyze
flutter test
```

- [Form and storage tests](test/widget_test.dart) cover validation, photo selection, local persistence and the daily list.
- [Sync tests](test/sync_test.dart) cover retry timing, overlapping attempts, restart recovery and missing photos.
- [HTTP tests](test/visit_api_test.dart) cover duplicate requests, failed uploads and lost acknowledgements.

## Packages and plugins

[pubspec.yaml](pubspec.yaml) declares the direct dependencies. The versions below come from [pubspec.lock](pubspec.lock), which also lists transitive dependencies and platform implementations.

| Package | Version | Role |
| --- | --- | --- |
| Flutter | SDK | Material UI, navigation and app lifecycle events |
| `provider` | 6.1.6 | Supplies controllers and services to widgets and rebuilds views when state changes |
| `hive_flutter` | 1.1.0 | Initializes Hive and stores visit records and sync confirmations locally |
| `image_picker` | 1.2.2 | Captures a shop front photo or selects one from the gallery |
| `path_provider` | 2.1.5 | Locates the application support directory for saved photos |
| `cupertino_icons` | 1.0.9 | Declared in the project. The current screens use Material icons. |
| `flutter_test` | Flutter SDK | Runs widget, storage, sync and HTTP tests |
| `flutter_lints` | 5.0.0 | Provides the rules in [analysis_options.yaml](analysis_options.yaml) |

The app and mock server use Dart’s built-in `dart:io` HTTP client and server. Retry scheduling uses `Timer` from `dart:async`.

## Project structure

[App configuration](lib/app/app.dart) registers Provider controllers and routes. Screens use stateless widgets. Controllers manage state with `ChangeNotifier`, and services handle storage, photo selection and network requests.

| Directory | Responsibility |
| --- | --- |
| [lib/core](lib/core) | API configuration, HTTP client, Hive setup, shared text, theme and widgets |
| [lib/features/log_visit](lib/features/log_visit) | Visit model, form validation, photo capture and local saves |
| [lib/features/todays_visits](lib/features/todays_visits) | Local date filtering, visit cards and daily refresh |
| [lib/features/sync](lib/features/sync) | Upload queue, retry scheduling and status widgets |
| [tool](tool) | Local HTTP server and visit request handler |

### Folder tree

The tree shows the application code, automated tests and local mock server. The native mobile projects live in [android/](android) and [ios/](ios).

```text
field-agent-app/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   └── app.dart
│   ├── core/
│   │   ├── config/
│   │   │   └── api_config.dart
│   │   ├── constants/
│   │   │   └── app_text.dart
│   │   ├── network/
│   │   │   └── visit_api.dart
│   │   ├── storage/
│   │   │   └── visit_storage.dart
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   └── widgets/
│   │       ├── field_section.dart
│   │       ├── shop_photo.dart
│   │       └── visit_header.dart
│   └── features/
│       ├── log_visit/
│       │   ├── controllers/
│       │   │   └── log_visit_controller.dart
│       │   ├── models/
│       │   │   └── visit.dart
│       │   ├── screens/
│       │   │   └── log_visit_screen.dart
│       │   ├── services/
│       │   │   ├── log_visit_service.dart
│       │   │   └── shop_photo_service.dart
│       │   ├── states/
│       │   │   └── save_status.dart
│       │   └── widgets/
│       │       ├── outcome_picker.dart
│       │       ├── save_visit_footer.dart
│       │       └── shop_photo_field.dart
│       ├── sync/
│       │   ├── controllers/
│       │   │   └── sync_controller.dart
│       │   ├── services/
│       │   │   └── sync_service.dart
│       │   ├── states/
│       │   │   └── sync_status.dart
│       │   └── widgets/
│       │       ├── sync_summary.dart
│       │       └── visit_sync_status.dart
│       └── todays_visits/
│           ├── controllers/
│           │   └── todays_visits_controller.dart
│           ├── screens/
│           │   └── todays_visits_screen.dart
│           ├── services/
│           │   └── todays_visits_service.dart
│           ├── states/
│           │   └── todays_visits_state.dart
│           └── widgets/
│               ├── empty_visits.dart
│               ├── saved_shop_photo.dart
│               └── visit_card.dart
├── test/
│   ├── sync_test.dart
│   ├── visit_api_test.dart
│   └── widget_test.dart
└── tool/
    ├── mock_api.dart
    └── services/
        └── visit_handler.dart
```
