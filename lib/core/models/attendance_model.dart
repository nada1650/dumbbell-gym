import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/firestore_helpers.dart';

enum AttendanceStatus {
  allowed('allowed'),
  deniedExpired('denied_expired'),
  deniedFrozen('denied_frozen');

  const AttendanceStatus(this.wireValue);
  final String wireValue;

  static AttendanceStatus fromWire(dynamic value) => FirestoreHelpers.parseEnum(
        AttendanceStatus.values,
        value,
        (e) => e.wireValue,
        AttendanceStatus.deniedExpired,
      );
}

/// Represents a QR check-in event in `attendance/{checkInId}`.
class AttendanceModel {
  const AttendanceModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.branchId,
    this.subscriptionId,
    required this.checkInAt,
    required this.dateKey,
    required this.hour,
    required this.status,
    required this.scannedBy,
  });

  final String id;
  final String userId;
  final String userName;
  final String branchId;
  final String? subscriptionId;
  final DateTime checkInAt;
  final String dateKey;
  final int hour;
  final AttendanceStatus status;
  final String scannedBy;

  factory AttendanceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final checkInAt = FirestoreHelpers.parseDateTimeOrNow(data['checkInAt']);

    return AttendanceModel(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      userName: (data['userName'] as String?) ?? '',
      branchId: (data['branchId'] as String?) ?? '',
      subscriptionId: data['subscriptionId'] as String?,
      checkInAt: checkInAt,
      dateKey: (data['dateKey'] as String?) ?? formatDateKey(checkInAt),
      hour: FirestoreHelpers.parseInt(data['hour']) ?? checkInAt.hour,
      status: AttendanceStatus.fromWire(data['status']),
      scannedBy: (data['scannedBy'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'branchId': branchId,
      if (subscriptionId != null) 'subscriptionId': subscriptionId,
      'checkInAt': Timestamp.fromDate(checkInAt),
      'dateKey': dateKey,
      'hour': hour,
      'status': status.wireValue,
      'scannedBy': scannedBy,
    };
  }

  static String formatDateKey(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }
}
