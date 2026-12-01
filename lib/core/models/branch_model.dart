import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/firestore_helpers.dart';

/// Represents a gym branch in `branches/{branchId}`.
class BranchModel {
  const BranchModel({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    this.isActive = true,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
  final bool isActive;
  final DateTime createdAt;

  factory BranchModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return BranchModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      address: (data['address'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      isActive: (data['isActive'] as bool?) ?? true,
      createdAt: FirestoreHelpers.parseDateTimeOrNow(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'phone': phone,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// Daily aggregated metrics stored in `branches/{branchId}/daily_stats/{dateKey}`
/// to power Admin Panel charts without scanning raw attendance or subscription logs.
class DailyStatsModel {
  const DailyStatsModel({
    required this.dateKey,
    this.totalCheckIns = 0,
    this.newSubscriptionsCount = 0,
    this.totalRevenue = 0,
    this.revenueByMethod = const {},
    this.hourlyCheckIns = const {},
  });

  final String dateKey;
  final int totalCheckIns;
  final int newSubscriptionsCount;
  final double totalRevenue;
  final Map<String, double> revenueByMethod;
  final Map<String, int> hourlyCheckIns;

  factory DailyStatsModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawRevenueMap = data['revenueByMethod'];
    final rawHourlyMap = data['hourlyCheckIns'];

    return DailyStatsModel(
      dateKey: (data['dateKey'] as String?) ?? doc.id,
      totalCheckIns: FirestoreHelpers.parseInt(data['totalCheckIns']) ?? 0,
      newSubscriptionsCount:
          FirestoreHelpers.parseInt(data['newSubscriptionsCount']) ?? 0,
      totalRevenue: FirestoreHelpers.parseDouble(data['totalRevenue']) ?? 0,
      revenueByMethod: rawRevenueMap is Map
          ? rawRevenueMap.map(
              (k, v) => MapEntry(
                k.toString(),
                FirestoreHelpers.parseDouble(v) ?? 0,
              ),
            )
          : const {},
      hourlyCheckIns: rawHourlyMap is Map
          ? rawHourlyMap.map(
              (k, v) => MapEntry(
                k.toString(),
                FirestoreHelpers.parseInt(v) ?? 0,
              ),
            )
          : const {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dateKey': dateKey,
      'totalCheckIns': totalCheckIns,
      'newSubscriptionsCount': newSubscriptionsCount,
      'totalRevenue': totalRevenue,
      'revenueByMethod': revenueByMethod,
      'hourlyCheckIns': hourlyCheckIns,
    };
  }
}
