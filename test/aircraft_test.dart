import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rperf/services/import_export_service.dart';

void main() {
  test('editing a duplicate leaves the original untouched', () {
    final original = ImportExportService.parseCsv(File('plane_samples/sample-dr40.csv').readAsStringSync()).single;
    final pointCount = original.points.length;
    final firstTo50 = original.points.first.takeoffOver50M;
    final headwind = original.correctionFactors.headwindTakeoffPercentPerKt;

    final copy = original.duplicate(id: 'copy', registration: 'COPY');
    copy.points.removeLast();
    copy.points.first.takeoffOver50M = 1;
    copy.correctionFactors.headwindTakeoffPercentPerKt = 99;

    expect(original.points.length, pointCount);
    expect(original.points.first.takeoffOver50M, firstTo50);
    expect(original.correctionFactors.headwindTakeoffPercentPerKt, headwind);
  });

  test('re-importing a profile keeps its aircraftId, so it replaces instead of duplicating', () {
    final csv = File('plane_samples/sample-dr40.csv').readAsStringSync();
    expect(ImportExportService.parseCsv(csv).single.id, ImportExportService.parseCsv(csv).single.id);
  });
}
