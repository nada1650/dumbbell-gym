import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/member/controllers/member_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

class MemberHomeTab extends GetView<MemberController> {
  const MemberHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isProfileLoading.value &&
          controller.member.value == null) {
        return const Center(child: CircularProgressIndicator());
      }

      final error = controller.profileError.value;
      final user = controller.member.value;
      if (user == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppColors.error,
                ),
                const SizedBox(height: 12),
                Text(
                  error ?? 'تعذر تحميل بيانات حسابك.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.retryLoad,
                  child: const Text('إعادة المحاولة'),
                ),
                TextButton(
                  onPressed: controller.signOut,
                  child: const Text('تسجيل الخروج'),
                ),
              ],
            ),
          ),
        );
      }

      final sub = user.currentSubscription;
      final isActive = sub?.isActiveNow ?? false;
      final counts = controller.last7DaysCounts;
      final monthlyCounts = controller.last30DaysCounts;
      final monthlyTotal = controller.last30DaysVisitsCount;
      final allowedTotal = controller.attendanceList
          .where((a) => a.status == AttendanceStatus.allowed)
          .length;

      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(user),
            const SizedBox(height: 16),
            _buildExpiryAlertBanner(sub),
            _buildCrowdMeterCard(),
            const SizedBox(height: 16),
            _buildQrPassCard(
              isActive: isActive,
              sub: sub,
            ),
            const SizedBox(height: 16),
            _buildAttendanceCard(counts: counts, totalRecent: allowedTotal),
            const SizedBox(height: 16),
            _buildMonthlyAttendanceCard(
              counts: monthlyCounts,
              totalMonth: monthlyTotal,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildHeader(UserModel user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primary,
          child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'ع',
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'أهلاً يا بطل',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpiryAlertBanner(CurrentSubscriptionSummary? sub) {
    if (sub == null) return const SizedBox.shrink();

    final isExpiringSoon = sub.isActiveNow && sub.daysRemaining <= 3;
    final isExpired = !sub.isActiveNow;
    if (!isExpiringSoon && !isExpired) return const SizedBox.shrink();

    final color = isExpired ? AppColors.error : const Color(0xFFF59E0B);
    final title = isExpired ? 'انتهى اشتراكك' : 'تنبيه قرب انتهاء الاشتراك';
    final message = isExpired
        ? 'انتهت باقة (${sub.planName}). يرجى التوجه للاستقبال لتجديد الاشتراك.'
        : (sub.daysRemaining == 0
            ? 'النهارده آخر يوم في باقة (${sub.planName})! جدد اشتراكك من الاستقبال.'
            : 'باقي ${sub.daysRemaining} يوم على انتهاء باقة (${sub.planName}). جدد اشتراكك من الاستقبال.');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isExpired
                ? Icons.error_outline_rounded
                : Icons.notifications_active_outlined,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.lightGray,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCrowdMeterCard() {
    return Obx(() {
      final count = controller.estimatedCrowdCount;
      final level = controller.crowdLevel;

      final (label, hint, color, progress) = switch (level) {
        CrowdLevel.quiet => (
            'هادي الآن',
            'الوقت مثالي للتمرين بدون انتظار',
            AppColors.success,
            (count / 35).clamp(0.12, 0.35),
          ),
        CrowdLevel.moderate => (
            'زحمة متوسطة',
            'حركة طبيعية في الجيم حالياً',
            const Color(0xFFF59E0B),
            (count / 35).clamp(0.4, 0.72),
          ),
        CrowdLevel.busy => (
            'مزدحم حالياً',
            'ذروة التمرين — متوقع انتظار على الأجهزة',
            AppColors.primary,
            (count / 35).clamp(0.75, 1.0),
          ),
      };

      return Container(
        padding: const EdgeInsets.all(16),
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
                const Row(
                  children: [
                    Icon(Icons.groups_rounded, size: 18, color: AppColors.lightGray),
                    SizedBox(width: 8),
                    Text(
                      'حالة الجيم الآن',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: AppColors.card,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    hint,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  '~$count متدرب',
                  style: const TextStyle(
                    color: AppColors.lightGray,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildQrPassCard({
    required bool isActive,
    required CurrentSubscriptionSummary? sub,
  }) {
    final statusColor = isActive ? AppColors.success : AppColors.error;
    final statusLabel = isActive
        ? 'نشط • متبقي ${sub!.daysRemaining} يوم'
        : (sub == null ? 'لا يوجد اشتراك' : 'الاشتراك منتهي');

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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (sub != null)
                Text(
                  sub.planName,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Center(
            child: Obx(() {
              // Rebuilds QR only when the 45-second time bucket changes.
              controller.qrBucket.value;
              final payload = controller.qrPassPayload;
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: payload.isEmpty
                    ? const SizedBox(
                        width: 180,
                        height: 180,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : QrImageView(
                        data: payload,
                        version: QrVersions.auto,
                        size: 180,
                        backgroundColor: AppColors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: AppColors.black,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: AppColors.black,
                        ),
                      ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Obx(
                () => Text(
                  'يتجدد خلال ${controller.secondsToRotate.value} ث',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: controller.qrPassPayload),
                  );
                  Get.snackbar('تم النسخ', 'تم نسخ رمز الدخول');
                },
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('نسخ الكود'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard({
    required List<int> counts,
    required int totalRecent,
  }) {
    const dayLabels = ['6-', '5-', '4-', '3-', '2-', 'أمس', 'اليوم'];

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
              const Text(
                'حضور آخر 7 أيام',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '$totalRecent زيارة',
                style: const TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 92,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(counts.length, (i) {
                final visited = counts[i] > 0;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 22,
                        height: visited ? 58 : 14,
                        decoration: BoxDecoration(
                          color: visited ? AppColors.primary : AppColors.card,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dayLabels[i],
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyAttendanceCard({
    required List<int> counts,
    required int totalMonth,
  }) {
    final activeDays = counts.where((c) => c > 0).length;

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
              const Text(
                'زيارات الجيم آخر 30 يوم',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '$totalMonth زيارة',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 68,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(counts.length, (i) {
                final visited = counts[i] > 0;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    height: visited ? 54 : 10,
                    decoration: BoxDecoration(
                      color: visited ? AppColors.success : AppColors.card,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'منذ 30 يوم',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
              ),
              Text(
                '$activeDays / 30 يوم التزام',
                style: const TextStyle(
                  color: AppColors.lightGray,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                'اليوم',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
