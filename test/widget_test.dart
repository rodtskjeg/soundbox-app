// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_first_app/main.dart';

void main() {
  testWidgets('App title appears in NavigationBar', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SoundCollectorApp());

    // Verify that our app shows the correct title
    expect(find.text('Sound Collections'), findsOneWidget);

    // Cupertino apps often have empty screens with instructional text
    expect(find.text('No Collections Yet'), findsOneWidget);

    // Verify that the create collection button is present
    expect(find.text('Create Collection'), findsOneWidget);
  });
}
