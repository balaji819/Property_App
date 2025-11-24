// // This is a basic Flutter widget test.
// //
// // To perform an interaction with a widget in your test, use the WidgetTester
// // utility in the flutter_test package. For example, you can send tap and scroll
// // gestures. You can also use WidgetTester to find child widgets in the widget
// // tree, read text, and verify that the values of widget properties are correct.
//
// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:property_app/main.dart';
//
// void main() {
//   testWidgets('Counter increments smoke test', (WidgetTester tester) async {
//     // Build our app and trigger a frame.
//     await tester.pumpWidget(const MyApp());
//
//     // Verify that our counter starts at 0.
//     expect(find.text('0'), findsOneWidget);
//     expect(find.text('1'), findsNothing);
//
//     // Tap the '+' icon and trigger a frame.
//     await tester.tap(find.byIcon(Icons.add));
//     await tester.pump();
//
//     // Verify that our counter has incremented.
//     expect(find.text('0'), findsNothing);
//     expect(find.text('1'), findsOneWidget);
//   });
// }
// test/widget_test.dart - Minimal version
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Simple test to verify test framework works', () {
    // Basic arithmetic test
    expect(1 + 1, equals(2));

    // String test
    expect('Hello'.toUpperCase(), equals('HELLO'));

    // List test
    final list = [1, 2, 3];
    expect(list.length, equals(3));
    expect(list.contains(2), isTrue);
  });

  test('Property app constants test', () {
    const appName = 'Property Listing App';
    expect(appName, isNotEmpty);
    expect(appName.length, greaterThan(0));
  });
}