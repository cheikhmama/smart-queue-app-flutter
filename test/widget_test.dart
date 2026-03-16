import 'package:flutter_test/flutter_test.dart';
import 'package:queuesmart/main.dart';

void main() {
  testWidgets('QueueSmart app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const QueueSmartApp());
    expect(find.text('QueueSmart'), findsWidgets);
  });
}
