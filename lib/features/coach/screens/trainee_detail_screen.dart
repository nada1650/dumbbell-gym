import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/coach/controllers/coach_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TraineeDetailScreen extends GetView<CoachController> {
  const TraineeDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final trainee = controller.selectedTrainee.value;
      if (trainee == null) {
        return const Scaffold(
          body: Center(child: Text('لم يتم اختيار متدرب')),
        );
      }

      return DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(trainee.name),
            actions: [
              TextButton.icon(
                onPressed: controller.isBusy.value
                    ? null
                    : () => _confirmDeductSession(trainee),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: Text('خصم حصة (${trainee.ptSessionsRemaining})'),
              ),
            ],
            bottom: const TabBar(
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.secondaryText,
              tabs: [
                Tab(text: 'النظام الغذائي'),
                Tab(text: 'القياسات'),
                Tab(text: 'التمارين'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildDietTab(context, trainee),
              _buildMetricsTab(context, trainee),
              _buildWorkoutsTab(context, trainee),
            ],
          ),
        ),
      );
    });
  }

  void _confirmDeductSession(UserModel trainee) {
    Get.defaultDialog(
      title: 'تسجيل حضور حصة',
      middleText:
          'خصم حصة واحدة من رصيد ${trainee.name}؟\nالمتبقي حالياً: ${trainee.ptSessionsRemaining} حصة',
      backgroundColor: AppColors.surface,
      textConfirm: 'تأكيد الخصم',
      textCancel: 'إلغاء',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.primary,
      onConfirm: () {
        Get.back<void>();
        controller.deductSession(trainee);
      },
    );
  }

  Widget _buildDietTab(BuildContext context, UserModel trainee) {
    return Obx(() {
      final diets = controller.traineeDiets;
      final activePlan = diets.isNotEmpty
          ? diets.firstWhereOrNull((d) => d.isActive) ?? diets.first
          : null;

      return Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            children: [
              if (diets.isEmpty)
                _emptyBox('لا توجد خطة غذائية لهذا المتدرب بعد.')
              else
                ...diets.map(_buildDietCard),
            ],
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              heroTag: null,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              onPressed: () => _openDietSheet(trainee, existing: activePlan),
              icon: Icon(activePlan == null ? Icons.add : Icons.edit_outlined),
              label: Text(
                activePlan == null ? 'إضافة دايت' : 'تعديل الدايت النشط',
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildDietCard(DietPlanModel plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: plan.isActive
              ? AppColors.success.withValues(alpha: 0.6)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  plan.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (plan.isActive)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'نشط',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statChip('سعرات', '${plan.targetCalories}'),
              const SizedBox(width: 6),
              _statChip('بروتين', '${plan.proteinGrams}جم'),
              const SizedBox(width: 6),
              _statChip('كارب', '${plan.carbsGrams}جم'),
              const SizedBox(width: 6),
              _statChip('دهون', '${plan.fatsGrams}جم'),
            ],
          ),
          if (plan.meals.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...plan.meals.map(
              (meal) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          meal.mealName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (meal.timeHint != null && meal.timeHint!.isNotEmpty)
                          Text(
                            meal.timeHint!,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    if (meal.items.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        meal.items.join(' • '),
                        style: const TextStyle(
                          color: AppColors.lightGray,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricsTab(BuildContext context, UserModel trainee) {
    return Obx(() {
      final metrics = controller.traineeMetrics;

      return Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            children: [
              if (metrics.isEmpty)
                _emptyBox('لم تُسجل قياسات جسمية للمتدرب بعد.')
              else
                ...metrics.map(_buildMetricCard),
            ],
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              heroTag: null,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              onPressed: () => _openMetricSheet(
                trainee,
                latest: metrics.isNotEmpty ? metrics.first : null,
              ),
              icon: const Icon(Icons.add),
              label: const Text('تسجيل قياس'),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildMetricCard(BodyMetricModel m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AttendanceModel.formatDateKey(m.recordedAt),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _badgeText('الوزن: ${m.weightKg} كجم'),
              _badgeText('الطول: ${m.heightCm} سم'),
              if (m.bodyFatPercent != null)
                _badgeText('الدهون: ${m.bodyFatPercent}%'),
              if (m.musclePercent != null)
                _badgeText('العضل: ${m.musclePercent}%'),
              if (m.chestCm != null) _badgeText('الصدر: ${m.chestCm} سم'),
              if (m.waistCm != null) _badgeText('الوسط: ${m.waistCm} سم'),
              if (m.armCm != null) _badgeText('الذراع: ${m.armCm} سم'),
              if (m.thighCm != null) _badgeText('الفخذ: ${m.thighCm} سم'),
              if (m.glutesCm != null) _badgeText('Glutes: ${m.glutesCm} سم'),
              ...m.customMeasurements.entries
                  .map((e) => _badgeText('${e.key}: ${e.value} سم')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutsTab(BuildContext context, UserModel trainee) {
    return Obx(() {
      final list = controller.traineeWorkouts;

      return Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            children: [
              if (list.isEmpty)
                _emptyBox('لا توجد تمارين مسجلة لهذا المتدرب بعد.')
              else
                ...list.map(_buildWorkoutCard),
            ],
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              heroTag: null,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              onPressed: () => _openAssignWorkoutSheet(trainee),
              icon: const Icon(Icons.add),
              label: const Text('إضافة تمرين'),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildWorkoutCard(WorkoutModel w) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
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
                  w.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                AttendanceModel.formatDateKey(w.date),
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (w.exercises.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...w.exercises.map(
              (ex) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${ex.name} (${ex.sets.map((s) => '${s.reps}×${s.weightKg} كجم').join('، ')})',
                  style: const TextStyle(
                    color: AppColors.lightGray,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyBox(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.secondaryText),
      ),
    );
  }

  Widget _statChip(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badgeText(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }

  void _openDietSheet(UserModel trainee, {DietPlanModel? existing}) {
    Get.bottomSheet(
      _CoachDietSheet(
        controller: controller,
        trainee: trainee,
        existing: existing,
      ),
      isScrollControlled: true,
    );
  }

  void _openMetricSheet(UserModel trainee, {BodyMetricModel? latest}) {
    Get.bottomSheet(
      _CoachMetricSheet(
        controller: controller,
        trainee: trainee,
        latest: latest,
      ),
      isScrollControlled: true,
    );
  }

  void _openAssignWorkoutSheet(UserModel trainee) {
    Get.bottomSheet(
      _CoachWorkoutSheet(controller: controller, trainee: trainee),
      isScrollControlled: true,
    );
  }
}

class _MealDraft {
  _MealDraft({String name = '', String time = '', String items = ''})
      : nameCtrl = TextEditingController(text: name),
        timeCtrl = TextEditingController(text: time),
        itemsCtrl = TextEditingController(text: items);

  final TextEditingController nameCtrl;
  final TextEditingController timeCtrl;
  final TextEditingController itemsCtrl;

  void dispose() {
    nameCtrl.dispose();
    timeCtrl.dispose();
    itemsCtrl.dispose();
  }
}

class _CoachDietSheet extends StatefulWidget {
  const _CoachDietSheet({
    required this.controller,
    required this.trainee,
    this.existing,
  });

  final CoachController controller;
  final UserModel trainee;
  final DietPlanModel? existing;

  @override
  State<_CoachDietSheet> createState() => _CoachDietSheetState();
}

class _CoachDietSheetState extends State<_CoachDietSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _calCtrl;
  late final TextEditingController _proteinCtrl;
  late final TextEditingController _carbsCtrl;
  late final TextEditingController _fatsCtrl;
  late final List<_MealDraft> _meals;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _calCtrl = TextEditingController(text: e != null ? '${e.targetCalories}' : '2200');
    _proteinCtrl = TextEditingController(text: e != null ? '${e.proteinGrams}' : '150');
    _carbsCtrl = TextEditingController(text: e != null ? '${e.carbsGrams}' : '220');
    _fatsCtrl = TextEditingController(text: e != null ? '${e.fatsGrams}' : '65');

    _meals = e != null && e.meals.isNotEmpty
        ? e.meals
            .map(
              (m) => _MealDraft(
                name: m.mealName,
                time: m.timeHint ?? '',
                items: m.items.join('، '),
              ),
            )
            .toList()
        : [_MealDraft(name: 'وجبة الإفطار')];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _calCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatsCtrl.dispose();
    for (final m in _meals) {
      m.dispose();
    }
    super.dispose();
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      Get.snackbar('حقل مطلوب', 'أدخل عنوان النظام الغذائي');
      return;
    }

    final parsedMeals = <DietMeal>[];
    for (final m in _meals) {
      final name = m.nameCtrl.text.trim();
      if (name.isEmpty) continue;
      final items = m.itemsCtrl.text
          .split(RegExp(r'[،,\n]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      parsedMeals.add(
        DietMeal(
          mealName: name,
          timeHint: m.timeCtrl.text.trim().isEmpty
              ? null
              : m.timeCtrl.text.trim(),
          items: items,
        ),
      );
    }

    widget.controller.saveDietPlan(
      memberUid: widget.trainee.uid,
      existingId: widget.existing?.id ?? '',
      title: title,
      targetCalories: int.tryParse(_calCtrl.text.trim()) ?? 2000,
      proteinGrams: int.tryParse(_proteinCtrl.text.trim()) ?? 140,
      carbsGrams: int.tryParse(_carbsCtrl.text.trim()) ?? 200,
      fatsGrams: int.tryParse(_fatsCtrl.text.trim()) ?? 60,
      meals: parsedMeals,
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null
                    ? 'إضافة نظام غذائي'
                    : 'تعديل النظام الغذائي',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _titleCtrl,
                        decoration: const InputDecoration(
                          hintText: 'عنوان الخطة (مثال: تنشيف 2200 سعرة)',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _calCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(hintText: 'السعرات'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _proteinCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(hintText: 'بروتين جم'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _carbsCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(hintText: 'كارب جم'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _fatsCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(hintText: 'دهون جم'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ...List.generate(_meals.length, (i) {
                        final meal = _meals[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: TextField(
                                      controller: meal.nameCtrl,
                                      decoration: const InputDecoration(
                                        hintText: 'اسم الوجبة',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      controller: meal.timeCtrl,
                                      decoration: const InputDecoration(
                                        hintText: 'الوقت (اختياري)',
                                      ),
                                    ),
                                  ),
                                  if (_meals.length > 1)
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _meals[i].dispose();
                                          _meals.removeAt(i);
                                        });
                                      },
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: AppColors.error,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: meal.itemsCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  hintText: 'المكونات (افصل بفاصلة ،)',
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _meals.add(_MealDraft())),
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة وجبة'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => ElevatedButton(
                  onPressed: widget.controller.isBusy.value ? null : _save,
                  child: widget.controller.isBusy.value
                      ? const CircularProgressIndicator(color: AppColors.white)
                      : const Text('حفظ النظام الغذائي'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoachMetricSheet extends StatefulWidget {
  const _CoachMetricSheet({
    required this.controller,
    required this.trainee,
    this.latest,
  });

  final CoachController controller;
  final UserModel trainee;
  final BodyMetricModel? latest;

  @override
  State<_CoachMetricSheet> createState() => _CoachMetricSheetState();
}

class _CoachMetricSheetState extends State<_CoachMetricSheet> {
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _fatCtrl;
  late final TextEditingController _muscleCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _glutesCtrl;

  @override
  void initState() {
    super.initState();
    final l = widget.latest;
    _weightCtrl = TextEditingController(text: l != null ? '${l.weightKg}' : '');
    _heightCtrl = TextEditingController(text: l != null ? '${l.heightCm}' : '');
    _fatCtrl = TextEditingController(
      text: l?.bodyFatPercent != null ? '${l!.bodyFatPercent}' : '',
    );
    _muscleCtrl = TextEditingController(
      text: l?.musclePercent != null ? '${l!.musclePercent}' : '',
    );
    _waistCtrl = TextEditingController(
      text: l?.waistCm != null ? '${l!.waistCm}' : '',
    );
    _glutesCtrl = TextEditingController(
      text: l?.glutesCm != null ? '${l!.glutesCm}' : '',
    );
  }

  @override
  void dispose() {
    for (final c in [
      _weightCtrl,
      _heightCtrl,
      _fatCtrl,
      _muscleCtrl,
      _waistCtrl,
      _glutesCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final w = double.tryParse(_weightCtrl.text.trim());
    final h = double.tryParse(_heightCtrl.text.trim());
    if (w == null || w <= 0 || h == null || h <= 0) {
      Get.snackbar('بيانات غير صحيحة', 'أدخل الوزن والطول بشكل صحيح');
      return;
    }

    widget.controller.addTraineeMetric(
      memberUid: widget.trainee.uid,
      weightKg: w,
      heightCm: h,
      bodyFatPercent: double.tryParse(_fatCtrl.text.trim()),
      musclePercent: double.tryParse(_muscleCtrl.text.trim()),
      waistCm: double.tryParse(_waistCtrl.text.trim()),
      glutesCm: double.tryParse(_glutesCtrl.text.trim()),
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
                'تسجيل قياسات المتدرب',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(hintText: 'الوزن (كجم)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _heightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(hintText: 'الطول (سم)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _fatCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(hintText: 'نسبة الدهون %'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _muscleCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(hintText: 'نسبة العضل %'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _waistCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(hintText: 'الوسط (سم)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _glutesCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(hintText: 'Glutes (سم)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Obx(
                () => ElevatedButton(
                  onPressed: widget.controller.isBusy.value ? null : _save,
                  child: widget.controller.isBusy.value
                      ? const CircularProgressIndicator(color: AppColors.white)
                      : const Text('حفظ القياس'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoachWorkoutSheet extends StatefulWidget {
  const _CoachWorkoutSheet({
    required this.controller,
    required this.trainee,
  });

  final CoachController controller;
  final UserModel trainee;

  @override
  State<_CoachWorkoutSheet> createState() => _CoachWorkoutSheetState();
}

class _CoachWorkoutSheetState extends State<_CoachWorkoutSheet> {
  final _titleCtrl = TextEditingController();
  final _exerciseCtrl = TextEditingController();
  final _repsCtrl = TextEditingController(text: '10');
  final _weightCtrl = TextEditingController(text: '40');

  @override
  void dispose() {
    _titleCtrl.dispose();
    _exerciseCtrl.dispose();
    _repsCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    final exercise = _exerciseCtrl.text.trim();
    if (title.isEmpty || exercise.isEmpty) {
      Get.snackbar('حقل مطلوب', 'أدخل عنوان التمرينة والتمرين');
      return;
    }
    widget.controller.assignWorkout(
      memberUid: widget.trainee.uid,
      title: title,
      exercises: [
        WorkoutExercise(
          name: exercise,
          sets: [
            ExerciseSet(
              reps: int.tryParse(_repsCtrl.text.trim()) ?? 10,
              weightKg: double.tryParse(_weightCtrl.text.trim()) ?? 0,
            ),
          ],
        ),
      ],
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
                'إضافة تمرين للمتدرب',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  hintText: 'عنوان التمرينة (مثال: يوم الدفع)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _exerciseCtrl,
                decoration: const InputDecoration(
                  hintText: 'التمرين (مثال: بنش برس)',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _repsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'العدات'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(hintText: 'الوزن (كجم)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Obx(
                () => ElevatedButton(
                  onPressed: widget.controller.isBusy.value ? null : _save,
                  child: widget.controller.isBusy.value
                      ? const CircularProgressIndicator(color: AppColors.white)
                      : const Text('إضافة التمرين'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
