import 'package:dumbel_gym/core/constanse/app_colors.dart';
import 'package:dumbel_gym/core/models/models.dart';
import 'package:dumbel_gym/features/admin/controllers/admin_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminUsersTab extends GetView<AdminController> {
  const AdminUsersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.filteredUsers;

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  onChanged: (v) => controller.searchQuery.value = v,
                  decoration: const InputDecoration(
                    hintText: 'بحث بالاسم أو رقم الموبايل...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip(AdminUserFilter.all, 'الكل'),
                      const SizedBox(width: 8),
                      _filterChip(
                        AdminUserFilter.pending,
                        'انتظار (${controller.pendingApprovalsCount})',
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        AdminUserFilter.expiredSub,
                        'اشتراك منتهي',
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        AdminUserFilter.staff,
                        'الموظفين والكباتن',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text(
                      'لا يوجد مستخدمون مطابقون للبحث.',
                      style: TextStyle(color: AppColors.secondaryText),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) => _buildUserCard(list[index]),
                  ),
          ),
        ],
      );
    });
  }

  Widget _filterChip(AdminUserFilter filter, String label) {
    final selected = controller.userFilter.value == filter;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        color: selected ? AppColors.white : AppColors.lightGray,
        fontSize: 12,
      ),
      onSelected: (_) => controller.userFilter.value = filter,
    );
  }

  Widget _buildUserCard(UserModel user) {
    final sub = user.currentSubscription;
    final subActive = sub?.isActiveNow ?? false;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.card,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'ع',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    user.phone,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _tag(_roleLabel(user.role), AppColors.card),
                    _tag(
                      _statusLabel(user.accountStatus),
                      user.accountStatus == AccountStatus.active
                          ? AppColors.success.withValues(alpha: 0.16)
                          : AppColors.error.withValues(alpha: 0.16),
                    ),
                    if (user.role == UserRole.member)
                      _tag(
                        subActive
                            ? 'اشتراك نشط (${sub!.daysRemaining} ي)'
                            : 'بدون اشتراك نشط',
                        subActive
                            ? AppColors.success.withValues(alpha: 0.16)
                            : AppColors.card,
                      ),
                  ],
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _showEditUserSheet(user),
            child: const Text('إدارة'),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11),
      ),
    );
  }

  String _roleLabel(UserRole role) {
    return switch (role) {
      UserRole.member => 'مشترك',
      UserRole.coach => 'كوتش',
      UserRole.receptionist => 'استقبال',
      UserRole.admin => 'مدير',
    };
  }

  String _statusLabel(AccountStatus status) {
    return switch (status) {
      AccountStatus.active => 'مفعّل',
      AccountStatus.pendingApproval => 'في الانتظار',
      AccountStatus.suspended => 'موقوف',
    };
  }

  void _showEditUserSheet(UserModel user) {
    Get.bottomSheet(
      _EditUserAdminSheet(controller: controller, user: user),
      isScrollControlled: true,
    );
  }
}

class _EditUserAdminSheet extends StatefulWidget {
  const _EditUserAdminSheet({
    required this.controller,
    required this.user,
  });

  final AdminController controller;
  final UserModel user;

  @override
  State<_EditUserAdminSheet> createState() => _EditUserAdminSheetState();
}

class _EditUserAdminSheetState extends State<_EditUserAdminSheet> {
  late UserRole _role;
  late AccountStatus _status;
  String? _selectedCoachId;
  late final TextEditingController _sessionsCtrl;

  @override
  void initState() {
    super.initState();
    _role = widget.user.role;
    _status = widget.user.accountStatus;
    _selectedCoachId = widget.user.coachId;
    _sessionsCtrl = TextEditingController(
      text: '${widget.user.ptSessionsRemaining}',
    );
  }

  @override
  void dispose() {
    _sessionsCtrl.dispose();
    super.dispose();
  }

  void _save() {
    UserModel? matchedCoach;
    if (_role == UserRole.member && _selectedCoachId != null) {
      for (final c in widget.controller.coaches) {
        if (c.uid == _selectedCoachId) {
          matchedCoach = c;
          break;
        }
      }
    }

    widget.controller.updateUserAccount(
      user: widget.user,
      role: _role,
      accountStatus: _status,
      coachId: matchedCoach?.uid,
      coachName: matchedCoach?.name,
      ptSessionsRemaining: _role == UserRole.member
          ? (int.tryParse(_sessionsCtrl.text.trim()) ?? 0)
          : 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final coaches = widget.controller.coaches;
    final hasSelectedCoach =
        coaches.any((c) => c.uid == _selectedCoachId);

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
              Text(
                'إدارة حساب: ${widget.user.name}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              const Text('حالة الحساب', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              DropdownButtonFormField<AccountStatus>(
                initialValue: _status,
                items: const [
                  DropdownMenuItem(
                    value: AccountStatus.active,
                    child: Text('مفعّل (Active)'),
                  ),
                  DropdownMenuItem(
                    value: AccountStatus.pendingApproval,
                    child: Text('في انتظار الموافقة'),
                  ),
                  DropdownMenuItem(
                    value: AccountStatus.suspended,
                    child: Text('موقوف'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
              ),
              const SizedBox(height: 12),
              const Text('الصلاحية / الدور', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              DropdownButtonFormField<UserRole>(
                initialValue: _role,
                items: const [
                  DropdownMenuItem(
                    value: UserRole.member,
                    child: Text('مشترك (Member)'),
                  ),
                  DropdownMenuItem(
                    value: UserRole.receptionist,
                    child: Text('موظف استقبال (Receptionist)'),
                  ),
                  DropdownMenuItem(
                    value: UserRole.coach,
                    child: Text('كوتش (Coach)'),
                  ),
                  DropdownMenuItem(
                    value: UserRole.admin,
                    child: Text('مدير (Admin)'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _role = v);
                },
              ),
              if (_role == UserRole.member) ...[
                const SizedBox(height: 12),
                const Text(
                  'المدرب الشخصي (اختياري)',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String?>(
                  initialValue: hasSelectedCoach ? _selectedCoachId : null,
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('بدون كوتش شخصي'),
                    ),
                    ...coaches.map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.uid,
                        child: Text(c.name),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedCoachId = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _sessionsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'عدد حصص التدريب الشخصي المتبقية',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Obx(
                () => ElevatedButton(
                  onPressed: widget.controller.isBusy.value ? null : _save,
                  child: widget.controller.isBusy.value
                      ? const CircularProgressIndicator(color: AppColors.white)
                      : const Text('حفظ التغييرات'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
