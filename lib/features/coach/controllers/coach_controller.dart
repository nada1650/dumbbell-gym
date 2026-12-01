import 'dart:async';

import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/routes/app_routes.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:dumbel_gym/features/coach/repositories/coach_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class CoachController extends GetxController {
  CoachController({
    CoachRepository? coachRepository,
    AuthenticationRepository? authRepository,
  })  : _repository = coachRepository ?? CoachRepository(),
        _authRepository = authRepository ?? AuthenticationRepository();

  final CoachRepository _repository;
  final AuthenticationRepository _authRepository;

  final trainees = <UserModel>[].obs;
  final searchQuery = ''.obs;
  final isLoading = true.obs;
  final isBusy = false.obs;

  final selectedTrainee = Rxn<UserModel>();
  final traineeDiets = <DietPlanModel>[].obs;
  final traineeMetrics = <BodyMetricModel>[].obs;
  final traineeWorkouts = <WorkoutModel>[].obs;

  StreamSubscription<List<UserModel>>? _traineesSub;
  final List<StreamSubscription<dynamic>> _detailSubs = [];

  @override
  void onInit() {
    super.onInit();
    _bindTrainees();
  }

  void _bindTrainees() {
    final uid = _authRepository.currentUserId;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    _traineesSub = _repository.watchTrainees(uid).listen(
      (list) {
        trainees.assignAll(list);
        isLoading.value = false;
        final current = selectedTrainee.value;
        if (current != null) {
          for (final item in list) {
            if (item.uid == current.uid) {
              selectedTrainee.value = item;
              break;
            }
          }
        }
      },
      onError: (Object error) {
        isLoading.value = false;
        debugPrint('Trainees stream error: $error');
      },
    );
  }

  List<UserModel> get filteredTrainees {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return trainees;
    return trainees
        .where(
          (t) =>
              t.name.toLowerCase().contains(q) ||
              t.phone.toLowerCase().contains(q),
        )
        .toList();
  }

  int get totalRemainingPtSessions =>
      trainees.fold(0, (sum, t) => sum + t.ptSessionsRemaining);

  void selectTrainee(UserModel trainee) {
    selectedTrainee.value = trainee;
    for (final s in _detailSubs) {
      s.cancel();
    }
    _detailSubs.clear();
    traineeDiets.clear();
    traineeMetrics.clear();
    traineeWorkouts.clear();

    _detailSubs.addAll([
      _repository.watchTraineeDietPlans(trainee.uid).listen(
        (list) => traineeDiets.assignAll(list),
        onError: (Object e) => debugPrint('Trainee diets stream error: $e'),
      ),
      _repository.watchTraineeMetrics(trainee.uid).listen(
        (list) => traineeMetrics.assignAll(list),
        onError: (Object e) => debugPrint('Trainee metrics stream error: $e'),
      ),
      _repository.watchTraineeWorkouts(trainee.uid).listen(
        (list) => traineeWorkouts.assignAll(list),
        onError: (Object e) => debugPrint('Trainee workouts stream error: $e'),
      ),
    ]);
  }

  Future<void> _runAction({
    required Future<void> Function() action,
    required String successTitle,
    required String successMessage,
    bool closeSheet = true,
  }) async {
    isBusy.value = true;
    try {
      await action();
      if (closeSheet) Get.back<void>();
      Get.snackbar(successTitle, successMessage);
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> saveDietPlan({
    required String memberUid,
    String existingId = '',
    required String title,
    required int targetCalories,
    required int proteinGrams,
    required int carbsGrams,
    required int fatsGrams,
    required List<DietMeal> meals,
  }) {
    final plan = DietPlanModel(
      id: existingId,
      title: title,
      coachId: _authRepository.currentUserId,
      isActive: true,
      targetCalories: targetCalories,
      proteinGrams: proteinGrams,
      carbsGrams: carbsGrams,
      fatsGrams: fatsGrams,
      meals: meals,
      updatedAt: DateTime.now(),
    );
    return _runAction(
      action: () => _repository.saveDietPlan(memberUid: memberUid, plan: plan),
      successTitle: 'تم الحفظ',
      successMessage: 'تم حفظ النظام الغذائي للمتدرب',
    );
  }

  Future<void> addTraineeMetric({
    required String memberUid,
    required double weightKg,
    required double heightCm,
    double? bodyFatPercent,
    double? musclePercent,
    double? chestCm,
    double? waistCm,
    double? armCm,
    double? thighCm,
    double? glutesCm,
  }) {
    final metric = BodyMetricModel(
      id: '',
      weightKg: weightKg,
      heightCm: heightCm,
      bodyFatPercent: bodyFatPercent,
      musclePercent: musclePercent,
      chestCm: chestCm,
      waistCm: waistCm,
      armCm: armCm,
      thighCm: thighCm,
      glutesCm: glutesCm,
      recordedBy: _authRepository.currentUserId,
      recordedAt: DateTime.now(),
    );
    return _runAction(
      action: () =>
          _repository.addTraineeMetric(memberUid: memberUid, metric: metric),
      successTitle: 'تم الحفظ',
      successMessage: 'تم تسجيل قياسات المتدرب',
    );
  }

  Future<void> assignWorkout({
    required String memberUid,
    required String title,
    required List<WorkoutExercise> exercises,
    String? notes,
  }) {
    final workout = WorkoutModel(
      id: '',
      title: title,
      date: DateTime.now(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      exercises: exercises,
    );
    return _runAction(
      action: () => _repository.addTraineeWorkout(
        memberUid: memberUid,
        workout: workout,
      ),
      successTitle: 'تم الحفظ',
      successMessage: 'تمت إضافة التمرين للمتدرب',
    );
  }

  Future<void> deductSession(UserModel trainee) {
    if (trainee.ptSessionsRemaining <= 0) {
      Get.snackbar('لا توجد حصص', 'رصيد الحصص المتبقية للمتدرب صفر');
      return Future.value();
    }
    final next = trainee.ptSessionsRemaining - 1;
    return _runAction(
      action: () => _repository.deductPtSession(
        memberUid: trainee.uid,
        nextRemaining: next,
      ),
      successTitle: 'تم خصم حصة',
      successMessage: 'المتبقي لـ ${trainee.name}: $next حصة',
      closeSheet: false,
    );
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    _traineesSub?.cancel();
    for (final s in _detailSubs) {
      s.cancel();
    }
    super.onClose();
  }
}
