import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';

import '../erp_shared_widgets.dart';

class JobRolesPermissionsScreen extends StatefulWidget {
  const JobRolesPermissionsScreen({super.key});

  @override
  State<JobRolesPermissionsScreen> createState() =>
      _JobRolesPermissionsScreenState();
}

class _JobRolesPermissionsScreenState extends State<JobRolesPermissionsScreen> {
  String _activeFilter = 'active'; // 'active', 'inactive', 'all'
  String? _selectedRoleTitle = 'موظف استقبال';

  String _staffCountLabel(FinancialProvider finProv, String roleTitle) {
    final count = finProv.getStaffCountForRole(roleTitle);
    if (count == 1) return '1 موظف معين';
    if (count == 2) return '2 موظفين معينين';
    if (count >= 3 && count <= 10) return '$count موظفين معينين';
    return '$count موظف';
  }

  void _showAddRoleDialog() {
    final titleController = TextEditingController();
    String? errorMsg;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(controllers: [titleController], child: StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'إضافة دور وظيفي جديد :',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.grey[600], size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'مسمى الوظيفة :',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B1E24),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: titleController,
                      onChanged: (_) {
                        if (errorMsg != null) {
                          setDialogState(() => errorMsg = null);
                        }
                      },
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 13.5,
                        color: Color(0xFF333333),
                      ),
                      decoration: InputDecoration(
                        hintText: 'أدخل المسمى الوظيفي...',
                        errorText: errorMsg,
                        hintStyle: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 12.5,
                          color: AppColors.textGray,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text(
                          'إلغاء',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            color: AppColors.textGray,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          final cleanTitle = titleController.text.trim();
                          try {
                            context.read<FinancialProvider>().addJobRole(cleanTitle);
                            setState(() {
                              _activeFilter = 'active';
                              _selectedRoleTitle = cleanTitle;
                            });
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('تمت إضافة الدور "$cleanTitle" بنجاح'),
                                backgroundColor: const Color(0xFF1B7A32),
                              ),
                            );
                          } catch (e) {
                            setDialogState(
                              () => errorMsg = e.toString().replaceAll('Exception: ', ''),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B7A32),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 10),
                        ),
                        child: const Text(
                          'إضافة',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      )),
    );
  }

  void _showEditRoleDialog(String currentTitle) {
    final titleController = TextEditingController(text: currentTitle);
    String? errorMsg;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(controllers: [titleController], child: StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'تعديل المسمى الوظيفي :',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.grey[600], size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'مسمى الوظيفة :',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B1E24),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: titleController,
                      onChanged: (_) {
                        if (errorMsg != null) {
                          setDialogState(() => errorMsg = null);
                        }
                      },
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 13.5,
                        color: Color(0xFF333333),
                      ),
                      decoration: InputDecoration(
                        errorText: errorMsg,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text(
                          'إلغاء',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            color: AppColors.textGray,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          final cleanNew = titleController.text.trim();
                          if (cleanNew.isEmpty) {
                            setDialogState(() => errorMsg = 'يرجى إدخال المسمى الوظيفي');
                            return;
                          }
                          try {
                            context.read<FinancialProvider>().renameJobRole(currentTitle, cleanNew);
                            context.read<AuthProvider>().renameRoleAcrossAccounts(currentTitle, cleanNew);
                            setState(() => _selectedRoleTitle = cleanNew);
                            Navigator.pop(ctx);
                          } catch (e) {
                            setDialogState(
                              () => errorMsg = e.toString().replaceAll('Exception: ', ''),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B7A32),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 10),
                        ),
                        child: const Text(
                          'حفظ',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = context.watch<FinancialProvider>();
    final allRoles = finProv.jobRoles;
    final visibleRoles = allRoles.where((r) {
      final isAct = r['isActive'] != false;
      if (_activeFilter == 'active') return isAct;
      if (_activeFilter == 'inactive') return !isAct;
      return true;
    }).toList();

    Map<String, dynamic>? selectedRole;
    if (visibleRoles.isNotEmpty) {
      selectedRole = visibleRoles
              .where((r) => r['title'] == _selectedRoleTitle)
              .firstOrNull ??
          visibleRoles.first;
    }

    final isWide = MediaQuery.of(context).size.width >= 900;
    final Map<String, bool> permissions = selectedRole != null && selectedRole['permissions'] is Map
        ? Map<String, bool>.from(
            (selectedRole['permissions'] as Map).map((k, v) => MapEntry(k.toString(), v == true)),
          )
        : {};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: const [
              Icon(Icons.home_outlined, size: 15, color: AppColors.textGray),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              ),
              Text(
                'الإدارة العامة',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              ),
              Text(
                'الأدوار الوظيفية',
                style: TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 12.5,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 20),

          LayoutBuilder(builder: (context, constraints) {
            return isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 300,
                        child: _buildRightRolesPanel(finProv, visibleRoles, selectedRole),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: selectedRole == null
                            ? _buildEmptySelectionPanel()
                            : _buildLeftPermissionsPanel(finProv, selectedRole, permissions),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _buildRightRolesPanel(finProv, visibleRoles, selectedRole),
                      const SizedBox(height: 20),
                      selectedRole == null
                          ? _buildEmptySelectionPanel()
                          : _buildLeftPermissionsPanel(finProv, selectedRole, permissions),
                    ],
                  );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptySelectionPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: const Column(
        children: [
          Icon(Icons.admin_panel_settings_outlined, size: 42, color: AppColors.textGray),
          SizedBox(height: 10),
          Text(
            'لا توجد أدوار وظيفية مطابقة لهذا الفلتر حالياً',
            style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray),
          ),
        ],
      ),
    );
  }

  Widget _buildRightRolesPanel(
    FinancialProvider finProv,
    List<Map<String, dynamic>> visibleRoles,
    Map<String, dynamic>? selectedRole,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              InkWell(
                onTap: _showAddRoleDialog,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1B7A32),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
              Container(
                width: 205,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _activeFilter,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGray),
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12.5,
                      color: AppColors.textDark,
                    ),
                    onChanged: (val) {
                      if (val != null) setState(() => _activeFilter = val);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: 'active',
                        child: Text('الوظائف النشطة', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Text('الوظائف غير النشطة', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'all',
                        child: Text('جميع الأدوار', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'الأدوار الوظيفية :',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 14),
          if (visibleRoles.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'لا توجد أدوار في هذه القائمة',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleRoles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final role = visibleRoles[index];
                final title = role['title'].toString();
                final bool isSelected = selectedRole?['title'] == title;

                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedRoleTitle = title),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF8B1E24) : const Color(0xFFE5E7EB),
                          width: isSelected ? 1.5 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isSelected ? 0.05 : 0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.chevron_left, size: 18, color: AppColors.textGray),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 13.5,
                                  color: isSelected ? const Color(0xFF8B1E24) : AppColors.textDark,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _staffCountLabel(finProv, title),
                                style: const TextStyle(
                                  fontFamily: 'TajawalR',
                                  fontSize: 10.5,
                                  color: AppColors.textGray,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildLeftPermissionsPanel(
    FinancialProvider finProv,
    Map<String, dynamic> selectedRole,
    Map<String, bool> permissions,
  ) {
    final roleTitle = selectedRole['title'].toString();
    final bool isRoleActive = selectedRole['isActive'] != false;
    final staffCount = finProv.getStaffCountForRole(roleTitle);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Text(
                'صلاحيات الوظيفة ($roleTitle) :',
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (roleTitle != 'مدير فرع' && roleTitle != 'مدير النظام') ...[
                    ElevatedButton(
                      onPressed: () {
                        finProv.toggleJobRoleStatus(roleTitle, !isRoleActive);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRoleActive ? const Color(0xFF8B1E24) : const Color(0xFF1B7A32),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Text(
                        isRoleActive ? 'إيقاف الدور الوظيفي' : 'تفعيل الدور الوظيفي',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                    InkWell(
                      onTap: () => _showEditRoleDialog(roleTitle),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B1E24),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.edit_note, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                  if (staffCount == 0 && roleTitle != 'مدير فرع' && roleTitle != 'مدير النظام')
                    InkWell(
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (dlgCtx) => Directionality(
                            textDirection: TextDirection.rtl,
                            child: AlertDialog(
                              title: const Text('تأكيد حذف الدور', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                              content: Text('هل أنت متأكد من حذف الدور الوظيفي "$roleTitle"؟', style: const TextStyle(fontFamily: 'TajawalR')),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(dlgCtx, false), child: const Text('إلغاء')),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(dlgCtx, true),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                  child: const Text('حذف'),
                                ),
                              ],
                            ),
                          ),
                        );
                        if (confirm != true || !mounted) return;
                        final authProv = context.read<AuthProvider>();
                        if (authProv.countAccountsWithRole(roleTitle) > 0) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('لا يمكن حذف الدور "$roleTitle" لوجود حسابات دخول نشطة مرتبطة به'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        try {
                          finProv.deleteJobRole(roleTitle);
                          setState(() => _selectedRoleTitle = null);
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: const Icon(Icons.delete_outline, color: Colors.red, size: 19),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          LayoutBuilder(builder: (context, constraints) {
            final int crossCount = constraints.maxWidth < 460
                ? 1
                : constraints.maxWidth < 680
                    ? 2
                    : constraints.maxWidth < 960
                        ? 3
                        : 4;

            final entries = permissions.entries.toList();
            final isProtectedAdmin = roleTitle == 'مدير فرع' || roleTitle == 'مدير النظام';

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 86,
              ),
              itemBuilder: (context, idx) {
                final permKey = entries[idx].key;
                final bool permValue = isProtectedAdmin ? true : entries[idx].value;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                  ),
                  child: Row(
                    children: [
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: permValue,
                          activeThumbColor: Colors.white,
                          activeTrackColor: const Color(0xFF8B1E24),
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: const Color(0xFFD1D5DB),
                          onChanged: isProtectedAdmin
                              ? null
                              : (val) {
                                  finProv.toggleJobRolePermission(roleTitle, permKey, val);
                                },
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          permKey,
                          style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 12,
                            color: AppColors.textDark,
                            height: 1.3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}
