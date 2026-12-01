import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/body_metric_model.dart';
import 'package:dumbel_gym/core/models/firestore_helpers.dart';
import 'package:dumbel_gym/core/models/subscription_model.dart';

enum UserRole {
  member('member'),
  coach('coach'),
  receptionist('receptionist'),
  admin('admin');

  const UserRole(this.wireValue);
  final String wireValue;

  static UserRole fromWire(dynamic value) => FirestoreHelpers.parseEnum(
        UserRole.values,
        value,
        (e) => e.wireValue,
        UserRole.member,
      );
}

enum AccountStatus {
  pendingApproval('pending_approval'),
  active('active'),
  suspended('suspended');

  const AccountStatus(this.wireValue);
  final String wireValue;

  static AccountStatus fromWire(dynamic value) => FirestoreHelpers.parseEnum(
        AccountStatus.values,
        value,
        (e) => e.wireValue,
        AccountStatus.pendingApproval,
      );
}

/// Denormalized summary of the member's active or latest subscription on `users/{uid}`.
class CurrentSubscriptionSummary {
  const CurrentSubscriptionSummary({
    required this.subscriptionId,
    required this.planName,
    required this.status,
    required this.startDate,
    required this.endDate,
  });

  final String subscriptionId;
  final String planName;
  final SubscriptionStatus status;
  final DateTime startDate;
  final DateTime endDate;

  bool get isActiveNow =>
      status == SubscriptionStatus.active && endDate.isAfter(DateTime.now());

  int get daysRemaining {
    final diff = endDate.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  factory CurrentSubscriptionSummary.fromMap(Map<String, dynamic> map) {
    return CurrentSubscriptionSummary(
      subscriptionId: (map['subscriptionId'] as String?) ?? '',
      planName: (map['planName'] as String?) ?? '',
      status: SubscriptionStatus.fromWire(map['status']),
      startDate: FirestoreHelpers.parseDateTimeOrNow(map['startDate']),
      endDate: FirestoreHelpers.parseDateTimeOrNow(map['endDate']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subscriptionId': subscriptionId,
      'planName': planName,
      'status': status.wireValue,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
    };
  }
}

/// Denormalized snapshot of the member's most recent body measurements.
class LatestMetricsSummary {
  const LatestMetricsSummary({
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
    required this.updatedAt,
  });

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
  final DateTime updatedAt;

  factory LatestMetricsSummary.fromMap(Map<String, dynamic> map) {
    return LatestMetricsSummary(
      weightKg: FirestoreHelpers.parseDouble(map['weightKg']) ?? 0,
      heightCm: FirestoreHelpers.parseDouble(map['heightCm']) ?? 0,
      bodyFatPercent: FirestoreHelpers.parseDouble(map['bodyFatPercent']),
      musclePercent: FirestoreHelpers.parseDouble(map['musclePercent']),
      chestCm: FirestoreHelpers.parseDouble(map['chestCm']),
      waistCm: FirestoreHelpers.parseDouble(map['waistCm']),
      armCm: FirestoreHelpers.parseDouble(map['armCm']),
      thighCm: FirestoreHelpers.parseDouble(map['thighCm']),
      glutesCm: FirestoreHelpers.parseDouble(map['glutesCm']),
      customMeasurements:
          BodyMetricModel.parseCustomMeasurements(map['customMeasurements']),
      updatedAt: FirestoreHelpers.parseDateTimeOrNow(map['updatedAt']),
    );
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
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

/// Represents a document in `users/{uid}` for members, coaches, receptionists, and admins.
class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.role,
    required this.accountStatus,
    this.branchId,
    this.photoUrl,
    this.qrSecret,
    this.coachId,
    this.coachName,
    this.ptSessionsRemaining = 0,
    this.currentSubscription,
    this.latestMetrics,
    this.lastCheckInAt,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String phone;
  final UserRole role;
  final AccountStatus accountStatus;
  final String? branchId;
  final String? photoUrl;
  final String? qrSecret;
  final String? coachId;
  final String? coachName;
  final int ptSessionsRemaining;
  final CurrentSubscriptionSummary? currentSubscription;
  final LatestMetricsSummary? latestMetrics;
  final DateTime? lastCheckInAt;
  final DateTime createdAt;

  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserModel.fromMap(data, fallbackId: doc.id);
  }

  factory UserModel.fromMap(
    Map<String, dynamic> map, {
    String? fallbackId,
  }) {
    final subMap = map['currentSubscription'];
    final metricsMap = map['latestMetrics'];

    return UserModel(
      uid: (map['uid'] as String?) ?? fallbackId ?? '',
      name: (map['name'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      role: UserRole.fromWire(map['role']),
      accountStatus: AccountStatus.fromWire(map['accountStatus']),
      branchId: map['branchId'] as String?,
      photoUrl: map['photoUrl'] as String?,
      qrSecret: map['qrSecret'] as String?,
      coachId: map['coachId'] as String?,
      coachName: map['coachName'] as String?,
      ptSessionsRemaining:
          FirestoreHelpers.parseInt(map['ptSessionsRemaining']) ?? 0,
      currentSubscription: subMap is Map
          ? CurrentSubscriptionSummary.fromMap(
              Map<String, dynamic>.from(subMap),
            )
          : null,
      latestMetrics: metricsMap is Map
          ? LatestMetricsSummary.fromMap(
              Map<String, dynamic>.from(metricsMap),
            )
          : null,
      lastCheckInAt: FirestoreHelpers.parseDateTime(map['lastCheckInAt']),
      createdAt: FirestoreHelpers.parseDateTimeOrNow(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'role': role.wireValue,
      'accountStatus': accountStatus.wireValue,
      'branchId': branchId,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (qrSecret != null) 'qrSecret': qrSecret,
      if (coachId != null) 'coachId': coachId,
      if (coachName != null) 'coachName': coachName,
      'ptSessionsRemaining': ptSessionsRemaining,
      if (currentSubscription != null)
        'currentSubscription': currentSubscription!.toMap(),
      if (latestMetrics != null) 'latestMetrics': latestMetrics!.toMap(),
      if (lastCheckInAt != null)
        'lastCheckInAt': Timestamp.fromDate(lastCheckInAt!),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
