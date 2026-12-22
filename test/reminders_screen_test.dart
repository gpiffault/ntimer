import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ntimer/l10n/app_localizations.dart';
import 'package:ntimer/main.dart';
import 'package:ntimer/screens/reminder_edit_screen.dart';

void main() {
  testWidgets('Delete reminder from edit screen removes it from list and updates persistence', (WidgetTester tester) async {
    // Register platform implementation and mock channels so NotificationService.init() succeeds cleanly
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final messenger = tester.binding.defaultBinaryMessenger;
    const timezoneChannel = MethodChannel('flutter_timezone');
    const notificationsChannel = MethodChannel('dexterous.com/flutter/local_notifications');

    messenger.setMockMethodCallHandler(
      timezoneChannel,
      (MethodCall methodCall) async {
        if (methodCall.method == 'getLocalTimezone') {
          return 'America/New_York';
        }
        return null;
      },
    );

    messenger.setMockMethodCallHandler(
      notificationsChannel,
      (MethodCall methodCall) async {
        if (methodCall.method == 'initialize') {
          return true;
        }
        return null;
      },
    );

    addTearDown(() {
      messenger.setMockMethodCallHandler(timezoneChannel, null);
      messenger.setMockMethodCallHandler(notificationsChannel, null);
    });

    // Set up mock SharedPreferences with an existing reminder
    SharedPreferences.setMockInitialValues({
      'reminders_list': '[{"id":"test_reminder_1","label":"Drink Water","hour":10,"minute":30,"is_enabled":true,"start_date":"2026-07-08T00:00:00.000","repeat_interval":1,"repeat_unit":"week","days_of_week":[1,3,5],"monthly_mode":"dayOfMonth"}]',
    });

    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // 1. Open the App Drawer
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    // 2. Tap the "Reminders" navigation item
    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();

    // 3. Verify the reminder "Drink Water" is displayed
    expect(find.text('Drink Water'), findsOneWidget);

    // 4. Tap the reminder to open the edit screen
    await tester.tap(find.text('Drink Water'));
    await tester.pumpAndSettle();

    // 5. Verify we are on the Edit Reminder screen and the delete button is present in the AppBar
    expect(find.byType(ReminderEditScreen), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);

    // 6. Tap the delete button
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    // 7. Verify the confirmation dialog is shown
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Delete Reminder?'), findsOneWidget);

    // 8. Tap the "DELETE" button in the confirmation dialog
    await tester.tap(find.text('DELETE'));
    // Pump frames to complete the route transitions and show the SnackBar
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // Dialog pop
    await tester.pump(const Duration(milliseconds: 400)); // Edit screen pop
    await tester.pump(const Duration(milliseconds: 200)); // SnackBar entry

    // 9. Verify we are back on the Reminders screen and "Drink Water" is deleted
    expect(find.byType(ReminderEditScreen), findsNothing);
    expect(find.text('Drink Water'), findsNothing);

    // 10. Verify empty state text is shown and the deleted snackbar is displayed
    expect(find.text('Deleted reminder "Drink Water"'), findsOneWidget);
    expect(find.text('No reminders scheduled yet.\nAdd a reminder and receive local notifications.'), findsOneWidget);
  });

  testWidgets('Delete button is not present when creating a new reminder', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NTimerApp());
    await tester.pumpAndSettle();

    // 1. Navigate to Reminders
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();

    // 2. Tap the Add FAB to create a new reminder
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // 3. Verify we are on the Add Reminder screen and the delete button is NOT present in the AppBar
    expect(find.byType(ReminderEditScreen), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('ReminderEditScreen uses grammatical French agreement for repeatEveryUnit', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ReminderEditScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Default repeatUnit is week (feminine)
    expect(find.text('Répéter toutes les'), findsOneWidget);
    expect(find.text('Répéter tous les'), findsNothing);

    // Switch to day (masculine)
    await tester.tap(find.text('semaine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('jour').last);
    await tester.pumpAndSettle();
    expect(find.text('Répéter tous les'), findsOneWidget);

    // Switch to month (masculine)
    await tester.tap(find.text('jour'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('mois').last);
    await tester.pumpAndSettle();
    expect(find.text('Répéter tous les'), findsOneWidget);

    // Switch to year (feminine)
    await tester.tap(find.text('mois'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('année').last);
    await tester.pumpAndSettle();
    expect(find.text('Répéter toutes les'), findsOneWidget);
  });
}
