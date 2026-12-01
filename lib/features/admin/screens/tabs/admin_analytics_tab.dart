import 'dart:math' as math;

import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/admin/controllers/admin_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminAnalyticsTab extends GetView<AdminController> {
  const AdminAnalyticsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.dailyStats.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final width = MediaQuery.of(context).size.width;
      final isWide = width >= 850;
      final revenueSeries = controller.revenueSeries(days: 14);
      final methodTotals = controller.revenueByMethodTotals;
      final peakHours = controller.peakHoursCheckIns;

      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildKpiGrid(isWide: isWide),
            const SizedBox(height: 18),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildRevenueChartCard(revenueSeries),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: _buildPaymentMethodsCard(methodTotals),
                  ),
                ],
              )
            else ...[
              _buildRevenueChartCard(revenueSeries),
              const SizedBox(height: 16),
              _buildPaymentMethodsCard(methodTotals),
            ],
            const SizedBox(height: 16),
            _buildPeakHoursCard(peakHours),
          ],
        ),
      );
    });
  }

  Widget _buildKpiGrid({required bool isWide}) {
    final cards = [
      _KpiItem(
        title: 'إيرادات اليوم',
        value: '${controller.todayRevenue.toStringAsFixed(0)} ج.م',
        subtitle: '${controller.todayNewSubs} اشتراك جديد',
        icon: Icons.payments_outlined,
        accent: AppColors.success,
      ),
      _KpiItem(
        title: 'إيرادات آخر 30 يوم',
        value: '${controller.last30DaysRevenue.toStringAsFixed(0)} ج.م',
        subtitle: '${controller.last30DaysNewSubs} اشتراك خلال الشهر',
        icon: Icons.trending_up_rounded,
        accent: AppColors.primary,
      ),
      _KpiItem(
        title: 'الاشتراكات النشطة',
        value: '${controller.activeSubscriptionsCount}',
        subtitle: '${controller.expiredSubscriptionsCount} منتهي / غير مشترك',
        icon: Icons.card_membership_outlined,
        accent: AppColors.success,
      ),
      _KpiItem(
        title: 'حضور اليوم',
        value: '${controller.todayCheckIns}',
        subtitle: 'إجمالي 30 يوم: ${controller.last30DaysCheckIns} دخول',
        icon: Icons.groups_outlined,
        accent: const Color(0xFFF59E0B),
      ),
    ];

    if (isWide) {
      return Row(
        children: List.generate(cards.length, (i) {
          return Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: i < cards.length - 1 ? 12 : 0),
              child: _buildKpiCard(cards[i]),
            ),
          );
        }),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildKpiCard(cards[0])),
            const SizedBox(width: 12),
            Expanded(child: _buildKpiCard(cards[1])),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildKpiCard(cards[2])),
            const SizedBox(width: 12),
            Expanded(child: _buildKpiCard(cards[3])),
          ],
        ),
      ],
    );
  }

  Widget _buildKpiCard(_KpiItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ),
              Icon(item.icon, size: 18, color: item.accent),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChartCard(List<DailyStatsModel> series) {
    final maxRevenue = series.fold<double>(
      0,
      (maxVal, s) => math.max(maxVal, s.totalRevenue),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'تحليل الإيرادات (آخر 14 يوم)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'أعلى يوم: ${maxRevenue.toStringAsFixed(0)} ج.م',
                style: const TextStyle(
                  color: AppColors.success,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: series.map((stat) {
                final ratio = maxRevenue > 0 ? (stat.totalRevenue / maxRevenue) : 0.0;
                final barHeight = stat.totalRevenue > 0
                    ? math.max(12.0, ratio * 110.0)
                    : 6.0;
                final dayLabel = stat.dateKey.length >= 10
                    ? stat.dateKey.substring(8, 10)
                    : stat.dateKey;

                return Expanded(
                  child: Tooltip(
                    message:
                        '${stat.dateKey}\n${stat.totalRevenue.toStringAsFixed(0)} ج.م',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: stat.totalRevenue > 0
                                ? AppColors.primary
                                : AppColors.card,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          dayLabel,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsCard(Map<PaymentMethod, double> totals) {
    final grandTotal = totals.values.fold(0.0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'توزيع الإيرادات حسب الدفع',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...PaymentMethod.values.map((method) {
            final amount = totals[method] ?? 0;
            final ratio = grandTotal > 0 ? (amount / grandTotal) : 0.0;
            final (label, color) = switch (method) {
              PaymentMethod.cash => ('كاش', AppColors.success),
              PaymentMethod.instapay => ('إنستاباي', const Color(0xFF38BDF8)),
              PaymentMethod.vodafoneCash => ('فودافون كاش', AppColors.primary),
            };

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${amount.toStringAsFixed(0)} ج.م (${(ratio * 100).round()}%)',
                        style: const TextStyle(
                          color: AppColors.lightGray,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: AppColors.card,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPeakHoursCard(Map<int, int> hours) {
    final maxVisits = hours.values.fold<int>(0, math.max);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ساعات الذروة في الجيم (آخر 30 يوم)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'يوضح أكثر الساعات ازدحاماً من 6 صباحاً حتى 11 مساءً',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 115,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: hours.entries.map((entry) {
                final ratio = maxVisits > 0 ? (entry.value / maxVisits) : 0.0;
                final barHeight =
                    entry.value > 0 ? math.max(10.0, ratio * 82.0) : 6.0;
                final showLabel = entry.key % 3 == 0;

                return Expanded(
                  child: Tooltip(
                    message: '${entry.key}:00 • ${entry.value} دخول',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: entry.value > 0
                                ? const Color(0xFFF59E0B)
                                : AppColors.card,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          showLabel ? '${entry.key}' : '',
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiItem {
  const _KpiItem({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
}
