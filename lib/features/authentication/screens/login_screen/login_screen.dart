import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/constanse/assets.dart';
import 'package:dumbel_gym/features/authentication/controllors/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          AppAssets.logo,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    controller.isSignUp.value
                        ? 'إنشاء حساب جديد'
                        : 'أهلاً بك من جديد!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.isSignUp.value
                        ? 'سجّل حسابك للبدء في رحلتك الرياضية'
                        : 'سجّل دخولك لمتابعة تمرينك واشتراكك',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (controller.isSignUp.value) ...[
                    const Text('الاسم بالكامل'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'أدخل اسمك بالكامل',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('رقم الموبايل'),
                    const SizedBox(height: 8),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: TextField(
                        controller: controller.phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.phone_outlined),
                          prefixText: '+20 ',
                          hintText: '10XXXXXXXX',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text('البريد الإلكتروني'),
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.email_outlined),
                        hintText: 'name@example.com',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('كلمة المرور'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller.passwordController,
                    obscureText: controller.obscurePassword.value,
                    textInputAction: controller.isSignUp.value
                        ? TextInputAction.next
                        : TextInputAction.done,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline),
                      hintText: '••••••',
                      suffixIcon: IconButton(
                        onPressed: controller.obscurePassword.toggle,
                        icon: Icon(
                          controller.obscurePassword.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (controller.isSignUp.value) ...[
                    const SizedBox(height: 16),
                    const Text('تأكيد كلمة المرور'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.confirmPasswordController,
                      obscureText: controller.obscureConfirmPassword.value,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline),
                        hintText: '••••••',
                        suffixIcon: IconButton(
                          onPressed: controller.obscureConfirmPassword.toggle,
                          icon: Icon(
                            controller.obscureConfirmPassword.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : controller.sendPasswordReset,
                        child: const Text('نسيت كلمة المرور؟'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed:
                          controller.isLoading.value ? null : controller.submit,
                      child: controller.isLoading.value
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : Text(
                              controller.isSignUp.value
                                  ? 'إنشاء الحساب'
                                  : 'تسجيل الدخول',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: controller.toggleMode,
                    child: Text(
                      controller.isSignUp.value
                          ? 'لديك حساب بالفعل؟ تسجيل الدخول'
                          : 'ليس لديك حساب؟ إنشاء حساب جديد',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
