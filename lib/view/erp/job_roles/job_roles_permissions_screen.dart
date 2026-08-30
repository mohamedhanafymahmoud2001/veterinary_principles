import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class JobRolesPermissionsScreen extends StatefulWidget {
  const JobRolesPermissionsScreen({super.key});

  @override
  State<JobRolesPermissionsScreen> createState() =>
      _JobRolesPermissionsScreenState();
}

class _JobRolesPermissionsScreenState
    extends State<JobRolesPermissionsScreen> {
  String _activeFilter = 'active'; // 'active' or 'inactive'
  int _selectedRoleIndex = 1; // Default to 'موظف استقبال'

  String _getStaffCountForRole(String roleTitle) {
    switch (roleTitle) {
      case 'طبيب بيطري':
        return '2 موظفين معينين';
      case 'فني مختبر':
        return '1 موظف معين';
      case 'مدير فرع':
        return '1 موظف معين';
      case 'موظف استقبال':
        return '1 موظف معين';
      case 'محاسب':
        return '1 موظف معين';
      default:
        return '0 موظفين';
    }
  }

  // Job Roles List
  final List<Map<String, dynamic>> _jobRoles = [
    {
      'title': 'مدير فرع',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': true,
        'إدارة مواعيد الكشوفات والعيادة': true,
        'إدارة الفواتير والمدفوعات': true,
        'عرض وتعديل نتائج التحاليل': true,
        'إدارة مخزون الصيدلية': true,
        'إدارة الموردين وطلبات الشراء': true,
        'عرض التقارير المالية': true,
        'إدارة بيانات العملاء والحيوانات': true,
      }
    },
    {
      'title': 'موظف استقبال',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': true,
        'إدارة مواعيد الكشوفات والعيادة': true,
        'إدارة الفواتير والمدفوعات': true,
        'عرض وتعديل نتائج التحاليل': true,
        'إدارة مخزون الصيدلية': true,
        'إدارة الموردين وطلبات الشراء': true,
        'عرض التقارير المالية': true,
        'إدارة بيانات العملاء والحيوانات': true,
      }
    },
    {
      'title': 'طبيب بيطري',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': true,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': true,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': true,
      }
    },
    {
      'title': 'فني مختبر',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': true,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': true,
      }
    },
    {
      'title': 'موظف نظافة',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': false,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': false,
      }
    },
    {
      'title': 'موظف امن',
      'isActive': true,
      'permissions': {
        'إدارة الحجوزات اليومية للعملاء': false,
        'إدارة مواعيد الكشوفات والعيادة': false,
        'إدارة الفواتير والمدفوعات': false,
        'عرض وتعديل نتائج التحاليل': false,
        'إدارة مخزون الصيدلية': false,
        'إدارة الموردين وطلبات الشراء': false,
        'عرض التقارير المالية': false,
        'إدارة بيانات العملاء والحيوانات': false,
      }
    },
  ];

  void _showAddRoleDialog() {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Dialog(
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
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 13.5,
                      color: Color(0xFF333333),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'أدخل المسمى الوظيفي...',
                      hintStyle: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textGray,
                      ),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                        if (titleController.text.trim().isNotEmpty) {
                          setState(() {
                            _jobRoles.add({
                              'title': titleController.text.trim(),
                              'isActive': true,
                              'permissions': {
                                'إدارة الحجوزات اليومية للعملاء': false,
                                'إدارة مواعيد الكشوفات والعيادة': false,
                                'إدارة الفواتير والمدفوعات': false,
                                'عرض وتعديل نتائج التحاليل': false,
                                'إدارة مخزون الصيدلية': false,
                                'إدارة الموردين وطلبات الشراء': false,
                                'عرض التقارير المالية': false,
                                'إدارة بيانات العملاء والحيوانات': false,
                              }
                            });
                            _selectedRoleIndex = _jobRoles.length - 1;
                          });
                          Navigator.pop(ctx);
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
    );
  }

  void _showEditRoleDialog(int index) {
    final titleController =
        TextEditingController(text: _jobRoles[index]['title']);

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Dialog(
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
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 13.5,
                      color: Color(0xFF333333),
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                        if (titleController.text.trim().isNotEmpty) {
                          setState(() {
                            _jobRoles[index]['title'] =
                                titleController.text.trim();
                          });
                          Navigator.pop(ctx);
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    final selectedRole = _jobRoles[_selectedRoleIndex];
    final Map<String, bool> permissions =
        Map<String, bool>.from(selectedRole['permissions']);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb
          Row(
            children: [
              const Icon(Icons.home_outlined, size: 15, color: AppColors.textGray),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              ),
              const Text(
                'الإدارة العامة',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              ),
              const Text(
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

          // Layout Body
          LayoutBuilder(builder: (context, constraints) {
            return isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Right Side Panel: Job Roles List (Width ~300)
                      SizedBox(
                        width: 300,
                        child: _buildRightRolesPanel(),
                      ),
                      const SizedBox(width: 20),
                      // Left Main Area: Permissions Grid
                      Expanded(
                        child: _buildLeftPermissionsPanel(selectedRole, permissions),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _buildRightRolesPanel(),
                      const SizedBox(height: 20),
                      _buildLeftPermissionsPanel(selectedRole, permissions),
                    ],
                  );
          }),
        ],
      ),
    );
  }

  Widget _buildRightRolesPanel() {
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
          // Filter & Add Row
          Row(
            children: [
              // Add (+) Button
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
              const Spacer(),
              // Dropdown Filter
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _activeFilter,
                    icon: const Icon(Icons.keyboard_arrow_down,
                        size: 18, color: AppColors.textGray),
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
                        child: Text('الوظائف النشطة'),
                      ),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Text('الوظائف غير النشطة'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Header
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

          // Roles List Cards
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _jobRoles.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final role = _jobRoles[index];
              final bool isSelected = index == _selectedRoleIndex;

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedRoleIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF8B1E24)
                            : const Color(0xFFE5E7EB),
                        width: isSelected ? 1.5 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                              alpha: isSelected ? 0.05 : 0.02),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.chevron_left,
                          size: 18,
                          color: AppColors.textGray,
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              role['title'],
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 13.5,
                                color: isSelected
                                    ? const Color(0xFF8B1E24)
                                    : AppColors.textDark,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _getStaffCountForRole(role['title']),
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
      Map<String, dynamic> selectedRole, Map<String, bool> permissions) {
    final bool isRoleActive = selectedRole['isActive'] ?? true;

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
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'صلاحيات الوظيفة :',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              Row(
                children: [
                  // Toggle Active/Disable Role Button
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        selectedRole['isActive'] = !isRoleActive;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRoleActive
                          ? const Color(0xFF8B1E24)
                          : const Color(0xFF1B7A32),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      isRoleActive ? 'إيقاف الدور الوظيفي' : 'تفعيل الدور الوظيفي',
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Edit Button
                  InkWell(
                    onTap: () => _showEditRoleDialog(_selectedRoleIndex),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B1E24),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.edit_note,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Permissions Grid (2 or 4 columns depending on width)
          LayoutBuilder(builder: (context, constraints) {
            final int crossCount = constraints.maxWidth < 600
                ? 2
                : constraints.maxWidth < 900
                    ? 3
                    : 4;

            final entries = permissions.entries.toList();

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 2.2,
              ),
              itemBuilder: (context, idx) {
                final permKey = entries[idx].key;
                final bool permValue = entries[idx].value;

                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                  ),
                  child: Row(
                    children: [
                      // Switch
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: permValue,
                          activeColor: Colors.white,
                          activeTrackColor: const Color(0xFF8B1E24),
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: const Color(0xFFD1D5DB),
                          onChanged: (val) {
                            setState(() {
                              selectedRole['permissions'][permKey] = val;
                            });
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
