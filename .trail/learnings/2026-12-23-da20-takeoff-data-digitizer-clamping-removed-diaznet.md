---
title: "DA20 takeoff data: digitizer clamping removed"
author: Diaznet
date: 2026-12-23
branch: fix/safety-review
cost: { minutes: 18, tokens: 227742 }
id: l-6998ee14
scope: repo
status: active
src: agent
touches:
  - plane_samples/sample-da20.csv
  - test/interpolation_test.dart
---

The DA20 takeoff sample came from rPerf-Tools' digitizer, which used to hold a traced line's last value past its
end. The POH chart's frame stops at 1000 m, so 10 000 ft above ~18 C, 8000 ft at 40 C and every over-50 ft value
from a ground roll above ~600 m read as ~1000/1008 m: too short. The tailwind factors (0 to 5.4 %/kt) came from the
dashed tailwind guide lines being mixed with the solid wind curves.
Fixed in rPerf-Tools fec4333 (off-chart = left out, physical wind curves only, smallest headwind / largest tailwind
per point). The sample's takeoff rows were rebuilt from that digitizer run (headless harness running the real
calibration.js + compute.js on projects/da20/POH_performance_TKOF.json): every distance kept is identical to
before, 136 points dropped, 118 over-50 values emptied. Takeoff tailwind factors are left EMPTY on purpose
(owner's choice): a tailwind takeoff errors until the POH value is entered. The first row's headwind is the
smallest per-point value (1.84) because rPerf reads the aircraft-wide factors from the first row.
Check for clipping in any digitized profile: distances flat across OAT at the top, or over-50 / roll ratio dropping.
