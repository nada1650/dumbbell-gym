import 'dart:math' as math;

import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/member/controllers/member_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum _MetricChartKind {
  weight('الوزن', 'كجم', AppColors.primary),
  muscle('العضل', '%', AppColors.success),
  fat('الدهون', '%', Color(0xFFF59E0B));

  const _MetricChartKind(this.label, this.unit, this.color);
  final String label;
  final String unit;
  final Color color;
}

class MemberProfileTab extends StatefulWidget {
  const MemberProfileTab({super.key});

  @override
  State<MemberProfileTab> createState() => _MemberProfileTabState();
}

class _MemberProfileTabState extends State<MemberProfileTab> {
  _MetricChartKind _selectedChart = _MetricChartKind.weight;

  MemberController get controller => Get.find<MemberController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = controller.member.value;
      if (user == null) {
        if (controller.isProfileLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: TextButton(
            onPressed: controller.signOut,
            child: const Text('تسجيل الخروج'),
          ),
        );
      }
      final metrics = user.latestMetrics;
      final history = controller.bodyMetrics;

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ملفي الشخصي',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: controller.signOut,
                icon: const Icon(Icons.logout, color: AppColors.error),
                tooltip: 'تسجيل الخروج',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoCard(user),
          const SizedBox(height: 16),
          _buildMetricsCard(context, metrics),
          const SizedBox(height: 16),
          _buildProgressChartCard(history),
          const SizedBox(height: 16),
          _buildMetricsHistoryCard(history),
          const SizedBox(height: 16),
          _buildCoachCard(user),
        ],
      );
    });
  }

  Widget _buildInfoCard(UserModel user) {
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
          Text(
            user.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              user.phone,
              style: const TextStyle(color: AppColors.secondaryText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsCard(
    BuildContext context,
    LatestMetricsSummary? metrics,
  ) {
    final customEntries = metrics?.customMeasurements.entries.toList() ?? [];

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
              const Text(
                'القياسات الجسمية',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => _showUpdateMetricsSheet(metrics),
                child: const Text('تحديث'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _metricTile(
                'الوزن',
                metrics != null ? '${metrics.weightKg} كجم' : '--',
              ),
              const SizedBox(width: 8),
              _metricTile(
                'الطول',
                metrics != null ? '${metrics.heightCm} سم' : '--',
              ),
              const SizedBox(width: 8),
              _metricTile(
                'الدهون',
                metrics?.bodyFatPercent != null
                    ? '${metrics!.bodyFatPercent}%'
                    : '--',
              ),
              const SizedBox(width: 8),
              _metricTile(
                'العضل',
                metrics?.musclePercent != null
                    ? '${metrics!.musclePercent}%'
                    : '--',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _metricTile(
                'الصدر',
                metrics?.chestCm != null ? '${metrics!.chestCm} سم' : '--',
              ),
              const SizedBox(width: 8),
              _metricTile(
                'الوسط',
                metrics?.waistCm != null ? '${metrics!.waistCm} سم' : '--',
              ),
              const SizedBox(width: 8),
              _metricTile(
                'الذراع',
                metrics?.armCm != null ? '${metrics!.armCm} سم' : '--',
              ),
              const SizedBox(width: 8),
              _metricTile(
                'الفخذ',
                metrics?.thighCm != null ? '${metrics!.thighCm} سم' : '--',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _metricTile(
                'Glutes',
                metrics?.glutesCm != null ? '${metrics!.glutesCm} سم' : '--',
              ),
              ...List.generate(3, (i) {
                if (i < customEntries.length) {
                  final entry = customEntries[i];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: _metricBox(entry.key, '${entry.value} سم'),
                    ),
                  );
                }
                return const Expanded(child: SizedBox.shrink());
              }),
            ],
          ),
          if (customEntries.length > 3) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: customEntries
                  .skip(3)
                  .map(
                    (e) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${e.key}: ${e.value} سم',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressChartCard(List<BodyMetricModel> history) {
    final chronological = history.reversed.toList();
    final points = <({DateTime date, double value})>[];
    for (final m in chronological) {
      final val = switch (_selectedChart) {
        _MetricChartKind.weight => m.weightKg,
        _MetricChartKind.muscle => m.musclePercent,
        _MetricChartKind.fat => m.bodyFatPercent,
      };
      if (val != null && val > 0) {
        points.add((date: m.recordedAt, value: val));
      }
    }

    final delta =
        points.length >= 2 ? points.last.value - points.first.value : null;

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
              const Expanded(
                child: Text(
                  'تطور القياسات',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              if (delta != null)
                Text(
                  '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} ${_selectedChart.unit}',
                  style: TextStyle(
                    color: _selectedChart.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: _MetricChartKind.values.map((kind) {
              final selected = _selectedChart == kind;
              return ChoiceChip(
                label: Text(kind.label),
                selected: selected,
                selectedColor: kind.color.withValues(alpha: 0.25),
                backgroundColor: AppColors.card,
                labelStyle: TextStyle(
                  color: selected ? kind.color : AppColors.secondaryText,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
                onSelected: (_) => setState(() => _selectedChart = kind),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          if (points.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'سجّل قياساتك لمتابعة الرسم البياني لتطور الوزن والعضل والدهون.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
            )
          else ...[
            SizedBox(
              height: 120,
              width: double.infinity,
              child: CustomPaint(
                painter: _MetricLinePainter(
                  values: points.map((p) => p.value).toList(),
                  lineColor: _selectedChart.color,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${AttendanceModel.formatDateKey(points.first.date)} (${points.first.value.toStringAsFixed(1)})',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
                Text(
                  '${AttendanceModel.formatDateKey(points.last.date)} (${points.last.value.toStringAsFixed(1)})',
                  style: TextStyle(
                    color: _selectedChart.color,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricsHistoryCard(List<BodyMetricModel> history) {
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
              const Text(
                'سجل القياسات السابقة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '${history.length} سجل',
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (history.isEmpty)
            const Text(
              'لا توجد قياسات مسجلة بعد.',
              style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
            )
          else
            ...history.take(8).map(
                  (m) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AttendanceModel.formatDateKey(m.recordedAt),
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              'وزن: ${m.weightKg} كجم',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            if (m.musclePercent != null)
                              Text(
                                'عضل: ${m.musclePercent}%',
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontSize: 12,
                                ),
                              ),
                            if (m.bodyFatPercent != null)
                              Text(
                                'دهون: ${m.bodyFatPercent}%',
                                style: const TextStyle(
                                  color: Color(0xFFF59E0B),
                                  fontSize: 12,
                                ),
                              ),
                            if (m.waistCm != null)
                              Text(
                                'وسط: ${m.waistCm} سم',
                                style: const TextStyle(
                                  color: AppColors.lightGray,
                                  fontSize: 12,
                                ),
                              ),
                            if (m.glutesCm != null)
                              Text(
                                'Glutes: ${m.glutesCm} سم',
                                style: const TextStyle(
                                  color: AppColors.lightGray,
                                  fontSize: 12,
                                ),
                              ),
                            ...m.customMeasurements.entries.map(
                              (e) => Text(
                                '${e.key}: ${e.value} سم',
                                style: const TextStyle(
                                  color: AppColors.lightGray,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _metricTile(String label, String value) {
    return Expanded(child: _metricBox(label, value));
  }

  Widget _metricBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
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
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildCoachCard(UserModel user) {
    final hasCoach = user.coachId != null && user.coachId!.isNotEmpty;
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
          const Text(
            'المدرب الشخصي (Private Coach)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (!hasCoach)
            const Text(
              'لا يوجد مدرب شخصي معيّن حالياً. تواصل مع الاستقبال للاشتراك مع كوتش.',
              style: TextStyle(color: AppColors.secondaryText),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  user.coachName ?? 'الكوتش',
                  style: const TextStyle(fontSize: 15),
                ),
                Text(
                  'متبقي ${user.ptSessionsRemaining} حصة',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showUpdateMetricsSheet(LatestMetricsSummary? current) {
    Get.bottomSheet(
      _UpdateMetricsSheet(
        controller: controller,
        current: current,
      ),
      isScrollControlled: true,
    );
  }
}

class _MetricLinePainter extends CustomPainter {
  const _MetricLinePainter({
    required this.values,
    required this.lineColor,
  });

  final List<double> values;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final gridPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = (size.height - 16) * (i / 2) + 8;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    final range = (maxVal - minVal).abs();

    final coords = <Offset>[];
    const padX = 10.0;
    const padY = 12.0;
    final usableW = math.max(1.0, size.width - padX * 2);
    final usableH = math.max(1.0, size.height - padY * 2);

    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : padX + (i / (values.length - 1)) * usableW;
      final normalizedY = range < 0.01 ? 0.5 : (values[i] - minVal) / range;
      final y = padY + (1 - normalizedY) * usableH;
      coords.add(Offset(x, y));
    }

    if (coords.length > 1) {
      final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (var i = 1; i < coords.length; i++) {
        linePath.lineTo(coords[i].dx, coords[i].dy);
      }

      final fillPath = Path.from(linePath)
        ..lineTo(coords.last.dx, size.height)
        ..lineTo(coords.first.dx, size.height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.28),
            lineColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(fillPath, fillPaint);

      final strokePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, strokePaint);
    }

    final dotPaint = Paint()..color = lineColor;
    final centerPaint = Paint()..color = AppColors.surface;
    for (final p in coords) {
      canvas.drawCircle(p, 4.5, dotPaint);
      canvas.drawCircle(p, 2.0, centerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MetricLinePainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.lineColor != lineColor;
  }
}

class _CustomMeasurementDraft {
  _CustomMeasurementDraft({String name = '', String value = ''})
      : nameCtrl = TextEditingController(text: name),
        valueCtrl = TextEditingController(text: value);

  final TextEditingController nameCtrl;
  final TextEditingController valueCtrl;

  void dispose() {
    nameCtrl.dispose();
    valueCtrl.dispose();
  }
}

class _UpdateMetricsSheet extends StatefulWidget {
  const _UpdateMetricsSheet({
    required this.controller,
    required this.current,
  });

  final MemberController controller;
  final LatestMetricsSummary? current;

  @override
  State<_UpdateMetricsSheet> createState() => _UpdateMetricsSheetState();
}

class _UpdateMetricsSheetState extends State<_UpdateMetricsSheet> {
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _fatCtrl;
  late final TextEditingController _muscleCtrl;
  late final TextEditingController _chestCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _armCtrl;
  late final TextEditingController _thighCtrl;
  late final TextEditingController _glutesCtrl;
  late final List<_CustomMeasurementDraft> _customDrafts;

  @override
  void initState() {
    super.initState();
    final c = widget.current;
    _weightCtrl =
        TextEditingController(text: c != null ? '${c.weightKg}' : '');
    _heightCtrl =
        TextEditingController(text: c != null ? '${c.heightCm}' : '');
    _fatCtrl = TextEditingController(
      text: c?.bodyFatPercent != null ? '${c!.bodyFatPercent}' : '',
    );
    _muscleCtrl = TextEditingController(
      text: c?.musclePercent != null ? '${c!.musclePercent}' : '',
    );
    _chestCtrl = TextEditingController(
      text: c?.chestCm != null ? '${c!.chestCm}' : '',
    );
    _waistCtrl = TextEditingController(
      text: c?.waistCm != null ? '${c!.waistCm}' : '',
    );
    _armCtrl = TextEditingController(
      text: c?.armCm != null ? '${c!.armCm}' : '',
    );
    _thighCtrl = TextEditingController(
      text: c?.thighCm != null ? '${c!.thighCm}' : '',
    );
    _glutesCtrl = TextEditingController(
      text: c?.glutesCm != null ? '${c!.glutesCm}' : '',
    );
    _customDrafts = c != null && c.customMeasurements.isNotEmpty
        ? c.customMeasurements.entries
            .map(
              (e) => _CustomMeasurementDraft(
                name: e.key,
                value: '${e.value}',
              ),
            )
            .toList()
        : <_CustomMeasurementDraft>[];
  }

  @override
  void dispose() {
    for (final ctrl in [
      _weightCtrl,
      _heightCtrl,
      _fatCtrl,
      _muscleCtrl,
      _chestCtrl,
      _waistCtrl,
      _armCtrl,
      _thighCtrl,
      _glutesCtrl,
    ]) {
      ctrl.dispose();
    }
    for (final d in _customDrafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _addCustomMeasurement() {
    setState(() => _customDrafts.add(_CustomMeasurementDraft()));
  }

  void _removeCustomMeasurement(int index) {
    setState(() {
      _customDrafts[index].dispose();
      _customDrafts.removeAt(index);
    });
  }

  void _save() {
    final w = double.tryParse(_weightCtrl.text.trim());
    final h = double.tryParse(_heightCtrl.text.trim());
    if (w == null || w <= 0 || h == null || h <= 0) {
      Get.snackbar('بيانات غير صحيحة', 'أدخل الوزن والطول بشكل صحيح');
      return;
    }

    final customMap = <String, double>{};
    for (final draft in _customDrafts) {
      final name = draft.nameCtrl.text.trim();
      final val = double.tryParse(draft.valueCtrl.text.trim());
      if (name.isNotEmpty && val != null && val > 0) {
        customMap[name] = val;
      }
    }

    widget.controller.logBodyMetric(
      weightKg: w,
      heightCm: h,
      bodyFatPercent: double.tryParse(_fatCtrl.text.trim()),
      musclePercent: double.tryParse(_muscleCtrl.text.trim()),
      chestCm: double.tryParse(_chestCtrl.text.trim()),
      waistCm: double.tryParse(_waistCtrl.text.trim()),
      armCm: double.tryParse(_armCtrl.text.trim()),
      thighCm: double.tryParse(_thighCtrl.text.trim()),
      glutesCm: double.tryParse(_glutesCtrl.text.trim()),
      customMeasurements: customMap,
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
              const Text(
                'تحديث القياسات الجسمية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _metricFieldRow(
                        leftController: _weightCtrl,
                        leftHint: 'الوزن (كجم)',
                        rightController: _heightCtrl,
                        rightHint: 'الطول (سم)',
                      ),
                      const SizedBox(height: 10),
                      _metricFieldRow(
                        leftController: _fatCtrl,
                        leftHint: 'نسبة الدهون %',
                        rightController: _muscleCtrl,
                        rightHint: 'نسبة العضل %',
                      ),
                      const SizedBox(height: 10),
                      _metricFieldRow(
                        leftController: _chestCtrl,
                        leftHint: 'محيط الصدر (سم)',
                        rightController: _waistCtrl,
                        rightHint: 'محيط الوسط (سم)',
                      ),
                      const SizedBox(height: 10),
                      _metricFieldRow(
                        leftController: _armCtrl,
                        leftHint: 'محيط الذراع (سم)',
                        rightController: _thighCtrl,
                        rightHint: 'محيط الفخذ (سم)',
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _glutesCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'محيط Glutes (سم)',
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_customDrafts.isNotEmpty) ...[
                        const Text(
                          'قياسات مخصصة أخرى',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...List.generate(_customDrafts.length, (i) {
                          final draft = _customDrafts[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    controller: draft.nameCtrl,
                                    decoration: const InputDecoration(
                                      hintText: 'اسم القياس (مثال: السمانة)',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: draft.valueCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'سم',
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _removeCustomMeasurement(i),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                      OutlinedButton.icon(
                        onPressed: _addCustomMeasurement,
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة قياس مخصص'),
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
                      : const Text('حفظ القياسات'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricFieldRow({
    required TextEditingController leftController,
    required String leftHint,
    required TextEditingController rightController,
    required String rightHint,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: leftController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(hintText: leftHint),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: rightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(hintText: rightHint),
          ),
        ),
      ],
    );
  }
}
