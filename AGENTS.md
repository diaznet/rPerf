# rPerf

Flutter mobile/desktop app that calculates takeoff and landing performance for general aviation aircraft. Pilots load performance data from their Pilot's Operating Handbook (POH), and the app interpolates distances for the current conditions (weight, pressure altitude, temperature, wind, slope, runway surface). Status: work in progress, personal use. Accuracy matters: results feed real flight planning.

**Safety rule:** when computing distances, favor results that err long (conservative) over results that err short, and flag anything that could underestimate a distance.

This repo sits in a workspace next to `../rPerf-Tools/` (browser tools that produce the CSV profiles this app imports). The CSV columns are a contract between the two: change them on both sides together.

## Features

- **Aircraft profiles**: create, edit, duplicate, import/export (CSV only) aircraft with POH performance points (weight, pressure altitude, OAT → distances).
- **Computation**: interpolation over weight × pressure altitude × OAT for takeoff ground roll, takeoff over 50 ft, landing ground roll, landing over 50 ft.
- **Corrections**: headwind/tailwind and slope factors (per aircraft, optionally per point), plus a grass penalty when the profile has no grass data.
- **Safety margin**: slider 0–100% applied on top of computed distances.
- **Envelope open only on the safe side**: inputs above the POH data, or a weight above MTOW, give an error instead of a number; inputs below it (lighter, colder, lower) use the lowest published value, with a note.
- **Airport & runway lookup**: on-demand from the OpenAIP API, cached in Hive and cleared each AIRAC cycle; declared distances (TORA/TODA/LDA) per runway direction.
- **Visuals**: runway go/no-go diagram, circular performance gauges, wind rose with headwind/crosswind breakdown.

## Commands

Run from this folder (`rPerf/`):

```bash
flutter pub get                    # install dependencies
flutter run                        # debug build
flutter analyze                    # static analysis
flutter test                       # unit tests run against the bundled plane_samples profiles
dart run build_runner build --delete-conflicting-outputs  # regenerate Hive adapters (*.g.dart)
flutter build apk --release        # Android release
flutter build ios --release        # iOS release
```

CI (Flutter pinned to 3.50.3 in both, Java 21):
- `.github/workflows/dev.yml`: on push to `dev**` and PRs to `main`: analyze, test, debug-key-signed APK artifact named `<version>-dev.<run>`.
- `.github/workflows/release.yml`: on tag `v*`: require the signing secrets, check the tag against `pubspec.yaml` and the changelog, analyze, test, build unsigned, sign, verify, publish `rperf-vX.Y.Z.apk` to GitHub Releases.
- `.github/dependabot.yml`: monthly grouped PRs for GitHub Actions and pub (minor/patch only). Gradle/AGP/Kotlin and Flutter are updated by hand, together (reasons in the file).

## Release and signing

- **Version** lives only in `pubspec.yaml`: `version: X.Y.Z+code`, code = X×10000 + Y×100 + Z (0.2.0 = 200; v0.1.x used CI run numbers, ≤ 2). Literal on purpose: F-Droid's update checker reads it with a regex. Never derive versions from run numbers or commit counts again.
- **Release** = bump the version, add `fastlane/metadata/android/en-US/changelogs/<code>.txt` (≤ 500 chars; it is also the GitHub release text), merge to `main`, push tag `vX.Y.Z`. `release.yml` fails on any mismatch.
- **Signing** happens only in CI, after the build: Gradle leaves the release APK unsigned when `RPERF_UNSIGNED_RELEASE=true` (otherwise it uses the debug key so `flutter run --release` works), then `apksigner sign --alignment-preserved true`. Never sign without that flag: re-aligning moves zip entries (69 of 85 in a test), so the APK no longer equals the unsigned build plus a signature and F-Droid's reproducible-build check fails. A guard step compares entry offsets.
- **Key**: `C:\Dev\_keys\rperf-release.keystore` (owner's machine, backed up), certificate SHA-256 `6068ffce…381f7cac`, pinned as `RELEASE_CERT_SHA256` in `release.yml`; a release signed with anything else fails. It signed v0.1.0/v0.1.1, so changing it would stop installed copies from updating. Repo settings: secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`; variable `KEY_ALIAS` (`rperf`). Any missing → the release fails (owner's choice: no unsigned or debug-signed release).
- **F-Droid** (not submitted, keep possible): no proprietary dependencies or trackers; `dependenciesInfo` disabled in `android/app/build.gradle.kts`; store listing in `fastlane/metadata/android/en-US/` (no screenshots yet); F-Droid must build with the same Flutter version as `FLUTTER_VERSION`. Expect the "NonFreeNet" anti-feature for OpenAIP. Before submitting, check reproducibility locally with `apksigcopier` (see osmand-smartcraft's AGENTS.md).

## Stack

- Dart (SDK ^3.13.0), Flutter >=3.47 with Material 3 via `package:material_ui` (import `package:material_ui/material_ui.dart`, not the deprecated `package:flutter/material.dart`). Android: Gradle 9.5, AGP 9.3, Kotlin 2.4, Java 17. Targets: Android (primary), iOS, desktop (partial: export falls back to the Downloads folder).
- Dependencies: `hive_ce` / `hive_ce_flutter` (local storage; maintained continuation of Hive v2), dev: `hive_ce_generator` + `build_runner`, `http` (OpenAIP), `path_provider`, `file_picker`, `share_plus`, `flutter_file_dialog`, `uuid`.
- Dev tooling: `flutter_launcher_icons` generates the app icon from `assets/images/rperf_logo.png`.
- Lints: `package:flutter_lints/flutter.yaml`; only `camel_case_types` is off (for `rPerfApp`). `build/`, `android/` and `ios/` are excluded from analysis.
- Native code: Flutter-generated boilerplate only (Kotlin `MainActivity`, Swift `AppDelegate`).
- External API: OpenAIP (`api.core.openaip.net/api`). The user supplies the API key in Settings. Hive boxes: `airport_meta` (API key, current AIRAC cycle as `YYNN`, e.g. `2605`), `airports_box` and `runways_box` (raw maps per ICAO).
- Errors: API and import failures are caught and logged with `debugPrint`; there is no crash reporting or analytics.

## Structure

```
lib/
  main.dart        entry point: Hive init (error screen on failure), MaterialApp
  models/          Aircraft, PerformancePoint, CorrectionFactors (Hive objects, *.g.dart adapters);
                   Airport, Runway, RunwayDirection (plain classes, JSON)
  pages/           aircraft_list_page (home), aircraft_edit_page, compute_page (calculator + airport/runway)
  services/        hive_service, airport_service (OpenAIP + cache + AIRAC), calculations (Calc),
                   interpolation (Interpolator), performance (corrections + runway checks), import_export_service (CSV)
  widgets/         labeled_text_field, stepper_field, performance_point_editor, performance_gauge,
                   runway_visualization, wind_arrow
assets/images/     app logo (launcher icon source) and splash image
plane_samples/     bundled sample aircraft CSVs (DA20, DR400, SportStar), importable from the app
test/              unit tests (interpolation envelope, performance/runway checks, airport parsing, aircraft, runway diagram),
                   compute page widget test (Hive in a temp folder, cached airport), widget smoke test
```

Data flow: pages → services → Hive boxes. Navigation is imperative `Navigator.push` between three pages (list → edit, list → compute).

Pages:
- **Aircraft list** (home): tap an aircraft → calculator; long-press → bottom sheet (Edit, Duplicate, Export (share), Delete); FAB creates an aircraft and opens the editor. App bar: Import (CSV file or a bundled sample), Export (share/save all), Settings menu (OpenAIP API key, Flush airport cache, About).
- **Aircraft edit**: metadata, correction factors, and the list of performance points (add/edit via the `PerformancePointEditor` dialog).
- **Compute**: condition inputs, margin slider, results, then the airport section. Typing an ICAO code suggests cached airports; 4 characters fetch it from OpenAIP; without an API key a SnackBar offers "Go to Settings". Selecting an airport fills the elevation, picks its first runway and sets Concrete/Grass from that runway's surface (unpaved → Grass; unknown, mixed, water, ice or snow → unchanged). The runway direction is never pre-selected ("Choose"): the wrong end would turn a tailwind into a headwind credit. Choosing it fills TORA/TODA/LDA (editable).

Widgets: `StepperField` (text field with −/+ buttons, step/min/max/precision), `LabeledTextField` (labelled `TextField`), `PerformancePointEditor` (dialog form for one point), `PerformanceGauge` (circular required-vs-available gauge), `RunwayVisualization` (`CustomPaint` runway diagram), `WindArrow` (wind rose with headwind/crosswind).

## Conventions

- **Services are static-only classes**: no instances, no dependency injection (`HiveService`, `AirportService`, `ImportExportService`, `Calc`, `Interpolator`, `Performance`). Follow this pattern.
- **No state management library**: `StatefulWidget`, `ValueListenableBuilder` on `box.listenable()` for Hive-driven updates, `ValueNotifier` for `AirportService.status`. Create controllers in `initState`, dispose them in `dispose`.
- **Hive**: persisted models extend `HiveObject` with `@HiveType`/`@HiveField`. TypeIds are fixed: Aircraft=0, PerformancePoint=1, CorrectionFactors=2; never renumber or reuse fields (PerformancePoint field 3, the old ΔISA, is retired). Aircraft live in the `aircraft_box_v2` box. Bump `AirportService._cacheSchema` when the cached airport/runway format changes. Check `Hive.isAdapterRegistered` before registering. Airport/runway data is cached as raw maps, not Hive objects.
- **JSON**: manual `toJson()` / `fromJson()`, defensive defaults (`?? ''`, `?? 0`, `.toDouble()`).
- **Naming**: camelCase members, PascalCase classes, `_` prefix for private. Exception: the app widget is `rPerfApp` (product branding), so keep it.
- **Files**: one primary class per file, named after it. Relative imports inside `lib/`. Widgets are self-contained, with no cross-widget dependencies.
- **Style**: compact; simple statements may share a line (`if (mounted) setState(() {});`).
- **UI**: forms use `Wrap` with fixed-width `SizedBox`es; dialogs via `showDialog<T>` returning typed results.

## Calculations

- Pressure altitude: `elev + (1013.25 − QNH) × 27` (hPa) or `elev + (29.92 − QNH) × 1000` (inHg).
- ISA temperature: `15 − 1.9812 × PA/1000`. ΔISA and density altitude (`PA + 120 × ΔISA`) are displayed for information only; they play no part in the distance calculation.
- **Interpolation axes are weight × pressure altitude × OAT**, the POH chart's own axes. Points are stored with `oatC`, exactly the CSV `temperatureC`; never convert to ΔISA.
- **The data is the envelope.** Each of the four distances is interpolated separately, from the points that publish it (`null` = not published; never write 0 for "missing"). On every axis the input must lie between two data values or on one. Above the highest value, `Interpolator.distance` returns an error naming the axis and range: never clamp or extrapolate upwards. Below the lowest value (lighter, colder, lower, e.g. a negative pressure altitude), it uses the lowest value, which errs long because distances grow with weight, altitude and OAT, and returns a note shown under the results (owner's decision, v0.2.x). Never extrapolate downwards and never return 0 m for missing data.
- A POH table published at one condition (DA20 landing: 800 kg, standard temperature per altitude) is stored as points at that weight and at ISA temperature rounded down; it then covers lighter and colder days, and warmer is an error. Between two table altitudes the OAT must be at or below the standard temperature of the higher one. Metres come from the POH's feet values rounded up, never below the table's own metres.
- Weight above MTOW, or an unreadable weight/OAT/QNH/elevation, is an input error: no silent defaults.
- Wind: with a wind direction and a runway direction chosen, the correction uses the signed runway headwind component (negative = tailwind); with the direction field empty, the wind field is the signed headwind. A typed wind direction that can't be used (unreadable, outside 0–360, or no runway direction) is an input error (`Performance.windDirectionError`), never read as a headwind.
- Wind limits (`Performance.maxHeadwindCreditKt` / `maxTailwindKt`, owner's decision, same for every aircraft): POH wind charts stop, so the headwind credit stops at 20 kt (with a note) and a tailwind above 10 kt is an error.
- Corrections are multiplicative with a floor of 0.1. Uphill slope lengthens takeoff and shortens landing. Grass without grass data = concrete × grass penalty, per distance.
- **A correction that lengthens a distance must be set, else error:** tailwind factor (with a tailwind), slope factor (uphill takeoff, downhill landing), grass penalty (grass without grass data). A value ≤ 0 counts as not set: these never shorten a distance, and old generator CSVs wrote 0 for "empty". A missing headwind or favourable-slope factor only loses the credit. Per-point factors override the aircraft's (`Performance.phase`). Between points, factors are never blended: the smallest headwind credit and the largest tailwind/slope penalty of the surrounding points apply, a penalty ≤ 0 (not set) at any of them stays not set, and a point without its own factor makes the aircraft's apply (`_Sample.lerp`). Blending let a 0 halve a neighbour's tailwind penalty. The edit page shows unset values as empty fields and export writes them as empty cells.
- Runway checks use fixed pairings, margin included: takeoff ground roll ↔ TORA and takeoff over 50 ft ↔ TODA (most limiting decides; a distance the POH doesn't publish is skipped), landing over 50 ft ↔ LDA. The "Distance type" selector only changes what the results table shows.
- Declared distances are used as published by OpenAIP. An unpublished TORA or LDA stays empty (`null`) and its check asks for the AIP value. An unpublished TODA is filled from TORA (TODA = TORA + clearway, so TORA never overstates it), visibly marked as a guess in the form and labelled "TODA (from TORA)" in the check; typing in the field makes it the pilot's value. Never substitute the physical runway length.
- A runway check with no verdict crosses the runway diagram out in red (EFIS-style); a check skipped only because the POH lacks that distance is not crossed out.

## CSV format

19 columns, aircraft metadata repeated on every row:
`aircraftId, registration, name, mtowKg, grassPenaltyPercentIfNoGrassData, runwayType, weightKg, pressureAltitudeFt, temperatureC, takeoffGroundRollM, takeoffOver50M, landingGroundRollM, landingOver50M, headwindTO%/kt, tailwindTO%/kt, headwindLDG%/kt, tailwindLDG%/kt, slopeTO%/%, slopeLDG%/%`.
`rPerf-Tools`' profile generator writes the same columns (see `docs/data-format.md`), so keep both sides in sync.

<!-- trail:start -->
## Trail — repo context graph

This repo is indexed in `.trail/cache/`: small linked markdown nodes that explain each
system and carry exact file:line spans, kept in sync with the code through git.

For ANY task here — understanding how something works, finding where code lives,
or scoping a change — get context from the graph before grepping or opening
source files. Re-ask freely (it's cheap) and reuse literal identifiers you
already have (symbol, error string, file name) as the query. New to this repo?
Run `trail map` first — a token-budgeted orientation (dir clusters, hubs,
hotspots), no LLM, no key.

- Run `trail ask "<your question>" --source` → ranked nodes with the relevant
  code spans inlined (each hit's ≤8-line crux by default; `--full` for whole
  definitions when the crux isn't enough). Match the tool to the task shape:
  for understanding or editing, the top node IS the answer — cite its
  `covers:` file:line spans and edit straight from `--source`. For
  exhaustive tasks ("every occurrence / every caller of this pattern"), ranked
  results are top-N, not complete — run `trail grep "<literal>"` instead
  (exhaustive over indexed files, grouped by enclosing symbol), falling back
  to raw `grep -rn` only for unindexed files.
- `trail skeleton <file>` → every definition's signature + span, ~10× cheaper
  than reading the file; use it to skim an API surface.
- `trail callers <symbol>` gives precomputed, exact edges — who calls this.
  Add `--direction out` for what it calls, or `--depth N` to walk
  transitively for the full blast radius. For structural questions, skip
  ranking and use this directly.
- Or browse: `.trail/cache/INDEX.md` lists every node; follow the links.
- Monorepos and folders of multiple repos rank fairly across sub-projects —
  hits carry `[scope/]` labels naming which one they're from. Narrow with
  `trail ask "<task>" --in <scope>/` once you know where you're working.

If a returned span is truncated ("+N more lines"), open the file at that exact
range before finalizing. Only open source files when a node genuinely lacks a
needed detail, and then at the exact file:line the node points to — never
re-read whole files.

After big code changes, refresh the graph with `trail build` (deterministic,
no API key, $0).
<!-- trail:end -->
