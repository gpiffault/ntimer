enum RepeatUnit { day, week, month, year }

enum MonthlyMode { dayOfMonth, nthWeekday, lastWeekday }

class Reminder {
  final String id;
  final String label;
  final int hour;
  final int minute;
  final bool isEnabled;
  final DateTime startDate;
  final DateTime? endDate;
  final int repeatInterval;
  final RepeatUnit repeatUnit;
  // Shown when repeatUnit == RepeatUnit.week
  final Set<int> daysOfWeek; // 1 = Monday, 7 = Sunday
  // Shown when repeatUnit == RepeatUnit.month
  final MonthlyMode monthlyMode;

  Reminder({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    this.isEnabled = true,
    required this.startDate,
    this.endDate,
    this.repeatInterval = 1,
    this.repeatUnit = RepeatUnit.week,
    this.daysOfWeek = const {},
    this.monthlyMode = MonthlyMode.dayOfMonth,
  });

  Reminder copyWith({
    String? id,
    String? label,
    int? hour,
    int? minute,
    bool? isEnabled,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    int? repeatInterval,
    RepeatUnit? repeatUnit,
    Set<int>? daysOfWeek,
    MonthlyMode? monthlyMode,
  }) {
    return Reminder(
      id: id ?? this.id,
      label: label ?? this.label,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      repeatInterval: repeatInterval ?? this.repeatInterval,
      repeatUnit: repeatUnit ?? this.repeatUnit,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      monthlyMode: monthlyMode ?? this.monthlyMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'hour': hour,
        'minute': minute,
        'is_enabled': isEnabled,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'repeat_interval': repeatInterval,
        'repeat_unit': repeatUnit.name,
        'days_of_week': daysOfWeek.toList()..sort(),
        'monthly_mode': monthlyMode.name,
      };

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      label: json['label'] as String,
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      isEnabled: json['is_enabled'] as bool? ?? true,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date'] as String) : null,
      repeatInterval: json['repeat_interval'] as int? ?? 1,
      repeatUnit: RepeatUnit.values.firstWhere(
        (e) => e.name == (json['repeat_unit'] as String?),
        orElse: () => RepeatUnit.week,
      ),
      daysOfWeek: (json['days_of_week'] as List<dynamic>?)?.map((e) => e as int).toSet() ?? {},
      monthlyMode: MonthlyMode.values.firstWhere(
        (e) => e.name == (json['monthly_mode'] as String?),
        orElse: () => MonthlyMode.dayOfMonth,
      ),
    );
  }
}
