import 'dart:async';

import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/routes/app_routes.dart';
import 'package:dumbel_gym/core/utils/qr_pass_helper.dart';
import 'package:dumbel_gym/features/admin/repositories/admin_repository.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

enum AdminUserFilter {
  all,
  pending,
  expiredSub,
  staff,
}

class AdminController extends GetxController {
  AdminController({
    AdminRepository? adminRepository,
    AuthenticationRepository? authRepository,
  })  : _repository = adminRepository ?? AdminRepository(),
        _authRepository = authRepository ?? AuthenticationRepository();

  final AdminRepository _repository;
  final AuthenticationRepository _authRepository;

  final currentTabIndex = 0.obs;
  final branchId = 'main_branch'.obs;

  final dailyStats = <DailyStatsModel>[].obs;
  final allUsers = <UserModel>[].obs;
  final plans = <PlanModel>[].obs;
  final recentSubscriptions = <SubscriptionModel>[].obs;

  final searchQuery = ''.obs;
  final userFilter = AdminUserFilter.all.obs;

  final isLoading = true.obs;
  final isBusy = false.obs;

  final List<StreamSubscription<dynamic>> _subs = [];

  @override
  void onInit() {
    super.onInit();
    _initAdminStreams();
  }

  Future<void> _initAdminStreams() async {
    final uid = _authRepository.currentUserId;
    if (uid != null) {
      try {
        final adminUser = await _authRepository.getUserModel(uid);
        final rawBranch = adminUser?.branchId?.trim();
        if (rawBranch != null && rawBranch.isNotEmpty) {
          branchId.value = rawBranch;
        }
      } catch (e) {
        debugPrint('Admin profile load error: $e');
      }
    }

    _bindBranchStreams(branchId.value);
  }

  void _bindBranchStreams(String activeBranchId) {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();

    _subs.addAll([
      _repository.watchDailyStats(activeBranchId).listen(
        (list) {
          dailyStats.assignAll(list);
          isLoading.value = false;
        },
        onError: (Object e) {
          isLoading.value = false;
          debugPrint('Daily stats stream error: $e');
        },
      ),
      _repository.watchAllUsers().listen(
        (list) {
          allUsers.assignAll(list);
          isLoading.value = false;
        },
        onError: (Object e) {
          isLoading.value = false;
          debugPrint('Users stream error: $e');
        },
      ),
      _repository.watchPlans(activeBranchId).listen(
        (list) => plans.assignAll(list),
        onError: (Object e) => debugPrint('Plans stream error: $e'),
      ),
      _repository.watchRecentSubscriptions().listen(
        (list) => recentSubscriptions.assignAll(list),
        onError: (Object e) => debugPrint('Subscriptions stream error: $e'),
      ),
    ]);
  }

  // =========================================================
  // Computed Analytics Metrics
  // =========================================================

  DailyStatsModel? get todayStats {
    final todayKey = AttendanceModel.formatDateKey(DateTime.now());
    for (final s in dailyStats) {
      if (s.dateKey == todayKey) return s;
    }
    return null;
  }

  double get todayRevenue => todayStats?.totalRevenue ?? 0;
  int get todayCheckIns => todayStats?.totalCheckIns ?? 0;
  int get todayNewSubs => todayStats?.newSubscriptionsCount ?? 0;

  double get last30DaysRevenue =>
      dailyStats.fold(0.0, (sum, s) => sum + s.totalRevenue);

  int get last30DaysCheckIns =>
      dailyStats.fold(0, (sum, s) => sum + s.totalCheckIns);

  int get last30DaysNewSubs =>
      dailyStats.fold(0, (sum, s) => sum + s.newSubscriptionsCount);

  List<UserModel> get membersOnly =>
      allUsers.where((u) => u.role == UserRole.member).toList();

  List<UserModel> get coaches => allUsers
      .where(
        (u) =>
            u.role == UserRole.coach &&
            u.accountStatus == AccountStatus.active,
      )
      .toList();

  int get activeSubscriptionsCount => membersOnly
      .where((m) => m.currentSubscription?.isActiveNow ?? false)
      .length;

  int get expiredSubscriptionsCount => membersOnly
      .where((m) => !(m.currentSubscription?.isActiveNow ?? false))
      .length;

  int get pendingApprovalsCount => allUsers
      .where((u) => u.accountStatus == AccountStatus.pendingApproval)
      .length;

  /// Revenue series for the last [days] ordered oldest -> today.
  List<DailyStatsModel> revenueSeries({int days = 14}) {
    final byDate = {for (final s in dailyStats) s.dateKey: s};
    final now = DateTime.now();
    return List.generate(days, (i) {
      final date = now.subtract(Duration(days: days - 1 - i));
      final key = AttendanceModel.formatDateKey(date);
      return byDate[key] ?? DailyStatsModel(dateKey: key);
    });
  }

  /// Totals by payment method across the fetched daily stats window.
  Map<PaymentMethod, double> get revenueByMethodTotals {
    final totals = <PaymentMethod, double>{
      PaymentMethod.cash: 0,
      PaymentMethod.instapay: 0,
      PaymentMethod.vodafoneCash: 0,
    };
    for (final s in dailyStats) {
      for (final method in PaymentMethod.values) {
        totals[method] =
            (totals[method] ?? 0) + (s.revenueByMethod[method.wireValue] ?? 0);
      }
    }
    return totals;
  }

  /// Aggregated check-ins by hour (6 AM -> 11 PM) across fetched daily stats.
  Map<int, int> get peakHoursCheckIns {
    final hours = {for (var h = 6; h <= 23; h++) h: 0};
    for (final stat in dailyStats) {
      stat.hourlyCheckIns.forEach((hourKey, count) {
        final h = int.tryParse(hourKey);
        if (h != null && hours.containsKey(h)) {
          hours[h] = (hours[h] ?? 0) + count;
        }
      });
    }
    return hours;
  }

  List<UserModel> get filteredUsers {
    final q = searchQuery.value.trim().toLowerCase();
    return allUsers.where((u) {
      final matchesFilter = switch (userFilter.value) {
        AdminUserFilter.all => true,
        AdminUserFilter.pending =>
          u.accountStatus == AccountStatus.pendingApproval,
        AdminUserFilter.expiredSub =>
          u.role == UserRole.member &&
              !(u.currentSubscription?.isActiveNow ?? false),
        AdminUserFilter.staff => u.role != UserRole.member,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return u.name.toLowerCase().contains(q) || u.phone.toLowerCase().contains(q);
    }).toList();
  }

  // =========================================================
  // Actions
  // =========================================================

  Future<void> _runAction({
    required Future<void> Function() action,
    required String successTitle,
    required String successMessage,
    bool closeOverlay = true,
  }) async {
    isBusy.value = true;
    try {
      await action();
      if (closeOverlay) Get.back<void>();
      Get.snackbar(successTitle, successMessage);
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> addPlan({
    required String name,
    required PlanType type,
    required int durationDays,
    required double price,
    int? sessionsCount,
  }) {
    final plan = PlanModel(
      id: '',
      branchId: branchId.value,
      name: name,
      type: type,
      durationDays: durationDays,
      price: price,
      sessionsCount: sessionsCount,
      maxFreezeDays: 0,
      isActive: true,
    );
    return _runAction(
      action: () => _repository.createPlan(plan),
      successTitle: 'تمت الإضافة',
      successMessage: 'تمت إضافة باقة "$name" بنجاح',
    );
  }

  Future<void> togglePlan(PlanModel plan, bool isActive) {
    return _runAction(
      action: () =>
          _repository.updatePlanActive(planId: plan.id, isActive: isActive),
      successTitle: 'تم التحديث',
      successMessage: isActive ? 'تم تفعيل الباقة' : 'تم إيقاف الباقة',
      closeOverlay: false,
    );
  }

  Future<void> deletePlan(PlanModel plan) {
    return _runAction(
      action: () => _repository.deletePlan(plan.id),
      successTitle: 'تم الحذف',
      successMessage: 'تم حذف باقة "${plan.name}"',
      closeOverlay: false,
    );
  }

  Future<void> updateUserAccount({
    required UserModel user,
    required UserRole role,
    required AccountStatus accountStatus,
    String? coachId,
    String? coachName,
    int? ptSessionsRemaining,
  }) {
    final needsSecret = accountStatus == AccountStatus.active &&
        (user.qrSecret == null || user.qrSecret!.isEmpty);
    final rawBranch = user.branchId?.trim();
    final targetBranch =
        (rawBranch != null && rawBranch.isNotEmpty) ? rawBranch : branchId.value;

    return _runAction(
      action: () => _repository.updateUserByAdmin(
        uid: user.uid,
        role: role,
        accountStatus: accountStatus,
        branchId: targetBranch,
        qrSecret: needsSecret ? QrPassHelper.generateSecret() : null,
        coachId: coachId,
        coachName: coachName,
        ptSessionsRemaining: ptSessionsRemaining,
      ),
      successTitle: 'تم الحفظ',
      successMessage: 'تم تحديث حساب ${user.name}',
    );
  }

  void openReceptionScanner() => Get.toNamed(AppRoutes.staffHome);

  Future<void> signOut() async {
    await _authRepository.signOut();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.onClose();
  }
}
