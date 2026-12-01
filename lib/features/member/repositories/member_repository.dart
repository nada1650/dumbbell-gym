import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/models.dart';

/// Handles Firestore reads and writes for the member experience.
class MemberRepository {
  MemberRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  Stream<UserModel?> watchMemberProfile(String uid) {
    return _userDoc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Stream<List<AttendanceModel>> watchRecentAttendance(
    String uid, {
    int limit = 60,
  }) {
    // Filter only by userId and sort client-side so no composite index is required.
    return _firestore
        .collection('attendance')
        .where('userId', isEqualTo: uid)
        .limit(limit * 2)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(AttendanceModel.fromFirestore).toList();
      list.sort((a, b) => b.checkInAt.compareTo(a.checkInAt));
      return list.take(limit).toList();
    });
  }

  Stream<List<WorkoutModel>> watchWorkouts(String uid, {int limit = 20}) {
    return _userDoc(uid)
        .collection('workouts')
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(WorkoutModel.fromFirestore).toList());
  }

  Future<void> addWorkout({
    required String uid,
    required WorkoutModel workout,
  }) async {
    await _userDoc(uid).collection('workouts').add(workout.toMap());
  }

  Future<void> updateWorkout({
    required String uid,
    required WorkoutModel workout,
  }) async {
    await _userDoc(uid)
        .collection('workouts')
        .doc(workout.id)
        .update(workout.toMap());
  }

  Future<void> deleteWorkout({
    required String uid,
    required String workoutId,
  }) async {
    await _userDoc(uid).collection('workouts').doc(workoutId).delete();
  }

  Stream<List<BodyMetricModel>> watchBodyMetrics(String uid, {int limit = 15}) {
    return _userDoc(uid)
        .collection('body_metrics')
        .orderBy('recordedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(BodyMetricModel.fromFirestore).toList());
  }

  Future<void> addBodyMetric({
    required String uid,
    required BodyMetricModel metric,
  }) async {
    final batch = _firestore.batch();
    final metricRef = _userDoc(uid).collection('body_metrics').doc();
    batch.set(metricRef, metric.toMap());

    final summary = LatestMetricsSummary(
      weightKg: metric.weightKg,
      heightCm: metric.heightCm,
      bodyFatPercent: metric.bodyFatPercent,
      musclePercent: metric.musclePercent,
      chestCm: metric.chestCm,
      waistCm: metric.waistCm,
      armCm: metric.armCm,
      thighCm: metric.thighCm,
      glutesCm: metric.glutesCm,
      customMeasurements: metric.customMeasurements,
      updatedAt: metric.recordedAt,
    );
    batch.update(_userDoc(uid), {'latestMetrics': summary.toMap()});

    await batch.commit();
  }

  Stream<DietPlanModel?> watchActiveDietPlan(String uid) {
    return _userDoc(uid)
        .collection('diet_plans')
        .where('isActive', isEqualTo: true)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return DietPlanModel.fromFirestore(snap.docs.first);
    });
  }

  /// Watches today's branch check-in counts from `branches/{branchId}/live_status/{dateKey}`.
  Stream<Map<String, int>> watchTodayHourlyCrowd(String branchId) {
    final dateKey = AttendanceModel.formatDateKey(DateTime.now());
    return _firestore
        .collection('branches')
        .doc(branchId)
        .collection('live_status')
        .doc(dateKey)
        .snapshots()
        .map((doc) {
      final data = doc.data();
      if (data == null) return const <String, int>{};
      final rawHourly = data['hourlyCounts'];
      if (rawHourly is! Map) return const <String, int>{};
      return rawHourly.map(
        (k, v) => MapEntry(k.toString(), FirestoreHelpers.parseInt(v) ?? 0),
      );
    });
  }
}
