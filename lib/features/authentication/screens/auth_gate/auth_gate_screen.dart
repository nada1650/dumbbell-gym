import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/constanse/assets.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/core/routes/app_routes.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shared helper that routes an authenticated user based on account status and role.
class RoleRouter {
  RoleRouter._();

  static Future<void> routeForUser(
    UserModel user,
    AuthenticationRepository repository,
  ) async {
    if (user.accountStatus == AccountStatus.pendingApproval) {
      Get.offAllNamed(AppRoutes.pendingApproval);
      return;
    }

    if (user.accountStatus != AccountStatus.active) {
      await repository.signOut();
      Get.offAllNamed(AppRoutes.login);
      Get.snackbar('الحساب غير متاح', 'يرجى التواصل مع إدارة الجيم');
      return;
    }

    switch (user.role) {
      case UserRole.member:
        Get.offAllNamed(AppRoutes.memberHome);
      case UserRole.receptionist:
        Get.offAllNamed(AppRoutes.staffHome);
      case UserRole.coach:
        Get.offAllNamed(AppRoutes.coachHome);
      case UserRole.admin:
        Get.offAllNamed(AppRoutes.adminHome);
    }
  }
}

/// Splash screen that checks for an existing Firebase session and redirects by role.
class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  final _repository = AuthenticationRepository();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveSession());
  }

  Future<void> _resolveSession() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    try {
      final profile = await _repository.getUserModel(currentUser.uid);
      if (profile == null) {
        await _repository.signOut();
        Get.offAllNamed(AppRoutes.login);
        return;
      }
      await RoleRouter.routeForUser(profile, _repository);
    } catch (_) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 140,
                height: 140,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.7),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    AppAssets.logo,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'دامبل جيم',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 20),
              const CircularProgressIndicator(color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
