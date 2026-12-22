import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reminder.dart';
import '../l10n/app_localizations.dart';

class ReminderEditScreen extends StatefulWidget {
  final Reminder? reminder;
  final Future<void> Function(Reminder)? onDelete;

  const ReminderEditScreen({super.key, this.reminder, this.onDelete});

  @override
  State<ReminderEditScreen> createState() => _ReminderEditScreenState();
}

class _ReminderEditScreenState extends State<ReminderEditScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _labelController;
  late TextEditingController _intervalController;
  
  late TimeOfDay _time;
  late DateTime _startDate;
  DateTime? _endDate;
  bool _hasEndDate = false;
  
  late RepeatUnit _repeatUnit;
  late Set<int> _daysOfWeek;
  late MonthlyMode _monthlyMode;



  @override
  void initState() {
    super.initState();
    final r = widget.reminder;
    
    _labelController = TextEditingController(text: r?.label ?? '');
    _intervalController = TextEditingController(text: (r?.repeatInterval ?? 1).toString());
    
    _time = r != null ? TimeOfDay(hour: r.hour, minute: r.minute) : TimeOfDay.now();
    _startDate = r?.startDate ?? DateTime.now();
    _endDate = r?.endDate;
    _hasEndDate = _endDate != null;
    
    _repeatUnit = r?.repeatUnit ?? RepeatUnit.week;
    
    // Default to the start date's day of week if creating a new weekly reminder
    _daysOfWeek = r?.daysOfWeek != null ? Set<int>.from(r!.daysOfWeek) : {_startDate.weekday};
    _monthlyMode = r?.monthlyMode ?? MonthlyMode.dayOfMonth;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  bool _isLastWeekday(DateTime date) {
    final lastDay = DateTime(date.year, date.month + 1, 0).day;
    return date.day + 7 > lastDay;
  }

  String _formatDate(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).format(date);
  }

  String _getNthWeekdayString(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final nth = (date.day - 1) ~/ 7 + 1;
    final ordList = l10n.ordinals.split(',');
    final ord = ordList[(nth - 1).clamp(0, 4)];
    final dow = DateFormat.EEEE(locale).format(date);
    return l10n.freqMonthlyOnNth('', ord, dow).trim();
  }

  String _getLastWeekdayString(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final dow = DateFormat.EEEE(locale).format(date);
    return l10n.freqMonthlyOnLast('', dow).trim();
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blueAccent,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _time = picked;
      });
    }
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blueAccent,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        
        // If we switched start date, the selected weekday has likely changed.
        // If the daysOfWeek only contained the old start date's weekday (common default), update it.
        // Also validate that if we aren't in a week of month last weekday, we reset the mode.
        if (_repeatUnit == RepeatUnit.week && _daysOfWeek.length <= 1) {
          _daysOfWeek = {_startDate.weekday};
        }
        
        if (_monthlyMode == MonthlyMode.lastWeekday && !_isLastWeekday(_startDate)) {
          _monthlyMode = MonthlyMode.nthWeekday;
        }

        if (_endDate != null) {
          final endDateOnly = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);
          if (endDateOnly.isBefore(picked)) {
            _endDate = picked;
          }
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final initial = _endDate ?? DateTime.now().add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(_startDate) ? _startDate : initial,
      firstDate: _startDate,
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blueAccent,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final interval = int.tryParse(_intervalController.text) ?? 1;
    
    // Ensure at least one weekday is selected for weekly repeat
    Set<int> finalDays = _daysOfWeek;
    if (_repeatUnit == RepeatUnit.week && finalDays.isEmpty) {
      finalDays = {_startDate.weekday};
    }

    final Reminder newReminder;
    if (widget.reminder != null) {
      newReminder = widget.reminder!.copyWith(
        label: _labelController.text.trim(),
        hour: _time.hour,
        minute: _time.minute,
        startDate: _startDate,
        endDate: _hasEndDate ? _endDate : null,
        clearEndDate: !_hasEndDate,
        repeatInterval: interval,
        repeatUnit: _repeatUnit,
        daysOfWeek: finalDays,
        monthlyMode: _monthlyMode,
      );
    } else {
      newReminder = Reminder(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        label: _labelController.text.trim(),
        hour: _time.hour,
        minute: _time.minute,
        isEnabled: true,
        startDate: _startDate,
        endDate: _hasEndDate ? _endDate : null,
        repeatInterval: interval,
        repeatUnit: _repeatUnit,
        daysOfWeek: finalDays,
        monthlyMode: _monthlyMode,
      );
    }

    Navigator.pop(context, newReminder);
  }

  Future<void> _delete() async {
    if (widget.reminder == null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(l10n.deleteReminderTitle),
        content: Text(l10n.deleteReminderConfirm(widget.reminder!.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelUppercase, style: const TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteUppercase, style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (widget.onDelete != null) {
        await widget.onDelete!(widget.reminder!);
      }
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.reminder != null;
    final hourStr = _time.hour.toString().padLeft(2, '0');
    final minuteStr = _time.minute.toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? l10n.editReminder : l10n.addReminder, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _delete,
            ),
        ],
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF020617)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Label Card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.label,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white60,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _labelController,
                          textCapitalization: TextCapitalization.sentences,
                          autofocus: widget.reminder == null,
                          style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            hintText: l10n.labelHint,
                            hintStyle: const TextStyle(color: Colors.white24),
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return l10n.enterLabelValidator;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Time Card
                  _buildCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.reminderTime,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white60,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.whenNotificationTriggers,
                              style: const TextStyle(fontSize: 12, color: Colors.white30),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: _selectTime,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.2)),
                            ),
                            child: Text(
                              '$hourStr:$minuteStr',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Colors.blueAccent,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Start Date Card
                  _buildCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.startDate,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white60,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.anchorDateRecurrence,
                              style: const TextStyle(fontSize: 12, color: Colors.white30),
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: _selectStartDate,
                          icon: const Icon(Icons.calendar_today, size: 16, color: Colors.white70),
                          label: Text(
                            _formatDate(context, _startDate),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Recurrence Rule Card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.recurrence,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white60,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Repeat Every X Unit
                        Row(
                          children: [
                            Text(l10n.repeatEveryUnit(_repeatUnit.name), style: const TextStyle(color: Colors.white70, fontSize: 15)),
                            const SizedBox(width: 12),
                            SizedBox(
                               width: 60,
                              child: TextFormField(
                                controller: _intervalController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: const Color(0xFF0F172A),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                                onChanged: (val) => setState(() {}),
                                validator: (val) {
                                  if (val == null || int.tryParse(val) == null || int.parse(val) <= 0) {
                                    return l10n.invalidIntervalValidator;
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F172A),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<RepeatUnit>(
                                    value: _repeatUnit,
                                    dropdownColor: const Color(0xFF1E293B),
                                    items: RepeatUnit.values.map((unit) {
                                      final interval = int.tryParse(_intervalController.text) ?? 1;
                                      String label = '';
                                      if (unit == RepeatUnit.day) label = interval == 1 ? l10n.day : l10n.days;
                                      if (unit == RepeatUnit.week) label = interval == 1 ? l10n.week : l10n.weeks;
                                      if (unit == RepeatUnit.month) label = interval == 1 ? l10n.month : l10n.months;
                                      if (unit == RepeatUnit.year) label = interval == 1 ? l10n.year : l10n.years;
                                      return DropdownMenuItem(
                                        value: unit,
                                        child: Text(label, style: const TextStyle(color: Colors.white)),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _repeatUnit = val;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        // Contextual options for week recurrence
                        if (_repeatUnit == RepeatUnit.week) ...[
                           const SizedBox(height: 20),
                           Text(l10n.occursOn, style: const TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.bold)),
                           const SizedBox(height: 10),
                           Row(
                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                             children: List.generate(7, (index) {
                               final dow = index + 1; // 1 = Monday
                               final isSelected = _daysOfWeek.contains(dow);
                               final weekdayShort = l10n.weekdayShortLetters.split(',');
                               return InkWell(
                                 onTap: () {
                                   setState(() {
                                     if (isSelected) {
                                       _daysOfWeek.remove(dow);
                                     } else {
                                       _daysOfWeek.add(dow);
                                     }
                                   });
                                 },
                                 customBorder: const CircleBorder(),
                                 child: Container(
                                   width: 38,
                                   height: 38,
                                   alignment: Alignment.center,
                                   decoration: BoxDecoration(
                                     shape: BoxShape.circle,
                                     color: isSelected ? Colors.blueAccent : const Color(0xFF0F172A),
                                     border: Border.all(
                                       color: isSelected ? Colors.blueAccent : Colors.white12,
                                     ),
                                   ),
                                   child: Text(
                                     weekdayShort[index],
                                     style: TextStyle(
                                       color: isSelected ? Colors.white : Colors.white60,
                                       fontWeight: FontWeight.bold,
                                       fontSize: 14,
                                     ),
                                   ),
                                 ),
                               );
                             }),
                           ),
                         ],

                        // Contextual options for month recurrence
                        if (_repeatUnit == RepeatUnit.month) ...[
                          const SizedBox(height: 20),
                          Text(l10n.monthlyRule, style: const TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<MonthlyMode>(
                                value: _monthlyMode,
                                isExpanded: true,
                                dropdownColor: const Color(0xFF1E293B),
                                items: [
                                  DropdownMenuItem(
                                    value: MonthlyMode.dayOfMonth,
                                    child: Text(l10n.onDayOfStartDate(_startDate.day), style: const TextStyle(color: Colors.white)),
                                  ),
                                  DropdownMenuItem(
                                    value: MonthlyMode.nthWeekday,
                                    child: Text(_getNthWeekdayString(context, _startDate), style: const TextStyle(color: Colors.white)),
                                  ),
                                  if (_isLastWeekday(_startDate))
                                    DropdownMenuItem(
                                      value: MonthlyMode.lastWeekday,
                                      child: Text(_getLastWeekdayString(context, _startDate), style: const TextStyle(color: Colors.white)),
                                    ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _monthlyMode = val;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Optional End Date Card
                  _buildCard(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.setEndDate,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white60,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.recurrenceCeasesHint,
                                  style: const TextStyle(fontSize: 12, color: Colors.white30),
                                ),
                              ],
                            ),
                            Transform.scale(
                              scale: 0.8,
                              child: Switch(
                                value: _hasEndDate,
                                activeThumbColor: Colors.blueAccent,
                                activeTrackColor: Colors.blueAccent.withValues(alpha: 0.2),
                                inactiveThumbColor: Colors.white30,
                                inactiveTrackColor: Colors.white10,
                                onChanged: (val) {
                                  setState(() {
                                    _hasEndDate = val;
                                    if (val && _endDate == null) {
                                      _endDate = DateTime(
                                        _startDate.year,
                                        _startDate.month,
                                        _startDate.day,
                                      ).add(const Duration(days: 30));
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        if (_hasEndDate) ...[
                          const SizedBox(height: 16),
                          const Divider(color: Colors.white10, height: 1),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(l10n.endDate, style: const TextStyle(color: Colors.white60, fontWeight: FontWeight.bold)),
                              OutlinedButton.icon(
                                onPressed: _selectEndDate,
                                icon: const Icon(Icons.calendar_today, size: 16, color: Colors.white70),
                                label: Text(
                                  _endDate != null ? _formatDate(context, _endDate!) : l10n.chooseDate,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.white12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      shadowColor: Colors.blueAccent.withValues(alpha: 0.4),
                      elevation: 8,
                    ),
                    child: Text(
                      isEdit ? l10n.saveChangesBtn : l10n.createReminderBtn,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
        ),
      ),
      child: child,
    );
  }
}
