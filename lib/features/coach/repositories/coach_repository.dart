import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dumbel_gym/core/models/models.dart';

/// Handles Firestore reads and writes for Private Coaches managing assigned trainees.
class CoachRepository {
  CoachRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  Stream<List<UserModel>> watchTrainees(String coachUid) {
    return _firestore
        .collection('users')
        .where('coachId', isEqualTo: coachUid)
        .snapshots()
        .map((snap) => snap.docs.map(UserModel.fromFirestore).toList());
  }

  Stream<List<DietPlanModel>> watchTraineeDietPlans(String memberUid) {
    return _userDoc(memberUid)
        .collection('diet_plans')
        .orderBy('updatedAt', descending: true)
        .limit(10)
        .snapshots()
        .map((snap) => snap.docs.map(DietPlanModel.fromFirestore).toList());
  }

  /// Saves a diet plan for [memberUid] and deactivates older active plans if [plan.isActive].
  Future<void> saveDietPlan({
    required String memberUid,
    required DietPlanModel plan,
  }) async {
    final col = _userDoc(memberUid).collection('diet_plans');
    final batch = _firestore.batch();

    if (plan.isActive) {
      final activeSnap = await col.where('isActive', isEqualTo: true).get();
      for (final doc in activeSnap.docs) {
        if (doc.id != plan.id) {
          batch.update(doc.reference, {'isActive': false});
        }
      }
    }

    final docRef = plan.id.isEmpty ? col.doc() : col.doc(plan.id);
    batch.set(docRef, plan.toMap());
    await batch.commit();
  }

  Stream<List<BodyMetricModel>> watchTraineeMetrics(
    String memberUid, {
    int limit = 15,
  }) {
    return _userDoc(memberUid)
        .collection('body_metrics')
        .orderBy('recordedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(BodyMetricModel.fromFirestore).toList());
  }

  Future<void> addTraineeMetric({
    required String memberUid,
    required BodyMetricModel metric,
  }) async {
    final batch = _firestore.batch();
    final metricRef = _userDoc(memberUid).collection('body_metrics').doc();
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
    batch.update(_userDoc(memberUid), {'latestMetrics': summary.toMap()});
    await batch.commit();
  }

  Stream<List<WorkoutModel>> watchTraineeWorkouts(
    String memberUid, {
    int limit = 20,
  }) {
    return _userDoc(memberUid)
        .collection('workouts')
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(WorkoutModel.fromFirestore).toList());
  }

  Future<void> addTraineeWorkout({
    required String memberUid,
    required WorkoutModel workout,
  }) async {
    await _userDoc(memberUid).collection('workouts').add(workout.toMap());
  }

  Future<void> deductPtSession({
    required String memberUid,
    required int nextRemaining,
  }) async {
    await _userDoc(memberUid).update({
      'ptSessionsRemaining': nextRemaining < 0 ? 0 : nextRemaining,
    });
  }
}
