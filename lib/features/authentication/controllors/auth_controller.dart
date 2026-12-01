import 'package:dumbel_gym/core/routes/app_routes.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:dumbel_gym/features/authentication/screens/auth_gate/auth_gate_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  AuthController({AuthenticationRepository? repository})
      : _repository = repository ?? AuthenticationRepository();

  final AuthenticationRepository _repository;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;
  final isSignUp = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  String? validateEgyptianPhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^1[0125]\d{8}$').hasMatch(digits)) {
      return 'أدخل رقم موبايل مصري صحيح (10 أرقام بعد +20)';
    }
    return null;
  }

  String normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return '+20$digits';
  }

  String? validateEmail(String value) {
    if (!GetUtils.isEmail(value.trim())) {
      return 'أدخل بريد إلكتروني صحيح';
    }
    return null;
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    final emailError = validateEmail(email);
    if (emailError != null) {
      Get.snackbar('بريد غير صحيح', emailError);
      return;
    }

    if (password.length < 6) {
      Get.snackbar('كلمة المرور قصيرة', 'يجب ألا تقل كلمة المرور عن 6 أحرف');
      return;
    }

    if (isSignUp.value) {
      final name = nameController.text.trim();
      if (name.isEmpty) {
        Get.snackbar('حقل مطلوب', 'من فضلك أدخل اسمك بالكامل');
        return;
      }

      final phoneError = validateEgyptianPhone(phoneController.text.trim());
      if (phoneError != null) {
        Get.snackbar('رقم غير صحيح', phoneError);
        return;
      }

      if (confirmPasswordController.text != password) {
        Get.snackbar('عدم تطابق', 'كلمتا المرور غير متطابقتين');
        return;
      }
    }

    isLoading.value = true;
    try {
      if (isSignUp.value) {
        await _handleSignUp(email: email, password: password);
      } else {
        await _handleLogin(email: email, password: password);
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar('خطأ في المصادقة', _mapAuthError(e));
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _handleSignUp({
    required String email,
    required String password,
  }) async {
    final credential = await _repository.signUpWithEmail(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      Get.snackbar('خطأ', 'تعذر إنشاء الحساب');
      return;
    }

    await _repository.createMemberProfile(
      uid: user.uid,
      name: nameController.text.trim(),
      phoneNumber: normalizePhone(phoneController.text.trim()),
    );

    Get.offAllNamed(AppRoutes.pendingApproval);
  }

  Future<void> _handleLogin({
    required String email,
    required String password,
  }) async {
    final credential = await _repository.signInWithEmail(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      Get.snackbar('خطأ', 'تعذر تسجيل الدخول');
      return;
    }

    final profile = await _repository.getUserModel(user.uid);
    if (profile == null) {
      await _repository.signOut();
      Get.snackbar('الحساب غير موجود', 'من فضلك أنشئ حساباً جديداً أولاً');
      return;
    }

    await RoleRouter.routeForUser(profile, _repository);
  }

  Future<void> sendPasswordReset() async {
    final email = emailController.text.trim();
    final emailError = validateEmail(email);
    if (emailError != null) {
      Get.snackbar(
        'أدخل البريد الإلكتروني',
        'اكتب بريدك الإلكتروني أولاً لنرسل لك رابط تغيير كلمة المرور',
      );
      return;
    }

    isLoading.value = true;
    try {
      await _repository.sendPasswordResetEmail(email);
      Get.snackbar(
        'تم الإرسال',
        'تم إرسال رابط إعادة تعيين كلمة المرور إلى $email',
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar('تعذر الإرسال', _mapAuthError(e));
    } catch (e) {
      Get.snackbar('خطأ', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void toggleMode() {
    isSignUp.toggle();
    nameController.clear();
    phoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
  }

  String _mapAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' => 'هذا البريد الإلكتروني مسجل بالفعل',
      'invalid-email' => 'صيغة البريد الإلكتروني غير صحيحة',
      'weak-password' => 'كلمة المرور ضعيفة، استخدم 6 أحرف على الأقل',
      'user-not-found' => 'لا يوجد حساب مسجل بهذا البريد الإلكتروني',
      'wrong-password' ||
      'invalid-credential' =>
        'البريد الإلكتروني أو كلمة المرور غير صحيحة',
      'user-disabled' => 'تم إيقاف هذا الحساب، تواصل مع الجيم',
      'too-many-requests' => 'محاولات كثيرة جداً، انتظر قليلاً ثم أعد المحاولة',
      'network-request-failed' => 'تأكد من اتصال الإنترنت وحاول مرة أخرى',
      _ => e.message ?? 'حدث خطأ غير متوقع',
    };
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
