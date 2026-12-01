import 'dart:async';

import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/routes/app_routes.dart';
import 'package:dumbel_gym/core/services/subscription_notification_service.dart';
import 'package:dumbel_gym/core/utils/qr_pass_helper.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:dumbel_gym/features/member/repositories/member_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

enum CrowdLevel {
  quiet,
  moderate,
  busy,
}

class MemberController extends GetxController {
  MemberController({
    MemberRepository? memberRepository,
    AuthenticationRepository? authRepository,
    SubscriptionNotificationService? notificationService,
  })  : _repository = memberRepository ?? MemberRepository(),
        _authRepository = authRepository ?? AuthenticationRepository(),
        _notificationService =
            notificationService ?? SubscriptionNotificationService.instance;

  final MemberRepository _repository;
  final AuthenticationRepository _authRepository;
  final SubscriptionNotificationService _notificationService;

  final currentTabIndex = 0.obs;
  final member = Rxn<UserModel>();
  final attendanceList = <AttendanceModel>[].obs;
  final workouts = <WorkoutModel>[].obs;
  final bodyMetrics = <BodyMetricModel>[].obs;
  final activeDiet = Rxn<DietPlanModel>();
  final hourlyCrowdCounts = <String, int>{}.obs;
  final secondsToRotate = QrPassHelper.secondsUntilRotation().obs;
  final qrBucket = QrPassHelper.currentBucket().obs;

  final isProfileLoading = true.obs;
  final profileError = RxnString();
  final isSubmitting = false.obs;

  Timer? _qrTimer;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  StreamSubscription<Map<String, int>>? _crowdSub;
  String? _boundCrowdBranchId;

  @override
  void onInit() {
    super.onInit();
    _bindStreams();
    _qrTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      secondsToRotate.value = QrPassHelper.secondsUntilRotation();
      final bucket = QrPassHelper.currentBucket();
      if (qrBucket.value != bucket) {
        qrBucket.value = bucket;
      }
    });
  }

  void _bindStreams() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _crowdSub?.cancel();
    _crowdSub = null;
    _boundCrowdBranchId = null;

    final uid = _authRepository.currentUserId;
    if (uid == null) {
      isProfileLoading.value = false;
      profileError.value = 'لا توجد جلسة مستخدم نشطة.';
      return;
    }

    isProfileLoading.value = true;
    profileError.value = null;

    _subscriptions.addAll([
      _repository.watchMemberProfile(uid).listen(
        (value) {
          member.value = value;
          isProfileLoading.value = false;
          if (value == null) {
            profileError.value = 'لم يتم العثور على بيانات العضو.';
          } else {
            profileError.value = null;
            final rawBranch = value.branchId?.trim();
            final branchId =
                (rawBranch != null && rawBranch.isNotEmpty)
                    ? rawBranch
                    : 'main_branch';
            _bindCrowdStream(branchId);
            unawaited(
              _notificationService.syncExpiryReminder(value.currentSubscription),
            );
          }
        },
        onError: (Object error) {
          isProfileLoading.value = false;
          profileError.value = error.toString();
          debugPrint('Member profile stream error: $error');
        },
      ),
      _repository.watchRecentAttendance(uid).listen(
        (list) => attendanceList.assignAll(list),
        onError: (Object error) {
          debugPrint('Attendance stream error: $error');
        },
      ),
      _repository.watchWorkouts(uid).listen(
        (list) => workouts.assignAll(list),
        onError: (Object error) {
          debugPrint('Workouts stream error: $error');
        },
      ),
      _repository.watchBodyMetrics(uid).listen(
        (list) => bodyMetrics.assignAll(list),
        onError: (Object error) {
          debugPrint('Body metrics stream error: $error');
        },
      ),
      _repository.watchActiveDietPlan(uid).listen(
        (plan) => activeDiet.value = plan,
        onError: (Object error) {
          debugPrint('Diet plan stream error: $error');
        },
      ),
    ]);
  }

  void _bindCrowdStream(String branchId) {
    if (_boundCrowdBranchId == branchId) return;
    _boundCrowdBranchId = branchId;
    _crowdSub?.cancel();
    _crowdSub = _repository.watchTodayHourlyCrowd(branchId).listen(
      (counts) => hourlyCrowdCounts.assignAll(counts),
      onError: (Object error) {
        debugPrint('Live crowd stream error: $error');
      },
    );
  }

  /// Estimates active trainees in the gym from the current and previous hour check-ins.
  int get estimatedCrowdCount {
    final now = DateTime.now();
    final currentHour = hourlyCrowdCounts[now.hour.toString()] ?? 0;
    final prevHour =
        now.hour > 0 ? (hourlyCrowdCounts[(now.hour - 1).toString()] ?? 0) : 0;
    return currentHour + (prevHour * 0.5).round();
  }

  CrowdLevel get crowdLevel {
    final count = estimatedCrowdCount;
    if (count <= 10) return CrowdLevel.quiet;
    if (count <= 25) return CrowdLevel.moderate;
    return CrowdLevel.busy;
  }

  void retryLoad() => _bindStreams();

  String get qrPassPayload {
    final user = member.value;
    if (user == null) return '';
    final secret = user.qrSecret;
    if (secret == null || secret.isEmpty) return user.uid;
    return QrPassHelper.buildPayload(uid: user.uid, qrSecret: secret);
  }

  List<int> get last7DaysCounts => _dailyCountsForWindow(7);

  List<int> get last30DaysCounts => _dailyCountsForWindow(30);

  int get last30DaysVisitsCount =>
      last30DaysCounts.fold(0, (sum, count) => sum + count);

  List<int> _dailyCountsForWindow(int days) {
    final now = DateTime.now();
    final counts = <int>[];
    for (var offset = days - 1; offset >= 0; offset--) {
      final day = now.subtract(Duration(days: offset));
      final key = AttendanceModel.formatDateKey(day);
      final dayCount = attendanceList
          .where(
            (a) => a.dateKey == key && a.status == AttendanceStatus.allowed,
          )
          .length;
      counts.add(dayCount);
    }
    return counts;
  }

  Future<void> _submitMemberAction({
    required Future<void> Function(String uid) action,
    required String successTitle,
    required String successMessage,
    bool closeSheet = true,
  }) async {
    final uid = member.value?.uid ?? _authRepository.currentUserId;
    if (uid == null) return;

    isSubmitting.value = true;
    try {
      await action(uid);
      if (closeSheet) Get.back<void>();
      Get.snackbar(successTitle, successMessage);
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> logWorkout({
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
    return _submitMemberAction(
      action: (uid) => _repository.addWorkout(uid: uid, workout: workout),
      successTitle: 'تم الحفظ',
      successMessage: 'تم تسجيل التمرينة بنجاح',
    );
  }

  Future<void> updateWorkout({
    required WorkoutModel existing,
    required String title,
    required List<WorkoutExercise> exercises,
    String? notes,
  }) {
    final updated = WorkoutModel(
      id: existing.id,
      title: title,
      date: existing.date,
      durationMinutes: existing.durationMinutes,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      exercises: exercises,
    );
    return _submitMemberAction(
      action: (uid) => _repository.updateWorkout(uid: uid, workout: updated),
      successTitle: 'تم التحديث',
      successMessage: 'تم تعديل التمرينة بنجاح',
    );
  }

  Future<void> deleteWorkout(String workoutId) {
    return _submitMemberAction(
      action: (uid) => _repository.deleteWorkout(
        uid: uid,
        workoutId: workoutId,
      ),
      successTitle: 'تم الحذف',
      successMessage: 'تم حذف التمرينة بنجاح',
      closeSheet: false,
    );
  }

  Future<void> logBodyMetric({
    required double weightKg,
    required double heightCm,
    double? bodyFatPercent,
    double? musclePercent,
    double? chestCm,
    double? waistCm,
    double? armCm,
    double? thighCm,
    double? glutesCm,
    Map<String, double> customMeasurements = const {},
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
      customMeasurements: customMeasurements,
      recordedBy: member.value?.uid ?? _authRepository.currentUserId,
      recordedAt: DateTime.now(),
    );
    return _submitMemberAction(
      action: (uid) => _repository.addBodyMetric(uid: uid, metric: metric),
      successTitle: 'تم التحديث',
      successMessage: 'تم حفظ القياسات الجسمية',
    );
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    _qrTimer?.cancel();
    _crowdSub?.cancel();
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.onClose();
  }
}
