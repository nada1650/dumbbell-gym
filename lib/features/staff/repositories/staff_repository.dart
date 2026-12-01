import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/utils/qr_pass_helper.dart';

/// Handles Firestore operations for receptionists (approvals, QR check-in, renewals).
class StaffRepository {
  StaffRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<UserModel>> watchPendingMembers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: UserRole.member.wireValue)
        .where('accountStatus', isEqualTo: AccountStatus.pendingApproval.wireValue)
        .snapshots()
        .map((snap) => snap.docs.map(UserModel.fromFirestore).toList());
  }

  Future<void> approveMember({
    required String memberUid,
    required String branchId,
  }) async {
    await _firestore.collection('users').doc(memberUid).update({
      'accountStatus': AccountStatus.active.wireValue,
      'branchId': branchId,
      'qrSecret': QrPassHelper.generateSecret(),
    });
  }

  Future<UserModel?> getMemberById(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromFirestore(doc);
  }

  /// Searches members by name, phone number, or partial digits within branch rules.
  Future<List<UserModel>> searchMembers({
    required String query,
    required String branchId,
    required bool isAdmin,
  }) async {
    final snap = isAdmin
        ? await _firestore
            .collection('users')
            .where('role', isEqualTo: UserRole.member.wireValue)
            .limit(150)
            .get()
        : await _firestore
            .collection('users')
            .where('branchId', isEqualTo: branchId)
            .limit(150)
            .get();

    final trimmed = query.trim().toLowerCase();
    final digits = query.replaceAll(RegExp(r'\D'), '');

    return snap.docs.map(UserModel.fromFirestore).where((user) {
      if (user.role != UserRole.member) return false;
      if (trimmed.isEmpty) return true;
      final nameMatches = user.name.toLowerCase().contains(trimmed);
      final phoneDigits = user.phone.replaceAll(RegExp(r'\D'), '');
      final phoneMatches =
          user.phone.toLowerCase().contains(trimmed) ||
          (digits.isNotEmpty && phoneDigits.contains(digits));
      return nameMatches || phoneMatches;
    }).toList();
  }

  Stream<List<PlanModel>> watchActivePlans(String branchId) {
    // Filter only by branchId in Firestore to avoid requiring a composite index.
    return _firestore
        .collection('plans')
        .where('branchId', isEqualTo: branchId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(PlanModel.fromFirestore)
              .where((plan) => plan.isActive)
              .toList(),
        );
  }

  /// Creates a subscription, updates the member's `currentSubscription` snapshot,
  /// and increments daily revenue stats in a single atomic batch.
  Future<void> activateSubscription({
    required UserModel member,
    required PlanModel plan,
    required PaymentMethod paymentMethod,
    required String staffUid,
    String? branchIdOverride,
  }) async {
    final now = DateTime.now();
    final endDate = now.add(Duration(days: plan.durationDays));
    final rawMemberBranch = member.branchId?.trim();
    final rawOverride = branchIdOverride?.trim();
    final branchId = (rawMemberBranch != null && rawMemberBranch.isNotEmpty)
        ? rawMemberBranch
        : ((rawOverride != null && rawOverride.isNotEmpty)
            ? rawOverride
            : plan.branchId);
    final dateKey = AttendanceModel.formatDateKey(now);

    final subRef = _firestore.collection('subscriptions').doc();
    final userRef = _firestore.collection('users').doc(member.uid);
    final statsRef = _firestore
        .collection('branches')
        .doc(branchId)
        .collection('daily_stats')
        .doc(dateKey);

    final subscription = SubscriptionModel(
      id: subRef.id,
      userId: member.uid,
      userName: member.name,
      branchId: branchId,
      planId: plan.id,
      planName: plan.name,
      type: plan.type,
      amountPaid: plan.price,
      paymentMethod: paymentMethod,
      status: SubscriptionStatus.active,
      startDate: now,
      endDate: endDate,
      createdBy: staffUid,
      createdAt: now,
    );

    final summary = CurrentSubscriptionSummary(
      subscriptionId: subRef.id,
      planName: plan.name,
      status: SubscriptionStatus.active,
      startDate: now,
      endDate: endDate,
    );

    final batch = _firestore.batch();
    batch.set(subRef, subscription.toMap());
    batch.update(userRef, {
      'currentSubscription': summary.toMap(),
      if (rawMemberBranch == null || rawMemberBranch.isEmpty)
        'branchId': branchId,
      if (member.qrSecret == null || member.qrSecret!.isEmpty)
        'qrSecret': QrPassHelper.generateSecret(),
      if (plan.sessionsCount != null)
        'ptSessionsRemaining': FieldValue.increment(plan.sessionsCount!),
    });
    batch.set(
      statsRef,
      {
        'dateKey': dateKey,
        'newSubscriptionsCount': FieldValue.increment(1),
        'totalRevenue': FieldValue.increment(plan.price),
        'revenueByMethod': {
          paymentMethod.wireValue: FieldValue.increment(plan.price),
        },
      },
      SetOptions(merge: true),
    );

    await batch.commit();
  }

  /// Logs a QR check-in event and updates daily/live attendance counters.
  Future<void> recordCheckIn({
    required UserModel member,
    required AttendanceStatus status,
    required String staffUid,
    required String branchId,
  }) async {
    final now = DateTime.now();
    final dateKey = AttendanceModel.formatDateKey(now);
    final attendanceRef = _firestore.collection('attendance').doc();
    final userRef = _firestore.collection('users').doc(member.uid);
    final statsRef = _firestore
        .collection('branches')
        .doc(branchId)
        .collection('daily_stats')
        .doc(dateKey);
    final liveStatusRef = _firestore
        .collection('branches')
        .doc(branchId)
        .collection('live_status')
        .doc(dateKey);

    final entry = AttendanceModel(
      id: attendanceRef.id,
      userId: member.uid,
      userName: member.name,
      branchId: branchId,
      subscriptionId: member.currentSubscription?.subscriptionId,
      checkInAt: now,
      dateKey: dateKey,
      hour: now.hour,
      status: status,
      scannedBy: staffUid,
    );

    final batch = _firestore.batch();
    batch.set(attendanceRef, entry.toMap());

    if (status == AttendanceStatus.allowed) {
      batch.update(userRef, {'lastCheckInAt': Timestamp.fromDate(now)});
      batch.set(
        statsRef,
        {
          'dateKey': dateKey,
          'totalCheckIns': FieldValue.increment(1),
          'hourlyCheckIns': {
            now.hour.toString(): FieldValue.increment(1),
          },
        },
        SetOptions(merge: true),
      );
      batch.set(
        liveStatusRef,
        {
          'dateKey': dateKey,
          'totalToday': FieldValue.increment(1),
          'hourlyCounts': {
            now.hour.toString(): FieldValue.increment(1),
          },
          'updatedAt': Timestamp.fromDate(now),
        },
        SetOptions(merge: true),
      );
    }

    await batch.commit();
  }
}
