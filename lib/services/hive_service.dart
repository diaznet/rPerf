import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../models/aircraft.dart';
import '../models/performance_point.dart';
import '../models/correction_factors.dart';
import 'airport_service.dart';

class HiveService {
  static const aircraftBoxName = 'aircraft_box_v2';
  // Pre-OAT box (points stored as delta ISA). Dropped on startup; profiles are re-imported from CSV.
  static const _legacyAircraftBoxName = 'aircraft_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(AircraftAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(PerformancePointAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(CorrectionFactorsAdapter());
    if (await Hive.boxExists(_legacyAircraftBoxName)) await Hive.deleteBoxFromDisk(_legacyAircraftBoxName);
    await Hive.openBox<Aircraft>(aircraftBoxName);
    await AirportService.init();
  }

  static Box<Aircraft> aircraftBox() => Hive.box<Aircraft>(aircraftBoxName);

  static Future<void> addAircraft(Aircraft a) async {
    final box = aircraftBox();
    await box.put(a.id, a);
  }

  static Future<void> deleteAircraft(String id) async {
    final box = aircraftBox();
    await box.delete(id);
  }
}
