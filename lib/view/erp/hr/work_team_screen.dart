import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';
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

  // Standard Job Roles defined in system permissions module
  final List<String> _systemJobRoles = [
    'مدير فرع',
    'طبيب بيطري',
    'فني مختبر',
    'موظف استقبال',
    'محاسب',
    'موظف نظافة',
    'موظف امن',
  ];

  // Default permissions mapping for each system job role
  final Map<String, Map<String, bool>> _rolePermissions = {
    'مدير فرع': {
      'إدارة الحجوزات اليومية للعملاء': true,
      'إدارة مواعيد الكشوفات والعيادة': true,
      'إدارة الفواتير والمدفوعات': true,
      'عرض وتعديل نتائج التحاليل': true,
      'إدارة مخزون الصيدلية': true,
      'إدارة الموردين وطلبات الشراء': true,
      'عرض التقارير المالية': true,
      'إدارة بيانات العملاء والحيوانات': true,
    },
    'موظف استقبال': {
      'إدارة الحجوزات اليومية للعملاء': true,
      'إدارة مواعيد الكشوفات والعيادة': true,
      'إدارة الفواتير والمدفوعات': true,
      'عرض وتعديل نتائج التحاليل': false,
      'إدارة مخزون الصيدلية': false,
      'إدارة الموردين وطلبات الشراء': false,
      'عرض التقارير المالية': false,
      'إدارة بيانات العملاء والحيوانات': true,
    },
    'طبيب بيطري': {
      'إدارة الحجوزات اليومية للعملاء': false,
      'إدارة مواعيد الكشوفات والعيادة': true,
      'إدارة الفواتير والمدفوعات': false,
      'عرض وتعديل نتائج التحاليل': true,
      'إدارة مخزون الصيدلية': false,
      'إدارة الموردين وطلبات الشراء': false,
      'عرض التقارير المالية': false,
      'إدارة بيانات العملاء والحيوانات': true,
    },
    'فني مختبر': {
      'إدارة الحجوزات اليومية للعملاء': false,
      'إدارة مواعيد الكشوفات والعيادة': false,
      'إدارة الفواتير والمدفوعات': false,
      'عرض وتعديل نتائج التحاليل': true,
      'إدارة مخزون الصيدلية': false,
      'إدارة الموردين وطلبات الشراء': false,
      'عرض التقارير المالية': false,
      'إدارة بيانات العملاء والحيوانات': true,
    },
    'محاسب': {
      'إدارة الحجوزات اليومية للعملاء': false,
      'إدارة مواعيد الكشوفات والعيادة': false,
      'إدارة الفواتير والمدفوعات': true,
      'عرض وتعديل نتائج التحاليل': false,
      'إدارة مخزون الصيدلية': true,
      'إدارة الموردين وطلبات الشراء': true,
      'عرض التقارير المالية': true,
      'إدارة بيانات العملاء والحيوانات': false,
    },
    'موظف نظافة': {
      'إدارة الحجوزات اليومية للعملاء': false,
      'إدارة مواعيد الكشوفات والعيادة': false,
      'إدارة الفواتير والمدفوعات': false,
      'عرض وتعديل نتائج التحاليل': false,
      'إدارة مخزون الصيدلية': false,
      'إدارة الموردين وطلبات الشراء': false,
      'عرض التقارير المالية': false,
      'إدارة بيانات العملاء والحيوانات': false,
    },
    'موظف امن': {
      'إدارة الحجوزات اليومية للعملاء': false,
      'إدارة مواعيد الكشوفات والعيادة': false,
      'إدارة الفواتير والمدفوعات': false,
      'عرض وتعديل نتائج التحاليل': false,
      'إدارة مخزون الصيدلية': false,
      'إدارة الموردين وطلبات الشراء': false,
      'عرض التقارير المالية': false,
      'إدارة بيانات العملاء والحيوانات': false,
    },
  };

  // Employee list synchronized with System Roles
  final List<Map<String, dynamic>> _employees = [
    {
      'id': 'EMP-101',
      'name': 'د. أحمد محمود السالم',
      'systemRole': 'طبيب بيطري',
      'role': 'طبيب بيطري أول - قسم الكشوفات والعمليات',
      'branch': 'فرع الرياض الرئيسي',
      'phone': '+966 50 123 4567',
      'email': 'ahmed.salem@vetprinciples.com',
      'salary': 14500,
      'hireDate': '2022-03-15',
      'status': 'نشط',
    },
    {
      'id': 'EMP-102',
      'name': 'د. سارة فهد القحطاني',
      'systemRole': 'فني مختبر',
      'role': 'أخصائية مختبرات بيطرية وقسم الفحوصات',
      'branch': 'فرع الرياض الرئيسي',
      'phone': '+966 55 987 6543',
      'email': 'sara.qahtani@vetprinciples.com',
      'salary': 12000,
      'hireDate': '2023-01-10',
      'status': 'نشط',
    },
    {
      'id': 'EMP-103',
      'name': 'م. خالد عبدالله الدوسري',
      'systemRole': 'مدير فرع',
      'role': 'مدير فرع جدة والإدارة الفنية',
      'branch': 'فرع جدة',
      'phone': '+966 54 321 8765',
      'email': 'khalid.dosari@vetprinciples.com',
      'salary': 16500,
      'hireDate': '2021-06-01',
      'status': 'نشط',
    },
    {
      'id': 'EMP-104',
      'name': 'عمر عبد الرحمن الشمري',
      'systemRole': 'موظف استقبال',
      'role': 'موظف استقبال وتنسيق مراجعين',
      'branch': 'فرع الرياض الرئيسي',
      'phone': '+966 56 444 3322',
      'email': 'omar.shammari@vetprinciples.com',
      'salary': 6500,
      'hireDate': '2023-08-20',
      'status': 'في إجازة',
    },
    {
      'id': 'EMP-105',
      'name': 'د. ياسر طارق الغامدي',
      'systemRole': 'طبيب بيطري',
      'role': 'جراح بيطري متخصص في العمليات الدقيقة',
      'branch': 'فرع الدمام',
      'phone': '+966 50 777 8899',
      'email': 'yasser.ghamdi@vetprinciples.com',
      'salary': 15800,
      'hireDate': '2022-11-05',
      'status': 'نشط',
    },
    {
      'id': 'EMP-106',
      'name': 'ريم محمد المطيري',
      'systemRole': 'محاسب',
      'role': 'محاسبة صيدلية ومسئولة حسابات',
      'branch': 'فرع جدة',
      'phone': '+966 53 111 2233',
      'email': 'reem.mutairi@vetprinciples.com',
      'salary': 8500,
      'hireDate': '2024-02-01',
      'status': 'نشط',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredEmployees {
    return _employees.where((emp) {
      final matchesSearch = emp['name'].toString().contains(_searchQuery) ||
          emp['id'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          emp['systemRole'].toString().contains(_searchQuery) ||
          emp['role'].toString().contains(_searchQuery);

      final matchesBranch = _selectedBranchFilter == 'الكل' || emp['branch'] == _selectedBranchFilter;
      final matchesRole = _selectedRoleFilter == 'الكل' || emp['systemRole'] == _selectedRoleFilter;
      final matchesStatus = _selectedStatusFilter == 'الكل' || emp['status'] == _selectedStatusFilter;

      return matchesSearch && matchesBranch && matchesRole && matchesStatus;
    }).toList();
  }

  int _getGrantedPermissionsCount(String systemRole) {
    final perms = _rolePermissions[systemRole];
    if (perms == null) return 0;
    return perms.values.where((v) => v == true).length;
  }

  void _showEmployeePermissionsDialog(Map<String, dynamic> emp) {
    final systemRole = emp['systemRole'] as String;
    final perms = _rolePermissions[systemRole] ?? {};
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

  void _showAddEditEmployeeDialog({Map<String, dynamic>? employeeToEdit}) {
    final isEditing = employeeToEdit != null;
    final nameCtrl = TextEditingController(text: employeeToEdit?['name'] ?? '');
    final idCtrl = TextEditingController(text: employeeToEdit?['id'] ?? 'EMP-${100 + _employees.length + 1}');
    String selectedSystemRole = employeeToEdit?['systemRole'] ?? _systemJobRoles.first;
    final roleDetailCtrl = TextEditingController(text: employeeToEdit?['role'] ?? '');
    final phoneCtrl = TextEditingController(text: employeeToEdit?['phone'] ?? '');
    final emailCtrl = TextEditingController(text: employeeToEdit?['email'] ?? '');
    final salaryCtrl = TextEditingController(text: employeeToEdit?['salary']?.toString() ?? '');
    String selectedBranch = employeeToEdit?['branch'] ?? 'فرع الرياض الرئيسي';
    String selectedStatus = employeeToEdit?['status'] ?? 'نشط';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final currentPerms = _rolePermissions[selectedSystemRole] ?? {};
          final activeCount = currentPerms.values.where((v) => v == true).length;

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

                      // System Role Dropdown & Detail Role Input
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedSystemRole,
                              decoration: const InputDecoration(
                                labelText: 'الدور الوظيفي (الصلاحيات)',
                                prefixIcon: Icon(Icons.security, size: 18),
                                border: OutlineInputBorder(),
                              ),
                              items: _systemJobRoles
                                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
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

                      // Live Permissions Preview Banner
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
                            Text(
                              'الدور الوظيفي "$selectedSystemRole" يمنح الموظف $activeCount من 8 صلاحيات بالنظام.',
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF166534)),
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
                              decoration: const InputDecoration(
                                labelText: 'الفرع',
                                prefixIcon: Icon(Icons.store, size: 18),
                                border: OutlineInputBorder(),
                              ),
                              items: ['فرع الرياض الرئيسي', 'فرع جدة', 'فرع الدمام']
                                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                                  .toList(),
                              onChanged: (val) => setDialogState(() => selectedBranch = val!),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedStatus,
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
                    if (nameCtrl.text.isEmpty) return;

                    setState(() {
                      final detailRoleText = roleDetailCtrl.text.isNotEmpty ? roleDetailCtrl.text : selectedSystemRole;

                      if (isEditing) {
                        employeeToEdit['name'] = nameCtrl.text;
                        employeeToEdit['systemRole'] = selectedSystemRole;
                        employeeToEdit['role'] = detailRoleText;
                        employeeToEdit['branch'] = selectedBranch;
                        employeeToEdit['status'] = selectedStatus;
                        employeeToEdit['phone'] = phoneCtrl.text;
                        employeeToEdit['email'] = emailCtrl.text;
                        employeeToEdit['salary'] = double.tryParse(salaryCtrl.text) ?? 0;
                      } else {
                        _employees.add({
                          'id': idCtrl.text,
                          'name': nameCtrl.text,
                          'systemRole': selectedSystemRole,
                          'role': detailRoleText,
                          'branch': selectedBranch,
                          'phone': phoneCtrl.text,
                          'email': emailCtrl.text,
                          'salary': double.tryParse(salaryCtrl.text) ?? 0,
                          'hireDate': DateTime.now().toString().split(' ')[0],
                          'status': selectedStatus,
                        });
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  child: Text(isEditing ? 'حفظ التعديلات' : 'إضافة الموظف',
                      style: const TextStyle(fontFamily: 'TajawalM')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredEmployees;
    final totalCount = _employees.length;
    final activeCount = _employees.where((e) => e['status'] == 'نشط').length;
    final leaveCount = _employees.where((e) => e['status'] == 'في إجازة').length;
    final vetsCount = _employees.where((e) => e['systemRole'] == 'طبيب بيطري').length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Header Bar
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
            onAdd: () => _showAddEditEmployeeDialog(),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Action Link to Job Roles & Permissions
                  Row(
                    children: [
                      const Text(
                        'إدارة طاقم العمل والربط بالصلاحيات',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const Spacer(),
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
                            items: ['الكل', ..._systemJobRoles]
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
                          childAspectRatio: 1.45,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemBuilder: (context, index) {
                          final emp = filtered[index];
                          return _buildEmployeeCard(emp);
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

  Widget _buildEmployeeCard(Map<String, dynamic> emp) {
    Color statusColor;
    if (emp['status'] == 'نشط') {
      statusColor = const Color(0xFF2E7D32);
    } else if (emp['status'] == 'في إجازة') {
      statusColor = const Color(0xFFED6C02);
    } else {
      statusColor = Colors.red;
    }

    final systemRole = emp['systemRole'] as String;
    final grantedPermsCount = _getGrantedPermissionsCount(systemRole);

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
            onTap: () => _showEmployeePermissionsDialog(emp),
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
                  Text(
                    'الدور: $systemRole',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '$grantedPermsCount/8 صلاحيات',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: AppColors.primary, fontWeight: FontWeight.bold),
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
              InkWell(
                onTap: () => _showEmployeePermissionsDialog(emp),
                child: const Text(
                  'معاينة الصلاحيات 🔍',
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                tooltip: 'تعديل البيانات',
                onPressed: () => _showAddEditEmployeeDialog(employeeToEdit: emp),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                tooltip: 'حذف الموظف',
                onPressed: () {
                  setState(() {
                    _employees.removeWhere((e) => e['id'] == emp['id']);
                  });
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
