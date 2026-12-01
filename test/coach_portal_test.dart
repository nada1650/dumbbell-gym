import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/theme/app_theme.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:dumbel_gym/features/coach/controllers/coach_controller.dart';
import 'package:dumbel_gym/features/coach/repositories/coach_repository.dart';
import 'package:dumbel_gym/features/coach/screens/coach_home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeAuthRepository extends Fake implements AuthenticationRepository {
  @override
  String? get currentUserId => 'coach_1';

  @override
  Future<void> signOut() async {}
}

class _FakeCoachRepository implements CoachRepository {
  @override
  Future<void> addTraineeMetric({
    required String memberUid,
    required BodyMetricModel metric,
  }) async {}

  @override
  Future<void> addTraineeWorkout({
    required String memberUid,
    required WorkoutModel workout,
  }) async {}

  @override
  Future<void> deductPtSession({
    required String memberUid,
    required int nextRemaining,
  }) async {}

  @override
  Future<void> saveDietPlan({
    required String memberUid,
    required DietPlanModel plan,
  }) async {}

  @override
  Stream<List<DietPlanModel>> watchTraineeDietPlans(String memberUid) =>
      const Stream.empty();

  @override
  Stream<List<BodyMetricModel>> watchTraineeMetrics(
    String memberUid, {
    int limit = 15,
  }) =>
      const Stream.empty();

  @override
  Stream<List<WorkoutModel>> watchTraineeWorkouts(
    String memberUid, {
    int limit = 20,
  }) =>
      const Stream.empty();

  @override
  Stream<List<UserModel>> watchTrainees(String coachUid) =>
      const Stream.empty();
}

class _TestCoachController extends CoachController {
  _TestCoachController()
      : super(
          coachRepository: _FakeCoachRepository(),
          authRepository: _FakeAuthRepository(),
        );

  @override
  void onInit() {
    super.onInit();
    isLoading.value = false;
    trainees.assignAll([
      UserModel(
        uid: 'm1',
        name: 'عمر خالد',
        phone: '+201001234567',
        role: UserRole.member,
        accountStatus: AccountStatus.active,
        coachId: 'coach_1',
        ptSessionsRemaining: 10,
        createdAt: DateTime(2026, 12, 1),
      ),
    ]);
  }
}

void main() {
  testWidgets('CoachHomeScreen opens TraineeDetailScreen and diet/metrics tabs',
      (tester) async {
    Get.testMode = true;
    Get.put<CoachController>(_TestCoachController());

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.darkTheme,
        home: const CoachHomeScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('بوابة الكوتش'), findsOneWidget);
    expect(find.text('عمر خالد'), findsOneWidget);
    expect(find.text('10 حصة'), findsOneWidget);

    await tester.tap(find.text('عمر خالد'));
    await tester.pumpAndSettle();

    expect(find.text('النظام الغذائي'), findsOneWidget);
    expect(find.text('خصم حصة (10)'), findsOneWidget);

    await tester.tap(find.text('إضافة دايت'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة نظام غذائي'), findsOneWidget);
    expect(find.text('إضافة وجبة'), findsOneWidget);
    Get.back<void>();
    await tester.pumpAndSettle();

    await tester.tap(find.text('القياسات'));
    await tester.pumpAndSettle();
    expect(find.text('تسجيل قياس'), findsOneWidget);

    await tester.tap(find.text('التمارين'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة تمرين'), findsOneWidget);

    await Get.delete<CoachController>(force: true);
    Get.reset();
  });
}
