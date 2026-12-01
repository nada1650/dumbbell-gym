import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/staff/controllers/staff_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class StaffShellScreen extends GetView<StaffController> {
  const StaffShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مكتب الاستقبال'),
        actions: [
          IconButton(
            onPressed: controller.signOut,
            icon: const Icon(Icons.logout, color: AppColors.error),
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),
      body: Obx(
        () => IndexedStack(
          index: controller.currentTabIndex.value,
          children: [
            _buildScannerTab(context),
            _buildApprovalsTab(),
          ],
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
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.qr_code_scanner_outlined),
              selectedIcon:
                  Icon(Icons.qr_code_scanner, color: AppColors.primary),
              label: 'تسجيل الدخول',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: controller.pendingMembers.isNotEmpty,
                label: Text('${controller.pendingMembers.length}'),
                child: const Icon(Icons.how_to_reg_outlined),
              ),
              selectedIcon:
                  const Icon(Icons.how_to_reg, color: AppColors.primary),
              label: 'الموافقات',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _QrCameraCard(controller: controller),
          const SizedBox(height: 16),
          Obx(() {
            final member = controller.scannedMember.value;
            if (member == null) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildScannedResultCard(
                  context,
                  member: member,
                  isTokenValid: controller.tokenValid.value ?? true,
                ),
                const SizedBox(height: 12),
              ],
            );
          }),
          _buildManualLookupCard(),
        ],
      ),
    );
  }

  Widget _buildManualLookupCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'بحث بالاسم أو الموبايل أو الكود',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller.scanInputController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => controller.lookupScannedPayload(),
            decoration: const InputDecoration(
              hintText: 'اسم العضو أو رقم الموبايل أو الكود',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => ElevatedButton(
              onPressed: controller.isScanning.value
                  ? null
                  : () => controller.lookupScannedPayload(),
              child: controller.isScanning.value
                  ? const CircularProgressIndicator(color: AppColors.white)
                  : const Text('بحث / فحص'),
            ),
          ),
          Obx(() {
            final results = controller.searchResults;
            if (results.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 14),
                Text(
                  'نتائج البحث (${results.length})',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ...results.map((m) {
                  final active = m.currentSubscription?.isActiveNow ?? false;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () => controller.selectSearchedMember(m),
                      title: Text(
                        m.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          m.phone,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (active ? AppColors.success : AppColors.error)
                              .withValues(alpha: 0.16),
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
                    ),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildScannedResultCard(
    BuildContext context, {
    required UserModel member,
    required bool isTokenValid,
  }) {
    final sub = member.currentSubscription;
    final subActive = sub?.isActiveNow ?? false;
    final canEnter = isTokenValid && subActive;
    final badgeColor = canEnter ? AppColors.success : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: badgeColor.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.card,
                child: Text(
                  member.name.isNotEmpty ? member.name[0].toUpperCase() : 'ع',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        member.phone,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  !isTokenValid
                      ? 'الكود منتهي'
                      : (subActive ? 'نشط' : 'منتهي'),
                  style: TextStyle(
                    color: badgeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (sub != null)
            Text(
              'الباقة: ${sub.planName} • متبقي ${sub.daysRemaining} يوم',
              style: const TextStyle(color: AppColors.lightGray, fontSize: 13),
            )
          else
            const Text(
              'لا يوجد اشتراك نشط حالياً.',
              style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        canEnter ? AppColors.success : AppColors.error,
                    foregroundColor:
                        canEnter ? AppColors.black : AppColors.white,
                  ),
                  onPressed: controller.isBusy.value
                      ? null
                      : () => controller.confirmCheckIn(
                            canEnter
                                ? AttendanceStatus.allowed
                                : AttendanceStatus.deniedExpired,
                          ),
                  child: Text(canEnter ? 'السماح بالدخول' : 'تسجيل رفض دخول'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: controller.isBusy.value
                      ? null
                      : () => _showRenewSheet(context),
                  child: const Text('تجديد الاشتراك'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalsTab() {
    return Obx(() {
      final list = controller.pendingMembers;
      if (list.isEmpty) {
        return const Center(
          child: Text(
            'لا يوجد أعضاء في انتظار الموافقة.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final member = list[index];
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
                        member.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          member.phone,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(96, 40),
                  ),
                  onPressed: controller.isBusy.value
                      ? null
                      : () => controller.approveMember(member),
                  child: const Text('موافقة'),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  String _paymentLabel(PaymentMethod method) {
    return switch (method) {
      PaymentMethod.cash => 'كاش',
      PaymentMethod.instapay => 'إنستاباي (InstaPay)',
      PaymentMethod.vodafoneCash => 'فودافون كاش',
    };
  }

  void _showRenewSheet(BuildContext context) {
    const fallbackPlan = PlanModel(
      id: 'monthly_default',
      branchId: 'main_branch',
      name: 'اشتراك شهري (افتراضي)',
      type: PlanType.gym,
      durationDays: 30,
      price: 500,
    );

    final selectedPlanId = RxnString(
      controller.availablePlans.isNotEmpty
          ? controller.availablePlans.first.id
          : null,
    );
    final selectedMethod = PaymentMethod.cash.obs;

    Get.bottomSheet(
      SafeArea(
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
            child: Obx(() {
              final plans = controller.availablePlans;
              final activeId = plans.any((p) => p.id == selectedPlanId.value)
                  ? selectedPlanId.value
                  : (plans.isNotEmpty ? plans.first.id : null);
              final chosenPlan = activeId != null
                  ? plans.firstWhere((p) => p.id == activeId)
                  : fallbackPlan;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'تفعيل / تجديد الاشتراك',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  if (plans.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: activeId,
                      items: plans
                          .map(
                            (p) => DropdownMenuItem<String>(
                              value: p.id,
                              child: Text(
                                '${p.name} (${p.price.toStringAsFixed(0)} ج.م • ${p.durationDays} يوم)',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) selectedPlanId.value = v;
                      },
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اشتراك شهري (افتراضي)',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '500 ج.م • 30 يوم (أضف باقات من لوحة الإدارة لتظهر هنا)',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentMethod>(
                    initialValue: selectedMethod.value,
                    items: PaymentMethod.values
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(_paymentLabel(m)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) selectedMethod.value = v;
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: controller.isBusy.value
                        ? null
                        : () => controller.activatePlanForScannedMember(
                              plan: chosenPlan,
                              paymentMethod: selectedMethod.value,
                            ),
                    child: controller.isBusy.value
                        ? const CircularProgressIndicator(
                            color: AppColors.white,
                          )
                        : const Text('تأكيد الدفع والتفعيل'),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _QrCameraCard extends StatefulWidget {
  const _QrCameraCard({required this.controller});

  final StaffController controller;

  @override
  State<_QrCameraCard> createState() => _QrCameraCardState();
}

class _QrCameraCardState extends State<_QrCameraCard> {
  late final MobileScannerController _scannerController;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      detectionTimeoutMs: 1000,
      formats: const [BarcodeFormat.qrCode],
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 230,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _scannerController,
                  onDetect: (capture) {
                    final raw = capture.barcodes.firstOrNull?.rawValue;
                    if (raw != null && raw.isNotEmpty) {
                      widget.controller.onCameraBarcodeDetected(raw);
                    }
                  },
                  errorBuilder: (_, error) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'الكاميرا غير متاحة (${error.errorCode.name}). استخدم البحث اليدوي بالأسفل.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 2.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                Obx(() {
                  if (!widget.controller.isCameraPaused.value) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    color: AppColors.black.withValues(alpha: 0.72),
                    child: Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(170, 44),
                        ),
                        onPressed: widget.controller.resumeCameraScan,
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('مسح العضو التالي'),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'وجّه الكاميرا نحو كود الـ QR',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _scannerController.toggleTorch,
                      icon: const Icon(Icons.flash_on, size: 20),
                      tooltip: 'الفلاش',
                    ),
                    IconButton(
                      onPressed: _scannerController.switchCamera,
                      icon: const Icon(Icons.cameraswitch, size: 20),
                      tooltip: 'تبديل الكاميرا',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
