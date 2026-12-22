import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ntimer/main.dart';
import 'package:ntimer/screens/setup_screen.dart';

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

    // Tap duration of the first segment ("Work", which is 30 seconds, displayed as "00:30")
    await tester.tap(find.text('00:30').first);
    await tester.pumpAndSettle();

    // Enter 3 and then 0 in the keypad (resulting in 30 seconds)
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();

    // Tap Confirm
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // The duration is still 30 seconds, so the preset should NOT be dirty
    expect(find.text('Workout C'), findsOneWidget);
    expect(find.text('Workout C •'), findsNothing);

    // Tap duration again to change it to something else (e.g. 50 seconds)
    await tester.tap(find.text('00:30').first);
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

  testWidgets('Adding new segments picks labels sequentially from default segment labels list', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // The initial segments are "Work" (index 0) and "Rest" (index 1).
    // Tapping "ADD SEGMENT" adds the 3rd segment, which should be "Run".
    await tester.tap(find.text('ADD SEGMENT'));
    await tester.pumpAndSettle();

    expect(find.text('Run'), findsOneWidget);

    // Tapping "ADD SEGMENT" again adds the 4th segment, which should be "Jump".
    await tester.tap(find.text('ADD SEGMENT'));
    await tester.pumpAndSettle();

    expect(find.text('Jump'), findsOneWidget);
  });

  testWidgets('Loading a preset assigns unique IDs so editing second segment leaves first unchanged', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final presetJson = jsonEncode([
      {
        'id': 'preset_1',
        'name': 'HIIT',
        'repeats': 4,
        'created_at': '2026-07-01T10:00:00.000',
        'segments': [
          {
            'id': 's1',
            'name': 'Sprint',
            'duration_seconds': 20,
            'color_value': 0xFFFF5252,
          },
          {
            'id': 's2',
            'name': 'Recover',
            'duration_seconds': 40,
            'color_value': 0xFF69F0AE,
          },
        ],
      },
    ]);

    SharedPreferences.setMockInitialValues({
      'timer_presets': presetJson,
    });

    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // Open PresetsScreen and load "HIIT"
    await tester.tap(find.byIcon(Icons.bookmarks_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HIIT'));
    await tester.pumpAndSettle();

    expect(find.text('00:20'), findsOneWidget);
    expect(find.text('00:40'), findsOneWidget);

    // Edit the second segment's duration (00:40 -> 00:55)
    await tester.tap(find.text('00:40'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // First segment stays 00:20; second segment updates to 00:55
    expect(find.text('00:20'), findsOneWidget);
    expect(find.text('00:55'), findsOneWidget);
    expect(find.text('00:40'), findsNothing);
  });

  testWidgets('Reordering first segment past the last succeeds without RangeError', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    final firstHandle = find.byIcon(Icons.drag_handle).first;
    final addSegmentBtn = find.text('ADD SEGMENT');

    final start = tester.getCenter(firstHandle);
    final end = tester.getCenter(addSegmentBtn) + const Offset(0, 40);

    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveTo(end);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final rows = tester.widgetList<TimerSegmentRow>(find.byType(TimerSegmentRow)).toList();
    expect(rows.length, 2);
    expect(rows[0].segment.name, 'Rest');
    expect(rows[1].segment.name, 'Work');
  });

  testWidgets('Editing a segment name inline marks preset dirty and saves without unfocusing', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // Save initial preset as "Inline Test"
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Preset as...'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'Inline Test',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Inline Test'), findsOneWidget);

    // Edit first segment name while keeping focus on the TextField
    final firstNameField = find.widgetWithText(TextField, 'Work');
    await tester.tap(firstNameField);
    await tester.pump();
    await tester.enterText(firstNameField, 'Sprint');
    await tester.pump();

    // Immediately marked dirty without unfocusing
    expect(find.text('Inline Test •'), findsOneWidget);

    // Save preset directly from menu while field is still active
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Preset'));
    await tester.pumpAndSettle();

    expect(find.text('Inline Test'), findsOneWidget);
    expect(find.text('Inline Test •'), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    final savedPresets = jsonDecode(prefs.getString('timer_presets')!) as List<dynamic>;
    final firstSegment = (savedPresets.first['segments'] as List<dynamic>).first;
    expect(firstSegment['name'], 'Sprint');
  });

  testWidgets('Duration picker displays inline error for 00:00 and clears on digit input', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('00:30').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // Error is rendered inside the bottom sheet (not a SnackBar behind it)
    expect(find.text('Duration must be greater than 0.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();

    expect(find.text('Duration must be greater than 0.'), findsNothing);
  });

  testWidgets('Renaming or deleting active preset in PresetsScreen syncs SetupScreen on return', (WidgetTester tester) async {
    final presetJson = jsonEncode([
      {
        'id': 'preset_sync_1',
        'name': 'Original Name',
        'repeats': 3,
        'created_at': '2026-07-01T10:00:00.000',
        'segments': [
          {
            'id': 's1',
            'name': 'Work',
            'duration_seconds': 30,
            'color_value': 0xFFFF5252,
          },
        ],
      },
    ]);

    SharedPreferences.setMockInitialValues({
      'timer_presets': presetJson,
    });

    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // Load "Original Name"
    await tester.tap(find.byIcon(Icons.bookmarks_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Original Name'));
    await tester.pumpAndSettle();
    expect(find.text('Original Name'), findsOneWidget);

    // Go back to PresetsScreen and rename it via long press
    await tester.tap(find.byIcon(Icons.bookmarks_outlined));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Original Name'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'Renamed Preset',
    );
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();

    // Navigate back without selecting a preset
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Renamed Preset'), findsOneWidget);
    expect(find.text('Original Name'), findsNothing);

    // Go back to PresetsScreen and delete it
    await tester.tap(find.byIcon(Icons.bookmarks_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Navigate back without selecting a preset
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Renamed Preset'), findsNothing);
  });
}
