// lib/models/body_info.dart
class BodyInfo {
  final DateTime dob;
  final double weightKg;
  final double targetWeightKg;
  final double heightCm;

  const BodyInfo({
    required this.dob,
    required this.weightKg,
    required this.targetWeightKg,
    required this.heightCm,
  });

  Map<String, dynamic> toJson() => {
    'dob': dob.toIso8601String(),
    'weight_kg': weightKg,
    'target_weight_kg': targetWeightKg,
    'height_cm': heightCm,
  };

  factory BodyInfo.fromJson(Map<String, dynamic> json) => BodyInfo(
    dob: DateTime.parse(json['dob'] as String),
    weightKg: (json['weight_kg'] as num).toDouble(),
    targetWeightKg: (json['target_weight_kg'] as num).toDouble(),
    heightCm: (json['height_cm'] as num).toDouble(),
  );
}
