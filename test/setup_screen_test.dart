import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ntimer/main.dart';

void main() {
  testWidgets('Setup screen menu shows Save Preset as... but not Save Preset initially', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // Verify initial layout
    expect(find.text('Timer'), findsOneWidget);

    // Tap the more icon to open the popup menu
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // "Save Preset as..." should be visible
    expect(find.text('Save Preset as...'), findsOneWidget);
    // "Save Preset" should NOT be visible
    expect(find.text('Save Preset'), findsNothing);

    // Close the menu
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
  });

  testWidgets('Saving preset and making changes updates menu visibility correctly', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // Open menu
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // Tap "Save Preset as..."
    await tester.tap(find.text('Save Preset as...'));
    await tester.pumpAndSettle();

    // Enter name "My Workout" in dialog
    final nameField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    expect(nameField, findsOneWidget);
    await tester.enterText(nameField, 'My Workout');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Verify preset name is displayed on screen
    expect(find.text('My Workout'), findsOneWidget);

    // Open menu again to check visibility
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // Since the preset is NOT dirty, "Save Preset" should NOT be shown.
    expect(find.text('Save Preset'), findsNothing);
    expect(find.text('Save Preset as...'), findsOneWidget);

    // Close menu
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Make a change: tap "add segment" to make the preset dirty
    await tester.tap(find.text('ADD SEGMENT'));
    await tester.pumpAndSettle();

    // Verify preset name now shows dirty indicator
    expect(find.text('My Workout •'), findsOneWidget);

    // Open menu again
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // Since preset has a name and is dirty, both "Save Preset" and "Save Preset as..." should be visible
    expect(find.text('Save Preset'), findsOneWidget);
    expect(find.text('Save Preset as...'), findsOneWidget);

    // Tap "Save Preset" to save in-place
    await tester.tap(find.text('Save Preset'));
    await tester.pumpAndSettle();

    // Verify dirty indicator is gone
    expect(find.text('My Workout'), findsOneWidget);
    expect(find.text('My Workout •'), findsNothing);

    // Open menu again
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // "Save Preset" should be hidden again
    expect(find.text('Save Preset'), findsNothing);
    expect(find.text('Save Preset as...'), findsOneWidget);
  });

  testWidgets('Preset dirty state is computed dynamically based on values (no dirty flag if values match)', (WidgetTester tester) async {
    // Set a larger physical size so the bottom sheet keypad fits on screen
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // Open menu and save as "Workout C"
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Preset as...'));
    await tester.pumpAndSettle();

    final nameField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(nameField, 'Workout C');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Verify it is not dirty initially
    expect(find.text('Workout C'), findsOneWidget);
    expect(find.text('Workout C •'), findsNothing);

    // Tap duration of the first segment ("Work", which is 40 seconds, displayed as "00:40")
    await tester.tap(find.text('00:40'));
    await tester.pumpAndSettle();

    // Enter 4 and then 0 in the keypad (resulting in 40 seconds)
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();

    // Tap Confirm
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // The duration is still 40 seconds, so the preset should NOT be dirty
    expect(find.text('Workout C'), findsOneWidget);
    expect(find.text('Workout C •'), findsNothing);

    // Tap duration again to change it to something else (e.g. 50 seconds)
    await tester.tap(find.text('00:40'));
    await tester.pumpAndSettle();

    // Enter 5 and then 0 in the keypad (resulting in 50 seconds)
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();

    // Tap Confirm
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // The duration is now 50 seconds, so the preset SHOULD be dirty (has dot indicator)
    expect(find.text('Workout C •'), findsOneWidget);
  });
}
