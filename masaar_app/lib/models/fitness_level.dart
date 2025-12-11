// lib/models/fitness_level.dart

enum FitnessLevel { veryLow, low, medium, mediumHigh, high, athlete }

extension FitnessLevelX on FitnessLevel {
  String get asKey => switch (this) {
    FitnessLevel.veryLow => 'veryLow',
    FitnessLevel.low => 'low',
    FitnessLevel.medium => 'medium',
    FitnessLevel.mediumHigh => 'mediumHigh',
    FitnessLevel.high => 'high',
    FitnessLevel.athlete => 'athlete',
  };
}

class FitnessLevelSer {
  static FitnessLevel fromKey(String key) => switch (key) {
    'veryLow' => FitnessLevel.veryLow,
    'low' => FitnessLevel.low,
    'medium' => FitnessLevel.medium,
    'mediumHigh' => FitnessLevel.mediumHigh,
    'high' => FitnessLevel.high,
    'athlete' => FitnessLevel.athlete,
    _ => throw ArgumentError('Unknown FitnessLevel key: $key'),
  };
}
