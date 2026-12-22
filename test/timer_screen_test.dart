import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntimer/models/segment.dart';
import 'package:ntimer/screens/timer_screen.dart';
import 'package:ntimer/services/audio_service.dart';
import 'package:ntimer/l10n/app_localizations.dart';

class _FakeAudioService implements AudioService {
  int initCalls = 0;
  int lowBeepCalls = 0;
  int highBeepCalls = 0;

  @override
  Future<void> init() async {
    initCalls++;
  }

  @override
  Future<void> playLowBeep() async {
    lowBeepCalls++;
  }

  @override
  Future<void> playHighBeep() async {
    highBeepCalls++;
  }

  @override
  void dispose() {}
}

class _FakeStopwatch extends Stopwatch {
  Duration _elapsed = Duration.zero;
  bool _running = false;

  void advanceTo(Duration value) {
    _elapsed = value;
  }

  @override
  Duration get elapsed => _elapsed;

  @override
  bool get isRunning => _running;

  @override
  void start() {
    _running = true;
  }

  @override
  void stop() {
    _running = false;
  }
}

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

  testWidgets('TimerScreen plays completion high beep when workout finishes', (WidgetTester tester) async {
    final fakeAudio = _FakeAudioService();
    final fakeStopwatch = _FakeStopwatch();
    final segments = [
      TimerSegment(
        id: 'test_segment',
        name: 'Work',
        duration: const Duration(seconds: 5),
        color: Colors.blue,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TimerScreen(
          segments: segments,
          repeats: 1,
          isSoundEnabled: true,
          audioService: fakeAudio,
          stopwatch: fakeStopwatch,
        ),
      ),
    );

    expect(fakeAudio.highBeepCalls, 0);

    // Advance into the workout segment (past 3s Prepare)
    fakeStopwatch.advanceTo(const Duration(seconds: 3, milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.highBeepCalls, 1);

    // Advance to workout end (3s Prepare + 5s Work = 8s)
    fakeStopwatch.advanceTo(const Duration(seconds: 8));
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.text('WORKOUT COMPLETE!'), findsOneWidget);
    expect(fakeAudio.highBeepCalls, 2);
    // Workout-only duration excludes the 3s Prepare phase (5s, not 8s)
    expect(find.text('00:05'), findsOneWidget);
    expect(find.text('00:08'), findsNothing);
  });

  testWidgets('TimerScreen fits landscape layout with long segment name without overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeAudio = _FakeAudioService();
    final fakeStopwatch = _FakeStopwatch()..advanceTo(const Duration(seconds: 4));

    final segments = [
      TimerSegment(
        id: 'long_seg',
        name: 'Extremely Long High Intensity Interval Training Segment Name',
        duration: const Duration(seconds: 30),
        color: Colors.cyanAccent,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TimerScreen(
          segments: segments,
          repeats: 1,
          isSoundEnabled: false,
          audioService: fakeAudio,
          stopwatch: fakeStopwatch,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));

    expect(tester.takeException(), isNull);
  });

  testWidgets('TimerScreen triggers low beeps once per second and tracks multi-repeat rounds accurately', (WidgetTester tester) async {
    final fakeAudio = _FakeAudioService();
    final fakeStopwatch = _FakeStopwatch();
    final segments = [
      TimerSegment(
        id: 'work',
        name: 'Work',
        duration: const Duration(seconds: 5),
        color: Colors.redAccent,
      ),
      TimerSegment(
        id: 'rest',
        name: 'Rest',
        duration: const Duration(seconds: 4),
        color: Colors.greenAccent,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TimerScreen(
          segments: segments,
          repeats: 2,
          isSoundEnabled: true,
          audioService: fakeAudio,
          stopwatch: fakeStopwatch,
        ),
      ),
    );

    // Prepare countdown: multiple ticks inside remaining <= 3s, <= 2s, <= 1s should beep once each
    fakeStopwatch.advanceTo(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 60));
    fakeStopwatch.advanceTo(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.lowBeepCalls, 1);

    fakeStopwatch.advanceTo(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 60));
    fakeStopwatch.advanceTo(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.lowBeepCalls, 2);

    fakeStopwatch.advanceTo(const Duration(milliseconds: 2100));
    await tester.pump(const Duration(milliseconds: 60));
    fakeStopwatch.advanceTo(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.lowBeepCalls, 3);
    expect(fakeAudio.highBeepCalls, 0);

    // Round 1, interval 1 (Work: 3..8s)
    fakeStopwatch.advanceTo(const Duration(seconds: 3, milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.highBeepCalls, 1);
    expect(find.text('1 / 2'), findsNWidgets(2));

    // Round 1, interval 2 (Rest: 8..12s)
    fakeStopwatch.advanceTo(const Duration(seconds: 8, milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.highBeepCalls, 2);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);

    // Round 2, interval 1 (Work: 12..17s)
    fakeStopwatch.advanceTo(const Duration(seconds: 12, milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.highBeepCalls, 3);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);

    // Round 2, interval 2 (Rest: 17..21s)
    fakeStopwatch.advanceTo(const Duration(seconds: 17, milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.highBeepCalls, 4);
    expect(find.text('2 / 2'), findsNWidgets(2));

    // Workout complete at 3 + (5 + 4) * 2 = 21s; workout-only summary is 18s
    fakeStopwatch.advanceTo(const Duration(seconds: 21));
    await tester.pump(const Duration(milliseconds: 60));
    expect(fakeAudio.highBeepCalls, 5);
    expect(find.text('WORKOUT COMPLETE!'), findsOneWidget);
    expect(find.text('2 rounds'), findsOneWidget);
    expect(find.text('4 intervals'), findsOneWidget);
    expect(find.text('00:18'), findsOneWidget);
  });
}
