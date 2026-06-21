import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/segment.dart';
import '../models/timer_preset.dart';
import '../services/persistence_service.dart';
import 'timer_screen.dart';
import 'presets_screen.dart';
import '../widgets/app_drawer.dart';

class SetupScreen extends StatefulWidget {
  final TimerPreset? initialPreset;

  const SetupScreen({super.key, this.initialPreset});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<TimerSegment> _segments = [
    TimerSegment(
      id: 'work_default',
      name: 'Work',
      duration: const Duration(seconds: 40),
      color: const Color(0xFFFF5252), // Red Accent
    ),
    TimerSegment(
      id: 'rest_default',
      name: 'Rest',
      duration: const Duration(seconds: 20),
      color: const Color(0xFF69F0AE), // Green Accent
    ),
  ];

  int _repeats = 6;
  bool _isSoundEnabled = true;
  final PersistenceService _persistenceService = PersistenceService();

  // Preset tracking
  TimerPreset? _currentPreset;
  List<TimerSegment> _baselineSegments = [];
  int _baselineRepeats = 6;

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
          a[i].color.value != b[i].color.value) {
        return false;
      }
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialPreset != null) {
      _applyPreset(widget.initialPreset!, markDirty: false);
    }
    _loadSavedSettings();
  }

  void _applyPreset(TimerPreset preset, {bool markDirty = false}) {
    _segments.clear();
    _segments.addAll(preset.segments.map((s) => s.copyWith(
      id: '${DateTime.now().millisecondsSinceEpoch}_${_segments.length}',
    )));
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
    // If we have an initial preset, skip loading from shared prefs
    if (widget.initialPreset != null) {
      _persistSettings();
      return;
    }
    final saved = await _persistenceService.loadSettings();
    if (saved != null) {
      final activePresetId = saved['activePresetId'] as String?;
      final isDirtyVal = saved['isDirty'] as bool? ?? false;
      TimerPreset? matchedPreset;

      if (activePresetId != null) {
        final presets = await _persistenceService.loadPresets();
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

  void _saveSettings() {
    setState(() {
      _persistSettings();
    });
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
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Unsaved Changes',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'You have unsaved changes. What would you like to do?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: const Text('Discard', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(context, 'save'),
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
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
      setState(() {
        _currentPreset = updated;
      });
      _persistSettings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Preset "${updated.name}" saved')),
        );
      }
      return true;
    } else {
      // No preset yet — ask for name
      return await _showNameDialogAndSave();
    }
  }

  Future<bool> _showNameDialogAndSave({String? initialName}) async {
    final nameController = TextEditingController(text: initialName);
    if (initialName != null) {
      nameController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: initialName.length,
      );
    }
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            initialName != null ? 'Save Preset As' : 'Save Preset',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: nameController,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Preset name',
              hintStyle: const TextStyle(color: Colors.white30),
              filled: true,
              fillColor: const Color(0xFF0F172A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onSubmitted: (value) {
              final trimmed = value.trim();
              if (trimmed.isNotEmpty) Navigator.pop(context, trimmed);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final trimmed = nameController.text.trim();
                if (trimmed.isNotEmpty) Navigator.pop(context, trimmed);
              },
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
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
    setState(() {
      _currentPreset = preset;
    });
    _persistSettings();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preset "$name" saved')),
      );
    }
    return true;
  }

  void _onMenuSavePreset() {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one segment before saving.')),
      );
      return;
    }
    _doSavePreset();
  }

  void _onMenuSavePresetAs() {
    if (_segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one segment before saving.')),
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
    if (_currentPreset == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No preset to delete.')),
      );
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Preset',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Delete "${_currentPreset!.name}"? This cannot be undone.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final presets = await _persistenceService.loadPresets();
    presets.removeWhere((p) => p.id == _currentPreset!.id);
    await _persistenceService.savePresets(presets);
    final deletedName = _currentPreset!.name;
    setState(() {
      _currentPreset = null;
      _baselineSegments = [];
      _baselineRepeats = 6;
    });
    _persistSettings();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preset "$deletedName" deleted')),
      );
    }
  }

  void _navigateToPresets() async {
    final result = await Navigator.push<TimerPreset>(
      context,
      MaterialPageRoute(builder: (context) => const PresetsScreen()),
    );
    if (result != null && mounted) {
      final proceed = await _checkUnsavedChanges();
      if (!proceed || !mounted) return;
      setState(() {
        _applyPreset(result, markDirty: false);
      });
      _persistSettings();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Loaded "${result.name}"')),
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
                    'Choose Color - ${segment.name}',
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
                  final isSelected = segment.color.value == color.value;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        final idx = _segments.indexWhere((s) => s.id == segment.id);
                        if (idx != -1) {
                          _segments[idx] = segment.copyWith(color: color);
                        }
                      });
                      _saveSettings();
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
                    });
                    return KeyEventResult.handled;
                  } else if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
                    final int m = int.parse(displayMin);
                    final int s = int.parse(displaySec);
                    final totalSeconds = (m * 60) + s;
                    if (totalSeconds <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Duration must be greater than 0.')),
                      );
                      return KeyEventResult.handled;
                    }
                    setState(() {
                      final idx = _segments.indexWhere((s) => s.id == segment.id);
                      if (idx != -1) {
                        _segments[idx] = segment.copyWith(duration: Duration(seconds: totalSeconds));
                      }
                    });
                    _saveSettings();
                    Navigator.pop(context);
                    return KeyEventResult.handled;
                  }

                  int? digit;
                  if (key == LogicalKeyboardKey.digit0 || key == LogicalKeyboardKey.numpad0) digit = 0;
                  else if (key == LogicalKeyboardKey.digit1 || key == LogicalKeyboardKey.numpad1) digit = 1;
                  else if (key == LogicalKeyboardKey.digit2 || key == LogicalKeyboardKey.numpad2) digit = 2;
                  else if (key == LogicalKeyboardKey.digit3 || key == LogicalKeyboardKey.numpad3) digit = 3;
                  else if (key == LogicalKeyboardKey.digit4 || key == LogicalKeyboardKey.numpad4) digit = 4;
                  else if (key == LogicalKeyboardKey.digit5 || key == LogicalKeyboardKey.numpad5) digit = 5;
                  else if (key == LogicalKeyboardKey.digit6 || key == LogicalKeyboardKey.numpad6) digit = 6;
                  else if (key == LogicalKeyboardKey.digit7 || key == LogicalKeyboardKey.numpad7) digit = 7;
                  else if (key == LogicalKeyboardKey.digit8 || key == LogicalKeyboardKey.numpad8) digit = 8;
                  else if (key == LogicalKeyboardKey.digit9 || key == LogicalKeyboardKey.numpad9) digit = 9;

                  if (digit != null) {
                    setModalState(() {
                      digits = '$digits$digit';
                      if (digits.length > 4) {
                        digits = digits.substring(digits.length - 4);
                      }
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
                            'Edit Duration - ${segment.name}',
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
                              });
                            }),
                          _buildKeypadButton('00', () {
                            setModalState(() {
                              digits = '${digits}00';
                              if (digits.length > 4) {
                                digits = digits.substring(digits.length - 4);
                              }
                            });
                          }),
                          _buildKeypadButton('0', () {
                            setModalState(() {
                              digits = '${digits}0';
                              if (digits.length > 4) {
                                digits = digits.substring(digits.length - 4);
                              }
                            });
                          }),
                          _buildKeypadIconButton(Icons.backspace_outlined, () {
                            setModalState(() {
                              digits = '0${digits.substring(0, digits.length - 1)}';
                            });
                          }),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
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
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Duration must be greater than 0.')),
                            );
                            return;
                          }
                          setState(() {
                            final idx = _segments.indexWhere((s) => s.id == segment.id);
                            if (idx != -1) {
                              _segments[idx] = segment.copyWith(duration: Duration(seconds: totalSeconds));
                            }
                          });
                          _saveSettings();
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Confirm',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                      child: const Text(
                        'Timer',
                        style: TextStyle(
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
                      tooltip: 'Presets',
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
                      itemBuilder: (context) => [
                        if (_currentPreset != null && _isDirty)
                          PopupMenuItem(
                            value: 'save',
                            child: Row(
                              children: [
                                const Icon(Icons.save_outlined, color: Colors.white70, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text('Save Preset', style: const TextStyle(color: Colors.white)),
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
                                child: Text('Save Preset as...', style: const TextStyle(color: Colors.white)),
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
                                child: Text('New Preset', style: const TextStyle(color: Colors.white)),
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
                                child: Text('Delete Preset', style: const TextStyle(color: Colors.redAccent)),
                              ),
                            ],
                          ),
                        ),
                      ],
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
                            const Text(
                              'No segments yet.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white60, fontSize: 16),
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
                                  _segments.add(TimerSegment(
                                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                                    name: 'New Segment',
                                    duration: const Duration(seconds: 30),
                                    color: _presetColors[0],
                                  ));
                                });
                                _saveSettings();
                              },
                              icon: const Icon(Icons.add),
                              label: const Text(
                                'ADD SEGMENT',
                                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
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
                          itemCount: _segments.length + 1,
                          onReorder: (oldIndex, newIndex) {
                            if (oldIndex >= _segments.length) return;
                            if (newIndex > _segments.length) {
                              newIndex = _segments.length;
                            }
                            setState(() {
                              if (oldIndex < newIndex) {
                                newIndex -= 1;
                              }
                              final item = _segments.removeAt(oldIndex);
                              _segments.insert(newIndex, item);
                            });
                            _saveSettings();
                          },
                          itemBuilder: (context, index) {
                            if (index == _segments.length) {
                              return Container(
                                key: const ValueKey('add_segment_button'),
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
                                      _segments.add(TimerSegment(
                                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                                        name: 'New Segment',
                                        duration: const Duration(seconds: 30),
                                        color: _presetColors[_segments.length % _presetColors.length],
                                      ));
                                    });
                                    _saveSettings();
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add, color: Colors.blueAccent),
                                        SizedBox(width: 8),
                                        Text(
                                          'ADD SEGMENT',
                                          style: TextStyle(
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
                              );
                            }

                            final segment = _segments[index];
                            return TimerSegmentRow(
                              key: ValueKey(segment.id),
                              segment: segment,
                              index: index,
                              onDelete: () {
                                setState(() {
                                  _segments.removeAt(index);
                                });
                                _saveSettings();
                              },
                              onChanged: (updated) {
                                setState(() {
                                  _segments[index] = updated;
                                });
                                _saveSettings();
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
                          const Row(
                            children: [
                              Icon(Icons.repeat, color: Colors.white60),
                              SizedBox(width: 12),
                              Text(
                                'Workout Repeats',
                                style: TextStyle(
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
                                    _saveSettings();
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
                                  _saveSettings();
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
                              const SnackBar(content: Text('Please add at least one segment to start the timer.')),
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
                        _saveSettings();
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
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintText: 'Segment Label',
                hintStyle: TextStyle(color: Colors.white30),
              ),
              textInputAction: TextInputAction.done,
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
