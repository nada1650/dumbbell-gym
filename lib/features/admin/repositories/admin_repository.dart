import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/models.dart';

/// Handles Firestore reads and writes for the Gym Owner Admin Panel.
class AdminRepository {
  AdminRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<DailyStatsModel>> watchDailyStats(
    String branchId, {
    int limit = 30,
  }) {
    return _firestore
        .collection('branches')
        .doc(branchId)
        .collection('daily_stats')
        .orderBy('dateKey', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(DailyStatsModel.fromFirestore).toList());
  }

  Stream<List<UserModel>> watchAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(UserModel.fromFirestore).toList());
  }

  Stream<List<PlanModel>> watchPlans(String branchId) {
    return _firestore
        .collection('plans')
        .where('branchId', isEqualTo: branchId)
        .snapshots()
        .map((snap) => snap.docs.map(PlanModel.fromFirestore).toList());
  }

  Future<void> createPlan(PlanModel plan) async {
    await _firestore.collection('plans').add(plan.toMap());
  }

  Future<void> updatePlanActive({
    required String planId,
    required bool isActive,
  }) async {
    await _firestore
        .collection('plans')
        .doc(planId)
        .update({'isActive': isActive});
  }

  Future<void> deletePlan(String planId) async {
    await _firestore.collection('plans').doc(planId).delete();
  }

  Future<void> updateUserByAdmin({
    required String uid,
    required UserRole role,
    required AccountStatus accountStatus,
    required String branchId,
    String? qrSecret,
    String? coachId,
    String? coachName,
    int? ptSessionsRemaining,
  }) async {
    final updates = <String, dynamic>{
      'role': role.wireValue,
      'accountStatus': accountStatus.wireValue,
      'branchId': branchId,
      'qrSecret': ?qrSecret,
      'coachId': coachId,
      'coachName': coachName,
      'ptSessionsRemaining': ?ptSessionsRemaining,
    };
    await _firestore.collection('users').doc(uid).update(updates);
  }

  Stream<List<SubscriptionModel>> watchRecentSubscriptions({int limit = 40}) {
    return _firestore
        .collection('subscriptions')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(SubscriptionModel.fromFirestore).toList());
  }
}
