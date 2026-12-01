import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/coach/controllers/coach_controller.dart';
import 'package:dumbel_gym/features/coach/screens/trainee_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CoachHomeScreen extends GetView<CoachController> {
  const CoachHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('بوابة الكوتش'),
        actions: [
          IconButton(
            onPressed: controller.signOut,
            icon: const Icon(Icons.logout, color: AppColors.error),
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.trainees.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = controller.filteredTrainees;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _kpiBox(
                            'المتدربون معي',
                            '${controller.trainees.length}',
                            Icons.people_outline,
                            AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _kpiBox(
                            'إجمالي الحصص المتبقية',
                            '${controller.totalRemainingPtSessions}',
                            Icons.fitness_center_outlined,
                            AppColors.success,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      onChanged: (v) => controller.searchQuery.value = v,
                      decoration: const InputDecoration(
                        hintText: 'بحث باسم المتدرب أو الموبايل...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            controller.trainees.isEmpty
                                ? 'لا يوجد متدربون معيّنون لك حالياً. يظهر المتدربون هنا بمجرد ربطهم بك من لوحة الإدارة.'
                                : 'لا يوجد متدرب مطابق للبحث.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) =>
                            _buildTraineeCard(list[index]),
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _kpiBox(String label, String value, IconData icon, Color accent) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTraineeCard(UserModel trainee) {
    final metrics = trainee.latestMetrics;
    final hasSessions = trainee.ptSessionsRemaining > 0;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        controller.selectTrainee(trainee);
        Get.to(() => const TraineeDetailScreen());
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary.withValues(alpha: 0.2),
              child: Text(
                trainee.name.isNotEmpty ? trainee.name[0].toUpperCase() : 'م',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trainee.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    metrics != null
                        ? 'الوزن: ${metrics.weightKg} كجم'
                            '${metrics.bodyFatPercent != null ? ' • دهون ${metrics.bodyFatPercent}%' : ''}'
                        : trainee.phone,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: (hasSessions ? AppColors.success : AppColors.error)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${trainee.ptSessionsRemaining} حصة',
                style: TextStyle(
                  color: hasSessions ? AppColors.success : AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
