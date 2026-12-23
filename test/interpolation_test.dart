import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rperf/models/aircraft.dart';
import 'package:rperf/models/performance_point.dart';
import 'package:rperf/services/import_export_service.dart';
import 'package:rperf/services/interpolation.dart';

Aircraft sample(String file) => ImportExportService.parseCsv(File('plane_samples/$file').readAsStringSync()).single;

void main() {
  final dr40 = sample('sample-dr40.csv');
  final da20 = sample('sample-da20.csv');

  DistanceResult to50(Aircraft a, double w, double pa, double oat) =>
      Interpolator.distance(a.points, 'concrete', DistanceKind.takeoffOver50, w, pa, oat);

  group('inside the envelope', () {
    test('a grid point returns the table value exactly', () {
      expect(to50(dr40, 900, 2000, -20).meters, 421);
    });

    test('interpolates along each axis', () {
      expect(to50(dr40, 850, 2000, -20).meters, closeTo(377, 1e-9));  // weight: 333..421
      expect(to50(dr40, 900, 1000, 10).meters, closeTo(487, 1e-9));   // altitude: 441..533
      expect(to50(dr40, 800, 2000, -19).meters, closeTo(336, 1e-9));  // OAT: 333..339
    });

    test('interpolates across all three axes at once', () {
      // w800: alt0 (347+351)/2 = 349, alt2000 (419+425)/2 = 422 -> 385.5
      // w900: alt0 (441+448)/2 = 444.5, alt2000 (533+540)/2 = 536.5 -> 490.5
      expect(to50(dr40, 850, 1000, 11).meters, closeTo(438, 1e-9));
    });

    test('the envelope edges themselves are inside', () {
      expect(to50(dr40, 1000, 8000, 14).ok, isTrue); // the chart's last value at 8000 ft, 1000 kg
      expect(to50(dr40, 800, 0, 4).ok, isTrue);      // colder at 0 ft is below the lowest guide line
    });
  });

  group('above the envelope is an error, never a clamped value', () {
    void expectAbove(DistanceResult r, String axis) {
      expect(r.ok, isFalse);
      expect(r.meters, isNull);
      expect(r.error, startsWith('$axis '));
      expect(r.error, contains('above the POH data'));
    }

    test('weight', () => expectAbove(to50(dr40, 1050, 0, 15), 'Weight'));
    test('pressure altitude', () => expectAbove(to50(dr40, 900, 9000, 15), 'Pressure altitude'));
    test('OAT', () => expectAbove(to50(dr40, 900, 2000, 45), 'OAT'));
  });

  group('below the envelope uses the lowest published value (errs long), with a note', () {
    void expectLowest(DistanceResult r, DistanceResult atEdge, String axis) {
      expect(r.meters, isNotNull);
      expect(r.meters, atEdge.meters);
      expect(r.notes, contains(startsWith('$axis ')));
      expect(atEdge.notes, isEmpty);
    }

    test('weight', () => expectLowest(to50(dr40, 750, 2000, 10), to50(dr40, 800, 2000, 10), 'Weight'));
    test('negative pressure altitude (high QNH at sea level)',
        () => expectLowest(to50(dr40, 900, -500, 10), to50(dr40, 900, 0, 10), 'Pressure altitude'));
    test('OAT', () => expectLowest(to50(dr40, 900, 2000, -25), to50(dr40, 900, 2000, -20), 'OAT'));
  });

  group('DA20 takeoff: nothing off the POH chart (its frame stops at 1000 m)', () {
    test('10 000 ft is published up to 15 °C only (the line leaves the chart at ~18 °C)', () {
      expect(to50(da20, 700, 10000, 15).ok, isFalse); // over 50 ft leaves the frame at 10 000 ft
      final roll = Interpolator.distance(da20.points, 'concrete', DistanceKind.takeoffGroundRoll, 700, 10000, 20);
      expect(roll.ok, isFalse);
      expect(roll.error, contains('above the POH data'));
      expect(Interpolator.distance(da20.points, 'concrete', DistanceKind.takeoffGroundRoll, 700, 10000, 15).ok, isTrue);
    });

    test('over 50 ft is refused where the chart leaves its frame, never read as ~1000 m', () {
      // was 1008 m for an 854 m ground roll
      expect(to50(da20, 800, 6000, 40).ok, isFalse);
      expect(Interpolator.distance(da20.points, 'concrete', DistanceKind.takeoffGroundRoll, 800, 6000, 40).meters, 854);
    });

    test('every takeoff point has a tailwind factor from the chart, none is 0 (not set)', () {
      final to = da20.points.where((p) => p.takeoffGroundRollM != null);
      expect(to.every((p) => (p.tailwindTakeoffPercentPerKt ?? 0) > 0), isTrue);
    });
  });

  group('DA20 landing: one POH table at 800 kg and standard temperature', () {
    DistanceResult ld50(double w, double pa, double oat) =>
        Interpolator.distance(da20.points, 'concrete', DistanceKind.landingOver50, w, pa, oat);

    test('a table point at its standard temperature', () {
      expect(ld50(800, 0, 15).meters, 415);
      expect(ld50(800, 0, 15).notes, isEmpty);
      expect(Interpolator.distance(da20.points, 'concrete', DistanceKind.landingGroundRoll, 800, 7000, 1.1).meters, 249);
    });

    test('colder and lighter use the table value', () {
      final r = ld50(700, 0, 5);
      expect(r.meters, 415);
      expect(r.notes, hasLength(2)); // weight and OAT
    });

    test('warmer than standard is refused (the POH gives no temperature correction)', () {
      final r = ld50(800, 0, 30);
      expect(r.ok, isFalse);
      expect(r.error, contains('only 15 °C'));
    });

    test('between table altitudes the OAT must be at or below both standard temperatures', () {
      expect(ld50(800, 1500, 10).meters, closeTo(427.5, 1e-9)); // 423 at 1000 ft, 432 at 2000 ft
      expect(ld50(800, 1500, 12).ok, isFalse);                  // 12 °C > 11 °C, standard at 2000 ft
    });
  });

  group('missing data', () {
    test('a distance the POH does not publish has no value, not 0 m', () {
      expect(Interpolator.hasData(dr40.points, 'concrete', DistanceKind.takeoffGroundRoll), isFalse);
      final gr = Interpolator.distance(dr40.points, 'concrete', DistanceKind.takeoffGroundRoll, 900, 0, 15);
      expect(gr.ok, isFalse);
      expect(gr.error, contains('No takeoff ground roll data'));
    });

    test('takeoff and landing use their own data, even on the same rows', () {
      // DA20: takeoff spans 600-800 kg, landing exists only at 800 kg
      expect(to50(da20, 700, 0, 15).notes, isEmpty);
      expect(Interpolator.distance(da20.points, 'concrete', DistanceKind.landingOver50, 700, 0, 15).notes,
          contains(startsWith('Weight')));
    });

    test('per-point correction factors come with the distance', () {
      final r = to50(dr40, 900, 2000, -20);
      expect(r.headwindPercentPerKt, 1.8);
      expect(r.tailwindPercentPerKt, 5);
    });
  });

  group('between points, correction factors take the conservative side, they are not blended', () {
    // Two points 100 kg apart, read halfway: the distance is interpolated, the factors are not
    DistanceResult mid({double? hwA, double? hwB, double? twA, double? twB}) {
      PerformancePoint p(double w, double d, double? hw, double? tw) => PerformancePoint(
          runwayType: 'concrete', weightKg: w, pressureAltitudeFt: 0, oatC: 15, takeoffOver50M: d,
          headwindTakeoffPercentPerKt: hw, tailwindTakeoffPercentPerKt: tw);
      return Interpolator.distance([p(800, 500, hwA, twA), p(900, 600, hwB, twB)], 'concrete',
          DistanceKind.takeoffOver50, 850, 0, 15);
    }

    test('the largest tailwind penalty and the smallest headwind credit', () {
      final r = mid(hwA: 2, hwB: 3, twA: 4, twB: 5);
      expect(r.meters, closeTo(550, 1e-9));
      expect(r.headwindPercentPerKt, 2);
      expect(r.tailwindPercentPerKt, 5);
    });

    test('a tailwind factor of 0 (not set) next to a set one stays not set, never halves the penalty', () {
      expect(mid(twA: 0, twB: 4).tailwindPercentPerKt, 0);
    });

    test("a point without its own factor makes the aircraft's apply", () {
      expect(mid(twA: null, twB: 4).tailwindPercentPerKt, isNull);
      expect(mid(hwA: 3, hwB: null).headwindPercentPerKt, isNull);
    });
  });
}
