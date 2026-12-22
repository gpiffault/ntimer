import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ntimer/main.dart';

void main() {
  testWidgets('NTimer app smoke test', (WidgetTester tester) async {
    // Mock SharedPreferences values before pumping the widget
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(const NTimerApp());

    // Verify that the title is displayed.
    expect(find.text('Timer'), findsOneWidget);

    // Verify that the default workout segments ("Work" and "Rest") are displayed.
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Rest'), findsOneWidget);

    // Verify that the start workout button (Play icon) is present.
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });
}
