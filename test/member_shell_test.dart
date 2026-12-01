import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/theme/app_theme.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:dumbel_gym/features/member/controllers/member_controller.dart';
import 'package:dumbel_gym/features/member/repositories/member_repository.dart';
import 'package:dumbel_gym/features/member/screens/member_shell_screen.dart';
import 'package:dumbel_gym/features/member/screens/tabs/member_profile_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

class _FakeAuthRepository extends Fake implements AuthenticationRepository {
  @override
  String? get currentUserId => 'u1';

  @override
  Future<void> signOut() async {}
}

class _FakeMemberRepository implements MemberRepository {
  @override
  Future<void> addBodyMetric({
    required String uid,
    required BodyMetricModel metric,
  }) async {}

  @override
  Future<void> addWorkout({
    required String uid,
    required WorkoutModel workout,
  }) async {}

  @override
  Future<void> updateWorkout({
    required String uid,
    required WorkoutModel workout,
  }) async {}

  @override
  Future<void> deleteWorkout({
    required String uid,
    required String workoutId,
  }) async {}

  @override
  Stream<DietPlanModel?> watchActiveDietPlan(String uid) =>
      const Stream.empty();

  @override
  Stream<List<BodyMetricModel>> watchBodyMetrics(
    String uid, {
    int limit = 15,
  }) =>
      const Stream.empty();

  @override
  Stream<UserModel?> watchMemberProfile(String uid) => const Stream.empty();

  @override
  Stream<List<AttendanceModel>> watchRecentAttendance(
    String uid, {
    int limit = 60,
  }) =>
      const Stream.empty();

  @override
  Stream<List<WorkoutModel>> watchWorkouts(String uid, {int limit = 20}) =>
      const Stream.empty();

  @override
  Stream<Map<String, int>> watchTodayHourlyCrowd(String branchId) =>
      const Stream.empty();
}

class _TestMemberController extends MemberController {
  _TestMemberController()
      : super(
          memberRepository: _FakeMemberRepository(),
          authRepository: _FakeAuthRepository(),
        );

  @override
  void onInit() {
    super.onInit();
    isProfileLoading.value = false;
    member.value = UserModel(
      uid: 'u1',
      name: 'Test Member',
      phone: '+201000000000',
      role: UserRole.member,
      accountStatus: AccountStatus.active,
      createdAt: DateTime(2026, 12, 1),
      currentSubscription: CurrentSubscriptionSummary(
        subscriptionId: 'sub_1',
        planName: 'اشتراك شهري',
        status: SubscriptionStatus.active,
        startDate: DateTime.now().subtract(const Duration(days: 28)),
        endDate: DateTime.now().add(const Duration(days: 2, hours: 5)),
      ),
    );
    workouts.add(
      WorkoutModel(
        id: 'w1',
        title: 'جزء علوي',
        date: DateTime(2026, 12, 1),
        exercises: const [
          WorkoutExercise(
            name: 'بنش برس',
            sets: [ExerciseSet(reps: 10, weightKg: 60)],
          ),
        ],
      ),
    );
    bodyMetrics.assignAll([
      BodyMetricModel(
        id: 'm2',
        weightKg: 78,
        heightCm: 179,
        musclePercent: 42,
        bodyFatPercent: 15,
        recordedAt: DateTime(2026, 12, 1),
      ),
      BodyMetricModel(
        id: 'm1',
        weightKg: 80,
        heightCm: 179,
        musclePercent: 40,
        bodyFatPercent: 18,
        recordedAt: DateTime(2026, 11, 1),
      ),
    ]);
  }
}

void main() {
  testWidgets('MemberShellScreen switches between Pass, Workouts, and Profile',
      (tester) async {
    Get.testMode = true;
    Get.put<MemberController>(_TestMemberController());

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.darkTheme,
        home: const MemberShellScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('Test Member'), findsOneWidget);
    expect(find.text('تنبيه قرب انتهاء الاشتراك'), findsOneWidget);
    expect(find.text('حالة الجيم الآن'), findsOneWidget);
    expect(find.text('زيارات الجيم آخر 30 يوم'), findsOneWidget);
    expect(find.textContaining('نشط • متبقي'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);

    await tester.tap(find.text('تماريني'));
    await tester.pump();
    expect(find.text('النظام الغذائي والتمارين'), findsOneWidget);
    expect(find.text('جزء علوي'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('تعديل التمرينة'), findsOneWidget);
    expect(find.text('تحديث التمرينة'), findsOneWidget);
    Get.back<void>();
    await tester.pumpAndSettle();

    await tester.tap(find.text('سجّل تمرينة'));
    await tester.pumpAndSettle();
    expect(find.text('تسجيل تمرينة اليوم'), findsOneWidget);
    await tester.tap(find.text('إضافة مجموعة'));
    await tester.pump();
    expect(find.text('م2'), findsOneWidget);
    await tester.ensureVisible(find.text('إضافة تمرين آخر'));
    await tester.tap(find.text('إضافة تمرين آخر'));
    await tester.pump();
    expect(find.text('إضافة مجموعة'), findsNWidgets(2));
    Get.back<void>();
    await tester.pumpAndSettle();

    await tester.tap(find.text('المتجر'));
    await tester.pump();
    expect(find.text('Coming Soon • قريباً'), findsOneWidget);

    await tester.tap(find.text('حسابي'));
    await tester.pump();
    expect(find.text('ملفي الشخصي'), findsOneWidget);
    expect(find.text('Glutes'), findsOneWidget);

    final profileScrollable = find.descendant(
      of: find.byType(MemberProfileTab),
      matching: find.byType(Scrollable),
    );
    await tester.drag(profileScrollable, const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('تطور القياسات'), findsOneWidget);

    await tester.tap(find.text('العضل').last);
    await tester.pump();
    expect(find.text('+2.0 %'), findsOneWidget);

    await tester.drag(profileScrollable, const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(find.text('سجل القياسات السابقة'), findsOneWidget);
    expect(find.text('2 سجل'), findsOneWidget);

    await tester.drag(profileScrollable, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تحديث'));
    await tester.pumpAndSettle();
    expect(find.text('تحديث القياسات الجسمية'), findsOneWidget);
    await tester.ensureVisible(find.text('إضافة قياس مخصص'));
    await tester.tap(find.text('إضافة قياس مخصص'));
    await tester.pump();
    expect(find.text('قياسات مخصصة أخرى'), findsOneWidget);

    await Get.delete<MemberController>(force: true);
    Get.reset();
  });
}
