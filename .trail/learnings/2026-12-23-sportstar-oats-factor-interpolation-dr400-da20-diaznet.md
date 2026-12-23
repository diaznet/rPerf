---
title: "SportStar OATs, factor interpolation, DR400/DA20 resampling checks"
author: Diaznet
date: 2026-12-23
branch: release/0.2.1
cost: { minutes: 1, tokens: 1405 }
id: l-c22218bd
scope: repo
status: active
src: agent
touches:
  - lib/services/interpolation.dart
  - plane_samples/sample-evss.csv
  - plane_samples/sample-dr40.csv
  - plane_samples/sample-da20.csv
---

decided: Correction factors are never interpolated between points (lib/services/interpolation.dart, _Sample.lerp): the smallest headwind credit and the largest tailwind/slope penalty of the surrounding points apply; a penalty <= 0 at any of them stays 0 (not set, so the condition is refused); a null makes the aircraft-wide factor apply. Blending let the DA20's 21 tailwind-0 points (digitizer edge artifact) halve their neighbours' penalty.

watch out: POH tables per ISA deviation (SportStar RTC, pages 5-7 to 5-12) print their own OAT per altitude. Every row must carry that printed OAT; the old sample-evss.csv stored every altitude at the sea-level OAT (-5..35 C) and read 13 % short at 10000 ft. The POH prints -11.0 C for 2000 ft ISA-20 (ISA gives -9.0): kept as printed, the colder value errs long.

watch out: the digitizer's frame is the Y calibration's range. The DR400 landing chart labels stop at 650 m but the frame and guide lines reach 700 m: calibrate up to the frame's top line or readings above the last label are dropped.

ruled out: checking DR400 takeoff against its printed example. The chart prints 550 m for 950 kg / 2000 ft / 5 C, but its own dashed path ends at about 575 m; the digitizer gives 584 m and an independent pixel reading 579 m. The label is a POH printing error.

decided: digitizer distances are rounded up (Math.ceil), and a tailwind reading that is not longer than the no-wind distance is skipped, never written as 0.
