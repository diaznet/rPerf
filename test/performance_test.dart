import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rperf/models/aircraft.dart';
import 'package:rperf/models/correction_factors.dart';
import 'package:rperf/models/performance_point.dart';
import 'package:rperf/services/calculations.dart';
import 'package:rperf/services/import_export_service.dart';
import 'package:rperf/services/interpolation.dart';
import 'package:rperf/services/performance.dart';

Aircraft sample(String file) => ImportExportService.parseCsv(File('plane_samples/$file').readAsStringSync()).single;

void main() {
  final dr40 = sample('sample-dr40.csv'); // TO over 50 ft at 900 kg / 2000 ft / -20 °C = 421 m; HW 1.8 %/kt, TW 5 %/kt
  final evss = sample('sample-evss.csv');

  PhaseResult phase(Aircraft a, {String runway = 'concrete', DistanceKind kind = DistanceKind.takeoffOver50, double headwind = 0}) =>
      Performance.phase(
        aircraft: a, runwayType: runway, kind: kind,
        weightKg: a == dr40 ? 900 : 600, paFt: a == dr40 ? 2000 : 0, oatC: a == dr40 ? -20 : 15,
        headwindKts: headwind, slopePercent: 0,
      );

  group('wind', () {
    test('headwind shortens and tailwind lengthens the distance', () {
      expect(phase(dr40).meters, closeTo(421, 1e-9));
      expect(phase(dr40, headwind: 10).meters, closeTo(421 * (1 - 0.18), 1e-9));
      expect(phase(dr40, headwind: -10).meters, closeTo(421 * 1.5, 1e-9));
    });

    test('headwind credit stops at 20 kt, with a note', () {
      final r = phase(dr40, headwind: 30);
      expect(r.meters, closeTo(421 * (1 - 0.018 * 20), 1e-9));
      expect(r.notes, contains(contains('credit limited to 20 kt')));
      expect(phase(dr40, headwind: 20).notes, isEmpty);
    });

    test('a tailwind above 10 kt is an error, 10 kt is computed', () {
      expect(phase(dr40, headwind: -10).ok, isTrue);
      final r = phase(dr40, headwind: -11);
      expect(r.ok, isFalse);
      expect(r.error, contains('above 10 kt'));
    });

    test('a wind direction that cannot be used is an error, never read as a headwind', () {
      expect(Performance.windDirectionError('', null), isNull);
      expect(Performance.windDirectionError('270', 90), isNull);
      expect(Performance.windDirectionError('270', null), contains('needs a runway direction'));
      expect(Performance.windDirectionError('27O', 90), contains('unreadable'));
      expect(Performance.windDirectionError('VRB', 90), contains('unreadable'));
      expect(Performance.windDirectionError('400', 90), contains('unreadable'));
    });

    test('a wind from behind the runway is a tailwind component', () {
      // Runway 27, wind 8 kt from 090: what the compute page now feeds into the correction
      final c = Calc.windComponents(windDirDeg: 90, runwayHdgDeg: 270, windSpeedKts: 8);
      expect(c.headwind, closeTo(-8, 1e-9));
      expect(phase(dr40, headwind: c.headwind).meters!, greaterThan(phase(dr40).meters!));
    });
  });

  group('grass', () {
    test('without grass data, concrete data plus the grass penalty is used', () {
      final r = phase(dr40, runway: 'grass');
      expect(r.grassFallback, isTrue);
      expect(r.meters, closeTo(421 * 1.15, 1e-9));
    });

    test('grass data is used directly when the POH has it', () {
      expect(phase(evss, runway: 'grass').grassFallback, isFalse);
    });

    test('no grass data and no penalty set is an error', () {
      final noPenalty = Aircraft(
        id: 'x', registration: 'X', name: 'X', mtowKg: dr40.mtowKg,
        correctionFactors: dr40.correctionFactors, points: dr40.points,
      );
      expect(phase(noPenalty, runway: 'grass').ok, isFalse);
    });
  });

  group('a correction that lengthens the distance must be set', () {
    // One POH point (800 kg, 0 ft, 15 °C), no per-point factors, so the aircraft factors apply
    Aircraft plane({CorrectionFactors? cf, double? grassPenalty, double? pointTailwindTo}) => Aircraft(
      id: 'p', registration: 'P', name: 'P', mtowKg: 900, grassPenaltyPercentIfNoGrassData: grassPenalty,
      correctionFactors: cf ?? CorrectionFactors(),
      points: [PerformancePoint(runwayType: 'concrete', weightKg: 800, pressureAltitudeFt: 0, oatC: 15,
          takeoffOver50M: 500, landingOver50M: 400, tailwindTakeoffPercentPerKt: pointTailwindTo)],
    );
    PhaseResult at(Aircraft a, {DistanceKind kind = DistanceKind.takeoffOver50, double headwind = 0, double slope = 0, String runway = 'concrete'}) =>
        Performance.phase(aircraft: a, runwayType: runway, kind: kind, weightKg: 800, paFt: 0, oatC: 15,
            headwindKts: headwind, slopePercent: slope);

    test('a tailwind without a tailwind factor is an error, for takeoff and landing', () {
      expect(at(plane(), headwind: -5).error, contains('no tailwind correction set for takeoff'));
      expect(at(plane(), kind: DistanceKind.landingOver50, headwind: -5).error, contains('for landing'));
    });

    test('a tailwind factor of 0 counts as not set, also per point (old CSVs wrote 0 for empty)', () {
      expect(at(plane(cf: CorrectionFactors(tailwindTakeoffPercentPerKt: 0)), headwind: -5).ok, isFalse);
      expect(at(plane(cf: CorrectionFactors(tailwindTakeoffPercentPerKt: 5), pointTailwindTo: 0), headwind: -5).ok, isFalse);
    });

    test('with the tailwind factor set, a tailwind lengthens the distance', () {
      expect(at(plane(cf: CorrectionFactors(tailwindTakeoffPercentPerKt: 5)), headwind: -10).meters, closeTo(750, 1e-9));
    });

    test('a headwind without a headwind factor just gets no credit', () {
      expect(at(plane(), headwind: 10).meters, closeTo(500, 1e-9));
    });

    test('uphill takeoff and downhill landing need the slope factor; the favourable slope gets no credit', () {
      expect(at(plane(), slope: 2).error, contains('Uphill takeoff'));
      expect(at(plane(), slope: -2).meters, closeTo(500, 1e-9));
      expect(at(plane(), kind: DistanceKind.landingOver50, slope: -2).error, contains('Downhill landing'));
      expect(at(plane(), kind: DistanceKind.landingOver50, slope: 2).meters, closeTo(400, 1e-9));
      expect(at(plane(cf: CorrectionFactors(slopeTakeoffPercentPerPercent: 10)), slope: 2).meters, closeTo(600, 1e-9));
    });

    test('a grass penalty of 0 counts as not set', () {
      expect(at(plane(grassPenalty: 0), runway: 'grass').ok, isFalse);
      expect(at(plane(grassPenalty: 20), runway: 'grass').meters, closeTo(600, 1e-9));
    });
  });

  group('runway checks', () {
    final ok = phase(dr40); // 421 m

    test('compares the distance plus margin with the declared distance', () {
      final c = Performance.check('TODA', ok, 400, 1.2);
      expect(c.requiredM, closeTo(505.2, 1e-9));
      expect(c.fits, isFalse);
    });

    test('a declared distance that is not published is an error', () {
      final c = Performance.check('TODA', ok, null, 1.2);
      expect(c.ok, isFalse);
      expect(c.notChecked, isFalse);
      expect(c.error, contains('not published'));
    });

    test('a distance the POH does not publish is skipped, the other check decides', () {
      final tora = Performance.check('TORA', phase(dr40, kind: DistanceKind.takeoffGroundRoll), 800, 1.0);
      final toda = Performance.check('TODA', ok, 800, 1.0);
      expect(tora.notChecked, isTrue);
      expect(Performance.limiting([tora, toda]).label, 'TODA');
    });

    test('the most limiting check decides the takeoff verdict', () {
      final tora = Performance.check('TORA', const PhaseResult.value(300), 400, 1.0); // 75 %
      final toda = Performance.check('TODA', const PhaseResult.value(370), 450, 1.0); // 82 %
      expect(Performance.limiting([tora, toda]).label, 'TODA');
    });

    test('a blocking error wins over a passing check', () {
      final tora = Performance.check('TORA', const PhaseResult.value(300), null, 1.0);
      final toda = Performance.check('TODA', ok, 800, 1.0);
      expect(Performance.limiting([tora, toda]).error, contains('TORA not published'));
    });
  });
}
