<div align="center">
  <h1>ChronoFix</h1>
  <p>A private, offline-first Flutter app to inspect, fix, and edit image and video timestamps—using filenames, Google Takeout or Meta JSON exports, or manual dates—with local undo backups and zero network access.</p>
  <p>
    <a href="https://github.com/neohzhi/chronofix/actions/workflows/test.yml"><img src="https://github.com/neohzhi/chronofix/actions/workflows/test.yml/badge.svg" alt="Tests" /></a>
    <a href="https://github.com/neohzhi/chronofix/actions/workflows/codeql.yml"><img src="https://github.com/neohzhi/chronofix/actions/workflows/codeql.yml/badge.svg" alt="CodeQL" /></a>
  </p>
</div>

| Field | Value |
| --- | --- |
| **Package / Application ID** | `chronofix` / `com.chronofix.app` |
| **Version** | `1.0.0+1` |
| **Platforms** | Android, iOS `15.0+` |
| **SDK** | Flutter `>=3.50.0` · Dart `>=3.14.0 <4.0.0` |
| **Legal** | [Privacy Policy](https://neohzhi.github.io/chronofix/legal/privacy-policy.html) · [Terms of Service](https://neohzhi.github.io/chronofix/legal/terms-of-service.html) |

---

## Features

- **Auto Fix from Filenames:** Parse dates and times from common camera, screenshot, and social media filename patterns.
- **Custom Filename Rules:** Add, edit, and manage custom filename parsing patterns directly in Settings.
- **Google Takeout & Meta Export Support:** Match Google Photos JSON sidecars (including truncated long filenames) as well as Facebook and Instagram JSON exports (`meta_export_service.dart`) to restore original timestamps.
- **Manual Date Editing:** Set exact dates and times for individual files or batches, including files with missing dates.
- **EXIF & MP4/MOV Date Writing:** Update embedded EXIF date/offset tags via Android `ExifInterface` (`chronofix/media` `MethodChannel`), and patch MP4/MOV header creation and modification times in place without changing file size (`mp4_dates.dart`).
- **Ordered Copy:** Copy files oldest-first into a destination folder so galleries sorting by date-added display them in chronological order; originals are never modified (`ordered_copy.dart`).
- **Undo Backups & History:** Automatically record original timestamps and EXIF tags in a local SQLite database before applying changes, with one-tap restore.
- **Ignore Rules:** Skip unwanted folders or filenames (exact match or `*` wildcards).
- **Theme Support:** Dark, Light, and System themes, following the system by default.
- **Strictly Offline & Private:** No `INTERNET` permission in release builds, no accounts, no ads, and no analytics.

---

## Project Structure

```text
lib/
├── app/                   # App widget, navigation shell, tabs, job overlay, theme
├── core/                  # constants, date, job, platform, text, theme, and widgets
└── features/
    ├── activity/          # Operation log view
    ├── backups/           # Local SQLite backup repository and undo/restore history screen
    ├── home/              # Task launcher dashboard
    ├── legal/             # In-app Privacy Policy & Terms of Service viewer
    ├── media/             # Scanning, EXIF/MP4/Takeout/Meta metadata, ordered copy, timestamp writer
    ├── patterns/          # Filename parser and custom pattern management
    └── settings/          # Appearance, saving, ignore rules, legal docs, and app info
android/app/src/main/kotlin/com/chronofix/app/
└── MainActivity.kt        # Background-threaded ExifInterface & MediaScanner MethodChannel ("chronofix/media")
ios/RunnerTests/           # Native iOS unit tests (1 file)
test/                      # Dart unit & widget tests (14 files)
docs/
└── legal/                 # Hosted HTML/Markdown Privacy Policy & Terms of Service
tool/
└── generate_legal_docs.py # Generates docs/legal/ from lib/core/constants/legal_copy.dart
```

---

## Tech Stack

- **Framework:** Flutter `>=3.50.0` (Dart SDK `>=3.14.0 <4.0.0`)
- **State Management:** `flutter_riverpod`
- **Persistence:** `sqflite`, `shared_preferences`, `path`
- **Media & Platform:** `exif`, `file_picker`, `permission_handler`, Android `ExifInterface` (`MethodChannel` `chronofix/media`)
- **UI & Formatting:** `material_ui`, `cupertino_icons`, `intl`
- **Linting & Testing:** `flutter_test`, `flutter_lints`

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) `>=3.50.0` (Dart `>=3.14.0 <4.0.0`)
- Android Studio / Android SDK (for Android builds) and/or Xcode (for iOS `15.0+` builds)

### Setup & Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Check formatting, static analysis, and tests
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

# 3. Run the app
flutter run
```

### Regenerating Legal Docs

When `lib/core/constants/legal_copy.dart` is updated, regenerate the static HTML and Markdown files in `docs/legal/`:

```bash
python3 tool/generate_legal_docs.py
```

---

## Privacy & Permissions

ChronoFix runs completely offline: Android release builds strip the `INTERNET` permission (`android/app/src/release/AndroidManifest.xml`), and the app opts out of Android automatic cloud backups (`android:allowBackup="false"`, `backup_rules.xml`, `data_extraction_rules.xml`). Storage access is requested solely to read and update timestamps of folders you explicitly choose. See the [Privacy Policy](docs/legal/privacy-policy.md) and [Terms of Service](docs/legal/terms-of-service.md) for full details.

---

## Contributing & Security

See [CONTRIBUTING.md](CONTRIBUTING.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), and [SECURITY.md](SECURITY.md).
