<div align="center">
  <h1>ChronoFix</h1>
  <p>A private, offline-first Flutter app to inspect, fix, and edit image and video timestamps—using filenames, Google Takeout metadata, or manual dates—with local undo backups and zero network access.</p>
</div>

- **Package Name:** `chronofix`
- **Platforms:** Android, iOS
- **Dart SDK:** `>=3.14.0 <4.0.0`
- **Legal:** [Privacy Policy](https://neohzhi.github.io/chronofix/legal/privacy-policy.html) · [Terms of Service](https://neohzhi.github.io/chronofix/legal/terms-of-service.html)

---

## Features

- **Auto Fix from Filenames:** Parse dates and times from common camera, screenshot, and social media filename patterns.
- **Custom Filename Rules:** Add, edit, and manage custom filename parsing patterns directly in Settings.
- **Google Takeout Support:** Match Google Photos JSON sidecar files (including truncated long filenames) to restore original timestamps.
- **Manual Date Editing:** Set exact dates and times for individual files or batches, including files with missing dates.
- **EXIF Date Writing (Android):** Optionally update embedded EXIF date tags alongside file modified timestamps so gallery apps sort accurately.
- **Undo Backups & History:** Automatically record original timestamps and EXIF tags in a local SQLite database before applying changes, with one-tap restore.
- **Ignore Rules:** Skip unwanted folders or filenames (exact match or `*` wildcards).
- **Theme Support:** Dark, Light, and System themes, following the system by default.
- **Strictly Offline & Private:** No internet permission, no accounts, no ads, and no analytics.

---

## Project Structure

```text
lib/
├── app/                   # App widget, navigation shell, tabs, job overlay, theme
├── core/                  # Legal copy, date rules, job control, platform services, tokens, widgets
└── features/
    ├── activity/          # Operation log view
    ├── backups/           # Local SQLite backup repository and undo/restore history screen
    ├── home/              # Task launcher dashboard
    ├── legal/             # In-app Privacy Policy & Terms of Service viewer
    ├── media/             # Scanning, metadata reading, Takeout matching, timestamp/EXIF writing
    ├── patterns/          # Filename parser and custom pattern management
    └── settings/          # Appearance, saving, ignore rules, legal docs, and app info
assets/
docs/
└── legal/                 # Hosted HTML/Markdown Privacy Policy & Terms of Service
tool/
└── generate_legal_docs.py   # Generates docs/legal/ from lib/core/constants/legal_copy.dart
```

---

## Tech Stack

- **Framework:** Flutter (Dart SDK `>=3.14.0 <4.0.0`)
- **State Management:** `flutter_riverpod`
- **Persistence:** `sqflite`, `shared_preferences`, `path`
- **Media & Platform:** `exif`, `file_picker`, `permission_handler`, Android `ExifInterface` (via `MethodChannel`)
- **UI & Formatting:** `material_ui`, `cupertino_icons`, `intl`

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (compatible with Dart `>=3.14.0 <4.0.0`)
- Android Studio / Android SDK (for Android builds) and/or Xcode (for iOS builds)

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

ChronoFix runs completely offline with no `INTERNET` permission in `AndroidManifest.xml` and opts out of Android automatic cloud backups (`android:allowBackup="false"`). Storage access is requested solely to read and update timestamps of folders you explicitly choose. See the [Privacy Policy](docs/legal/privacy-policy.md) for full details.
