import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/firestore_helpers.dart';

enum PlanType {
  gym('gym'),
  privateCoaching('private_coaching');

  const PlanType(this.wireValue);
  final String wireValue;

  static PlanType fromWire(dynamic value) => FirestoreHelpers.parseEnum(
        PlanType.values,
        value,
        (e) => e.wireValue,
        PlanType.gym,
      );
}

/// Represents a membership or private-coaching package in `plans/{planId}`.
class PlanModel {
  const PlanModel({
    required this.id,
    required this.branchId,
    required this.name,
    required this.type,
    required this.durationDays,
    required this.price,
    this.sessionsCount,
    this.maxFreezeDays = 0,
    this.isActive = true,
  });

  final String id;
  final String branchId;
  final String name;
  final PlanType type;
  final int durationDays;
  final double price;
  final int? sessionsCount;
  final int maxFreezeDays;
  final bool isActive;

  factory PlanModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return PlanModel(
      id: doc.id,
      branchId: (data['branchId'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      type: PlanType.fromWire(data['type']),
      durationDays: FirestoreHelpers.parseInt(data['durationDays']) ?? 30,
      price: FirestoreHelpers.parseDouble(data['price']) ?? 0,
      sessionsCount: FirestoreHelpers.parseInt(data['sessionsCount']),
      maxFreezeDays: FirestoreHelpers.parseInt(data['maxFreezeDays']) ?? 0,
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'branchId': branchId,
      'name': name,
      'type': type.wireValue,
      'durationDays': durationDays,
      'price': price,
      if (sessionsCount != null) 'sessionsCount': sessionsCount,
      'maxFreezeDays': maxFreezeDays,
      'isActive': isActive,
    };
  }
}
