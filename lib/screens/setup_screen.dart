import 'package:material_ui/material_ui.dart';
import '../models/segment.dart';
import '../models/timer_preset.dart';
import '../services/persistence_service.dart';
import '../theme/app_theme.dart';
import 'timer_screen.dart';
import 'presets_screen.dart';
import '../widgets/app_drawer.dart';
import '../widgets/color_picker_sheet.dart';
import '../widgets/duration_picker_sheet.dart';
import '../widgets/timer_segment_row.dart';
import '../l10n/app_localizations.dart';

export '../widgets/timer_segment_row.dart';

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
      color: AppColors.segmentPresetColors[0],
    ));
    _segments.add(TimerSegment(
      id: 'initial_rest',
      name: 'Rest',
      duration: const Duration(seconds: 30),
      color: AppColors.segmentPresetColors[1],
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
        backgroundColor: AppColors.surface,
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
        backgroundColor: AppColors.surface,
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
      color: AppColors.segmentPresetColors[
          _segments.length % AppColors.segmentPresetColors.length],
    ));
  }

  Future<void> _showColorPicker(TimerSegment segment) async {
    final selected = await showColorPickerSheet(
      context: context,
      segmentName: segment.name,
      selectedColor: segment.color,
    );
    if (selected == null || !mounted) return;
    setState(() {
      final idx = _segments.indexWhere((s) => s.id == segment.id);
      if (idx != -1) {
        _segments[idx] = segment.copyWith(color: selected);
      }
    });
    _persistSettings();
  }

  Future<void> _showDurationPicker(TimerSegment segment) async {
    final duration = await showDurationPickerSheet(
      context: context,
      segmentName: segment.name,
    );
    if (duration == null || !mounted) return;
    setState(() {
      final idx = _segments.indexWhere((s) => s.id == segment.id);
      if (idx != -1) {
        _segments[idx] = segment.copyWith(duration: duration);
      }
    });
    _persistSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(currentRoute: 'timer'),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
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
                      color: AppColors.surface,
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
                              color: AppColors.surface.withValues(alpha: 0.3),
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
                        color: AppColors.surface,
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
      backgroundColor: AppColors.surface,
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
          fillColor: AppColors.backgroundTop,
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
