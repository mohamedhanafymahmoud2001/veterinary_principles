import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class AddBranchScreen extends StatefulWidget {
  final VoidCallback onBack;
  const AddBranchScreen({super.key, required this.onBack});

  @override
  State<AddBranchScreen> createState() => _AddBranchScreenState();
}

class _AddBranchScreenState extends State<AddBranchScreen> {
  // Basic Info
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedDepartment;
  String? _selectedManager;
  int _capacity = 0;

  // Work Hours
  final Map<String, Map<String, dynamic>> _workDays = {
    'Sat': {'ar': 'السبت', 'open': false, 'from': '00:00', 'to': '00:00'},
    'Sun': {'ar': 'الأحد', 'open': false, 'from': '00:00', 'to': '00:00'},
    'Mon': {'ar': 'الإثنين', 'open': false, 'from': '00:00', 'to': '00:00'},
    'Tus': {'ar': 'الثلاثاء', 'open': false, 'from': '00:00', 'to': '00:00'},
    'Wed': {'ar': 'الأربعاء', 'open': false, 'from': '00:00', 'to': '00:00'},
    'Thur': {'ar': 'الخميس', 'open': false, 'from': '00:00', 'to': '00:00'},
    'Fri': {'ar': 'الجمعة', 'open': true, 'from': '05:00 PM', 'to': '90:00 AM'},
  };

  // Employees
  final List<Map<String, dynamic>> _employees = [
    {
      'name': 'محمد خالد ابن سلمان',
      'phone': '+20 182763542',
      'role': 'موظف إستقبال',
      'active': true,
    },
    {
      'name': 'محمد خالد ابن سلمان',
      'phone': '+20 182763542',
      'role': 'موظف إستقبال',
      'active': true,
    },
    {
      'name': 'محمد خالد ابن سلمان',
      'phone': '+20 182763542',
      'role': 'موظف إستقبال',
      'active': false,
    },
    {
      'name': 'محمد خالد ابن سلمان',
      'phone': '+20 182763542',
      'role': 'موظف إستقبال',
      'active': true,
    },
    {
      'name': 'محمد خالد ابن سلمان',
      'phone': '+20 182763542',
      'role': 'موظف إستقبال',
      'active': true,
    },
    {
      'name': 'محمد خالد ابن سلمان',
      'phone': '+20 182763542',
      'role': 'موظف إستقبال',
      'active': false,
    },
  ];

  bool _showPauseDialog = false;

  final List<String> _departments = [
    'العيادة الطبية',
    'الصيدلية',
    'المختبر البيطري',
    'الإستقبال',
  ];

  final List<String> _managers = [
    'محمد خالد ابن سلمان',
    'أحمد محمد العتيبي',
    'فهد عبدالله الغامدي',
  ];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        children: [
          Column(
            children: [
              // Top breadcrumb bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                child: screenWidth < 700
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Breadcrumb(items: const [
                            'الرئيسية',
                            'إدارة الأفرع والأقسام',
                            'إنشاء فرع جديد',
                          ]),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3CD),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFFFE082)),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.info_outline,
                                    size: 14, color: Color(0xFFF57C00)),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'لاحظ عند إضافة الفرع يمكنك تحديث البيانات الأساسية لاحقا',
                                    style: TextStyle(
                                      fontFamily: 'TajawalR',
                                      fontSize: 11,
                                      color: Color(0xFF795548),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          _Breadcrumb(items: const [
                            'الرئيسية',
                            'إدارة الأفرع والأقسام',
                            'إنشاء فرع جديد',
                          ]),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3CD),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFFFE082)),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.info_outline,
                                    size: 14, color: Color(0xFFF57C00)),
                                SizedBox(width: 6),
                                Text(
                                  'لاحظ عند إضافة الفرع يمكنك تحديث البيانات الأساسية لاحقا',
                                  style: TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 11,
                                    color: Color(0xFF795548),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),

              // Action buttons row
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                child: screenWidth < 500
                    ? Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: _ActionButton(
                              label: 'إيقاف عمل الفرع مؤقتا',
                              color: AppColors.primary,
                              onTap: () =>
                                  setState(() => _showPauseDialog = true),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: _ActionButton(
                              label: 'إضافة الفرع للنظام',
                              color: const Color(0xFF2E7D32),
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('تم إضافة الفرع بنجاح')),
                                );
                                widget.onBack();
                              },
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          _ActionButton(
                            label: 'إيقاف عمل الفرع مؤقتا',
                            color: AppColors.primary,
                            onTap: () =>
                                setState(() => _showPauseDialog = true),
                          ),
                          const SizedBox(width: 10),
                          _ActionButton(
                            label: 'إضافة الفرع للنظام',
                            color: const Color(0xFF2E7D32),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('تم إضافة الفرع بنجاح')),
                              );
                              widget.onBack();
                            },
                          ),
                        ],
                      ),
              ),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),

              // Main layout with 3 layout modes
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Builder(
                    builder: (context) {
                      final Widget col1BasicInfo = _BasicInfoPanel(
                        nameController: _nameController,
                        phoneController: _phoneController,
                        emailController: _emailController,
                        departments: _departments,
                        selectedDepartment: _selectedDepartment,
                        onDepartmentChanged: (v) =>
                            setState(() => _selectedDepartment = v),
                        managers: _managers,
                        selectedManager: _selectedManager,
                        onManagerChanged: (v) =>
                            setState(() => _selectedManager = v),
                        capacity: _capacity,
                        onCapacityChanged: (v) =>
                            setState(() => _capacity = v),
                      );

                      final Widget col2WorkHours = _WorkHoursPanel(
                        workDays: _workDays,
                        onToggle: (day) => setState(() {
                          _workDays[day]!['open'] =
                              !_workDays[day]!['open'];
                        }),
                      );

                      final Widget col3Employees = _EmployeesPanel(employees: _employees);

                      if (screenWidth >= 1100) {
                        // Desktop: 3-column layout
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: col1BasicInfo),
                              const SizedBox(width: 16),
                              Expanded(flex: 4, child: col2WorkHours),
                              const SizedBox(width: 16),
                              Expanded(flex: 3, child: col3Employees),
                            ],
                          ),
                        );
                      } else if (screenWidth >= 750) {
                        // Tablet: 2-column layout
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: col1BasicInfo),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                children: [
                                  col2WorkHours,
                                  const SizedBox(height: 16),
                                  col3Employees,
                                ],
                              ),
                            ),
                          ],
                        );
                      } else {
                        // Mobile: 1-column layout
                        return Column(
                          children: [
                            col1BasicInfo,
                            const SizedBox(height: 16),
                            col2WorkHours,
                            const SizedBox(height: 16),
                            col3Employees,
                          ],
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),

          // Pause Dialog Overlay
          if (_showPauseDialog)
            _PauseDialog(
              onClose: () => setState(() => _showPauseDialog = false),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────── BASIC INFO PANEL ───────────────────────────
class _BasicInfoPanel extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final List<String> departments;
  final String? selectedDepartment;
  final void Function(String?) onDepartmentChanged;
  final List<String> managers;
  final String? selectedManager;
  final void Function(String?) onManagerChanged;
  final int capacity;
  final void Function(int) onCapacityChanged;

  const _BasicInfoPanel({
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.departments,
    required this.selectedDepartment,
    required this.onDepartmentChanged,
    required this.managers,
    required this.selectedManager,
    required this.onManagerChanged,
    required this.capacity,
    required this.onCapacityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _PanelCard(
      title: 'البيانات الأساسية :',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FieldLabel(label: 'اسم الفرع :'),
          _ElegantTextField(
              controller: nameController, hint: 'ادخل اسم الفرع'),
          const SizedBox(height: 14),

          _FieldLabel(label: 'الأقسام المتاحة :'),
          _ElegantDropdown(
            hint: 'حدد اقسام الفرع',
            items: const [
              'العيادة الطبية',
              'الصيدلية',
              'المختبر',
              'الإستقبال'
            ],
            value: selectedDepartment,
            onChanged: onDepartmentChanged,
          ),
          const SizedBox(height: 14),

          _FieldLabel(label: 'حدد مدير الفرع :'),
          Row(
            children: [
              // + button
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ElegantDropdown(
                  hint: 'اختر مدير الفرع',
                  items: managers,
                  value: selectedManager,
                  onChanged: onManagerChanged,
                ),
              ),
            ],
          ),

          // Manager info card (if selected)
          if (selectedManager != null) ...[
            const SizedBox(height: 10),
            _ManagerCard(name: selectedManager!),
          ] else ...[
            const SizedBox(height: 10),
            _ManagerCard(name: 'محمد خالد ابن سلمان'),
          ],
          const SizedBox(height: 14),

          _FieldLabel(label: 'رقم الجوال :'),
          _ElegantTextField(
              controller: phoneController, hint: 'رقم الجوال'),
          const SizedBox(height: 14),

          _FieldLabel(label: 'البريد الإلكتروني :'),
          _ElegantTextField(
              controller: emailController, hint: 'عنوان البريد'),
          const SizedBox(height: 14),

          _FieldLabel(label: 'الطاقة الإستيعابية :'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Row(
              children: [
                const Text('زيارة يومية',
                    style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12,
                        color: AppColors.textGray)),
                const Spacer(),
                Text('$capacity',
                    style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 12,
                        color: AppColors.textDark)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Map placeholder
          _FieldLabel(label: 'الموقع على الخريطة :'),
          Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFFDDE8D0),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  CustomPaint(
                    painter: _MapGridPainterSmall(),
                    size: Size.infinite,
                  ),
                  const Center(
                    child: Icon(Icons.location_pin,
                        color: AppColors.primary, size: 36),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── WORK HOURS PANEL ───────────────────────────
class _WorkHoursPanel extends StatelessWidget {
  final Map<String, Map<String, dynamic>> workDays;
  final void Function(String) onToggle;

  const _WorkHoursPanel({
    required this.workDays,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final days = workDays.entries.toList();
    final leftDays = [days[0], days[2], days[4], days[6]];
    final rightDays = [days[1], days[3], days[5]];

    return _PanelCard(
      title: 'مواعيد العمل :',
      child: Column(
        children: [
          // Hint
          if (!workDays.values.any((d) => d['open'] == true))
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3CD),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFE082)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline,
                      size: 14, color: Color(0xFFF57C00)),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'قم بتحديد أيام العمل ليسمح بتسجيل المواعيد',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 11,
                        color: Color(0xFF795548),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Days grid
          ...List.generate(4, (i) {
            final left = leftDays[i];
            final right = i < rightDays.length ? rightDays[i] : null;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                      child: _DayRow(
                          dayKey: left.key, data: left.value, onToggle: onToggle)),
                  if (right != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                        child: _DayRow(
                            dayKey: right.key,
                            data: right.value,
                            onToggle: onToggle)),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final String dayKey;
  final Map<String, dynamic> data;
  final void Function(String) onToggle;

  const _DayRow({
    required this.dayKey,
    required this.data,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOpen = data['open'] == true;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                dayKey,
                style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 12,
                    color: AppColors.textDark),
              ),
              const Spacer(),
              if (!isOpen)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'مغلق',
                    style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 10,
                        color: AppColors.primary),
                  ),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'يوم عمل',
                    style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 10,
                        color: Color(0xFF2E7D32)),
                  ),
                ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () => onToggle(dayKey),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 36,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isOpen
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFBDBDBD),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 200),
                    alignment: isOpen
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text('من',
                  style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 10,
                      color: AppColors.textGray)),
              const SizedBox(width: 4),
              Text(
                isOpen ? data['from'] : '00 : 00',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 11,
                  color: isOpen ? AppColors.primary : AppColors.textGray,
                ),
              ),
              const SizedBox(width: 8),
              const Text('الي',
                  style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 10,
                      color: AppColors.textGray)),
              const SizedBox(width: 4),
              Text(
                isOpen ? data['to'] : '00 : 00',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 11,
                  color: isOpen ? AppColors.primary : AppColors.textGray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── EMPLOYEES PANEL ───────────────────────────
class _EmployeesPanel extends StatelessWidget {
  final List<Map<String, dynamic>> employees;
  const _EmployeesPanel({required this.employees});

  @override
  Widget build(BuildContext context) {
    return _PanelCard(
      title: 'تحديد الموظفين :',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'حدد الموظفين :',
            style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 12,
                color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'اختر الموظف',
                      style: TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 12,
                          color: AppColors.textGray),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...employees.map((emp) => _EmployeeRow(employee: emp)).toList(),
        ],
      ),
    );
  }
}

class _EmployeeRow extends StatelessWidget {
  final Map<String, dynamic> employee;
  const _EmployeeRow({required this.employee});

  @override
  Widget build(BuildContext context) {
    final bool active = employee['active'] == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.1),
            ),
            child: const Icon(Icons.person, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee['name'],
                  style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12,
                      color: AppColors.textDark),
                ),
                Text(
                  employee['phone'],
                  style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 10,
                      color: AppColors.textGray),
                ),
              ],
            ),
          ),
          // Role tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: active
                  ? const Color(0xFF2E7D32).withValues(alpha: 0.08)
                  : AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              employee['role'],
              style: TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 10,
                color: active ? const Color(0xFF2E7D32) : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Active / inactive dot
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: active ? const Color(0xFF2E7D32) : AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              active ? Icons.check : Icons.close,
              color: Colors.white,
              size: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── PAUSE DIALOG ───────────────────────────
class _PauseDialog extends StatelessWidget {
  final VoidCallback onClose;
  const _PauseDialog({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: Center(
        child: Container(
          width: 360,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 24),
                  const Text(
                    'إيقاف عمل الفرع',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 15,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: onClose,
                    child: const Icon(Icons.close,
                        size: 20, color: AppColors.textGray),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'سيتم إيقاف عمل الفرع بالكامل؟',
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onClose,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'حفظ',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────── SHARED WIDGETS ───────────────────────────
class _PanelCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _PanelCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 14,
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'TajawalM',
          fontSize: 12,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}

class _ElegantTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _ElegantTextField({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: TextField(
        controller: controller,
        textDirection: TextDirection.rtl,
        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: AppColors.textGray),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }
}

class _ElegantDropdown extends StatelessWidget {
  final String hint;
  final List<String> items;
  final String? value;
  final void Function(String?) onChanged;

  const _ElegantDropdown({
    required this.hint,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 12,
                color: AppColors.textGray),
          ),
          isExpanded: true,
          style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: AppColors.textDark),
          items: items
              .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ManagerCard extends StatelessWidget {
  final String name;
  const _ManagerCard({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12,
                      color: AppColors.textDark),
                ),
                const Text(
                  '+20 182763542',
                  style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 10,
                      color: AppColors.textGray),
                ),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '?',
                style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 16,
                    color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.color.withValues(alpha: 0.85)
                : widget.color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
                fontFamily: 'TajawalM', fontSize: 13, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  final List<String> items;
  const _Breadcrumb({required this.items});

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];
    for (int i = 0; i < items.length; i++) {
      children.add(
        GestureDetector(
          onTap: () {},
          child: Text(
            items[i],
            style: TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: i == items.length - 1
                  ? AppColors.textDark
                  : AppColors.textGray,
              fontWeight: i == items.length - 1
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ),
      );
      if (i < items.length - 1) {
        children.add(const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_left,
              size: 14, color: AppColors.textGray),
        ));
      }
    }
    return Row(children: children);
  }
}

class _MapGridPainterSmall extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFBDD4B0)
      ..strokeWidth = 0.8;

    const step = 20.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
