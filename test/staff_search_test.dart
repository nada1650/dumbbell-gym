import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:dumbel_gym/features/staff/controllers/staff_controller.dart';
import 'package:dumbel_gym/features/staff/repositories/staff_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeAuthRepository extends Fake implements AuthenticationRepository {
  @override
  String? get currentUserId => 'staff_1';

  @override
  Future<void> signOut() async {}
}

class _FakeStaffRepository implements StaffRepository {
  final List<UserModel> members = [
    UserModel(
      uid: 'u1',
      name: 'أحمد علي',
      phone: '+201001112233',
      role: UserRole.member,
      accountStatus: AccountStatus.active,
      branchId: 'main_branch',
      createdAt: DateTime(2026, 12, 1),
    ),
    UserModel(
      uid: 'u2',
      name: 'أحمد حسن',
      phone: '+201009998877',
      role: UserRole.member,
      accountStatus: AccountStatus.active,
      branchId: 'main_branch',
      createdAt: DateTime(2026, 12, 1),
    ),
  ];

  @override
  Future<void> activateSubscription({
    required UserModel member,
    required PlanModel plan,
    required PaymentMethod paymentMethod,
    required String staffUid,
    String? branchIdOverride,
  }) async {}

  @override
  Future<void> approveMember({
    required String memberUid,
    required String branchId,
  }) async {}

  @override
  Future<UserModel?> getMemberById(String uid) async {
    for (final m in members) {
      if (m.uid == uid) return m;
    }
    return null;
  }

  @override
  Future<void> recordCheckIn({
    required UserModel member,
    required AttendanceStatus status,
    required String staffUid,
    required String branchId,
  }) async {}

  @override
  Future<List<UserModel>> searchMembers({
    required String query,
    required String branchId,
    required bool isAdmin,
  }) async {
    final q = query.trim().toLowerCase();
    final digits = query.replaceAll(RegExp(r'\D'), '');
    return members.where((m) {
      final phoneDigits = m.phone.replaceAll(RegExp(r'\D'), '');
      return m.name.toLowerCase().contains(q) ||
          (digits.isNotEmpty && phoneDigits.contains(digits));
    }).toList();
  }

  @override
  Stream<List<PlanModel>> watchActivePlans(String branchId) =>
      const Stream.empty();

  @override
  Stream<List<UserModel>> watchPendingMembers() => const Stream.empty();
}

void main() {
  test('StaffController searches members by name and phone number', () async {
    Get.testMode = true;
    final controller = StaffController(
      staffRepository: _FakeStaffRepository(),
      authRepository: _FakeAuthRepository(),
    );
    Get.put<StaffController>(controller);

    // Multiple matches by shared first name
    await controller.lookupScannedPayload('أحمد');
    expect(controller.searchResults.length, 2);
    expect(controller.scannedMember.value, isNull);

    // Selecting one from search results
    controller.selectSearchedMember(controller.searchResults.first);
    expect(controller.scannedMember.value?.uid, 'u1');
    expect(controller.searchResults, isEmpty);

    // Single match by local Egyptian phone number
    await controller.lookupScannedPayload('01009998877');
    expect(controller.scannedMember.value?.uid, 'u2');
    expect(controller.searchResults, isEmpty);

    await Get.delete<StaffController>(force: true);
    Get.reset();
  });
}
