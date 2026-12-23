import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rperf/widgets/runway_visualization.dart';

void main() {
  // An 800 px wide test surface gives the runway rectangle (16, 16) -> (784, 86)
  const topLeft = Offset(16, 16), bottomRight = Offset(784, 86);
  const bottomLeft = Offset(16, 86), topRight = Offset(784, 16);

  Future<Finder> pump(WidgetTester tester, {required bool unavailable, double? availableM = 800, double? distanceM = 500}) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: RunwayVisualization(
          leIdent: '09', heIdent: '27', runwayLengthM: 1000,
          availableM: availableM, availableLabel: 'TODA', operationLabel: 'Takeoff',
          distFromLeft: true, distanceM: distanceM, unavailable: unavailable,
        ),
      ),
    ));
    return find.descendant(of: find.byType(RunwayVisualization), matching: find.byType(CustomPaint));
  }

  // `paints..line` only checks the next line drawn (the centre-line dashes come first), so search all calls
  bool Function(Symbol, List<dynamic>) redLine(Offset p1, Offset p2) => (method, args) =>
      method == #drawLine && args[0] == p1 && args[1] == p2 &&
      (args[2] as Paint).color.toARGB32() == Colors.red.toARGB32();

  testWidgets('no verdict: the runway is crossed out from corner to corner', (tester) async {
    final runway = await pump(tester, unavailable: true, availableM: null, distanceM: null);
    expect(runway, paints..something(redLine(topLeft, bottomRight)));
    expect(runway, paints..something(redLine(bottomLeft, topRight)));
    expect(find.text('Takeoff: no result'), findsOneWidget);
  });

  testWidgets('a verdict draws no cross', (tester) async {
    final runway = await pump(tester, unavailable: false);
    expect(runway, isNot(paints..something(redLine(topLeft, bottomRight))));
    expect(find.text('Takeoff: 500 m'), findsOneWidget);
  });
}
