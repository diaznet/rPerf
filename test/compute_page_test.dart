import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rperf/models/aircraft.dart';
import 'package:rperf/models/airport.dart';
import 'package:rperf/models/correction_factors.dart';
import 'package:rperf/models/performance_point.dart';
import 'package:rperf/pages/compute_page.dart';
import 'package:rperf/services/airport_service.dart';
import 'package:rperf/services/hive_service.dart';
import 'package:rperf/services/import_export_service.dart';

/// A cached airport with one grass runway 09/27; only 09 publishes declared distances.
Future<void> cacheTestAirport() async {
  Map<String, dynamic> rwy(String id, double hdg, {Map<String, dynamic>? declared}) => {
    'designator': id, 'trueHeading': hdg,
    'dimension': {'length': {'value': 1000, 'unit': 0}, 'width': {'value': 30, 'unit': 0}},
    'surface': {'mainComposite': 1}, // grass
    'declaredDistance': ?declared,
  };
  final runways = AirportService.parseRunways({
    'runways': [
      rwy('09', 90, declared: {'tora': {'value': 900, 'unit': 0}, 'toda': {'value': 950, 'unit': 0}, 'lda': {'value': 850, 'unit': 0}}),
      rwy('27', 270),
    ],
  }, 'LFXX');
  await Hive.box<List>('runways_box').put('LFXX', runways.map((r) => r.toJson()).toList());
  await Hive.box<Map>('airports_box').put('LFXX',
      const Airport(icao: 'LFXX', name: 'Test field', elevationFt: 500, latDeg: 0, lonDeg: 0).toJson());
}

void main() {
  late Directory dir;
  late Aircraft dr40;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('rperf_compute_test');
    Hive.init(dir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(AircraftAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(PerformancePointAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(CorrectionFactorsAdapter());
    await Hive.openBox<Aircraft>(HiveService.aircraftBoxName);
    await AirportService.init();
    dr40 = ImportExportService.parseCsv(File('plane_samples/sample-dr40.csv').readAsStringSync()).single;
    await HiveService.addAircraft(dr40);
    await cacheTestAirport();
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  testWidgets('a runway direction is chosen, never pre-selected; the surface sets the runway type; '
      'a wind direction needs that runway direction', (tester) async {
    tester.view.physicalSize = const Size(1400, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The test font draws every glyph as a full square, so dropdown labels overflow in tests only
    final onError = FlutterError.onError;
    FlutterError.onError = (d) { if (!d.exceptionAsString().contains('overflowed')) onError?.call(d); };
    addTearDown(() => FlutterError.onError = onError);
    await tester.pumpWidget(MaterialApp(home: ComputePage(aircraftId: dr40.id)));

    await tester.enterText(find.widgetWithText(TextField, 'Airport ICAO'), 'LFXX');
    await tester.pump();

    // Grass runway: the runway type follows it
    expect(find.byKey(const ValueKey('surface-grass')), findsOneWidget);
    // No direction yet: no declared distances, no runway check
    expect(find.byKey(const ValueKey('direction-0-null')), findsOneWidget);
    expect(find.widgetWithText(TextField, 'TORA (m)'), findsNothing);

    // Wind from 270 at 8 kt: without a runway direction it can't be used, and must not become a headwind
    await tester.enterText(find.widgetWithText(TextField, 'Wind direction (°)'), '270');
    await tester.enterText(find.widgetWithText(TextField, 'Wind (kts) +head/-tail'), '8');
    await tester.pump();
    expect(find.textContaining('needs a runway direction'), findsOneWidget);

    // Choose RWY 09: the wind is now a tailwind and the declared distances are filled
    await tester.tap(find.byKey(const ValueKey('direction-0-null')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RWY 09').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('needs a runway direction'), findsNothing);
    expect(find.text('Tailwind: 8 kt'), findsOneWidget);
    final tora = tester.widget<TextField>(find.widgetWithText(TextField, 'TORA (m)'));
    expect(tora.controller!.text, '900');

    // An unreadable direction is an error too
    await tester.enterText(find.widgetWithText(TextField, 'Wind direction (°)'), 'VRB');
    await tester.pump();
    expect(find.textContaining('is unreadable'), findsOneWidget);
  });
}
