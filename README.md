<p align="center">
  <img src="assets/images/rperf_logo.png" alt="rPerf Logo" width="120">
</p>

<h1 align="center">rPerf</h1>

<p align="center">
  Takeoff & Landing Performance Calculator for General Aviation
</p>

<p align="center">
  <a href="https://github.com/diaznet/rPerf/actions/workflows/dev.yml"><img src="https://github.com/diaznet/rPerf/actions/workflows/dev.yml/badge.svg" alt="Dev Build"></a>
  <a href="https://github.com/diaznet/rPerf/actions/workflows/release.yml"><img src="https://github.com/diaznet/rPerf/actions/workflows/release.yml/badge.svg" alt="Release"></a>
  <img src="https://img.shields.io/badge/Flutter-3.50-blue?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green" alt="Platform">
  <img src="https://img.shields.io/badge/License-BSD--3--Clause-blue" alt="License">
</p>

---

## Screenshots

<p align="center">
  <img src="assets/images/snapshot1.png" alt="Aircraft List" width="700">
</p>
<p align="center">
  <img src="assets/images/snapshot2.png" alt="Performance Computation" width="700">
</p>
<p align="center">
  <img src="assets/images/snapshot3.png" alt="Runway Visualization" width="700">
</p>

---

## What is rPerf?

rPerf is a mobile/desktop aviation app that calculates takeoff and landing performance for general aviation aircraft. Pilots enter performance data from their Pilot's Operating Handbook (POH) and the app interpolates distances for any given set of conditions.

## Features

- **Multi-dimensional interpolation** — weight × pressure altitude × OAT, on the POH chart's own axes
- **Aircraft profiles** — manage multiple aircraft with full POH performance data
- **Airport & runway lookup** — on-demand data from OpenAIP with AIRAC-cycle-aware caching
- **Runway visualization** — go/no-go overlay comparing computed distance vs available runway
- **Performance gauges** — circular indicators showing runway usage percentage
- **Wind analysis** — headwind/crosswind decomposition with visual wind rose
- **Correction factors** — wind, slope, and grass surface penalties
- **Safety margin** — configurable 0–100% margin on top of computed distances
- **Safe data envelope** - inputs above the POH data or above MTOW are refused, never extrapolated; lighter, colder or lower than the data uses the lowest published value (errs long) and says so
- **Import/Export** — CSV format compatible with the rPerf-Tools digitizer

## Quick Start

```bash
flutter pub get
flutter run
```

## Data Workflow

1. Digitize POH charts using [rPerf-Tools](https://github.com/diaznet/rPerf-Tools)
2. Export CSV from the Aircraft Profile Generator
3. Import into rPerf via the aircraft list menu

## Tech Stack

| Component | Technology |
|-----------|-----------|
| Framework | Flutter (Material 3) |
| Language | Dart ≥3.13 (Flutter ≥3.47) |
| Storage | Hive CE (`hive_ce`, local NoSQL) |
| API | OpenAIP (airport/runway data) |
| Platforms | Android, iOS, Desktop |

## Build

```bash
flutter build apk --release        # Android
flutter build ios --release         # iOS
dart run build_runner build         # Regenerate Hive adapters
```

## Install

Download `rperf-vX.Y.Z.apk` from [GitHub Releases](https://github.com/diaznet/rPerf/releases). Every release is signed with the same key, so new versions install over old ones.

## Release

1. Bump `version:` in `pubspec.yaml`: `X.Y.Z+code` with code = X×10000 + Y×100 + Z (e.g. `0.2.0+200`).
2. Write the release notes in `fastlane/metadata/android/en-US/changelogs/<code>.txt` (max. 500 characters, also shown by F-Droid).
3. Merge to `main`, then tag it:

```bash
git tag v0.2.0
git push origin v0.2.0
```

The `Release` workflow checks that the tag matches `pubspec.yaml` and that the release notes exist, builds and tests, signs the APK and publishes it. It fails, and publishes nothing, if a signing secret is missing or the APK isn't signed with the rPerf release key.

## Project Structure

```
lib/
├── main.dart              # App entry, splash screen
├── models/                # Hive-persisted data models
├── pages/                 # Full-screen pages (list, edit, compute)
├── services/              # Business logic (interpolation, calculations, API)
└── widgets/               # Reusable UI components
```

## Related

- **[rPerf-Tools](https://github.com/diaznet/rPerf-Tools)** — POH chart digitizer and aircraft profile generator

---

<p align="center">
  <em>Built for pilots, by a pilot.</em>
</p>
