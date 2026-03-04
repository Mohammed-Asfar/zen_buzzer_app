import 'package:flutter_test/flutter_test.dart';
import 'package:zen_buzzer_app/main.dart';

void main() {
  testWidgets('ZenBuzzer app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ZenBuzzerApp());
    // Just verify it can build without crashing
    expect(find.text('ZenBuzzer'), findsWidgets);
  });
}
