import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';
import '../erp_shared_widgets.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTime _selectedDate = DateTime.now();
  String _selectedStatusFilter = 'الكل';

  final List<String> _statusOptions = ['الكل', 'منظم', 'متأخر', 'غائب', 'في إجازة'];

  // Dummy Attendance Logs Data
  final List<Map<String, dynamic>> _attendanceLogs = [
    {
      'id': 'ATT-001',
      'empId': 'EMP-101',
      'empName': 'د. أحمد محمود السالم',
      'role': 'طبيب بيطري أول',
      'branch': 'فرع الرياض الرئيسي',
      'checkIn': '08:00 ص',
      'checkOut': '04:30 م',
      'workHours': '8.5 ساعة',
      'overtime': '0.5 ساعة',
      'delay': '0 دقيقة',
      'status': 'منظم',
      'notes': 'التزام ممتاز بالمواعيد',
    },
    {
      'id': 'ATT-002',
      'empId': 'EMP-102',
      'empName': 'د. سارة فهد القحطاني',
      'role': 'أخصائية مختبرات بيطرية',
      'branch': 'فرع الرياض الرئيسي',
      'checkIn': '08:45 ص',
      'checkOut': '04:00 م',
      'workHours': '7.25 ساعة',
      'overtime': '0 ساعة',
      'delay': '45 دقيقة',
      'status': 'متأخر',
      'notes': 'تأخير بعذر ازدحام مروري',
    },
    {
      'id': 'ATT-003',
      'empId': 'EMP-103',
      'empName': 'م. خالد عبدالله الدوسري',
      'role': 'مدير الفرع',
      'branch': 'فرع جدة',
      'checkIn': '07:55 ص',
      'checkOut': '05:00 م',
      'workHours': '9.0 ساعات',
      'overtime': '1.0 ساعة',
      'delay': '0 دقيقة',
      'status': 'منظم',
      'notes': 'اجتماع إدارة فنية',
    },
    {
      'id': 'ATT-004',
      'empId': 'EMP-104',
      'empName': 'عمر عبد الرحمن الشمري',
      'role': 'موظف استقبال وتنسيق',
      'branch': 'فرع الرياض الرئيسي',
      'checkIn': '--:--',
      'checkOut': '--:--',
      'workHours': '0 ساعة',
      'overtime': '0 ساعة',
      'delay': '0 دقيقة',
      'status': 'في إجازة',
      'notes': 'إجازة سنوية معتمدة',
    },
    {
      'id': 'ATT-005',
      'empId': 'EMP-105',
      'empName': 'د. ياسر طارق الغامدي',
      'role': 'جراح بيطري متخصص',
      'branch': 'فرع الدمام',
      'checkIn': '08:10 ص',
      'checkOut': '04:30 م',
      'workHours': '8.33 ساعة',
      'overtime': '0.3 ساعة',
      'delay': '10 دقائق',
      'status': 'منظم',
      'notes': 'عملية جراحية طارئة',
    },
    {
      'id': 'ATT-006',
      'empId': 'EMP-106',
      'empName': 'ريم محمد المطيري',
      'role': 'محاسبة صيدلية ومستودع',
      'branch': 'فرع جدة',
      'checkIn': '--:--',
      'checkOut': '--:--',
      'workHours': '0 ساعة',
      'overtime': '0 ساعة',
      'delay': '8 ساعات',
      'status': 'غائب',
      'notes': 'غائب بدون إذن مسبق',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredLogs {
    return _attendanceLogs.where((log) {
      final matchesSearch = log['empName'].toString().contains(_searchQuery) ||
          log['empId'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          log['role'].toString().contains(_searchQuery);

      final matchesStatus = _selectedStatusFilter == 'الكل' || log['status'] == _selectedStatusFilter;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _showManualAttendanceDialog() {
    final empIdCtrl = TextEditingController();
    final checkInCtrl = TextEditingController(text: '08:00 ص');
    final checkOutCtrl = TextEditingController(text: '04:00 م');
    final notesCtrl = TextEditingController();
    String selectedStatus = 'منظم';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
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
                    child: const Icon(Icons.access_time_outlined, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'تسجيل حضور / انصراف يدوي',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: empIdCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم أو كود الموظف',
                          prefixIcon: Icon(Icons.person_search, size: 18),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: checkInCtrl,
                              decoration: const InputDecoration(
                                labelText: 'وقت الحضور',
                                prefixIcon: Icon(Icons.login, size: 18),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: checkOutCtrl,
                              decoration: const InputDecoration(
                                labelText: 'وقت الانصراف',
                                prefixIcon: Icon(Icons.logout, size: 18),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'حالة الحضور',
                          prefixIcon: Icon(Icons.fact_check_outlined, size: 18),
                          border: OutlineInputBorder(),
                        ),
                        items: ['منظم', 'متأخر', 'غائب', 'في إجازة']
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (val) => setDialogState(() => selectedStatus = val!),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: notesCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات / سبب التعديل اليدوي',
                          prefixIcon: Icon(Icons.note_alt_outlined, size: 18),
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
                    if (empIdCtrl.text.isEmpty) return;

                    setState(() {
                      _attendanceLogs.insert(0, {
                        'id': 'ATT-00${_attendanceLogs.length + 1}',
                        'empId': 'EMP-NEW',
                        'empName': empIdCtrl.text,
                        'role': 'موظف',
                        'branch': 'فرع الرياض الرئيسي',
                        'checkIn': checkInCtrl.text,
                        'checkOut': checkOutCtrl.text,
                        'workHours': '8.0 ساعات',
                        'overtime': '0 ساعة',
                        'delay': '0 دقيقة',
                        'status': selectedStatus,
                        'notes': notesCtrl.text.isEmpty ? 'تسجيل يدوي من الإدارة' : notesCtrl.text,
                      });
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('حفظ السجل', style: TextStyle(fontFamily: 'TajawalM')),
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
    final filtered = _filteredLogs;
    final totalCount = _attendanceLogs.length;
    final presentCount = _attendanceLogs.where((l) => l['status'] == 'منظم' || l['status'] == 'متأخر').length;
    final lateCount = _attendanceLogs.where((l) => l['status'] == 'متأخر').length;
    final absentCount = _attendanceLogs.where((l) => l['status'] == 'غائب').length;
    final leaveCount = _attendanceLogs.where((l) => l['status'] == 'في إجازة').length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Header Bar
          ErpScreenHeader(
            breadcrumbItems: const ['الموارد البشرية', 'الحضور و الإنصراف'],
            addButtonLabel: 'تسجيل يدوي',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () => _showManualAttendanceDialog(),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Stat Cards Row
                  LayoutBuilder(builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 700;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildKpiCard(
                          title: 'الحاضرون اليوم',
                          value: '$presentCount / $totalCount',
                          icon: Icons.check_circle_outline,
                          color: const Color(0xFF2E7D32),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'حالات التأخير',
                          value: '$lateCount موظفين',
                          icon: Icons.schedule_outlined,
                          color: const Color(0xFFED6C02),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'حالات الغياب',
                          value: '$absentCount موظف',
                          icon: Icons.cancel_outlined,
                          color: Colors.red,
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'في إجازة رسمية',
                          value: '$leaveCount موظف',
                          icon: Icons.beach_access_outlined,
                          color: const Color(0xFF0288D1),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 20),

                  // Date Picker & Filter Bar
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'التاريخ: ${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            side: const BorderSide(color: AppColors.primary),
                          ),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setState(() => _selectedDate = picked);
                            }
                          },
                          icon: const Icon(Icons.edit_calendar, size: 16, color: AppColors.primary),
                          label: const Text('تغيير اليوم', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
                        ),
                        const Spacer(),
                        const Text('حالة الحضور: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                        DropdownButton<String>(
                          value: _selectedStatusFilter,
                          underline: const SizedBox(),
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                          items: _statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Attendance Logs Table
                  Container(
                    width: double.infinity,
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
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                        horizontalMargin: 16,
                        columnSpacing: 24,
                        columns: const [
                          DataColumn(label: Text('الموظف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الفرع والمسمى الوظيفي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الحضور', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الانصراف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('ساعات العمل', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('التأخير / الإضافي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('ملاحظات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                        ],
                        rows: filtered.map((log) {
                          Color badgeColor;
                          if (log['status'] == 'منظم') {
                            badgeColor = const Color(0xFF2E7D32);
                          } else if (log['status'] == 'متأخر') {
                            badgeColor = const Color(0xFFED6C02);
                          } else if (log['status'] == 'غائب') {
                            badgeColor = Colors.red;
                          } else {
                            badgeColor = const Color(0xFF0288D1);
                          }

                          return DataRow(
                            cells: [
                              DataCell(
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(log['empName'], style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13)),
                                    Text(log['empId'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  ],
                                ),
                              ),
                              DataCell(
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(log['role'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                    Text(log['branch'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  ],
                                ),
                              ),
                              DataCell(Text(log['checkIn'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                              DataCell(Text(log['checkOut'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                              DataCell(Text(log['workHours'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                              DataCell(
                                Text(
                                  log['delay'] != '0 دقيقة' ? 'تأخير: ${log['delay']}' : 'إضافي: ${log['overtime']}',
                                  style: TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 11.5,
                                    color: log['delay'] != '0 دقيقة' ? Colors.red : const Color(0xFF0F6224),
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    log['status'],
                                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: badgeColor, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(log['notes'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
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
}
