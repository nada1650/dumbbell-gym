import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/firestore_helpers.dart';
import 'package:dumbel_gym/core/models/plan_model.dart';

enum SubscriptionStatus {
  active('active'),
  expired('expired'),
  frozen('frozen'),
  cancelled('cancelled');

  const SubscriptionStatus(this.wireValue);
  final String wireValue;

  static SubscriptionStatus fromWire(dynamic value) =>
      FirestoreHelpers.parseEnum(
        SubscriptionStatus.values,
        value,
        (e) => e.wireValue,
        SubscriptionStatus.expired,
      );
}

enum PaymentMethod {
  cash('cash'),
  instapay('instapay'),
  vodafoneCash('vodafone_cash');

  const PaymentMethod(this.wireValue);
  final String wireValue;

  static PaymentMethod fromWire(dynamic value) => FirestoreHelpers.parseEnum(
        PaymentMethod.values,
        value,
        (e) => e.wireValue,
        PaymentMethod.cash,
      );
}

/// Represents a member subscription record in `subscriptions/{subscriptionId}`.
class SubscriptionModel {
  const SubscriptionModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.branchId,
    required this.planId,
    required this.planName,
    required this.type,
    this.coachId,
    required this.amountPaid,
    required this.paymentMethod,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String branchId;
  final String planId;
  final String planName;
  final PlanType type;
  final String? coachId;
  final double amountPaid;
  final PaymentMethod paymentMethod;
  final SubscriptionStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final String createdBy;
  final DateTime createdAt;

  bool get isActiveNow =>
      status == SubscriptionStatus.active && endDate.isAfter(DateTime.now());

  factory SubscriptionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return SubscriptionModel(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      userName: (data['userName'] as String?) ?? '',
      branchId: (data['branchId'] as String?) ?? '',
      planId: (data['planId'] as String?) ?? '',
      planName: (data['planName'] as String?) ?? '',
      type: PlanType.fromWire(data['type']),
      coachId: data['coachId'] as String?,
      amountPaid: FirestoreHelpers.parseDouble(data['amountPaid']) ?? 0,
      paymentMethod: PaymentMethod.fromWire(data['paymentMethod']),
      status: SubscriptionStatus.fromWire(data['status']),
      startDate: FirestoreHelpers.parseDateTimeOrNow(data['startDate']),
      endDate: FirestoreHelpers.parseDateTimeOrNow(data['endDate']),
      createdBy: (data['createdBy'] as String?) ?? '',
      createdAt: FirestoreHelpers.parseDateTimeOrNow(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'branchId': branchId,
      'planId': planId,
      'planName': planName,
      'type': type.wireValue,
      if (coachId != null) 'coachId': coachId,
      'amountPaid': amountPaid,
      'paymentMethod': paymentMethod.wireValue,
      'status': status.wireValue,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
