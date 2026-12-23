---
title: "rPerf distances: OAT axis, data-as-envelope, null for missing, fixed runway-check pairings"
author: Diaznet
date: 2026-10-24
branch: fix/performance-envelope
cost: { minutes: 72, tokens: 464651 }
id: l-55387111
scope: repo
status: active
src: agent
touches:
  - README.md
  - docs/data-format.md
  - lib/models/aircraft.dart
  - lib/models/correction_factors.dart
  - lib/pages/aircraft_list_page.dart
  - test/aircraft_test.dart
  - lib/models/airport.dart
  - lib/pages/compute_page.dart
  - lib/services/airport_service.dart
  - test/airport_service_test.dart
---

## Decided
- Interpolation runs on weight x pressure altitude x OAT, the POH chart's own axes. PerformancePoint stores oatC (Hive field 14); field 3 (the old deltaIsaC) is retired and must never be reused. Interpolating at constant delta ISA between altitude rows did not follow the chart and made the temperature envelope uneven per altitude.
- The data is the envelope (lib/services/interpolation.dart): on every axis the input must sit between two data values or on one, else Interpolator.distance returns an error naming the axis. No clamping, no extrapolation. The owner asked for this explicitly: an invented number is worse than no number for flight planning.
- Missing distances are null, never 0 (model, CSV import, point editor). Each of the four distances is interpolated from the points that publish it.
- Runway checks use fixed pairings in lib/services/performance.dart: TO ground roll vs TORA, TO over 50 ft vs TODA (most limiting decides; a distance the POH doesn't publish is skipped), LDG over 50 ft vs LDA. The Distance type selector only changes the displayed numbers.
- Unpublished TORA/TODA/LDA stay null; never fall back to the physical runway length or to TORA.
- Storage is hive_ce (Hive 2.2.3 unmaintained, hive_generator no longer builds; Hive 4 never left dev preview).

## Watch out
- The bundled DR400 sample has no ground-roll data and the DA20 sample has landing data only at 800 kg / 15 degC: errors there are correct, not bugs.
- Context7's /isar/hive documents Hive 4, not the Hive 2 API used here; use /io-design-team/hive_ce.
