import 'package:hive_ce/hive_ce.dart';

part 'performance_point.g.dart';

@HiveType(typeId: 1)
class PerformancePoint extends HiveObject {
  @HiveField(0)
  String runwayType; // 'concrete' or 'grass'
  @HiveField(1)
  double weightKg;
  @HiveField(2)
  double pressureAltitudeFt;
  // Field 3 (deltaIsaC) is retired: points are stored on the POH's own OAT axis. Never reuse it.
  @HiveField(14)
  double oatC;

  // Distances in meters; null = not published for this point
  @HiveField(4)
  double? takeoffGroundRollM;
  @HiveField(5)
  double? takeoffOver50M;
  @HiveField(6)
  double? landingGroundRollM;
  @HiveField(7)
  double? landingOver50M;

  // Optional per-point correction factors (override aircraft-level defaults)
  @HiveField(8)
  double? headwindTakeoffPercentPerKt;
  @HiveField(9)
  double? tailwindTakeoffPercentPerKt;
  @HiveField(10)
  double? headwindLandingPercentPerKt;
  @HiveField(11)
  double? tailwindLandingPercentPerKt;
  @HiveField(12)
  double? slopeTakeoffPercentPerPercent;
  @HiveField(13)
  double? slopeLandingPercentPerPercent;

  PerformancePoint({
    required this.runwayType,
    required this.weightKg,
    required this.pressureAltitudeFt,
    required this.oatC,
    this.takeoffGroundRollM,
    this.takeoffOver50M,
    this.landingGroundRollM,
    this.landingOver50M,
    this.headwindTakeoffPercentPerKt,
    this.tailwindTakeoffPercentPerKt,
    this.headwindLandingPercentPerKt,
    this.tailwindLandingPercentPerKt,
    this.slopeTakeoffPercentPerPercent,
    this.slopeLandingPercentPerPercent,
  });

  PerformancePoint copy() => PerformancePoint(
    runwayType: runwayType,
    weightKg: weightKg,
    pressureAltitudeFt: pressureAltitudeFt,
    oatC: oatC,
    takeoffGroundRollM: takeoffGroundRollM,
    takeoffOver50M: takeoffOver50M,
    landingGroundRollM: landingGroundRollM,
    landingOver50M: landingOver50M,
    headwindTakeoffPercentPerKt: headwindTakeoffPercentPerKt,
    tailwindTakeoffPercentPerKt: tailwindTakeoffPercentPerKt,
    headwindLandingPercentPerKt: headwindLandingPercentPerKt,
    tailwindLandingPercentPerKt: tailwindLandingPercentPerKt,
    slopeTakeoffPercentPerPercent: slopeTakeoffPercentPerPercent,
    slopeLandingPercentPerPercent: slopeLandingPercentPerPercent,
  );
}
