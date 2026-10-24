import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rperf/models/aircraft.dart';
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
      expect(to50(dr40, 900, 0, -20).meters, 370);
    });

    test('interpolates along each axis', () {
      expect(to50(dr40, 850, 0, -20).meters, closeTo(334, 1e-9));     // weight: 298..370
      expect(to50(dr40, 900, 1000, -20).meters, closeTo(395.5, 1e-9)); // altitude: 370..421
      expect(to50(dr40, 800, 2000, -17.5).meters, closeTo(340, 1e-9)); // OAT: 333..347
    });

    test('interpolates across all three axes at once', () {
      // w800: alt0 298, alt2000 340 -> 319; w900: alt0 370, alt2000 431.5 -> 400.75
      expect(to50(dr40, 850, 1000, -17.5).meters, closeTo(359.875, 1e-9));
    });

    test('the envelope edges themselves are inside', () {
      expect(to50(dr40, 1000, 8000, 40).ok, isTrue);
      expect(to50(dr40, 800, 0, -20).ok, isTrue);
    });
  });

  group('outside the envelope is an error, never a clamped value', () {
    void expectOutside(DistanceResult r, String axis) {
      expect(r.ok, isFalse);
      expect(r.meters, isNull);
      expect(r.error, startsWith(axis));
    }

    test('weight', () {
      expectOutside(to50(dr40, 1050, 0, 15), 'Weight');
      expectOutside(to50(dr40, 750, 0, 15), 'Weight');
    });

    test('pressure altitude', () {
      expectOutside(to50(dr40, 900, 9000, 15), 'Pressure altitude');
      expectOutside(to50(dr40, 900, -500, 15), 'Pressure altitude');
    });

    test('OAT', () {
      expectOutside(to50(dr40, 900, 2000, 45), 'OAT');
      expectOutside(to50(dr40, 900, 2000, -25), 'OAT');
    });

    test('DA20 landing is only published at 15 °C: other temperatures are refused', () {
      final ld = Interpolator.distance(da20.points, 'concrete', DistanceKind.landingOver50, 800, 0, 30);
      expect(ld.ok, isFalse);
      expect(ld.error, contains('only 15 °C'));
      expect(Interpolator.distance(da20.points, 'concrete', DistanceKind.landingOver50, 800, 0, 15).meters, 415);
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
      expect(to50(da20, 700, 0, 15).ok, isTrue);
      expect(Interpolator.distance(da20.points, 'concrete', DistanceKind.landingOver50, 700, 0, 15).error, startsWith('Weight'));
    });

    test('per-point correction factors are interpolated with the distance', () {
      final r = to50(dr40, 900, 0, -20);
      expect(r.headwindPercentPerKt, 1.8);
      expect(r.tailwindPercentPerKt, 5);
    });
  });
}
