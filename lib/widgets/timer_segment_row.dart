import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import '../models/segment.dart';
import '../theme/app_theme.dart';

/// Stateful widget representing a single segment row for fluid inline label editing.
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
        color: AppColors.surface,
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
