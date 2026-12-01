import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/admin/controllers/admin_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminSubscriptionsTab extends GetView<AdminController> {
  const AdminSubscriptionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.recentSubscriptions;

      if (list.isEmpty) {
        return const Center(
          child: Text(
            'لا توجد اشتراكات مسجلة بعد.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) => _buildSubCard(list[index]),
      );
    });
  }

  Widget _buildSubCard(SubscriptionModel sub) {
    final active = sub.isActiveNow;
    final methodLabel = switch (sub.paymentMethod) {
      PaymentMethod.cash => 'كاش',
      PaymentMethod.instapay => 'إنستاباي',
      PaymentMethod.vodafoneCash => 'فودافون كاش',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.userName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${sub.planName} • $methodLabel',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'من ${AttendanceModel.formatDateKey(sub.startDate)} إلى ${AttendanceModel.formatDateKey(sub.endDate)}',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${sub.amountPaid.toStringAsFixed(0)} ج.م',
                style: const TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (active ? AppColors.success : AppColors.error)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  active ? 'نشط' : 'منتهي',
                  style: TextStyle(
                    color: active ? AppColors.success : AppColors.error,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
