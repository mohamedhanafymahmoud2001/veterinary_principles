import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/financial_provider.dart';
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
  bool _showAllDates = false;
  String _selectedStatusFilter = 'الكل';

  final List<String> _statusOptions = ['الكل', 'منظم', 'متأخر', 'غائب', 'في إجازة'];

  // سجلات الحضور مصدرها FinancialProvider (مرتبطة بالإجازات وكشف المرتبات)
  List<Map<String, dynamic>> get _attendanceLogs {
    final allLogs = context.read<FinancialProvider>().attendanceLogs;
    if (_showAllDates) return allLogs;
    final dateStr = SafeCast.formatDate(_selectedDate);
    return allLogs
        .where((l) => (l['date']?.toString() ?? dateStr) == dateStr)
        .toList();
  }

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
    final finProv = context.read<FinancialProvider>();
    final employees = finProv.hrEmployees;
    String? selectedEmpId = employees.isNotEmpty ? employees.first['id'].toString() : null;
    final checkInCtrl = TextEditingController(text: '08:00 ص');
    final checkOutCtrl = TextEditingController(text: '04:00 م');
    final notesCtrl = TextEditingController();
    String selectedStatus = 'منظم';

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [checkInCtrl, checkOutCtrl, notesCtrl], child: StatefulBuilder(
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
                  const Expanded(
                    child: Text(
                      'تسجيل حضور / انصراف يدوي',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: selectedEmpId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'الموظف',
                          prefixIcon: Icon(Icons.person_search, size: 18),
                          border: OutlineInputBorder(),
                        ),
                        items: employees
                            .map((e) => DropdownMenuItem(
                                  value: e['id'].toString(),
                                  child: Text('${e['name']} (${e['id']})', overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (val) => setDialogState(() => selectedEmpId = val),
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
                    if (selectedEmpId == null) return;
                    try {
                      finProv.addAttendanceLog(
                        empQuery: selectedEmpId!,
                        checkIn: checkInCtrl.text,
                        checkOut: checkOutCtrl.text,
                        status: selectedStatus,
                        notes: notesCtrl.text,
                        date: _selectedDate,
                      );
                      Navigator.pop(ctx);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text('حفظ السجل', style: TextStyle(fontFamily: 'TajawalM')),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  String _currentTimeLabel() {
    final now = DateTime.now();
    final h12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final period = now.hour >= 12 ? 'م' : 'ص';
    return '${h12.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} $period';
  }

  void _showLivePunchDialog() {
    final finProv = context.read<FinancialProvider>();
    final employees = finProv.hrEmployees;
    if (employees.isEmpty) return;
    String empId = employees.first['id'].toString();
    String actionType = 'تسجيل حضور (Check-In)';
    final timeStr = _currentTimeLabel();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.fingerprint, color: AppColors.primary, size: 28),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('جهاز البصمة وتسجيل الحضور المباشر', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.access_time_filled, size: 36, color: AppColors.primary),
                          const SizedBox(height: 6),
                          Text('الوقت الحالي للنظام: $timeStr', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: empId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'الموظف', border: OutlineInputBorder()),
                      items: employees
                          .map((e) => DropdownMenuItem(
                                value: e['id'].toString(),
                                child: Text('${e['name']} (${e['id']})', overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (val) => setDialogState(() => empId = val!),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: actionType,
                      decoration: const InputDecoration(labelText: 'نوع العملية', border: OutlineInputBorder()),
                      items: ['تسجيل حضور (Check-In)', 'تسجيل انصراف (Check-Out)']
                          .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13))))
                          .toList(),
                      onChanged: (val) => setDialogState(() => actionType = val!),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () {
                    finProv.punchLiveAttendance(
                      empId: empId,
                      actionType: actionType,
                      timeStr: timeStr,
                      date: DateTime.now(),
                    );
                    final empName = employees.firstWhere((e) => e['id'] == empId)['name'];
                    Navigator.pop(ctx);
                    setState(() => _selectedDate = DateTime.now());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم $actionType للموظف $empName بنجاح عند $timeStr'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                  child: const Text('تأكيد البصمة', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _triggerFinancialAdjustment(Map<String, dynamic> log) {
    final finProv = context.read<FinancialProvider>();
    final isPenalty = log['status'] == 'غائب' || log['status'] == 'متأخر';
    final alreadyApplied = log['adjustmentApplied'] == true;
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(isPenalty ? Icons.remove_circle_outline : Icons.add_circle_outline,
                  color: isPenalty ? Colors.red : Colors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(isPenalty ? 'تسجيل خصم جزاء مالية' : 'تسجيل بونص مكافأة',
                    style: const TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الموظف: ${log['empName']} (${log['empId']})', style: const TextStyle(fontFamily: 'TajawalB')),
              Text('حالة اليوم: ${log['status']} - ${log['notes']}',
                  style: const TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
              const SizedBox(height: 12),
              Text(
                alreadyApplied
                    ? 'تم ترحيل هذه المعاملة إلى كشف المرتبات مسبقاً.'
                    : (isPenalty
                        ? 'سيتم ترحيل قيد الخصم إلى كشف مرتبات الموظف لهذا الشهر.'
                        : 'سيتم إضافة البونص إلى كشف مرتبات الموظف لهذا الشهر.'),
                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isPenalty ? Colors.red : const Color(0xFF0F6224),
              ),
              onPressed: alreadyApplied
                  ? null
                  : () {
                      try {
                        finProv.applyAttendanceAdjustment(log['id'].toString());
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم تسجيل المعاملة بنجاح وترحيلها لشاشة كشف المرتبات (Payroll)'),
                            backgroundColor: Color(0xFF0F6224),
                          ),
                        );
                      } catch (e) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                        );
                      }
                    },
              child: const Text('تأكيد وترحيل', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FinancialProvider>();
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
                  // Quick Live Punch Banner
                  Container(
                    padding: const EdgeInsets.all(14),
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
                    child: LayoutBuilder(
                      builder: (context, bannerConstraints) {
                        final isNarrow = bannerConstraints.maxWidth < 520;
                        final btn = ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: _showLivePunchDialog,
                          icon: const Icon(Icons.fingerprint, color: Colors.white, size: 18),
                          label: const Text('تسجيل بصمة حية', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 12)),
                        );
                        final infoRow = Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.touch_app_outlined, color: AppColors.primary, size: 26),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('محطة بصمة الحضور والانصراف المباشرة (Live Punch Device)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 14)),
                                  SizedBox(height: 2),
                                  Text(
                                    'تسجيل حضور/انصراف سريع للموظفين والربط مع طلبات الإجازات المعتمدة والخصومات تلقائياً.',
                                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                        if (isNarrow) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              infoRow,
                              const SizedBox(height: 10),
                              Align(alignment: Alignment.centerLeft, child: btn),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: infoRow),
                            const SizedBox(width: 12),
                            btn,
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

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
                    child: LayoutBuilder(builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 620;
                      final dateAndBtn = [
                        const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                          Text(
                          _showAllDates
                              ? 'التاريخ: عرض جميع الأيام (${_attendanceLogs.length} سجل)'
                              : 'التاريخ: ${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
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
                              setState(() {
                                _selectedDate = picked;
                                _showAllDates = false;
                              });
                            }
                          },
                          icon: const Icon(Icons.edit_calendar, size: 16, color: AppColors.primary),
                          label: const Text('تغيير اليوم', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            backgroundColor: _showAllDates
                                ? AppColors.primary.withValues(alpha: 0.1)
                                : null,
                            side: BorderSide(
                              color: _showAllDates
                                  ? AppColors.primary
                                  : Colors.grey.shade400,
                            ),
                          ),
                          onPressed: () =>
                              setState(() => _showAllDates = !_showAllDates),
                          icon: Icon(
                            _showAllDates
                                ? Icons.today_outlined
                                : Icons.date_range_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          label: Text(
                            _showAllDates ? 'تحديد يوم واحد' : 'عرض كل الأيام',
                            style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 12,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ];
                      final filterRow = Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('حالة الحضور: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                          DropdownButton<String>(
                            value: _selectedStatusFilter,
                            underline: const SizedBox(),
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                            items: _statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                            onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                          ),
                        ],
                      );
                      if (isMobile) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: dateAndBtn,
                            ),
                            const SizedBox(height: 8),
                            filterRow,
                          ],
                        );
                      }
                      return Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: dateAndBtn,
                          ),
                          filterRow,
                        ],
                      );
                    }),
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
                          DataColumn(label: Text('ملاحظات والربط بالإجازة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('إجراء البونص/الخصم', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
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
                              DataCell(
                                log['linkedAction'] != null && log['status'] != 'في إجازة'
                                    ? OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          side: BorderSide(
                                            color: log['status'] == 'غائب' || log['status'] == 'متأخر' ? Colors.red : const Color(0xFF0F6224),
                                          ),
                                        ),
                                        onPressed: () => _triggerFinancialAdjustment(log),
                                        icon: Icon(
                                          log['status'] == 'غائب' || log['status'] == 'متأخر' ? Icons.remove_circle : Icons.add_circle,
                                          size: 14,
                                          color: log['status'] == 'غائب' || log['status'] == 'متأخر' ? Colors.red : const Color(0xFF0F6224),
                                        ),
                                        label: Text(
                                          log['linkedAction'],
                                          style: TextStyle(
                                            fontFamily: 'TajawalR',
                                            fontSize: 10.5,
                                            color: log['status'] == 'غائب' || log['status'] == 'متأخر' ? Colors.red : const Color(0xFF0F6224),
                                          ),
                                        ),
                                      )
                                    : Text(
                                        log['status'] == 'في إجازة' ? 'إجازة معتمدة' : '--',
                                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                      ),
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
