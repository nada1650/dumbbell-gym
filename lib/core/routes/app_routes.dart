import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/features/admin/controllers/admin_controller.dart';
import 'package:dumbel_gym/features/admin/screens/admin_home_screen.dart';
import 'package:dumbel_gym/features/authentication/repositories/authentication_repository.dart';
import 'package:dumbel_gym/features/authentication/screens/auth_gate/auth_gate_screen.dart';
import 'package:dumbel_gym/features/authentication/screens/login_screen/login_screen.dart';
import 'package:dumbel_gym/features/coach/controllers/coach_controller.dart';
import 'package:dumbel_gym/features/coach/screens/coach_home_screen.dart';
import 'package:dumbel_gym/features/member/controllers/member_controller.dart';
import 'package:dumbel_gym/features/member/screens/member_shell_screen.dart';
import 'package:dumbel_gym/features/staff/controllers/staff_controller.dart';
import 'package:dumbel_gym/features/staff/screens/staff_shell_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppRoutes {
  AppRoutes._();

  static const authGate = '/auth-gate';
  static const login = '/login';
  static const pendingApproval = '/pending-approval';
  static const memberHome = '/member-home';
  static const staffHome = '/staff-home';
  static const coachHome = '/coach-home';
  static const adminHome = '/admin-home';

  static final pages = [
    GetPage(
      name: authGate,
      page: () => const AuthGateScreen(),
    ),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: pendingApproval,
      page: () => const PendingApprovalScreen(),
    ),
    GetPage(
      name: memberHome,
      page: () => const MemberShellScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<MemberController>(() => MemberController());
      }),
    ),
    GetPage(
      name: staffHome,
      page: () => const StaffShellScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<StaffController>(() => StaffController());
      }),
    ),
    GetPage(
      name: coachHome,
      page: () => const CoachHomeScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CoachController>(() => CoachController());
      }),
    ),
    GetPage(
      name: adminHome,
      page: () => const AdminHomeScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AdminController>(() => AdminController());
      }),
    ),
  ];
}

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = AuthenticationRepository();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.hourglass_top_rounded,
                  size: 64,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 20),
                const Text(
                  'في انتظار موافقة الجيم',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'اطلب من موظف الاستقبال الموافقة على حسابك ليتم تفعيل بطاقة الـ QR الخاصة بك.',
                  style: TextStyle(color: AppColors.secondaryText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    final uid = FirebaseAuth.instance.currentUser?.uid;
                    if (uid == null) {
                      Get.offAllNamed(AppRoutes.login);
                      return;
                    }
                    final user = await repository.getUserModel(uid);
                    if (user != null) {
                      await RoleRouter.routeForUser(user, repository);
                    }
                  },
                  child: const Text('التحقق من حالة الموافقة'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () async {
                    await repository.signOut();
                    Get.offAllNamed(AppRoutes.login);
                  },
                  child: const Text('تسجيل الخروج'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
