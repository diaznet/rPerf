import 'dart:math' as math;

import '../models/performance_point.dart';

enum DistanceKind {
  takeoffGroundRoll('takeoff ground roll', true),
  takeoffOver50('takeoff over 50 ft', true),
  landingGroundRoll('landing ground roll', false),
  landingOver50('landing over 50 ft', false);

  final String label;
  final bool isTakeoff;
  const DistanceKind(this.label, this.isTakeoff);

  double? valueOf(PerformancePoint p) => switch (this) {
    DistanceKind.takeoffGroundRoll => p.takeoffGroundRollM,
    DistanceKind.takeoffOver50 => p.takeoffOver50M,
    DistanceKind.landingGroundRoll => p.landingGroundRollM,
    DistanceKind.landingOver50 => p.landingOver50M,
  };
}

/// One interpolated POH distance, or the reason there is none.
/// [meters] and [error] are mutually exclusive: a distance is never invented outside the data.
class DistanceResult {
  final double? meters;
  final String? error;

  // Per-point correction factors for this phase, interpolated like the distance (null = use aircraft defaults)
  final double? headwindPercentPerKt;
  final double? tailwindPercentPerKt;
  final double? slopePercentPerPercent;

  /// Inputs below the data, where the lowest published value was used instead (errs long).
  final List<String> notes;

  const DistanceResult._({this.meters, this.error, this.headwindPercentPerKt, this.tailwindPercentPerKt,
      this.slopePercentPerPercent, this.notes = const []});

  const DistanceResult.failure(String error) : this._(error: error);

  bool get ok => meters != null;
}

/// Interpolates POH distances over weight × pressure altitude × OAT.
///
/// The envelope is the data itself, open only on the safe side. Distances grow with weight,
/// pressure altitude and OAT, so:
/// - above the highest data value on any axis: error, never an extrapolated or clamped value;
/// - below the lowest one (lighter, lower, colder): the lowest published value is used, which errs
///   long, and a note says so. E.g. a POH table at max weight and standard temperature covers lighter
///   weights and colder days, and a negative pressure altitude (high QNH at sea level) uses 0 ft.
class Interpolator {
  static const _eps = 1e-6;

  /// True when at least one point of [runwayType] publishes [kind].
  static bool hasData(List<PerformancePoint> points, String runwayType, DistanceKind kind) =>
      points.any((p) => p.runwayType == runwayType && _has(kind, p));

  static DistanceResult distance(
    List<PerformancePoint> points,
    String runwayType,
    DistanceKind kind,
    double weightKg,
    double paFt,
    double oatC,
  ) {
    final pts = points.where((p) => p.runwayType == runwayType && _has(kind, p)).toList();
    if (pts.isEmpty) return DistanceResult.failure('No ${kind.label} data for $runwayType');

    final notes = <String>{};
    try {
      final s = _overAxis(
        keys: _distinct(pts.map((p) => p.weightKg)),
        value: weightKg,
        axis: 'Weight', unit: 'kg', context: '', notes: notes,
        sampleAt: (w) {
          final atW = pts.where((p) => _eq(p.weightKg, w)).toList();
          return _overAxis(
            keys: _distinct(atW.map((p) => p.pressureAltitudeFt)),
            value: paFt,
            axis: 'Pressure altitude', unit: 'ft', context: ' at ${_fmt(w)} kg', notes: notes,
            sampleAt: (alt) {
              final atAlt = atW.where((p) => _eq(p.pressureAltitudeFt, alt)).toList();
              return _overAxis(
                keys: _distinct(atAlt.map((p) => p.oatC)),
                value: oatC,
                axis: 'OAT', unit: '°C', context: ' at ${_fmt(alt)} ft, ${_fmt(w)} kg', notes: notes,
                sampleAt: (t) => _Sample.of(kind, atAlt.firstWhere((p) => _eq(p.oatC, t))),
              );
            },
          );
        },
      );
      return DistanceResult._(
        meters: s.meters,
        headwindPercentPerKt: s.headwind,
        tailwindPercentPerKt: s.tailwind,
        slopePercentPerPercent: s.slope,
        notes: notes.toList(),
      );
    } on _OutsideEnvelope catch (e) {
      return DistanceResult.failure(e.message);
    }
  }

  /// Interpolates along one axis between the two data values that bracket [value].
  /// Below the data the lowest value is used (noted in [notes]); above it is an error.
  static _Sample _overAxis({
    required List<double> keys,
    required double value,
    required String axis,
    required String unit,
    required String context,
    required Set<String> notes,
    required _Sample Function(double key) sampleAt,
  }) {
    if (value > keys.last + _eps) {
      final range = keys.length == 1
          ? 'only ${_fmt(keys.first)} $unit'
          : '${_fmt(keys.first)} to ${_fmt(keys.last)} $unit';
      throw _OutsideEnvelope('$axis ${_fmt(value)} $unit is above the POH data ($range$context)');
    }
    if (value < keys.first - _eps) {
      // Lighter, lower or colder than any published value: the distance can only be shorter
      notes.add('$axis ${_fmt(value)} $unit is below the POH data: the lowest published $axis is used (errs long)');
      return sampleAt(keys.first);
    }
    var lo = keys.first;
    var hi = keys.last;
    for (final k in keys) {
      if (k <= value + _eps) lo = k;
      if (k >= value - _eps) { hi = k; break; }
    }
    final a = sampleAt(lo);
    if (_eq(lo, hi)) return a;
    return _Sample.lerp(a, sampleAt(hi), (value - lo) / (hi - lo));
  }

  static bool _has(DistanceKind kind, PerformancePoint p) {
    final v = kind.valueOf(p);
    return v != null && v > 0;
  }

  static List<double> _distinct(Iterable<double> values) {
    final sorted = values.toList()..sort();
    final out = <double>[];
    for (final v in sorted) {
      if (out.isEmpty || !_eq(out.last, v)) out.add(v);
    }
    return out;
  }

  static bool _eq(double a, double b) => (a - b).abs() < _eps;

  static String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}

class _Sample {
  final double meters;
  final double? headwind;
  final double? tailwind;
  final double? slope;

  const _Sample(this.meters, this.headwind, this.tailwind, this.slope);

  factory _Sample.of(DistanceKind kind, PerformancePoint p) => kind.isTakeoff
      ? _Sample(kind.valueOf(p)!, p.headwindTakeoffPercentPerKt, p.tailwindTakeoffPercentPerKt, p.slopeTakeoffPercentPerPercent)
      : _Sample(kind.valueOf(p)!, p.headwindLandingPercentPerKt, p.tailwindLandingPercentPerKt, p.slopeLandingPercentPerPercent);

  /// The distance is interpolated; the correction factors are not, they take the conservative side
  /// of the points around the input. Blending them would let a point whose factor is unknown (0)
  /// shrink its neighbour's tailwind penalty, or average a small headwind credit up.
  static _Sample lerp(_Sample a, _Sample b, double t) => _Sample(
    a.meters + (b.meters - a.meters) * t,
    _credit(a.headwind, b.headwind),
    _penalty(a.tailwind, b.tailwind),
    _penalty(a.slope, b.slope),
  );

  // null = the point has no factor of its own, so the aircraft's applies (Performance.phase): if any
  // surrounding point relies on it, the result does too.

  /// A credit (headwind): the smallest one.
  static double? _credit(double? a, double? b) => a == null || b == null ? null : math.min(a, b);

  /// A penalty (tailwind, adverse slope): the largest one; a value <= 0 is "not set" (see
  /// Performance.phase) and stays not set, so the condition is refused rather than under-corrected.
  static double? _penalty(double? a, double? b) {
    if (a == null || b == null) return null;
    if (a <= 0 || b <= 0) return 0;
    return math.max(a, b);
  }
}

class _OutsideEnvelope implements Exception {
  final String message;
  const _OutsideEnvelope(this.message);
}
