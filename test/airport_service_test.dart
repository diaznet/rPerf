import 'package:flutter_test/flutter_test.dart';
import 'package:rperf/services/airport_service.dart';

Map<String, dynamic> rwy(String designator, double heading, {Map<String, dynamic>? declared}) => {
  'designator': designator,
  'trueHeading': heading,
  'dimension': {'length': {'value': 1000, 'unit': 0}, 'width': {'value': 30, 'unit': 0}},
  'surface': {'mainComposite': 2},
  if (declared != null) 'declaredDistance': declared,
};

void main() {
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
}
