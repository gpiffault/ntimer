import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntimer/models/segment.dart';
import 'package:ntimer/screens/timer_screen.dart';
import 'package:ntimer/l10n/app_localizations.dart';

void main() {
  testWidgets('TimerScreen Play/Pause state transitions work', (WidgetTester tester) async {
    final segments = [
      TimerSegment(
        id: 'test_segment',
        name: 'Test Segment',
        duration: const Duration(seconds: 5),
        color: Colors.blue,
      ),
    ];

    // Build the TimerScreen within a MaterialApp
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TimerScreen(
          segments: segments,
          repeats: 1,
          isSoundEnabled: false,
        ),
      ),
    );

    // Verify initial state: should be running (Pause icon displayed)
    expect(find.byIcon(Icons.pause), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsNothing);

    // Tap the Pause button
    await tester.tap(find.byIcon(Icons.pause));
    await tester.pumpAndSettle();

    // Verify state: should be paused (Play icon displayed)
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.byIcon(Icons.pause), findsNothing);

    // Tap the Play button to resume
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    // Verify state: should be running again (Pause icon displayed)
    expect(find.byIcon(Icons.pause), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
  });
}
