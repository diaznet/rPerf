import '../models/aircraft.dart';
import 'calculations.dart';
import 'interpolation.dart';

/// Corrected POH distance for one phase (before safety margin), or why there is none.
class PhaseResult {
  final double? meters;
  final String? error;
  final bool noPohData;     // the POH publishes no data at all for this distance
  final bool grassFallback; // concrete data × grass penalty was used
  final List<String> notes; // inputs below the POH data, where the lowest published value was used

  const PhaseResult.value(double this.meters, {this.grassFallback = false, this.notes = const []})
      : error = null, noPohData = false;
  const PhaseResult.failure(String this.error, {this.noPohData = false, this.grassFallback = false})
      : meters = null, notes = const [];

  bool get ok => meters != null;
}

/// One comparison of a required distance (margin included) against a declared distance.
class RunwayCheck {
  final String label;        // TORA / TODA / LDA
  final double? requiredM;
  final double? availableM;
  final String? error;
  final bool notChecked;     // skipped because the POH doesn't publish this distance

  const RunwayCheck._(this.label, {this.requiredM, this.availableM, this.error, this.notChecked = false});

  bool get ok => error == null && !notChecked;
  double get percent => requiredM! / availableM! * 100;
  bool get fits => requiredM! <= availableM!;
}

class Performance {
  /// Distance for [kind] at the given conditions, corrected for wind and slope.
  /// [headwindKts] is the runway headwind component: negative = tailwind.
  static PhaseResult phase({
    required Aircraft aircraft,
    required String runwayType,
    required DistanceKind kind,
    required double weightKg,
    required double paFt,
    required double oatC,
    required double headwindKts,
    required double slopePercent,
  }) {
    var surface = runwayType;
    var penalty = 1.0;
    final grassFallback = runwayType == 'grass' && !Interpolator.hasData(aircraft.points, 'grass', kind);
    if (grassFallback) {
      final pct = aircraft.grassPenaltyPercentIfNoGrassData;
      // 0 counts as not set: grass never shortens a distance, and old profiles wrote 0 for "empty"
      if (pct == null || pct <= 0) {
        return PhaseResult.failure('No grass ${kind.label} data and no grass penalty set for this aircraft', noPohData: true);
      }
      surface = 'concrete';
      penalty = 1.0 + pct / 100.0;
    }

    final r = Interpolator.distance(aircraft.points, surface, kind, weightKg, paFt, oatC);
    if (!r.ok) {
      return PhaseResult.failure(
        grassFallback ? '${r.error} (concrete data, used for grass)' : r.error!,
        noPohData: !Interpolator.hasData(aircraft.points, surface, kind),
        grassFallback: grassFallback,
      );
    }

    final cf = aircraft.correctionFactors;
    final headwindFactor = r.headwindPercentPerKt ?? (kind.isTakeoff ? cf.headwindTakeoffPercentPerKt : cf.headwindLandingPercentPerKt);
    final tailwindFactor = r.tailwindPercentPerKt ?? (kind.isTakeoff ? cf.tailwindTakeoffPercentPerKt : cf.tailwindLandingPercentPerKt);
    final slopeFactor = r.slopePercentPerPercent ?? (kind.isTakeoff ? cf.slopeTakeoffPercentPerPercent : cf.slopeLandingPercentPerPercent);
    final phaseName = kind.isTakeoff ? 'takeoff' : 'landing';

    // A correction that lengthens the distance must be set: a tailwind, an uphill takeoff or a downhill
    // landing never makes a distance shorter, so a factor of 0 (or missing) is "not set" and the result
    // would err short. A missing headwind or favourable-slope factor only loses a credit: that is allowed.
    if (headwindKts < 0 && tailwindFactor <= 0) {
      return PhaseResult.failure('Tailwind ${(-headwindKts).toStringAsFixed(0)} kt but no tailwind correction set '
          'for $phaseName: enter the POH value (%/kt) in the aircraft profile');
    }
    final slopeLengthens = kind.isTakeoff ? slopePercent > 0 : slopePercent < 0;
    if (slopeLengthens && slopeFactor <= 0) {
      return PhaseResult.failure('${kind.isTakeoff ? 'Uphill takeoff' : 'Downhill landing'} but no slope correction set '
          'for $phaseName: enter the POH value (%/%) in the aircraft profile');
    }

    final corrected = Calc.applyCorrections(
      base: r.meters!,
      windKts: headwindKts,
      slopePercent: slopePercent,
      headwindPercentPerKt: headwindFactor,
      tailwindPercentPerKt: tailwindFactor,
      slopePercentPerPercent: slopeFactor,
      isTakeoff: kind.isTakeoff,
    );
    return PhaseResult.value(corrected * penalty, grassFallback: grassFallback, notes: r.notes);
  }

  /// Compares [phase] (plus margin) with a declared distance. Pairings are fixed:
  /// takeoff ground roll ↔ TORA, takeoff over 50 ft ↔ TODA, landing over 50 ft ↔ LDA.
  static RunwayCheck check(String label, PhaseResult phase, double? availableM, double marginFactor) {
    if (!phase.ok) {
      return phase.noPohData
          ? RunwayCheck._(label, error: phase.error, notChecked: true)
          : RunwayCheck._(label, error: phase.error);
    }
    if (availableM == null || availableM <= 0) {
      return RunwayCheck._(label, error: '$label not published — enter it from the AIP');
    }
    return RunwayCheck._(label, requiredM: phase.meters! * marginFactor, availableM: availableM);
  }

  /// The takeoff verdict is the most limiting usable check. A check the POH has no data for is
  /// skipped, but any other failure (envelope, missing declared distance) blocks the verdict.
  static RunwayCheck limiting(List<RunwayCheck> checks) {
    final blocking = checks.where((c) => c.error != null && !c.notChecked);
    if (blocking.isNotEmpty) return blocking.first;
    final usable = checks.where((c) => c.ok).toList();
    if (usable.isEmpty) return checks.first;
    usable.sort((a, b) => b.percent.compareTo(a.percent));
    return usable.first;
  }
}
