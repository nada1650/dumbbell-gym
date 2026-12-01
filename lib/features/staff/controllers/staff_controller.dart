import 'dart:async';

import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/routes/app_routes.dart';
import 'package:dumbel_gym/core/utils/qr_pass_helper.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:dumbel_gym/features/staff/repositories/staff_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StaffController extends GetxController {
  StaffController({
    StaffRepository? staffRepository,
    AuthenticationRepository? authRepository,
  })  : _repository = staffRepository ?? StaffRepository(),
        _authRepository = authRepository ?? AuthenticationRepository();

  final StaffRepository _repository;
  final AuthenticationRepository _authRepository;

  final currentTabIndex = 0.obs;
  final staffProfile = Rxn<UserModel>();
  final pendingMembers = <UserModel>[].obs;
  final scannedMember = Rxn<UserModel>();
  final searchResults = <UserModel>[].obs;
  final tokenValid = RxnBool();
  final availablePlans = <PlanModel>[].obs;

  final isCameraPaused = false.obs;
  final isScanning = false.obs;
  final isBusy = false.obs;
  final scanInputController = TextEditingController();

  String? _lastScannedRaw;
  DateTime? _lastScannedAt;
  StreamSubscription<List<UserModel>>? _pendingSub;
  StreamSubscription<List<PlanModel>>? _plansSub;
  String? _boundPlansBranchId;

  @override
  void onInit() {
    super.onInit();
    _bindPlansStream('main_branch');
    _loadStaffContext();
    _pendingSub = _repository.watchPendingMembers().listen(
      (list) => pendingMembers.assignAll(list),
      onError: (Object error) {
        debugPrint('Pending members stream error: $error');
      },
    );
  }

  Future<void> _loadStaffContext() async {
    final uid = _authRepository.currentUserId;
    if (uid == null) return;
    try {
      final profile = await _repository.getMemberById(uid);
      staffProfile.value = profile;
      _bindPlansStream(_effectiveBranchId);
    } catch (e) {
      debugPrint('Staff context load error: $e');
    }
  }

  void _bindPlansStream(String branchId) {
    if (_boundPlansBranchId == branchId) return;
    _boundPlansBranchId = branchId;
    _plansSub?.cancel();
    _plansSub = _repository.watchActivePlans(branchId).listen(
      (list) => availablePlans.assignAll(list),
      onError: (Object error) {
        debugPrint('Staff plans stream error: $error');
      },
    );
  }

  String get _effectiveBranchId {
    final branch = staffProfile.value?.branchId?.trim();
    if (branch == null || branch.isEmpty) return 'main_branch';
    return branch;
  }

  Future<void> onCameraBarcodeDetected(String rawValue) async {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty || isCameraPaused.value || isScanning.value) return;

    final now = DateTime.now();
    if (_lastScannedRaw == trimmed &&
        _lastScannedAt != null &&
        now.difference(_lastScannedAt!).inSeconds < 3) {
      return;
    }

    _lastScannedRaw = trimmed;
    _lastScannedAt = now;
    isCameraPaused.value = true;
    scanInputController.text = trimmed;
    await lookupScannedPayload(trimmed);
  }

  void resumeCameraScan() {
    scannedMember.value = null;
    searchResults.clear();
    tokenValid.value = null;
    scanInputController.clear();
    isCameraPaused.value = false;
  }

  void selectSearchedMember(UserModel member) {
    scannedMember.value = member;
    tokenValid.value = true;
    searchResults.clear();
  }

  Future<void> lookupScannedPayload([String? rawPayload]) async {
    final input = (rawPayload ?? scanInputController.text).trim();
    if (input.isEmpty) {
      Get.snackbar('حقل مطلوب', 'أدخل اسم العضو أو رقم الموبايل أو الكود');
      return;
    }

    searchResults.clear();
    isScanning.value = true;
    try {
      // Signed QR tokens always contain `uid|bucket|sig`.
      if (input.contains('|')) {
        final uid = QrPassHelper.extractUid(input);
        if (uid == null) {
          Get.snackbar('كود غير صالح', 'امسح كود عضو صحيح');
          return;
        }
        await _loadAndVerifySingleMember(uid: uid, signedPayload: input);
        return;
      }

      // Search by name or phone number first.
      final isAdmin = staffProfile.value?.role == UserRole.admin;
      final matches = await _repository.searchMembers(
        query: input,
        branchId: _effectiveBranchId,
        isAdmin: isAdmin,
      );

      if (matches.length == 1) {
        scannedMember.value = matches.first;
        tokenValid.value = true;
        return;
      }

      if (matches.length > 1) {
        scannedMember.value = null;
        searchResults.assignAll(matches);
        return;
      }

      // Fallback: check if the input was a direct member UID.
      await _loadAndVerifySingleMember(uid: input);
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      isScanning.value = false;
    }
  }

  Future<void> _loadAndVerifySingleMember({
    required String uid,
    String? signedPayload,
  }) async {
    final member = await _repository.getMemberById(uid);
    if (member == null) {
      scannedMember.value = null;
      tokenValid.value = null;
      Get.snackbar('غير موجود', 'لا يوجد عضو مطابق للبحث');
      return;
    }

    if (signedPayload != null &&
        member.qrSecret != null &&
        member.qrSecret!.isNotEmpty) {
      tokenValid.value = QrPassHelper.verifyPayload(
        payload: signedPayload,
        uid: member.uid,
        qrSecret: member.qrSecret!,
      );
    } else {
      tokenValid.value = true;
    }

    scannedMember.value = member;
  }

  Future<void> confirmCheckIn(AttendanceStatus status) async {
    final member = scannedMember.value;
    final staffUid = _authRepository.currentUserId;
    if (member == null || staffUid == null) return;

    isBusy.value = true;
    try {
      final memberBranch = member.branchId?.trim();
      final branchId = (memberBranch != null && memberBranch.isNotEmpty)
          ? memberBranch
          : _effectiveBranchId;
      await _repository.recordCheckIn(
        member: member,
        status: status,
        staffUid: staffUid,
        branchId: branchId,
      );
      await lookupScannedPayload(member.uid);
      Get.snackbar(
        status == AttendanceStatus.allowed ? 'تم تسجيل الدخول' : 'تم تسجيل الرفض',
        'تم تسجيل حالة الدخول للعضو ${member.name}',
      );
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> activatePlanForScannedMember({
    required PlanModel plan,
    required PaymentMethod paymentMethod,
  }) async {
    final member = scannedMember.value;
    final staffUid = _authRepository.currentUserId;
    if (member == null || staffUid == null) return;

    isBusy.value = true;
    try {
      await _repository.activateSubscription(
        member: member,
        plan: plan,
        paymentMethod: paymentMethod,
        staffUid: staffUid,
        branchIdOverride: _effectiveBranchId,
      );
      await lookupScannedPayload(member.uid);
      Get.back<void>();
      Get.snackbar('تم التفعيل', 'تم تفعيل ${plan.name} للعضو ${member.name}');
    } catch (e) {
      Get.snackbar(
        'خطأ في التفعيل',
        '$e\n(دور العضو: ${member.role.wireValue} | فرع الموظف: $_effectiveBranchId)',
      );
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> approveMember(UserModel member) async {
    isBusy.value = true;
    try {
      await _repository.approveMember(
        memberUid: member.uid,
        branchId: _effectiveBranchId,
      );
      Get.snackbar('تمت الموافقة', 'تم تفعيل حساب ${member.name} بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    _pendingSub?.cancel();
    _plansSub?.cancel();
    scanInputController.dispose();
    super.onClose();
  }
}
