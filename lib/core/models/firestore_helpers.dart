import 'package:cloud_firestore/cloud_firestore.dart';

/// Shared parsing helpers for converting Firestore document values to Dart types.
class FirestoreHelpers {
  FirestoreHelpers._();

  static DateTime? parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static DateTime parseDateTimeOrNow(dynamic value) {
    return parseDateTime(value) ?? DateTime.now();
  }

  static Timestamp? toTimestamp(DateTime? value) {
    return value == null ? null : Timestamp.fromDate(value);
  }

  static double? parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Resolves an enum value by matching [wireName] via [toWire], or returns [fallback].
  static T parseEnum<T>(
    List<T> values,
    dynamic raw,
    String Function(T value) toWire,
    T fallback,
  ) {
    if (raw is! String) return fallback;
    for (final item in values) {
      if (toWire(item) == raw) return item;
    }
    return fallback;
  }
}
