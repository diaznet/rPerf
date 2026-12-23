---
title: "Flutter plugin upgrades: stale Kotlin cache breaks the build; file_picker 13 reads bytes, not paths"
author: Diaznet
date: 2026-12-23
branch: chore/dependencies
cost: { minutes: 8, tokens: 81602 }
id: l-6acbb115
scope: repo
status: active
src: agent
touches:
  - ".github/workflows/dev.yml"
  - ".github/workflows/release.yml"
  - AGENTS.md
  - README.md
  - android/app/build.gradle.kts
  - fastlane/metadata/android/en-US/changelogs/200.txt
  - fastlane/metadata/android/en-US/full_description.txt
  - fastlane/metadata/android/en-US/short_description.txt
  - fastlane/metadata/android/en-US/title.txt
  - pubspec.yaml
---

## Watch out
- After a plugin major update (seen with share_plus 12 -> 13 on Flutter 3.50 / AGP 9 / Kotlin 2.4), the build can fail inside the plugin with "Unresolved reference 'SharePlusPendingIntent'". The plugin source is fine: a stale Kotlin incremental cache / running Kotlin-Gradle daemon is the cause, and `flutter clean` alone does not fix it. Fix: `cd android; .\gradlew.bat --stop`, delete `android/.kotlin`, `android/.gradle`, `android/build`, then `flutter clean` and rebuild. CI builds from scratch and is not affected.

## Decided
- file_picker 13: use `FilePicker.pickFile(...)` and read the file with `readAsBytes()`; never `path!`, which is null for content:// picks on Android.
