---
title: DA20 landing table encoding
author: Diaznet
date: 2026-12-23
branch: feat/below-data-lowest-value
cost: { minutes: 1, tokens: 1877 }
id: l-4dd17871
scope: repo
status: active
src: agent
touches:
  - plane_samples/sample-da20.csv
  - lib/services/interpolation.dart
---

The POH DA20-C1 landing table (5.3.12 Table 4) gives distances by altitude only, at 800 kg and standard
temperature. It is stored as points at 800 kg and ISA temperature rounded down (15, 13, 11 ... 1.1 C), so
with the "below the data uses the lowest value" rule it covers lighter and colder days; warmer is an error.
Between two table altitudes the OAT must be at or below the standard temperature of the HIGHER one
(e.g. 1500 ft needs <= 11 C), slightly stricter than ISA but safe. Metres: the feet values rounded up,
never below the table's own metres (414 vs 415 at 0 ft). The 1000 RPM ground-idle note (+5% / +7%) is
NOT applied: the owner's aircraft idles below 1000 RPM. Takeoff rows kept at 15 C; landing rows are
separate landing-only rows, with no landing wind factors (POH publishes none).
