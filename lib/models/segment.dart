import 'package:material_ui/material_ui.dart';

class TimerSegment {
  final String id;
  final String name;
  final Duration duration;
  final Color color;

  TimerSegment({
    required this.id,
    required this.name,
    required this.duration,
    required this.color,
  });

  TimerSegment copyWith({
    String? id,
    String? name,
    Duration? duration,
    Color? color,
  }) {
    return TimerSegment(
      id: id ?? this.id,
      name: name ?? this.name,
      duration: duration ?? this.duration,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'duration_seconds': duration.inSeconds,
        'color_value': color.toARGB32(), // Modern non-deprecated color integer serialization
      };

  factory TimerSegment.fromJson(Map<String, dynamic> json) {
    return TimerSegment(
      id: json['id'] as String,
      name: json['name'] as String,
      duration: Duration(seconds: json['duration_seconds'] as int),
      color: Color(json['color_value'] as int),
    );
  }
}
