import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/theme/app_theme.dart';
import 'package:dumbel_gym/features/admin/controllers/admin_controller.dart';
import 'package:dumbel_gym/features/admin/repositories/admin_repository.dart';
import 'package:dumbel_gym/features/admin/screens/admin_home_screen.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeAuthRepository extends Fake implements AuthenticationRepository {
  @override
  String? get currentUserId => 'admin_1';

  @override
  Future<UserModel?> getUserModel(String uid) async => null;

  @override
  Future<void> signOut() async {}
}

class _FakeAdminRepository implements AdminRepository {
  @override
  Future<void> createPlan(PlanModel plan) async {}

  @override
  Future<void> deletePlan(String planId) async {}

  @override
  Future<void> updatePlanActive({
    required String planId,
    required bool isActive,
  }) async {}

  @override
  Future<void> updateUserByAdmin({
    required String uid,
    required UserRole role,
    required AccountStatus accountStatus,
    required String branchId,
    String? qrSecret,
    String? coachId,
    String? coachName,
    int? ptSessionsRemaining,
  }) async {}

  @override
  Stream<List<UserModel>> watchAllUsers() => const Stream.empty();

  @override
  Stream<List<DailyStatsModel>> watchDailyStats(
    String branchId, {
    int limit = 30,
  }) =>
      const Stream.empty();

  @override
  Stream<List<PlanModel>> watchPlans(String branchId) => const Stream.empty();

  @override
  Stream<List<SubscriptionModel>> watchRecentSubscriptions({int limit = 40}) =>
      const Stream.empty();
}

class _TestAdminController extends AdminController {
  _TestAdminController()
      : super(
          adminRepository: _FakeAdminRepository(),
          authRepository: _FakeAuthRepository(),
        );

  @override
  void onInit() {
    super.onInit();
    isLoading.value = false;
    final todayKey = AttendanceModel.formatDateKey(DateTime.now());
    dailyStats.assignAll([
      DailyStatsModel(
        dateKey: todayKey,
        totalCheckIns: 34,
        newSubscriptionsCount: 3,
        totalRevenue: 2500,
        revenueByMethod: {'cash': 1500, 'instapay': 1000},
        hourlyCheckIns: {'18': 12, '19': 22},
      ),
    ]);
    plans.assignAll([
      const PlanModel(
        id: 'p1',
        branchId: 'main_branch',
        name: 'اشتراك 3 شهور',
        type: PlanType.gym,
        durationDays: 90,
        price: 1200,
      ),
    ]);
    allUsers.assignAll([
      UserModel(
        uid: 'm1',
        name: 'كريم أحمد',
        phone: '+201001112233',
        role: UserRole.member,
        accountStatus: AccountStatus.pendingApproval,
        createdAt: DateTime(2026, 12, 1),
      ),
    ]);
    recentSubscriptions.assignAll([
      SubscriptionModel(
        id: 's1',
        userId: 'm1',
        userName: 'أحمد محمود',
        branchId: 'main_branch',
        planId: 'p1',
        planName: 'اشتراك 3 شهور',
        type: PlanType.gym,
        amountPaid: 1200,
        paymentMethod: PaymentMethod.instapay,
        status: SubscriptionStatus.active,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 90)),
        createdBy: 'admin_1',
        createdAt: DateTime.now(),
      ),
    ]);
  }
}

void main() {
  testWidgets('AdminHomeScreen renders analytics, plans, users, and subscriptions',
      (tester) async {
    Get.testMode = true;
    Get.put<AdminController>(_TestAdminController());

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.darkTheme,
        home: const AdminHomeScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('لوحة تحكم صاحب الجيم'), findsOneWidget);
    expect(find.text('تحليل الإيرادات (آخر 14 يوم)'), findsOneWidget);
    expect(find.text('ساعات الذروة في الجيم (آخر 30 يوم)'), findsOneWidget);

    await tester.tap(find.text('الباقات'));
    await tester.pump();
    expect(find.text('اشتراك 3 شهور'), findsOneWidget);

    await tester.tap(find.text('إضافة باقة'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة باقة جديدة'), findsOneWidget);
    expect(find.textContaining('تجميد'), findsNothing);
    expect(find.textContaining('Freeze'), findsNothing);
    Get.back<void>();
    await tester.pumpAndSettle();

    await tester.tap(find.text('الأعضاء'));
    await tester.pump();
    expect(find.text('كريم أحمد'), findsOneWidget);

    await tester.tap(find.text('الاشتراكات'));
    await tester.pump();
    expect(find.text('أحمد محمود'), findsOneWidget);

    await Get.delete<AdminController>(force: true);
    Get.reset();
  });
}
