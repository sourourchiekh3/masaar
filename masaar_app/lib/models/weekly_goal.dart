// lib/models/weekly_goal.dart
enum StartOfWeek { sunday, monday, saturday }

class WeeklyGoal {
  final int daysPerWeek;        // 1..7
  final StartOfWeek startOfWeek;

  const WeeklyGoal({
    required this.daysPerWeek,
    required this.startOfWeek,
  });

  Map<String, dynamic> toJson() => {
    'days_per_week': daysPerWeek,
    'start_of_week': startOfWeek.name, // 'sunday' | 'monday' | 'saturday'
  };

  factory WeeklyGoal.fromJson(Map<String, dynamic> json) {
    final days = (json['days_per_week'] as num?)?.toInt() ?? 3;
    final sowStr = (json['start_of_week'] as String?) ?? 'sunday';
    final sow = StartOfWeek.values.firstWhere(
          (e) => e.name == sowStr,
      orElse: () => StartOfWeek.sunday,
    );
    return WeeklyGoal(daysPerWeek: days, startOfWeek: sow);
  }
}
