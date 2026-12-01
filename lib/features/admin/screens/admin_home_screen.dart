import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/features/admin/controllers/admin_controller.dart';
import 'package:dumbel_gym/features/admin/screens/tabs/admin_analytics_tab.dart';
import 'package:dumbel_gym/features/admin/screens/tabs/admin_plans_tab.dart';
import 'package:dumbel_gym/features/admin/screens/tabs/admin_subscriptions_tab.dart';
import 'package:dumbel_gym/features/admin/screens/tabs/admin_users_tab.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminHomeScreen extends GetView<AdminController> {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const tabs = [
      AdminAnalyticsTab(),
      AdminPlansTab(),
      AdminUsersTab(),
      AdminSubscriptionsTab(),
    ];

    final isWide = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم صاحب الجيم'),
        actions: [
          TextButton.icon(
            onPressed: controller.openReceptionScanner,
            icon: const Icon(Icons.qr_code_scanner, size: 18),
            label: const Text('الاستقبال'),
          ),
          IconButton(
            onPressed: controller.signOut,
            icon: const Icon(Icons.logout, color: AppColors.error),
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),
      body: SafeArea(
        child: isWide
            ? Row(
                children: [
                  Obx(
                    () => NavigationRail(
                      backgroundColor: AppColors.surface,
                      selectedIndex: controller.currentTabIndex.value,
                      onDestinationSelected: (i) {
                        controller.currentTabIndex.value = i;
                      },
                      labelType: NavigationRailLabelType.all,
                      indicatorColor: AppColors.primary.withValues(alpha: 0.2),
                      destinations: [
                        const NavigationRailDestination(
                          icon: Icon(Icons.analytics_outlined),
                          selectedIcon:
                              Icon(Icons.analytics, color: AppColors.primary),
                          label: Text('التحليلات'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.card_membership_outlined),
                          selectedIcon: Icon(
                            Icons.card_membership,
                            color: AppColors.primary,
                          ),
                          label: Text('الباقات'),
                        ),
                        NavigationRailDestination(
                          icon: Badge(
                            isLabelVisible:
                                controller.pendingApprovalsCount > 0,
                            label: Text('${controller.pendingApprovalsCount}'),
                            child: const Icon(Icons.people_outline),
                          ),
                          selectedIcon:
                              const Icon(Icons.people, color: AppColors.primary),
                          label: const Text('الأعضاء'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.receipt_long_outlined),
                          selectedIcon: Icon(
                            Icons.receipt_long,
                            color: AppColors.primary,
                          ),
                          label: Text('الاشتراكات'),
                        ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1, color: AppColors.border),
                  Expanded(
                    child: Obx(
                      () => IndexedStack(
                        index: controller.currentTabIndex.value,
                        children: tabs,
                      ),
                    ),
                  ),
                ],
              )
            : Obx(
                () => IndexedStack(
                  index: controller.currentTabIndex.value,
                  children: tabs,
                ),
              ),
      ),
      bottomNavigationBar: isWide
          ? null
          : Obx(
              () => NavigationBar(
                backgroundColor: AppColors.surface,
                indicatorColor: AppColors.primary.withValues(alpha: 0.2),
                selectedIndex: controller.currentTabIndex.value,
                onDestinationSelected: (i) {
                  controller.currentTabIndex.value = i;
                },
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.analytics_outlined),
                    selectedIcon:
                        Icon(Icons.analytics, color: AppColors.primary),
                    label: 'التحليلات',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.card_membership_outlined),
                    selectedIcon: Icon(
                      Icons.card_membership,
                      color: AppColors.primary,
                    ),
                    label: 'الباقات',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: controller.pendingApprovalsCount > 0,
                      label: Text('${controller.pendingApprovalsCount}'),
                      child: const Icon(Icons.people_outline),
                    ),
                    selectedIcon:
                        const Icon(Icons.people, color: AppColors.primary),
                    label: 'الأعضاء',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    selectedIcon: Icon(
                      Icons.receipt_long,
                      color: AppColors.primary,
                    ),
                    label: 'الاشتراكات',
                  ),
                ],
              ),
            ),
    );
  }
}
