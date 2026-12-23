import 'package:flutter_test/flutter_test.dart';
import 'package:rperf/services/airport_service.dart';

Map<String, dynamic> rwy(String designator, double heading, {Map<String, dynamic>? declared, int surface = 2}) => {
  'designator': designator,
  'trueHeading': heading,
  'dimension': {'length': {'value': 1000, 'unit': 0}, 'width': {'value': 30, 'unit': 0}},
  'surface': {'mainComposite': surface},
  'declaredDistance': ?declared,
};

void main() {
  test('the runway surface sets the runway type: unpaved counts as grass, unknown leaves the choice', () {
    String? typeFor(int code) =>
        AirportService.parseRunways({'runways': [rwy('09', 90, surface: code), rwy('27', 270, surface: code)]}, 'TEST')
            .single.rPerfRunwayType;
    expect(typeFor(2), 'concrete'); // asphalt
    expect(typeFor(3), 'concrete');
    expect(typeFor(1), 'grass');
    expect(typeFor(6), 'grass'); // gravel: grass data errs long compared with concrete
    expect(typeFor(9), 'grass'); // soil
    expect(typeFor(0), isNull); // unknown
    expect(typeFor(10), isNull); // mixed
    expect(typeFor(8), isNull); // snow
  });

  test('published declared distances are used as-is, feet converted to meters', () {
    final r = AirportService.parseRunways({
      'runways': [
        rwy('09', 90, declared: {'tora': {'value': 900, 'unit': 0}, 'toda': {'value': 3281, 'unit': 1}, 'lda': {'value': 850, 'unit': 0}}),
        rwy('27', 270),
      ],
    }, 'TEST').single;
    expect(r.le.toraM, 900);
    expect(r.le.todaM, closeTo(1000, 0.1));
    expect(r.le.ldaM, 850);
  });

  test('unpublished declared distances stay empty instead of the physical length', () {
    final r = AirportService.parseRunways({
      'runways': [
        rwy('09', 90, declared: {'tora': {'value': 900, 'unit': 0}}),
        rwy('27', 270),
      ],
    }, 'TEST').single;
    expect(r.le.toraM, 900);
    expect(r.le.todaM, isNull); // not TORA, not the 1000 m physical length
    expect(r.le.ldaM, isNull);
    expect(r.he.toraM, isNull); // no declaredDistance at all
    expect(r.he.todaM, isNull);
    expect(r.he.ldaM, isNull);
  });

  group('TODA proposed for the form', () {
    final r = AirportService.parseRunways({
      'runways': [
        rwy('09', 90, declared: {'tora': {'value': 900, 'unit': 0}, 'lda': {'value': 850, 'unit': 0}}),
        rwy('27', 270, declared: {'tora': {'value': 950, 'unit': 0}, 'toda': {'value': 1100, 'unit': 0}}),
        rwy('18', 180),
        rwy('36', 360),
      ],
    }, 'TEST');

    test('unpublished TODA is copied from TORA and flagged as a guess', () {
      expect(r[0].le.todaOrTora, 900);
      expect(r[0].le.todaGuessedFromTora, isTrue);
    });

    test('a published TODA is used as-is', () {
      expect(r[0].he.todaOrTora, 1100);
      expect(r[0].he.todaGuessedFromTora, isFalse);
    });

    test('without TORA there is nothing to guess from, and TORA/LDA are never guessed', () {
      expect(r[1].le.todaOrTora, isNull);
      expect(r[1].le.todaGuessedFromTora, isFalse);
      expect(r[0].he.ldaM, isNull); // LDA stays unpublished even though TORA and TODA exist
    });
  });
}
