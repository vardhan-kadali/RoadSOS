// Basic smoke test for RoadSOS app.
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';

void main() {
  testWidgets('RoadSOS app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RoadSOSApp());
    expect(find.byType(RoadSOSApp), findsOneWidget);
  });
}
