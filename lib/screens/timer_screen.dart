import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/segment.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/workout_painter.dart';
import '../l10n/app_localizations.dart';

class TimerScreen extends StatefulWidget {
  final List<TimerSegment> segments;
  final int repeats;
  final bool isSoundEnabled;
  final AudioService? audioService;
  final Stopwatch? stopwatch;

  const TimerScreen({
    super.key,
    required this.segments,
    required this.repeats,
    required this.isSoundEnabled,
    this.audioService,
    this.stopwatch,
  });

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  late List<TimerSegment> _allIntervals;
  int _activeIntervalIndex = 0;
  
  Duration _activeIntervalElapsed = Duration.zero;
  Duration _totalWorkoutElapsed = Duration.zero;
  late Duration _totalWorkoutDuration;
  late Duration _workoutOnlyDuration;
  
  Timer? _timer;
  late final Stopwatch _stopwatch;
  late final AudioService _audioService;
  
  // Tracks beep trigger seconds to ensure sound plays exactly once per second boundary
  final Set<int> _playedBeeps = {};
  
  bool _isFinished = false;
  bool _isPaused = false;
  late bool _isSoundEnabled;

  @override
  void initState() {
    super.initState();
    _isSoundEnabled = widget.isSoundEnabled;
    _stopwatch = widget.stopwatch ?? Stopwatch();
    _audioService = widget.audioService ?? AudioService();
  }

  bool _isWorkoutInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isWorkoutInitialized) {
      _initWorkout();
      _startTimer();
      _isWorkoutInitialized = true;
    }
  }

  void _initWorkout() {
    // 1. Prepend a 3-second "Prepare" segment
    _allIntervals = [
      TimerSegment(
        id: 'prepare_segment',
        name: AppLocalizations.of(context)!.prepareSegment,
        duration: const Duration(seconds: 3),
        color: AppColors.prepareAmber, // Amber
      )
    ];

    // 2. Add workout segments multiplied by repeats
    for (int r = 0; r < widget.repeats; r++) {
      for (final segment in widget.segments) {
        _allIntervals.add(segment.copyWith(
          id: '${segment.id}_r${r}_${_allIntervals.length}',
        ));
      }
    }

    // 3. Calculate workout-only and total duration (including Prepare segment)
    _workoutOnlyDuration = widget.segments.fold(
          Duration.zero,
          (sum, segment) => sum + segment.duration,
        ) *
        widget.repeats;
    _totalWorkoutDuration = _allIntervals.fold(
      Duration.zero,
      (sum, segment) => sum + segment.duration,
    );
  }

  void _startTimer() {
    // Initialize audio service (runs once)
    _audioService.init();

    // Prevent screen from going to sleep while timer is running
    WakelockPlus.enable();

    _stopwatch.start();

    // 50ms tick rate for high-precision timer updates and smooth animations
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_isFinished) return;
      _tick();
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    _stopwatch.stop();
    WakelockPlus.disable();
    setState(() {
      _isPaused = true;
    });
  }

  void _resumeTimer() {
    WakelockPlus.enable();
    _stopwatch.start();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_isFinished) return;
      _tick();
    });
    setState(() {
      _isPaused = false;
    });
  }

  void _tick() {
    final elapsed = _stopwatch.elapsed;
    _totalWorkoutElapsed = elapsed;

    if (elapsed >= _totalWorkoutDuration) {
      _finishWorkout();
      return;
    }

    // Find current interval index and elapsed time within it
    Duration accumulated = Duration.zero;
    int index = 0;
    for (int i = 0; i < _allIntervals.length; i++) {
      final duration = _allIntervals[i].duration;
      if (elapsed < accumulated + duration) {
        index = i;
        break;
      }
      accumulated += duration;
    }

    final currentSegment = _allIntervals[index];
    final activeElapsed = elapsed - accumulated;

    setState(() {
      // Check for segment transition (increment of activeIntervalIndex)
      if (index > _activeIntervalIndex) {
        if (_isSoundEnabled) {
          _audioService.playHighBeep();
        }
        _playedBeeps.clear();
      }

      _activeIntervalIndex = index;
      _activeIntervalElapsed = activeElapsed;

      // Sound countdown logic:
      // Play low beep when remaining time <= 3.0s, 2.0s, and 1.0s
      final double remainingSec = (currentSegment.duration - _activeIntervalElapsed).inMilliseconds / 1000.0;

      if (remainingSec <= 3.0 && remainingSec > 2.0 && !_playedBeeps.contains(3)) {
        _playedBeeps.add(3);
        if (_isSoundEnabled) {
          _audioService.playLowBeep();
        }
      } else if (remainingSec <= 2.0 && remainingSec > 1.0 && !_playedBeeps.contains(2)) {
        _playedBeeps.add(2);
        if (_isSoundEnabled) {
          _audioService.playLowBeep();
        }
      } else if (remainingSec <= 1.0 && remainingSec > 0.0 && !_playedBeeps.contains(1)) {
        _playedBeeps.add(1);
        if (_isSoundEnabled) {
          _audioService.playLowBeep();
        }
      }
    });
  }

  void _finishWorkout() {
    _timer?.cancel();
    _stopwatch.stop();
    if (_isSoundEnabled) {
      _audioService.playHighBeep();
    }
    // Allow screen to sleep again when the workout is finished
    WakelockPlus.disable();
    setState(() {
      _isFinished = true;
      _totalWorkoutElapsed = _totalWorkoutDuration;
      _activeIntervalIndex = _allIntervals.length;
      _activeIntervalElapsed = Duration.zero;
    });
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return "00:00";
    final totalCeilSeconds = (duration.inMilliseconds / 1000.0).ceil();
    final minutes = (totalCeilSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalCeilSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _formatCountdown(Duration duration, Duration elapsed) {
    final remaining = duration - elapsed;
    return _formatDuration(remaining);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    // Ensure screen can sleep when leaving the timer screen
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isPrepare = _activeIntervalIndex == 0;
    final currentSegment = _activeIntervalIndex < _allIntervals.length
        ? _allIntervals[_activeIntervalIndex]
        : null;

    // Calculate current round and active segment index within the repeats
    // Index 0 is Prepare.
    // Index 1 to N represents segment repetitions.
    int activeRound = 1;
    int activeSegmentInRound = 1;
    final int workoutSegmentsCount = widget.segments.length;

    if (!isPrepare && currentSegment != null && workoutSegmentsCount > 0) {
      final int workoutIndex = _activeIntervalIndex - 1; // offset by 1 for Prepare
      activeRound = (workoutIndex ~/ workoutSegmentsCount) + 1;
      activeSegmentInRound = (workoutIndex % workoutSegmentsCount) + 1;
    }

    final totalRemaining = _totalWorkoutDuration - _totalWorkoutElapsed;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar with back button (acts as Stop too)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white70),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      AppLocalizations.of(context)!.workoutInProgress,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Main Ring Visualization
              Expanded(
                child: Center(
                  child: _isFinished
                      ? _buildFinishedWidget()
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final double maxDim = math.min(
                              constraints.maxWidth * 0.85,
                              constraints.maxHeight * 0.95,
                            );
                            final double size = math.min(maxDim, 360.0).clamp(0.0, 360.0);
                            final double innerClearRadius = math.max(0.0, size / 2 - 57);
                            return SizedBox(
                              width: size,
                              height: size,
                              child: Stack(
                                children: [
                                  // Custom Ring Painter
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: WorkoutPainter(
                                        allIntervals: _allIntervals,
                                        activeIntervalIndex: _activeIntervalIndex,
                                        activeIntervalElapsed: _activeIntervalElapsed,
                                        totalWorkoutElapsed: _totalWorkoutElapsed,
                                      ),
                                    ),
                                  ),
                                  // Text Content Inside the Circle
                                  Center(
                                    child: SizedBox(
                                      width: innerClearRadius * 1.72,
                                      height: innerClearRadius * 1.52,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: math.max(1.0, innerClearRadius * 1.72),
                                          ),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                currentSegment?.name.toUpperCase() ?? '',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w900,
                                                  color: currentSegment?.color ?? Colors.white,
                                                  letterSpacing: 2.0,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                _formatCountdown(
                                                  currentSegment?.duration ?? Duration.zero,
                                                  _activeIntervalElapsed,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 68,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                  fontFeatures: [FontFeature.tabularFigures()],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                AppLocalizations.of(context)!.remainingInSegment,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white38,
                                                  letterSpacing: 1.0,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                              Text(
                                                _formatDuration(totalRemaining),
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white60,
                                                ),
                                              ),
                                              Text(
                                                AppLocalizations.of(context)!.totalTimeRemaining,
                                                style: const TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white30,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),

              // Bottom Stats and Stop Button
              if (!_isFinished) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildBottomStatColumn(
                        title: AppLocalizations.of(context)!.round,
                        value: isPrepare ? '-' : '$activeRound / ${widget.repeats}',
                      ),
                      Container(height: 32, width: 1, color: Colors.white10),
                      _buildBottomStatColumn(
                        title: AppLocalizations.of(context)!.interval,
                        value: isPrepare
                            ? AppLocalizations.of(context)!.prepareSegment
                            : '$activeSegmentInRound / $workoutSegmentsCount',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Center-aligned Stop Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 36.0, left: 24.0, right: 24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Empty widget to balance the row and keep stop button centered
                      const SizedBox(width: 48),
                      
                      // Centered Play/Pause Button
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _isPaused
                                  ? Colors.blueAccent.withValues(alpha: 0.3)
                                  : Colors.amber.withValues(alpha: 0.3),
                              blurRadius: 18,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isPaused ? Colors.blueAccent : Colors.amber,
                            foregroundColor: Colors.white,
                            shape: const CircleBorder(),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: _isPaused ? _resumeTimer : _pauseTimer,
                          child: Icon(_isPaused ? Icons.play_arrow : Icons.pause, size: 36),
                        ),
                      ),
                      
                      // Sound Toggle Button on the right
                      IconButton(
                        iconSize: 28,
                        color: _isSoundEnabled ? Colors.white : Colors.white38,
                        icon: Icon(
                          _isSoundEnabled ? Icons.volume_up : Icons.volume_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _isSoundEnabled = !_isSoundEnabled;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomStatColumn({required String title, required String value}) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white38,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildFinishedWidget() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Glowing Check Icon
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success.withValues(alpha: 0.1),
                    border: Border.all(color: AppColors.success, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.success.withValues(alpha: 0.3),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.check, size: 48, color: AppColors.success),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                l10n.workoutComplete,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.awesomeJob,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.white60),
              ),
              const SizedBox(height: 40),
              // Stat Dashboard Box
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(l10n.totalRepeatsStat, l10n.roundsCount(widget.repeats)),
                    const Divider(color: Colors.white10, height: 24),
                    _buildSummaryRow(l10n.totalDurationStat, _formatDuration(_workoutOnlyDuration)),
                    const Divider(color: Colors.white10, height: 24),
                    _buildSummaryRow(l10n.workoutIntervalsStat, l10n.intervalsCount(widget.segments.length * widget.repeats)),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                  shadowColor: Colors.blueAccent.withValues(alpha: 0.4),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  l10n.backToSetupBtn,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 15, color: Colors.white60)),
        Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }
}
