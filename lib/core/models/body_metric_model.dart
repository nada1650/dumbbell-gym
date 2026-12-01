import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/firestore_helpers.dart';

/// Represents a body measurement entry in `users/{uid}/body_metrics/{metricId}`.
class BodyMetricModel {
  const BodyMetricModel({
    required this.id,
    required this.weightKg,
    required this.heightCm,
    this.bodyFatPercent,
    this.musclePercent,
    this.chestCm,
    this.waistCm,
    this.armCm,
    this.thighCm,
    this.glutesCm,
    this.customMeasurements = const {},
    this.recordedBy,
    required this.recordedAt,
  });

  final String id;
  final double weightKg;
  final double heightCm;
  final double? bodyFatPercent;
  final double? musclePercent;
  final double? chestCm;
  final double? waistCm;
  final double? armCm;
  final double? thighCm;
  final double? glutesCm;
  final Map<String, double> customMeasurements;
  final String? recordedBy;
  final DateTime recordedAt;

  double? get bmi {
    if (heightCm <= 0) return null;
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  factory BodyMetricModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return BodyMetricModel(
      id: doc.id,
      weightKg: FirestoreHelpers.parseDouble(data['weightKg']) ?? 0,
      heightCm: FirestoreHelpers.parseDouble(data['heightCm']) ?? 0,
      bodyFatPercent: FirestoreHelpers.parseDouble(data['bodyFatPercent']),
      musclePercent: FirestoreHelpers.parseDouble(data['musclePercent']),
      chestCm: FirestoreHelpers.parseDouble(data['chestCm']),
      waistCm: FirestoreHelpers.parseDouble(data['waistCm']),
      armCm: FirestoreHelpers.parseDouble(data['armCm']),
      thighCm: FirestoreHelpers.parseDouble(data['thighCm']),
      glutesCm: FirestoreHelpers.parseDouble(data['glutesCm']),
      customMeasurements: parseCustomMeasurements(data['customMeasurements']),
      recordedBy: data['recordedBy'] as String?,
      recordedAt: FirestoreHelpers.parseDateTimeOrNow(data['recordedAt']),
    );
  }

  static Map<String, double> parseCustomMeasurements(dynamic raw) {
    if (raw is! Map) return const {};
    final result = <String, double>{};
    raw.forEach((key, value) {
      final name = key.toString().trim();
      final parsed = FirestoreHelpers.parseDouble(value);
      if (name.isNotEmpty && parsed != null) {
        result[name] = parsed;
      }
    });
    return result;
  }

  Map<String, dynamic> toMap() {
    return {
      'weightKg': weightKg,
      'heightCm': heightCm,
      if (bodyFatPercent != null) 'bodyFatPercent': bodyFatPercent,
      if (musclePercent != null) 'musclePercent': musclePercent,
      if (chestCm != null) 'chestCm': chestCm,
      if (waistCm != null) 'waistCm': waistCm,
      if (armCm != null) 'armCm': armCm,
      if (thighCm != null) 'thighCm': thighCm,
      if (glutesCm != null) 'glutesCm': glutesCm,
      if (customMeasurements.isNotEmpty)
        'customMeasurements': customMeasurements,
      if (recordedBy != null) 'recordedBy': recordedBy,
      'recordedAt': Timestamp.fromDate(recordedAt),
    };
  }
}
