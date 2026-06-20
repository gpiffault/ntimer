import 'segment.dart';

class TimerPreset {
  final String id;
  final String name;
  final List<TimerSegment> segments;
  final int repeats;
  final DateTime createdAt;

  TimerPreset({
    required this.id,
    required this.name,
    required this.segments,
    required this.repeats,
    required this.createdAt,
  });

  TimerPreset copyWith({
    String? id,
    String? name,
    List<TimerSegment>? segments,
    int? repeats,
    DateTime? createdAt,
  }) {
    return TimerPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      segments: segments ?? this.segments,
      repeats: repeats ?? this.repeats,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'segments': segments.map((s) => s.toJson()).toList(),
        'repeats': repeats,
        'created_at': createdAt.toIso8601String(),
      };

  factory TimerPreset.fromJson(Map<String, dynamic> json) {
    return TimerPreset(
      id: json['id'] as String,
      name: json['name'] as String,
      segments: (json['segments'] as List<dynamic>)
          .map((item) => TimerSegment.fromJson(item as Map<String, dynamic>))
          .toList(),
      repeats: json['repeats'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
