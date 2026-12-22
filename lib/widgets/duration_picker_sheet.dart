import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

Future<Duration?> showDurationPickerSheet({
  required BuildContext context,
  required String segmentName,
}) {
  String digits = '0000';
  String? errorMessage;

  return showModalBottomSheet<Duration>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final displayMin = digits.substring(0, 2);
          final displaySec = digits.substring(2, 4);

          void appendDigits(String newDigits) {
            setModalState(() {
              digits = '$digits$newDigits';
              if (digits.length > 4) {
                digits = digits.substring(digits.length - 4);
              }
              errorMessage = null;
            });
          }

          void backspace() {
            setModalState(() {
              digits = '0${digits.substring(0, digits.length - 1)}';
              errorMessage = null;
            });
          }

          void confirm() {
            final int m = int.parse(displayMin);
            final int s = int.parse(displaySec);
            final totalSeconds = (m * 60) + s;
            if (totalSeconds <= 0) {
              setModalState(() {
                errorMessage = AppLocalizations.of(context)!.durationGreaterZero;
              });
              return;
            }
            Navigator.pop(context, Duration(seconds: totalSeconds));
          }

          return Focus(
            autofocus: true,
            onKeyEvent: (FocusNode node, KeyEvent event) {
              if (event is KeyDownEvent) {
                final key = event.logicalKey;
                if (key == LogicalKeyboardKey.backspace) {
                  backspace();
                  return KeyEventResult.handled;
                } else if (key == LogicalKeyboardKey.enter ||
                    key == LogicalKeyboardKey.numpadEnter) {
                  confirm();
                  return KeyEventResult.handled;
                }

                final digitKeys = {
                  LogicalKeyboardKey.digit0: '0',
                  LogicalKeyboardKey.numpad0: '0',
                  LogicalKeyboardKey.digit1: '1',
                  LogicalKeyboardKey.numpad1: '1',
                  LogicalKeyboardKey.digit2: '2',
                  LogicalKeyboardKey.numpad2: '2',
                  LogicalKeyboardKey.digit3: '3',
                  LogicalKeyboardKey.numpad3: '3',
                  LogicalKeyboardKey.digit4: '4',
                  LogicalKeyboardKey.numpad4: '4',
                  LogicalKeyboardKey.digit5: '5',
                  LogicalKeyboardKey.numpad5: '5',
                  LogicalKeyboardKey.digit6: '6',
                  LogicalKeyboardKey.numpad6: '6',
                  LogicalKeyboardKey.digit7: '7',
                  LogicalKeyboardKey.numpad7: '7',
                  LogicalKeyboardKey.digit8: '8',
                  LogicalKeyboardKey.numpad8: '8',
                  LogicalKeyboardKey.digit9: '9',
                  LogicalKeyboardKey.numpad9: '9',
                };
                final digit = digitKeys[key];
                if (digit != null) {
                  appendDigits(digit);
                  return KeyEventResult.handled;
                }
              }
              return KeyEventResult.ignored;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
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
                          AppLocalizations.of(context)!.editDurationTitle(segmentName),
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

                    // Custom shifting numeric keypad grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      childAspectRatio: 2.3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        for (var i = 1; i <= 9; i++)
                          _KeypadButton(
                            label: '$i',
                            onTap: () => appendDigits('$i'),
                          ),
                        _KeypadButton(
                          label: '00',
                          onTap: () => appendDigits('00'),
                        ),
                        _KeypadButton(
                          label: '0',
                          onTap: () => appendDigits('0'),
                        ),
                        _KeypadIconButton(
                          icon: Icons.backspace_outlined,
                          onTap: backspace,
                        ),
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
                      onPressed: confirm,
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

class _KeypadButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _KeypadButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.backgroundTop,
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
}

class _KeypadIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _KeypadIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.backgroundTop,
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
}
