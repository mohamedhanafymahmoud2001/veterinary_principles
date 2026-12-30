import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';
import '../erp_shared_widgets.dart';

class WorkTeamScreen extends StatefulWidget {
  final VoidCallback? onNavigateToJobRoles;

  const WorkTeamScreen({
    super.key,
    this.onNavigateToJobRoles,
  });

  @override
  State<WorkTeamScreen> createState() => _WorkTeamScreenState();
}

class _WorkTeamScreenState extends State<WorkTeamScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedBranchFilter = 'الكل';
  String _selectedRoleFilter = 'الكل';
  String _selectedStatusFilter = 'الكل';

  final List<String> _branches = ['الكل', 'فرع الرياض الرئيسي', 'فرع جدة', 'فرع الدمام'];
  final List<String> _statuses = ['الكل', 'نشط', 'في إجازة', 'موقوف'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filteredEmployees(FinancialProvider finProv) {
    final q = _searchQuery.trim().toLowerCase();
    return finProv.hrEmployees.where((emp) {
      final matchesSearch = q.isEmpty ||
          emp['name'].toString().toLowerCase().contains(q) ||
          emp['id'].toString().toLowerCase().contains(q) ||
          emp['systemRole'].toString().toLowerCase().contains(q) ||
          emp['role'].toString().toLowerCase().contains(q);

      final matchesBranch = _selectedBranchFilter == 'الكل' || emp['branch'] == _selectedBranchFilter;
      final matchesRole = _selectedRoleFilter == 'الكل' || emp['systemRole'] == _selectedRoleFilter;
      final matchesStatus = _selectedStatusFilter == 'الكل' || emp['status'] == _selectedStatusFilter;

      return matchesSearch && matchesBranch && matchesRole && matchesStatus;
    }).toList();
  }

  void _showEmployeePermissionsDialog(FinancialProvider finProv, Map<String, dynamic> emp) {
    final systemRole = emp['systemRole'].toString();
    final perms = finProv.getPermissionsForRole(systemRole);
    final activeCount = perms.values.where((v) => v == true).length;
    final totalCount = perms.length;

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.security, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'صلاحيات الموظف: ${emp['name']}',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'الدور الوظيفي: $systemRole ($activeCount من $totalCount صلاحية مفعّلة)',
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: perms.entries.map((entry) {
                  final isGranted = entry.value;
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isGranted ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isGranted ? const Color(0xFFBBF7D0) : const Color(0xFFFECACA),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isGranted ? Icons.check_circle : Icons.cancel,
                          size: 18,
                          color: isGranted ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            entry.key,
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 12.5,
                              color: isGranted ? const Color(0xFF166534) : const Color(0xFF991B1B),
                              fontWeight: isGranted ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                        Text(
                          isGranted ? 'مسموح' : 'غير متاح',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 11,
                            color: isGranted ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          actions: [
            if (widget.onNavigateToJobRoles != null)
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onNavigateToJobRoles!();
                },
                icon: const Icon(Icons.admin_panel_settings_outlined, size: 16, color: AppColors.primary),
                label: const Text('تعديل صلاحيات الدور', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditEmployeeDialog(FinancialProvider finProv, {Map<String, dynamic>? employeeToEdit}) {
    final isEditing = employeeToEdit != null;
    final roles = finProv.jobRoles.map((r) => r['title'].toString()).toList();
    final nameCtrl = TextEditingController(text: employeeToEdit?['name']?.toString() ?? '');
    final idCtrl = TextEditingController(text: employeeToEdit?['id']?.toString() ?? 'EMP-${101 + finProv.hrEmployees.length}');
    String selectedSystemRole = employeeToEdit?['systemRole']?.toString() ?? (roles.isNotEmpty ? roles.first : 'طبيب بيطري');
    if (!roles.contains(selectedSystemRole) && roles.isNotEmpty) {
      selectedSystemRole = roles.first;
    }
    final roleDetailCtrl = TextEditingController(text: employeeToEdit?['role']?.toString() ?? '');
    final phoneCtrl = TextEditingController(text: employeeToEdit?['phone']?.toString() ?? '');
    final emailCtrl = TextEditingController(text: employeeToEdit?['email']?.toString() ?? '');
    final salaryCtrl = TextEditingController(text: employeeToEdit?['salary']?.toString() ?? '');
    String selectedBranch = employeeToEdit?['branch']?.toString() ?? 'فرع الرياض الرئيسي';
    String selectedStatus = employeeToEdit?['status']?.toString() ?? 'نشط';

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [nameCtrl, idCtrl, roleDetailCtrl, phoneCtrl, emailCtrl, salaryCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          final currentPerms = finProv.getPermissionsForRole(selectedSystemRole);
          final activeCount = currentPerms.values.where((v) => v == true).length;
          final totalPerms = currentPerms.length;

          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.badge, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isEditing ? 'تعديل بيانات موظف وصلاحياته' : 'إضافة موظف جديد وتعيين دوره',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: SizedBox(
                width: 560,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: idCtrl,
                              readOnly: isEditing,
                              decoration: const InputDecoration(
                                labelText: 'كود الموظف',
                                prefixIcon: Icon(Icons.qr_code, size: 18),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'اسم الموظف الثلاثي',
                                prefixIcon: Icon(Icons.person, size: 18),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedSystemRole,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'الدور الوظيفي (الصلاحيات)',
                                prefixIcon: Icon(Icons.security, size: 18),
                                border: OutlineInputBorder(),
                              ),
                              items: roles
                                  .map((r) => DropdownMenuItem(value: r, child: Text(r, overflow: TextOverflow.ellipsis)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setDialogState(() {
                                    selectedSystemRole = val;
                                    if (roleDetailCtrl.text.isEmpty) {
                                      roleDetailCtrl.text = val;
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: roleDetailCtrl,
                              decoration: const InputDecoration(
                                labelText: 'المسمى الوظيفي التفصيلي',
                                prefixIcon: Icon(Icons.work_outline, size: 18),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.verified_user_outlined, size: 16, color: Color(0xFF16A34A)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'الدور الوظيفي "$selectedSystemRole" يمنح الموظف $activeCount من $totalPerms صلاحية بالنظام.',
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF166534)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedBranch,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'الفرع',
                                prefixIcon: Icon(Icons.store, size: 18),
                                border: OutlineInputBorder(),
                              ),
                              items: ['فرع الرياض الرئيسي', 'فرع جدة', 'فرع الدمام']
                                  .map((b) => DropdownMenuItem(value: b, child: Text(b, overflow: TextOverflow.ellipsis)))
                                  .toList(),
                              onChanged: (val) => setDialogState(() => selectedBranch = val!),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedStatus,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'حالة العمل',
                                prefixIcon: Icon(Icons.info_outline, size: 18),
                                border: OutlineInputBorder(),
                              ),
                              items: ['نشط', 'في إجازة', 'موقوف']
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                  .toList(),
                              onChanged: (val) => setDialogState(() => selectedStatus = val!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'رقم الجوال',
                                prefixIcon: Icon(Icons.phone, size: 18),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'البريد الإلكتروني',
                                prefixIcon: Icon(Icons.email, size: 18),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: salaryCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'الراتب الأساسي (ريال)',
                          prefixIcon: Icon(Icons.monetization_on_outlined, size: 18),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM')),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6224),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    final salaryVal = double.tryParse(salaryCtrl.text.trim()) ?? 0.0;
                    final authProv = context.read<AuthProvider>();
                    try {
                      if (isEditing) {
                        final oldEmail = employeeToEdit['email']?.toString();
                        finProv.updateHrEmployee(
                          empId: employeeToEdit['id'].toString(),
                          name: nameCtrl.text,
                          systemRole: selectedSystemRole,
                          roleDetail: roleDetailCtrl.text,
                          branch: selectedBranch,
                          phone: phoneCtrl.text,
                          email: emailCtrl.text,
                          salary: salaryVal,
                          status: selectedStatus,
                        );
                        authProv.syncStaffAccount(
                          name: nameCtrl.text,
                          email: emailCtrl.text,
                          oldEmail: oldEmail,
                          phone: phoneCtrl.text,
                          role: selectedSystemRole,
                          branch: selectedBranch,
                          isActive: selectedStatus != 'موقوف',
                        );
                      } else {
                        finProv.addHrEmployee(
                          customId: idCtrl.text,
                          name: nameCtrl.text,
                          systemRole: selectedSystemRole,
                          roleDetail: roleDetailCtrl.text,
                          branch: selectedBranch,
                          phone: phoneCtrl.text,
                          email: emailCtrl.text,
                          salary: salaryVal,
                          status: selectedStatus,
                        );
                        authProv.syncStaffAccount(
                          name: nameCtrl.text,
                          email: emailCtrl.text,
                          phone: phoneCtrl.text,
                          role: selectedSystemRole,
                          branch: selectedBranch,
                          isActive: selectedStatus != 'موقوف',
                        );
                      }
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEditing ? 'تم تحديث بيانات الموظف وربط مسير الرواتب بنجاح' : 'تمت إضافة الموظف وإدراجه في كشف المرتبات بنجاح'),
                          backgroundColor: const Color(0xFF0F6224),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: Text(isEditing ? 'حفظ التعديلات' : 'إضافة الموظف',
                      style: const TextStyle(fontFamily: 'TajawalM')),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = context.watch<FinancialProvider>();
    final employees = finProv.hrEmployees;
    final systemJobRoles = finProv.jobRoles.map((r) => r['title'].toString()).toList();
    if (!systemJobRoles.contains(_selectedRoleFilter) && _selectedRoleFilter != 'الكل') {
      _selectedRoleFilter = 'الكل';
    }
    final filtered = _filteredEmployees(finProv);
    final totalCount = employees.length;
    final activeCount = employees.where((e) => e['status'] == 'نشط').length;
    final leaveCount = employees.where((e) => e['status'] == 'في إجازة').length;
    final vetsCount = employees.where((e) => e['systemRole'] == 'طبيب بيطري').length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['الموارد البشرية', 'طاقم العمل'],
            addButtonLabel: 'إضافة موظف جديد',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () => _showAddEditEmployeeDialog(finProv),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Action Link to Job Roles & Permissions
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      const Text(
                        'إدارة طاقم العمل والربط بالصلاحيات',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      if (widget.onNavigateToJobRoles != null)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: widget.onNavigateToJobRoles,
                          icon: const Icon(Icons.admin_panel_settings_outlined, size: 16),
                          label: const Text('إدارة الأدوار والصلاحيات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                        ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // KPI Stat Cards Row
                  LayoutBuilder(builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 700;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildKpiCard(
                          title: 'إجمالي طاقم العمل',
                          value: '$totalCount موظف',
                          icon: Icons.people_alt_outlined,
                          color: const Color(0xFF1E88E5),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'الأطباء البيطريون',
                          value: '$vetsCount طبيب',
                          icon: Icons.medical_services_outlined,
                          color: const Color(0xFF00897B),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'الموظفون النشطون',
                          value: '$activeCount موظف',
                          icon: Icons.check_circle_outline,
                          color: const Color(0xFF2E7D32),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'في إجازة رسمية',
                          value: '$leaveCount موظف',
                          icon: Icons.flight_takeoff_outlined,
                          color: const Color(0xFFED6C02),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 20),

                  // Filter Row with Job Roles Filter
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          const Icon(Icons.filter_alt_outlined, size: 20, color: AppColors.textGray),
                          const SizedBox(width: 8),
                          const Text(
                            'تصفية حسب:',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 16),
                          const Text('الدور الوظيفي: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                          DropdownButton<String>(
                            value: _selectedRoleFilter,
                            underline: const SizedBox(),
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                            items: ['الكل', ...systemJobRoles]
                                .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                                .toList(),
                            onChanged: (val) => setState(() => _selectedRoleFilter = val!),
                          ),
                          const SizedBox(width: 20),
                          const Text('الفرع: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                          DropdownButton<String>(
                            value: _selectedBranchFilter,
                            underline: const SizedBox(),
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                            items: _branches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                            onChanged: (val) => setState(() => _selectedBranchFilter = val!),
                          ),
                          const SizedBox(width: 20),
                          const Text('الحالة: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                          DropdownButton<String>(
                            value: _selectedStatusFilter,
                            underline: const SizedBox(),
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                            items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                            onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Employee Cards Grid
                  if (filtered.isEmpty)
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: const Center(
                        child: Text(
                          'لا يوجد موظفون يطابقون شروط البحث والدور المنسق',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray),
                        ),
                      ),
                    )
                  else
                    LayoutBuilder(builder: (context, constraints) {
                      int crossAxisCount = 3;
                      if (constraints.maxWidth < 700) {
                        crossAxisCount = 1;
                      } else if (constraints.maxWidth < 1150) {
                        crossAxisCount = 2;
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisExtent: 244,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemBuilder: (context, index) {
                          final emp = filtered[index];
                          return _buildEmployeeCard(finProv, emp);
                        },
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(FinancialProvider finProv, Map<String, dynamic> emp) {
    Color statusColor;
    if (emp['status'] == 'نشط') {
      statusColor = const Color(0xFF2E7D32);
    } else if (emp['status'] == 'في إجازة') {
      statusColor = const Color(0xFFED6C02);
    } else {
      statusColor = Colors.red;
    }

    final systemRole = emp['systemRole'] as String;
    final grantedPermsCount = finProv.getGrantedPermissionsCountForRole(systemRole);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Avatar + Name + Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  emp['name'].toString().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join(),
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emp['name'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${emp['role']} | ${emp['id']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  emp['status'],
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: statusColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          const Divider(height: 14, color: Color(0xFFF0F0F0)),

          // Role & Permissions summary pill
          InkWell(
            onTap: () => _showEmployeePermissionsDialog(finProv, emp),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, size: 15, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'الدور: $systemRole',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    flex: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$grantedPermsCount/${finProv.getPermissionsForRole(emp['systemRole']?.toString() ?? '').length} صلاحيات',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Info Rows
          _buildInfoRow(Icons.store_outlined, 'الفرع:', emp['branch']),
          const SizedBox(height: 3),
          _buildInfoRow(Icons.phone_outlined, 'الهاتف:', emp['phone']),
          const SizedBox(height: 3),
          _buildInfoRow(Icons.monetization_on_outlined, 'الراتب الأساسي:', '${emp['salary']} ريال'),

          const Spacer(),

          // Actions Row
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _showEmployeePermissionsDialog(finProv, emp),
                  child: const Text(
                    'معاينة الصلاحيات 🔍',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: const Icon(Icons.lock_reset, size: 17, color: Colors.orange),
                tooltip: 'إعادة تعيين كلمة المرور',
                onPressed: () {
                  final passCtrl = TextEditingController(text: 'Staff@2026');
                  showDialog(
                    context: context,
                    builder: (ctx) => Directionality(
                      textDirection: TextDirection.rtl,
                      child: AlertDialog(
                        title: Text('إعادة تعيين كلمة مرور ${emp['name']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14)),
                        content: TextField(
                          controller: passCtrl,
                          decoration: const InputDecoration(
                            labelText: 'كلمة المرور المؤقتة الجديدة (6 أحرف على الأقل)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                            onPressed: () {
                              final authProv = context.read<AuthProvider>();
                              final email = emp['email']?.toString() ?? '';
                              authProv.syncStaffAccount(
                                name: emp['name']?.toString() ?? '',
                                email: email,
                                phone: emp['phone']?.toString() ?? '',
                                role: emp['systemRole']?.toString() ?? 'موظف استقبال',
                                branch: emp['branch']?.toString() ?? '',
                                isActive: emp['status'] != 'موقوف',
                              );
                              final ok = authProv.adminResetStaffPassword(email, passCtrl.text);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(ok
                                      ? 'تم تحديث كلمة المرور بنجاح لحساب $email'
                                      : (authProv.lastError ?? 'تعذر تحديث كلمة المرور')),
                                  backgroundColor: ok ? const Color(0xFF0F6224) : Colors.red,
                                ),
                              );
                            },
                            child: const Text('حفظ'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                tooltip: 'تعديل البيانات',
                onPressed: () => _showAddEditEmployeeDialog(finProv, employeeToEdit: emp),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                tooltip: 'حذف الموظف',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => Directionality(
                      textDirection: TextDirection.rtl,
                      child: AlertDialog(
                        title: const Text('تأكيد حذف الموظف', style: TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
                        content: Text('سيتم حذف ${emp['name']} وتعطيل حساب دخوله وسجل راتبه المعلق من النظام. هل تريد المتابعة؟'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                            onPressed: () {
                              try {
                                final email = emp['email']?.toString() ?? '';
                                finProv.deleteHrEmployee(emp['id'].toString());
                                context.read<AuthProvider>().deactivateStaffAccount(email);
                                Navigator.pop(ctx);
                              } catch (e) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                                );
                              }
                            },
                            child: const Text('حذف'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textGray),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark),
          ),
        ),
      ],
    );
  }
}
