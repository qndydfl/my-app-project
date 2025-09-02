// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:carfull/main.dart';

void main() {
  testWidgets('CarFull app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CarFullApp());

    // Verify that the mode selection screen is displayed
    expect(find.text('CarFull'), findsOneWidget);
    expect(find.text('차량 공유 서비스'), findsOneWidget);
    expect(find.text('드라이버'), findsOneWidget);
    expect(find.text('승객'), findsOneWidget);
  });
}
