---
title: "rPerf distances: OAT axis, data-as-envelope, null for missing, TODA from TORA as flagged guess"
author: Diaznet
date: 2026-10-24
branch: fix/performance-envelope
id: l-b1082265
scope: repo
status: active
replaces: l-55387111
src: agent
touches:
  - ".kiro/steering/code-pages.md"
  - ".kiro/steering/code-services.md"
  - ".kiro/steering/guidelines.md"
  - ".kiro/steering/product.md"
  - ".kiro/steering/structure.md"
  - ".kiro/steering/tech.md"
  - lib/services/interpolation.dart
  - lib/services/performance.dart
---

## Decided
- Interpolation runs on weight x pressure altitude x OAT (the POH chart's axes). PerformancePoint stores oatC in Hive field 14; field 3 (old deltaIsaC) is retired, never reuse it.
- The data is the envelope (lib/services/interpolation.dart): on every axis the input must sit between two data values or on one, else an error naming the axis. No clamping or extrapolation: the owner prefers no number to an invented one.
- Missing distances are null, never 0. Each of the four distances is interpolated only from points that publish it.
- Runway checks (lib/services/performance.dart): TO ground roll vs TORA, TO over 50 ft vs TODA (most limiting decides; a distance the POH doesn't publish is skipped), LDG over 50 ft vs LDA.
- Declared distances: unpublished TORA/LDA stay null (check errors). Unpublished TODA is filled from TORA (TODA = TORA + clearway), visibly flagged as a guess in the form and labelled "TODA (from TORA)" (owner's choice, Oct 25; replaces "never fall back to TORA"). Never use the physical runway length.
- No verdict = runway diagram crossed out in red, EFIS-style.

## Watch out
- The DR400 sample has no ground-roll data and the DA20 sample has landing data only at 800 kg / 15 degC: those errors are correct.
- Context7's /isar/hive is Hive 4 (never released); this app uses hive_ce (/io-design-team/hive_ce).
