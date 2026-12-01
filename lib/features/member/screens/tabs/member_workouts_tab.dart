import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/member/controllers/member_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MemberWorkoutsTab extends GetView<MemberController> {
  const MemberWorkoutsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final diet = controller.activeDiet.value;
      final workouts = controller.workouts;

      return Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            children: [
              const Text(
                'النظام الغذائي والتمارين',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildDietCard(diet),
              const SizedBox(height: 20),
              const Text(
                'آخر التمارين',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (workouts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'لم تسجل أي تمرينة بعد. اضغط على "سجّل تمرينة" بعد التمرين.',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                )
              else
                ...workouts.map(_buildWorkoutCard),
            ],
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              heroTag: null,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              onPressed: () => _showLogWorkoutSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('سجّل تمرينة'),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildDietCard(DietPlanModel? diet) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: diet == null
          ? const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'النظام الغذائي',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'لا يوجد نظام غذائي نشط حالياً.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  diet.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _macroTile('السعرات', '${diet.targetCalories}'),
                    const SizedBox(width: 6),
                    _macroTile('البروتين', '${diet.proteinGrams} جم'),
                    const SizedBox(width: 6),
                    _macroTile('الكارب', '${diet.carbsGrams} جم'),
                    const SizedBox(width: 6),
                    _macroTile('الدهون', '${diet.fatsGrams} جم'),
                  ],
                ),
                if (diet.meals.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...diet.meals.map(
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
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              if (meal.timeHint != null &&
                                  meal.timeHint!.isNotEmpty)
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

  Widget _macroTile(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutCard(WorkoutModel workout) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            children: [
              Expanded(
                child: Text(
                  workout.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                AttendanceModel.formatDateKey(workout.date),
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => _showLogWorkoutSheet(
                  Get.context!,
                  initialWorkout: workout,
                ),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.lightGray,
                ),
                tooltip: 'تعديل التمرينة',
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => _confirmDeleteWorkout(workout),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.error,
                ),
                tooltip: 'حذف التمرينة',
              ),
            ],
          ),
          if (workout.notes != null && workout.notes!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              workout.notes!,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
          if (workout.exercises.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...workout.exercises.map((exercise) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    if (exercise.sets.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: List.generate(exercise.sets.length, (i) {
                          final s = exercise.sets[i];
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'م${i + 1}: ${s.reps} عدة × ${s.weightKg} كجم',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  void _confirmDeleteWorkout(WorkoutModel workout) {
    Get.defaultDialog(
      title: 'حذف التمرينة',
      middleText: 'هل تريد حذف تمرينة "${workout.title}"؟',
      backgroundColor: AppColors.surface,
      textConfirm: 'حذف',
      textCancel: 'إلغاء',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.error,
      onConfirm: () {
        Get.back<void>();
        controller.deleteWorkout(workout.id);
      },
    );
  }

  void _showLogWorkoutSheet(
    BuildContext context, {
    WorkoutModel? initialWorkout,
  }) {
    Get.bottomSheet(
      _LogWorkoutSheet(
        controller: controller,
        initialWorkout: initialWorkout,
      ),
      isScrollControlled: true,
    );
  }
}

class _SetDraft {
  _SetDraft({String reps = '10', String weight = '40'})
      : repsCtrl = TextEditingController(text: reps),
        weightCtrl = TextEditingController(text: weight);

  final TextEditingController repsCtrl;
  final TextEditingController weightCtrl;

  void dispose() {
    repsCtrl.dispose();
    weightCtrl.dispose();
  }
}

class _ExerciseDraft {
  _ExerciseDraft({String name = '', List<_SetDraft>? initialSets})
      : nameCtrl = TextEditingController(text: name),
        sets = initialSets != null && initialSets.isNotEmpty
            ? initialSets
            : [_SetDraft()];

  final TextEditingController nameCtrl;
  final List<_SetDraft> sets;

  void dispose() {
    nameCtrl.dispose();
    for (final s in sets) {
      s.dispose();
    }
  }
}

class _LogWorkoutSheet extends StatefulWidget {
  const _LogWorkoutSheet({
    required this.controller,
    this.initialWorkout,
  });

  final MemberController controller;
  final WorkoutModel? initialWorkout;

  @override
  State<_LogWorkoutSheet> createState() => _LogWorkoutSheetState();
}

class _LogWorkoutSheetState extends State<_LogWorkoutSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _notesCtrl;
  late final List<_ExerciseDraft> _exercises;

  bool get _isEditing => widget.initialWorkout != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialWorkout;
    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _notesCtrl = TextEditingController(text: existing?.notes ?? '');

    if (existing != null && existing.exercises.isNotEmpty) {
      _exercises = existing.exercises
          .map(
            (ex) => _ExerciseDraft(
              name: ex.name,
              initialSets: ex.sets
                  .map(
                    (s) => _SetDraft(
                      reps: '${s.reps}',
                      weight: '${s.weightKg}',
                    ),
                  )
                  .toList(),
            ),
          )
          .toList();
    } else {
      _exercises = [_ExerciseDraft()];
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    for (final ex in _exercises) {
      ex.dispose();
    }
    super.dispose();
  }

  void _addExercise() {
    setState(() => _exercises.add(_ExerciseDraft()));
  }

  void _removeExercise(int index) {
    if (_exercises.length <= 1) return;
    setState(() {
      _exercises[index].dispose();
      _exercises.removeAt(index);
    });
  }

  void _addSet(int exerciseIndex) {
    setState(() {
      final ex = _exercises[exerciseIndex];
      final nextSet = _SetDraft();
      if (ex.sets.isNotEmpty) {
        nextSet.repsCtrl.text = ex.sets.last.repsCtrl.text;
        nextSet.weightCtrl.text = ex.sets.last.weightCtrl.text;
      }
      ex.sets.add(nextSet);
    });
  }

  void _removeSet(int exerciseIndex, int setIndex) {
    final sets = _exercises[exerciseIndex].sets;
    if (sets.length <= 1) return;
    setState(() {
      sets[setIndex].dispose();
      sets.removeAt(setIndex);
    });
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      Get.snackbar('حقل مطلوب', 'أدخل عنوان التمرينة (مثال: جزء علوي)');
      return;
    }

    final parsedExercises = <WorkoutExercise>[];
    for (final draft in _exercises) {
      final name = draft.nameCtrl.text.trim();
      if (name.isEmpty) continue;

      final sets = <ExerciseSet>[];
      for (final s in draft.sets) {
        final reps = int.tryParse(s.repsCtrl.text.trim()) ?? 0;
        final weight = double.tryParse(s.weightCtrl.text.trim()) ?? 0;
        if (reps > 0) {
          sets.add(ExerciseSet(reps: reps, weightKg: weight));
        }
      }
      if (sets.isEmpty) {
        Get.snackbar('بيانات ناقصة', 'أدخل عدات صحيحة لتمرين "$name"');
        return;
      }
      parsedExercises.add(WorkoutExercise(name: name, sets: sets));
    }

    if (parsedExercises.isEmpty) {
      Get.snackbar('حقل مطلوب', 'أدخل تمريناً واحداً على الأقل');
      return;
    }

    if (_isEditing) {
      widget.controller.updateWorkout(
        existing: widget.initialWorkout!,
        title: title,
        exercises: parsedExercises,
        notes: _notesCtrl.text,
      );
    } else {
      widget.controller.logWorkout(
        title: title,
        exercises: parsedExercises,
        notes: _notesCtrl.text,
      );
    }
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
                _isEditing ? 'تعديل التمرينة' : 'تسجيل تمرينة اليوم',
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
                          hintText: 'عنوان التمرينة اليوم (مثال: جزء علوي / رجل)',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _notesCtrl,
                        decoration: const InputDecoration(
                          hintText: 'ملاحظات (اختياري)',
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...List.generate(_exercises.length, _buildExerciseBox),
                      OutlinedButton.icon(
                        onPressed: _addExercise,
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة تمرين آخر'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => ElevatedButton(
                  onPressed:
                      widget.controller.isSubmitting.value ? null : _save,
                  child: widget.controller.isSubmitting.value
                      ? const CircularProgressIndicator(
                          color: AppColors.white,
                        )
                      : Text(_isEditing ? 'تحديث التمرينة' : 'حفظ التمرينة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseBox(int exIndex) {
    final ex = _exercises[exIndex];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ex.nameCtrl,
                  decoration: InputDecoration(
                    hintText: 'تمرين ${exIndex + 1} (مثال: بنش برس)',
                  ),
                ),
              ),
              if (_exercises.length > 1)
                IconButton(
                  onPressed: () => _removeExercise(exIndex),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(ex.sets.length, (setIdx) {
            final setDraft = ex.sets[setIdx];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(
                      'م${setIdx + 1}',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: setDraft.repsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'العدات'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: setDraft.weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(hintText: 'الوزن (كجم)'),
                    ),
                  ),
                  if (ex.sets.length > 1)
                    IconButton(
                      onPressed: () => _removeSet(exIndex, setIdx),
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.secondaryText,
                      ),
                    ),
                ],
              ),
            );
          }),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _addSet(exIndex),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('إضافة مجموعة'),
            ),
          ),
        ],
      ),
    );
  }
}
