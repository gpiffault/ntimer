import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timered/main.dart';

void main() {
  testWidgets('TimerEd app smoke test', (WidgetTester tester) async {
    // Mock SharedPreferences values before pumping the widget
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(const TimerEdApp());

    // Verify that the title is displayed.
    expect(find.text('TimerEd'), findsOneWidget);

    // Verify that the default workout segments ("Work" and "Rest") are displayed.
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Rest'), findsOneWidget);

    // Verify that the start workout button (Play icon) is present.
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });
}
