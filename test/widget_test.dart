import 'package:flutter_test/flutter_test.dart';
import 'package:shika/main.dart';

void main() {
  testWidgets('App starts and shows title', (WidgetTester tester) async {
    await tester.pumpWidget(const ShikaApp());

    expect(find.text('Shika'), findsOneWidget);
  });
}
