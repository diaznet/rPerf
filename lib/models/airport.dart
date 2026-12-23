class Airport {
  final String icao;
  final String name;
  final double elevationFt;
  final double latDeg;
  final double lonDeg;

  const Airport({
    required this.icao,
    required this.name,
    required this.elevationFt,
    required this.latDeg,
    required this.lonDeg,
  });

  Map<String, dynamic> toJson() => {
    'icao': icao,
    'name': name,
    'elevationFt': elevationFt,
    'latDeg': latDeg,
    'lonDeg': lonDeg,
  };

  factory Airport.fromJson(Map<String, dynamic> j) => Airport(
    icao: (j['icao'] ?? '').toString(),
    name: (j['name'] ?? '').toString(),
    elevationFt: (j['elevationFt'] ?? 0).toDouble(),
    latDeg: (j['latDeg'] ?? 0).toDouble(),
    lonDeg: (j['lonDeg'] ?? 0).toDouble(),
  );
}

/// Declared distances for one direction of a runway; null = not published.
class RunwayDirection {
  final String ident;  // e.g. "09", "27L"
  final double? toraM; // Take-Off Run Available
  final double? todaM; // Take-Off Distance Available
  final double? ldaM;  // Landing Distance Available

  const RunwayDirection({
    required this.ident,
    required this.toraM,
    required this.todaM,
    required this.ldaM,
  });

  /// No declared distances published for this direction.
  const RunwayDirection.unpublished({required this.ident}) : toraM = null, todaM = null, ldaM = null;

  /// TODA to propose: the published one, else TORA. TODA = TORA + clearway, so TORA never overstates it.
  /// TORA and LDA are never guessed.
  double? get todaOrTora => todaM ?? toraM;

  /// True when [todaOrTora] is a guess copied from TORA rather than a published TODA.
  bool get todaGuessedFromTora => todaM == null && toraM != null;

  Map<String, dynamic> toJson() => {
    'ident': ident,
    'toraM': toraM,
    'todaM': todaM,
    'ldaM': ldaM,
  };

  factory RunwayDirection.fromJson(Map<String, dynamic> j) => RunwayDirection(
    ident: (j['ident'] ?? '').toString(),
    toraM: (j['toraM'] as num?)?.toDouble(),
    todaM: (j['todaM'] as num?)?.toDouble(),
    ldaM: (j['ldaM'] as num?)?.toDouble(),
  );
}

class Runway {
  final String airportIcao;
  final String leIdent;
  final String heIdent;
  final double lengthM; // physical length
  final double widthM;
  final String surface;
  final bool lighted;
  final RunwayDirection le;
  final RunwayDirection he;

  const Runway({
    required this.airportIcao,
    required this.leIdent,
    required this.heIdent,
    required this.lengthM,
    required this.widthM,
    required this.surface,
    required this.lighted,
    required this.le,
    required this.he,
  });

  String get displayName => '$leIdent / $heIdent';

  /// rPerf runway type for this OpenAIP surface: paved → 'concrete', unpaved → 'grass' (the only
  /// unpaved data rPerf has, and longer than concrete). Null when it can't be told (unknown, mixed,
  /// water, ice, snow): the pilot's choice stays.
  String? get rPerfRunwayType => switch (surface) {
        'Asphalt' || 'Concrete' => 'concrete',
        'Grass' || 'Sand' || 'Gravel' || 'Soil' => 'grass',
        _ => null,
      };

  Map<String, dynamic> toJson() => {
    'airportIcao': airportIcao,
    'leIdent': leIdent,
    'heIdent': heIdent,
    'lengthM': lengthM,
    'widthM': widthM,
    'surface': surface,
    'lighted': lighted,
    'le': le.toJson(),
    'he': he.toJson(),
  };

  factory Runway.fromJson(Map<String, dynamic> j) {
    final lengthM = (j['lengthM'] ?? 0).toDouble();
    final leIdent = (j['leIdent'] ?? '').toString();
    final heIdent = (j['heIdent'] ?? '').toString();
    return Runway(
      airportIcao: (j['airportIcao'] ?? '').toString(),
      leIdent: leIdent,
      heIdent: heIdent,
      lengthM: lengthM,
      widthM: (j['widthM'] ?? 0).toDouble(),
      surface: (j['surface'] ?? '').toString(),
      lighted: j['lighted'] == true,
      le: j['le'] != null
          ? RunwayDirection.fromJson(Map<String, dynamic>.from(j['le']))
          : RunwayDirection.unpublished(ident: leIdent),
      he: j['he'] != null
          ? RunwayDirection.fromJson(Map<String, dynamic>.from(j['he']))
          : RunwayDirection.unpublished(ident: heIdent),
    );
  }
}
