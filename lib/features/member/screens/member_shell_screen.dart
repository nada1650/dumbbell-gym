import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/features/member/controllers/member_controller.dart';
import 'package:dumbel_gym/features/member/screens/tabs/member_home_tab.dart';
import 'package:dumbel_gym/features/member/screens/tabs/member_profile_tab.dart';
import 'package:dumbel_gym/features/member/screens/tabs/member_store_tab.dart';
import 'package:dumbel_gym/features/member/screens/tabs/member_workouts_tab.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MemberShellScreen extends GetView<MemberController> {
  const MemberShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const tabs = [
      MemberHomeTab(),
      MemberWorkoutsTab(),
      MemberStoreTab(),
      MemberProfileTab(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Obx(
          () => IndexedStack(
            index: controller.currentTabIndex.value,
            children: tabs,
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primary.withValues(alpha: 0.2),
          selectedIndex: controller.currentTabIndex.value,
          onDestinationSelected: (index) {
            controller.currentTabIndex.value = index;
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.qr_code_2_outlined),
              selectedIcon: Icon(Icons.qr_code_2, color: AppColors.primary),
              label: 'بطاقتي',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined),
              selectedIcon: Icon(Icons.fitness_center, color: AppColors.primary),
              label: 'تماريني',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront, color: AppColors.primary),
              label: 'المتجر',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.primary),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}
