import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/segment.dart';
import '../models/timer_preset.dart';
import '../services/persistence_service.dart';
import 'timer_screen.dart';
import 'presets_screen.dart';
import '../widgets/app_drawer.dart';
import '../l10n/app_localizations.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<TimerSegment> _segments = [];

  int _repeats = 6;
  bool _isSoundEnabled = true;
  final PersistenceService _persistenceService = PersistenceService();

  // Preset tracking
  TimerPreset? _currentPreset;
  List<TimerSegment> _baselineSegments = [];
  int _baselineRepeats = 6;
  int _segmentIdCounter = 0;

  String _nextSegmentId() =>
      '${DateTime.now().millisecondsSinceEpoch}_${_segmentIdCounter++}';

  bool get _isDirty {
    if (_currentPreset != null) {
      return _repeats != _currentPreset!.repeats ||
          !_areSegmentsEqual(_segments, _currentPreset!.segments);
    } else {
      return _repeats != _baselineRepeats ||
          !_areSegmentsEqual(_segments, _baselineSegments);
    }
  }

  bool _areSegmentsEqual(List<TimerSegment> a, List<TimerSegment> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].name != b[i].name ||
          a[i].duration.inSeconds != b[i].duration.inSeconds ||
          a[i].color.toARGB32() != b[i].color.toARGB32()) {
        return false;
      }
    }
    return true;
  }

  bool _localeApplied = false;

  @override
  void initState() {
    super.initState();
    _segments.add(TimerSegment(
      id: 'initial_work',
      name: 'Work',
      duration: const Duration(seconds: 30),
      color: _presetColors[0],
    ));
    _segments.add(TimerSegment(
      id: 'initial_rest',
      name: 'Rest',
      duration: const Duration(seconds: 30),
      color: _presetColors[1],
    ));
    _baselineSegments = List<TimerSegment>.from(_segments);
    _baselineRepeats = _repeats;
    _loadSavedSettings();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_localeApplied) {
      _localeApplied = true;
      for (int i = 0; i < _segments.length; i++) {
        if (_segments[i].id == 'initial_work' && _segments[i].name == 'Work') {
          _segments[i] = _segments[i].copyWith(name: AppLocalizations.of(context)!.presetWork);
        } else if (_segments[i].id == 'initial_rest' && _segments[i].name == 'Rest') {
          _segments[i] = _segments[i].copyWith(name: AppLocalizations.of(context)!.presetRest);
        }
      }
      if (_baselineSegments.isNotEmpty && _baselineSegments[0].id == 'initial_work') {
        _baselineSegments = List<TimerSegment>.from(_segments);
      }
    }
  }

  void _applyPreset(TimerPreset preset, {bool markDirty = false}) {
    _segments.clear();
    _segments.addAll(
      preset.segments.map((s) => s.copyWith(id: _nextSegmentId())),
    );
    _repeats = preset.repeats;
    _currentPreset = preset;
    if (markDirty) {
      _baselineSegments = [];
      _baselineRepeats = -1;
    } else {
      _baselineSegments = List<TimerSegment>.from(_segments);
      _baselineRepeats = _repeats;
    }
  }

  Future<void> _loadSavedSettings() async {
    final saved = await _persistenceService.loadSettings();
    if (!mounted) return;
    if (saved != null) {
      final activePresetId = saved['activePresetId'] as String?;
      final isDirtyVal = saved['isDirty'] as bool? ?? false;
      TimerPreset? matchedPreset;

      if (activePresetId != null) {
        final presets = await _persistenceService.loadPresets();
        if (!mounted) return;
        final matches = presets.where((p) => p.id == activePresetId);
        if (matches.isNotEmpty) {
          matchedPreset = matches.first;
        }
      }

      setState(() {
        _segments.clear();
        _segments.addAll(saved['segments'] as List<TimerSegment>);
        _repeats = saved['repeats'] as int;
        _isSoundEnabled = saved['isSoundEnabled'] as bool;
        _currentPreset = matchedPreset;
        
        if (matchedPreset == null && isDirtyVal) {
          _baselineSegments = [];
          _baselineRepeats = -1;
        } else {
          _baselineSegments = List<TimerSegment>.from(_segments);
          _baselineRepeats = _repeats;
        }
      });
    }
  }

  /// Persists current settings without marking as dirty.
  void _persistSettings() {
    _persistenceService.saveSettings(
      segments: _segments,
      repeats: _repeats,
      isSoundEnabled: _isSoundEnabled,
      activePresetId: _currentPreset?.id,
      isDirty: _isDirty,
    );
  }

  /// Returns true if the user chose to save or discard, false if cancelled.
  Future<bool> _checkUnsavedChanges() async {
    if (!_isDirty) return true;
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.unsavedChangesTitle,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          l10n.unsavedChangesContent,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: Text(l10n.cancel, style: const TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: Text(l10n.discard, style: const TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(context, 'save'),
            child: Text(l10n.save, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (result == 'save') {
      final saved = await _doSavePreset();
      return saved;
    } else if (result == 'discard') {
      return true;
    }
    return false; // cancelled
  }

  Future<bool> _doSavePreset() async {
    if (_currentPreset != null) {
      // Update existing preset in-place
      final updated = _currentPreset!.copyWith(
        segments: List<TimerSegment>.from(_segments),
        repeats: _repeats,
      );
      final presets = await _persistenceService.loadPresets();
      final idx = presets.indexWhere((p) => p.id == updated.id);
      if (idx != -1) {
        presets[idx] = updated;
      } else {
        presets.add(updated);
      }
      await _persistenceService.savePresets(presets);
      if (!mounted) return true;
      setState(() {
        _currentPreset = updated;
      });
      _persistSettings();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.presetSaved(updated.name))),
      );
      return true;
    } else {
      // No preset yet — ask for name
      return await _showNameDialogAndSave();
    }
  }

  Future<bool> _showNameDialogAndSave({String? initialName}) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _PresetNameDialog(
        initialName: initialName,
        title: initialName != null ? l10n.savePresetAsTitle : l10n.savePresetTitle,
        hintText: l10n.presetName,
        cancelLabel: l10n.cancel,
        saveLabel: l10n.save,
      ),
    );
    if (name == null || name.isEmpty) return false;
    final preset = TimerPreset(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      segments: List<TimerSegment>.from(_segments),
      repeats: _repeats,
      createdAt: DateTime.now(),
    );
    final presets = await _persistenceService.loadPresets();
    presets.add(preset);
    await _persistenceService.savePresets(presets);
    if (!mounted) return true;
    setState(() {
      _currentPreset = preset;
    });
    _persistSettings();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.presetSaved(name))),
    );
    return true;
  }

  void _onMenuSavePreset() {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.addSegmentBeforeSaving)),
      );
      return;
    }
    _doSavePreset();
  }

  void _onMenuSavePresetAs() {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.addSegmentBeforeSaving)),
      );
      return;
    }
    _showNameDialogAndSave(initialName: _currentPreset?.name);
  }

  void _onMenuNewPreset() async {
    final proceed = await _checkUnsavedChanges();
    if (!proceed || !mounted) return;
    setState(() {
      _segments.clear();
      _repeats = 6;
      _currentPreset = null;
      _baselineSegments = [];
      _baselineRepeats = 6;
    });
    _persistSettings();
  }

  void _onMenuDeletePreset() async {
    final l10n = AppLocalizations.of(context)!;
    if (_currentPreset == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noPresetToDelete)),
      );
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.deletePresetTitle,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          l10n.deletePresetWarning(_currentPreset!.name),
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel, style: const TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final presets = await _persistenceService.loadPresets();
    presets.removeWhere((p) => p.id == _currentPreset!.id);
    final deletedName = _currentPreset!.name;
    await _persistenceService.savePresets(presets);
    if (!mounted) return;
    setState(() {
      _currentPreset = null;
      _baselineSegments = [];
      _baselineRepeats = 6;
    });
    _persistSettings();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.presetDeletedWithName(deletedName))),
    );
  }

  void _navigateToPresets() async {
    final result = await Navigator.push<TimerPreset>(
      context,
      MaterialPageRoute(builder: (context) => const PresetsScreen()),
    );
    if (!mounted) return;

    if (_currentPreset != null) {
      final presets = await _persistenceService.loadPresets();
      if (!mounted) return;
      final matches = presets.where((p) => p.id == _currentPreset!.id);
      if (matches.isNotEmpty) {
        final matched = matches.first;
        if (matched.name != _currentPreset!.name) {
          setState(() {
            _currentPreset = matched;
          });
        }
      } else {
        setState(() {
          _currentPreset = null;
          _baselineSegments = [];
          _baselineRepeats = -1;
        });
        _persistSettings();
      }
    }

    if (result != null && mounted) {
      final proceed = await _checkUnsavedChanges();
      if (!proceed || !mounted) return;
      setState(() {
        _applyPreset(result, markDirty: false);
      });
      _persistSettings();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.loadedPreset(result.name))),
      );
    }
  }

  // Predefined beautiful neon colors for the color picker
  final List<Color> _presetColors = [
    const Color(0xFFFF5252), // Red
    const Color(0xFF69F0AE), // Green
    const Color(0xFF40C4FF), // Blue
    const Color(0xFFFFAB40), // Orange
    const Color(0xFFE040FB), // Purple
    const Color(0xFFFFD740), // Yellow
    const Color(0xFFFF4081), // Pink
    const Color(0xFF18FFFF), // Cyan
  ];

  // Predefined default names for new segments
  List<String> get _presetNames {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.presetWork,
      l10n.presetRest,
      l10n.presetRun,
      l10n.presetJump,
      l10n.presetDrink,
      l10n.presetEat,
      l10n.presetSing,
      l10n.presetSleep,
    ];
  }

  void _addSegment() {
    _segments.add(TimerSegment(
      id: _nextSegmentId(),
      name: _presetNames[_segments.length % _presetNames.length],
      duration: const Duration(seconds: 30),
      color: _presetColors[_segments.length % _presetColors.length],
    ));
  }

  // Helper methods to build custom keypad buttons
  Widget _buildKeypadButton(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadIconButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
        ),
        child: Icon(
          icon,
          size: 24,
          color: Colors.white70,
        ),
      ),
    );
  }

  void _showColorPicker(TimerSegment segment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF1E293B),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.chooseColorTitle(segment.name),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: _presetColors.length,
                itemBuilder: (context, index) {
                  final color = _presetColors[index];
                  final isSelected = segment.color.toARGB32() == color.toARGB32();
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        final idx = _segments.indexWhere((s) => s.id == segment.id);
                        if (idx != -1) {
                          _segments[idx] = segment.copyWith(color: color);
                        }
                      });
                      _persistSettings();
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: isSelected ? 0.5 : 0.1),
                            blurRadius: 8,
                            spreadRadius: isSelected ? 2 : 0,
                          )
                        ],
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.black, size: 24)
                          : null,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _showDurationPicker(TimerSegment segment) {
    String digits = "0000";
    String? errorMessage;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final displayMin = digits.substring(0, 2);
            final displaySec = digits.substring(2, 4);

            return Focus(
              autofocus: true,
              onKeyEvent: (FocusNode node, KeyEvent event) {
                if (event is KeyDownEvent) {
                  final key = event.logicalKey;
                  if (key == LogicalKeyboardKey.backspace) {
                    setModalState(() {
                      digits = '0${digits.substring(0, digits.length - 1)}';
                      errorMessage = null;
                    });
                    return KeyEventResult.handled;
                  } else if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
                    final int m = int.parse(displayMin);
                    final int s = int.parse(displaySec);
                    final totalSeconds = (m * 60) + s;
                    if (totalSeconds <= 0) {
                      setModalState(() {
                        errorMessage = AppLocalizations.of(context)!.durationGreaterZero;
                      });
                      return KeyEventResult.handled;
                    }
                    setState(() {
                      final idx = _segments.indexWhere((s) => s.id == segment.id);
                      if (idx != -1) {
                        _segments[idx] = segment.copyWith(duration: Duration(seconds: totalSeconds));
                      }
                    });
                    _persistSettings();
                    Navigator.pop(context);
                    return KeyEventResult.handled;
                  }

                  final digitKeys = {
                    LogicalKeyboardKey.digit0: 0, LogicalKeyboardKey.numpad0: 0,
                    LogicalKeyboardKey.digit1: 1, LogicalKeyboardKey.numpad1: 1,
                    LogicalKeyboardKey.digit2: 2, LogicalKeyboardKey.numpad2: 2,
                    LogicalKeyboardKey.digit3: 3, LogicalKeyboardKey.numpad3: 3,
                    LogicalKeyboardKey.digit4: 4, LogicalKeyboardKey.numpad4: 4,
                    LogicalKeyboardKey.digit5: 5, LogicalKeyboardKey.numpad5: 5,
                    LogicalKeyboardKey.digit6: 6, LogicalKeyboardKey.numpad6: 6,
                    LogicalKeyboardKey.digit7: 7, LogicalKeyboardKey.numpad7: 7,
                    LogicalKeyboardKey.digit8: 8, LogicalKeyboardKey.numpad8: 8,
                    LogicalKeyboardKey.digit9: 9, LogicalKeyboardKey.numpad9: 9,
                  };
                  final digit = digitKeys[key];

                  if (digit != null) {
                    setModalState(() {
                      digits = '$digits$digit';
                      if (digits.length > 4) {
                        digits = digits.substring(digits.length - 4);
                      }
                      errorMessage = null;
                    });
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E293B),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.editDurationTitle(segment.name),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white70),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Big display of digits
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          textBaseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          children: [
                            Text(
                              displayMin,
                              style: const TextStyle(
                                fontSize: 54,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'm',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white54,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              displaySec,
                              style: const TextStyle(
                                fontSize: 54,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              's',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white54,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Custom Shifting numeric keypad grid
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        childAspectRatio: 2.3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        children: [
                          for (var i = 1; i <= 9; i++)
                            _buildKeypadButton('$i', () {
                              setModalState(() {
                                digits = '$digits$i';
                                if (digits.length > 4) {
                                  digits = digits.substring(digits.length - 4);
                                }
                                errorMessage = null;
                              });
                            }),
                          _buildKeypadButton('00', () {
                            setModalState(() {
                              digits = '${digits}00';
                              if (digits.length > 4) {
                                digits = digits.substring(digits.length - 4);
                              }
                              errorMessage = null;
                            });
                          }),
                          _buildKeypadButton('0', () {
                            setModalState(() {
                              digits = '${digits}0';
                              if (digits.length > 4) {
                                digits = digits.substring(digits.length - 4);
                              }
                              errorMessage = null;
                            });
                          }),
                          _buildKeypadIconButton(Icons.backspace_outlined, () {
                            setModalState(() {
                              digits = '0${digits.substring(0, digits.length - 1)}';
                              errorMessage = null;
                            });
                          }),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (errorMessage != null) ...[
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else
                        const SizedBox(height: 8),
                      
                      // Confirm button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          final int m = int.parse(displayMin);
                          final int s = int.parse(displaySec);
                          final totalSeconds = (m * 60) + s;
                          if (totalSeconds <= 0) {
                            setModalState(() {
                              errorMessage = AppLocalizations.of(context)!.durationGreaterZero;
                            });
                            return;
                          }
                          setState(() {
                            final idx = _segments.indexWhere((s) => s.id == segment.id);
                            if (idx != -1) {
                              _segments[idx] = segment.copyWith(duration: Duration(seconds: totalSeconds));
                            }
                          });
                          _persistSettings();
                          Navigator.pop(context);
                        },
                        child: Text(
                          AppLocalizations.of(context)!.confirm,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(currentRoute: 'timer'),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF020617)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.timerTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    if (_currentPreset != null)
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4.0),
                            child: Text(
                              '${_currentPreset!.name}${_isDirty ? ' •' : ''}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white38,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                      ),
                    IconButton(
                      icon: const Icon(Icons.bookmarks_outlined, color: Colors.white70, size: 24),
                      tooltip: AppLocalizations.of(context)!.presetsTitle,
                      onPressed: _navigateToPresets,
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white70, size: 24),
                      color: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (value) {
                        switch (value) {
                          case 'save':
                            _onMenuSavePreset();
                          case 'save_as':
                            _onMenuSavePresetAs();
                          case 'new':
                            _onMenuNewPreset();
                          case 'delete':
                            _onMenuDeletePreset();
                        }
                      },
                      itemBuilder: (context) {
                        final l10n = AppLocalizations.of(context)!;
                        return [
                          if (_currentPreset != null && _isDirty)
                            PopupMenuItem(
                              value: 'save',
                              child: Row(
                                children: [
                                  const Icon(Icons.save_outlined, color: Colors.white70, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(l10n.savePresetMenu, style: const TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            ),
                          PopupMenuItem(
                            value: 'save_as',
                            child: Row(
                              children: [
                                const Icon(Icons.save_as_outlined, color: Colors.white70, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(l10n.savePresetAsMenu, style: const TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'new',
                            child: Row(
                              children: [
                                const Icon(Icons.add_circle_outline, color: Colors.white70, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(l10n.newPresetMenu, style: const TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(l10n.deletePresetMenu, style: const TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            ),
                          ),
                        ];
                      },
                    ),
                  ],
                ),
              ),

              // Reorderable list of segments
              Expanded(
                child: _segments.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.hourglass_empty, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context)!.noSegmentsYet,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white60, fontSize: 16),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
                                foregroundColor: Colors.blueAccent,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(color: Colors.blueAccent.withValues(alpha: 0.4), width: 1.5),
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _addSegment();
                                });
                                _persistSettings();
                              },
                              icon: const Icon(Icons.add),
                              label: Text(
                                AppLocalizations.of(context)!.addSegmentBtn,
                                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Theme(
                        data: Theme.of(context).copyWith(
                          canvasColor: Colors.transparent,
                        ),
                        child: ReorderableListView.builder(
                          buildDefaultDragHandles: false,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: _segments.length,
                          onReorderItem: (oldIndex, newIndex) {
                            if (oldIndex < 0 || oldIndex >= _segments.length) return;
                            setState(() {
                              final item = _segments.removeAt(oldIndex);
                              final insertIndex = newIndex.clamp(0, _segments.length);
                              _segments.insert(insertIndex, item);
                            });
                            _persistSettings();
                          },
                          footer: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B).withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.blueAccent.withValues(alpha: 0.4),
                                style: BorderStyle.solid,
                                width: 1.5,
                              ),
                            ),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _addSegment();
                                });
                                _persistSettings();
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.add, color: Colors.blueAccent),
                                    const SizedBox(width: 8),
                                    Text(
                                      AppLocalizations.of(context)!.addSegmentBtn,
                                      style: const TextStyle(
                                        color: Colors.blueAccent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          itemBuilder: (context, index) {
                            final segment = _segments[index];
                            return TimerSegmentRow(
                              key: ValueKey(segment.id),
                              segment: segment,
                              index: index,
                              onDelete: () {
                                setState(() {
                                  _segments.removeAt(index);
                                });
                                _persistSettings();
                              },
                              onChanged: (updated) {
                                setState(() {
                                  final idx = _segments.indexWhere((s) => s.id == updated.id);
                                  if (idx != -1) {
                                    _segments[idx] = updated;
                                  }
                                });
                                _persistSettings();
                              },
                              onColorTap: () => _showColorPicker(segment),
                              onTimeTap: () => _showDurationPicker(segment),
                            );
                          },
                        ),
                      ),
              ),

              // Controls Card (repeats indicator)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Column(
                  children: [
                    // Repeats counter
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.repeat, color: Colors.white60),
                              const SizedBox(width: 12),
                              Text(
                                AppLocalizations.of(context)!.workoutRepeats,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, color: Colors.white70),
                                onPressed: () {
                                  if (_repeats > 1) {
                                    setState(() => _repeats--);
                                    _persistSettings();
                                  }
                                },
                              ),
                              Container(
                                alignment: Alignment.center,
                                width: 36,
                                child: Text(
                                  _repeats.toString(),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, color: Colors.white70),
                                onPressed: () {
                                  setState(() => _repeats++);
                                  _persistSettings();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Play Button & Sound Toggle Section
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0, top: 12.0, left: 24.0, right: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Empty widget to balance the row and keep play button centered
                    const SizedBox(width: 48),
                    
                    // Centered Play Button
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withValues(alpha: 0.4),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          shape: const CircleBorder(),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () {
                          if (_segments.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(AppLocalizations.of(context)!.addSegmentToStart)),
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TimerScreen(
                                segments: _segments,
                                repeats: _repeats,
                                isSoundEnabled: _isSoundEnabled,
                              ),
                            ),
                          );
                        },
                        child: const Icon(Icons.play_arrow, size: 36),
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
                        _persistSettings();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Stateful Widget representing a single segment row for fluid inline label editing
class TimerSegmentRow extends StatefulWidget {
  final TimerSegment segment;
  final int index;
  final VoidCallback onDelete;
  final ValueChanged<TimerSegment> onChanged;
  final VoidCallback onColorTap;
  final VoidCallback onTimeTap;

  const TimerSegmentRow({
    super.key,
    required this.segment,
    required this.index,
    required this.onDelete,
    required this.onChanged,
    required this.onColorTap,
    required this.onTimeTap,
  });

  @override
  State<TimerSegmentRow> createState() => _TimerSegmentRowState();
}

class _TimerSegmentRowState extends State<TimerSegmentRow> {
  late TextEditingController _nameController;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.segment.name);
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant TimerSegmentRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync text only if name changed externally and this textfield is not currently focused by the user
    if (oldWidget.segment.name != widget.segment.name && !_focusNode.hasFocus) {
      _nameController.text = widget.segment.name;
    }
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      final trimmedName = _nameController.text.trim();
      if (trimmedName.isNotEmpty && trimmedName != widget.segment.name) {
        widget.onChanged(widget.segment.copyWith(name: trimmedName));
      } else {
        _nameController.text = widget.segment.name;
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
        ),
      ),
      child: Row(
        children: [
          // Drag handle on the left
          MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: ReorderableDragStartListener(
              index: widget.index,
              child: const Icon(Icons.drag_handle, color: Colors.white30),
            ),
          ),
          const SizedBox(width: 16),
          // Color bar indicator capsule (Click to select color)
          GestureDetector(
            onTap: widget.onColorTap,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                width: 14,
                height: 32,
                decoration: BoxDecoration(
                  color: widget.segment.color,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: widget.segment.color.withValues(alpha: 0.3),
                      blurRadius: 4,
                      spreadRadius: 1,
                    )
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Segment Name (editable in place)
          Expanded(
            child: TextField(
              controller: _nameController,
              focusNode: _focusNode,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintText: AppLocalizations.of(context)!.segmentLabelHint,
                hintStyle: const TextStyle(color: Colors.white30),
              ),
              textInputAction: TextInputAction.done,
              onChanged: (value) {
                final trimmed = value.trim();
                if (trimmed.isNotEmpty && trimmed != widget.segment.name) {
                  widget.onChanged(widget.segment.copyWith(name: trimmed));
                }
              },
              onSubmitted: (value) {
                final trimmed = value.trim();
                if (trimmed.isNotEmpty) {
                  widget.onChanged(widget.segment.copyWith(name: trimmed));
                } else {
                  _nameController.text = widget.segment.name;
                }
              },
            ),
          ),
          // Segment Duration digital pill (Click to open Android-style keypad)
          GestureDetector(
            onTap: widget.onTimeTap,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.02)),
                ),
                child: Text(
                  _formatDuration(widget.segment.duration),
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Delete Button
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
            onPressed: widget.onDelete,
          ),
        ],
      ),
    );
  }
}

class _PresetNameDialog extends StatefulWidget {
  final String? initialName;
  final String title;
  final String hintText;
  final String cancelLabel;
  final String saveLabel;

  const _PresetNameDialog({
    this.initialName,
    required this.title,
    required this.hintText,
    required this.cancelLabel,
    required this.saveLabel,
  });

  @override
  State<_PresetNameDialog> createState() => _PresetNameDialogState();
}

class _PresetNameDialogState extends State<_PresetNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    if (widget.initialName != null) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.initialName!.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isNotEmpty) {
      Navigator.pop(context, trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: const TextStyle(color: Colors.white30),
          filled: true,
          fillColor: const Color(0xFF0F172A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancelLabel, style: const TextStyle(color: Colors.white60)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _submit,
          child: Text(widget.saveLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
