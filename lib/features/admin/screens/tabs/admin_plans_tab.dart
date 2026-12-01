import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/admin/controllers/admin_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminPlansTab extends GetView<AdminController> {
  const AdminPlansTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.plans;

      return Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            children: [
              const Text(
                'باقات الاشتراكات',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'أضف أو عطّل الباقات المتاحة لموظف الاستقبال وقت التجديد.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'لا توجد باقات مضافة بعد. اضغط على "إضافة باقة" لإنشاء باقات الجيم (شهر، 3 شهور، تدريب شخصي).',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                )
              else
                ...list.map(_buildPlanCard),
            ],
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              heroTag: null,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              onPressed: () => _showAddPlanSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('إضافة باقة'),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildPlanCard(PlanModel plan) {
    final isPt = plan.type == PlanType.privateCoaching;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        plan.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: (isPt
                                ? const Color(0xFF38BDF8)
                                : AppColors.primary)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isPt ? 'تدريب شخصي' : 'اشتراك جيم',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isPt
                              ? const Color(0xFF38BDF8)
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${plan.price.toStringAsFixed(0)} ج.م • ${plan.durationDays} يوم'
                  '${plan.sessionsCount != null ? ' • ${plan.sessionsCount} حصة' : ''}',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: plan.isActive,
            activeThumbColor: AppColors.success,
            onChanged: (val) => controller.togglePlan(plan, val),
          ),
          IconButton(
            onPressed: () => controller.deletePlan(plan),
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            tooltip: 'حذف الباقة',
          ),
        ],
      ),
    );
  }

  void _showAddPlanSheet(BuildContext context) {
    Get.bottomSheet(
      _AddPlanSheet(controller: controller),
      isScrollControlled: true,
    );
  }
}

class _AddPlanSheet extends StatefulWidget {
  const _AddPlanSheet({required this.controller});

  final AdminController controller;

  @override
  State<_AddPlanSheet> createState() => _AddPlanSheetState();
}

class _AddPlanSheetState extends State<_AddPlanSheet> {
  final _nameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController(text: '30');
  final _priceCtrl = TextEditingController();
  final _sessionsCtrl = TextEditingController(text: '12');
  PlanType _selectedType = PlanType.gym;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _priceCtrl.dispose();
    _sessionsCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    final duration = int.tryParse(_durationCtrl.text.trim());
    final price = double.tryParse(_priceCtrl.text.trim());
    final sessions = _selectedType == PlanType.privateCoaching
        ? int.tryParse(_sessionsCtrl.text.trim())
        : null;

    if (name.isEmpty ||
        duration == null ||
        duration <= 0 ||
        price == null ||
        price < 0) {
      Get.snackbar('بيانات ناقصة', 'أدخل اسم الباقة والمدة والسعر بشكل صحيح');
      return;
    }

    widget.controller.addPlan(
      name: name,
      type: _selectedType,
      durationDays: duration,
      price: price,
      sessionsCount: sessions,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'إضافة باقة جديدة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  hintText: 'اسم الباقة (مثال: اشتراك 3 شهور)',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PlanType>(
                initialValue: _selectedType,
                items: const [
                  DropdownMenuItem(
                    value: PlanType.gym,
                    child: Text('عضوية جيم'),
                  ),
                  DropdownMenuItem(
                    value: PlanType.privateCoaching,
                    child: Text('باقة تدريب شخصي (Private Coach)'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _durationCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'المدة (يوم)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _priceCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(hintText: 'السعر (ج.م)'),
                    ),
                  ),
                ],
              ),
              if (_selectedType == PlanType.privateCoaching) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _sessionsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'عدد الحصص'),
                ),
              ],
              const SizedBox(height: 16),
              Obx(
                () => ElevatedButton(
                  onPressed: widget.controller.isBusy.value ? null : _submit,
                  child: widget.controller.isBusy.value
                      ? const CircularProgressIndicator(color: AppColors.white)
                      : const Text('حفظ الباقة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
