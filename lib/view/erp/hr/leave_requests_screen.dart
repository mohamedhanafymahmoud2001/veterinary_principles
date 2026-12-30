import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';
import '../erp_shared_widgets.dart';

class LeaveRequestsScreen extends StatefulWidget {
  final VoidCallback? onNavigateToAttendance;

  const LeaveRequestsScreen({
    super.key,
    this.onNavigateToAttendance,
  });

  @override
  State<LeaveRequestsScreen> createState() => _LeaveRequestsScreenState();
}

class _LeaveRequestsScreenState extends State<LeaveRequestsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatusFilter = 'الكل';
  String _selectedTypeFilter = 'الكل';

  String _currentUserRolePermission = 'مدير HR (صلاحية واعتماد كامل)';

  final List<String> _userRoles = [
    'مدير HR (صلاحية واعتماد كامل)',
    'مدير فرع (توصية واعتماد فرعي)',
    'موظف / طبيب بيطري (تقديم واستعراض شخصي)',
  ];

  final List<String> _statusOptions = ['الكل', 'بانتظار الاعتماد', 'معتمدة', 'مرفوضة', 'ملغاة'];
  final List<String> _typeOptions = [
    'الكل',
    'إجازة سنوية اعتيادية',
    'إجازة مرضية',
    'إجازة طارئة',
    'إجازة بدون راتب',
    'إجازة دراسية',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filteredRequests(FinancialProvider finProv) {
    final q = _searchQuery.trim().toLowerCase();
    return finProv.leaveRequests.where((req) {
      final matchesSearch = q.isEmpty ||
          req['empName'].toString().toLowerCase().contains(q) ||
          req['id'].toString().toLowerCase().contains(q) ||
          req['leaveType'].toString().toLowerCase().contains(q);
      final matchesStatus = _selectedStatusFilter == 'الكل' || req['status'] == _selectedStatusFilter;
      final matchesType = _selectedTypeFilter == 'الكل' || req['leaveType'] == _selectedTypeFilter;
      return matchesSearch && matchesStatus && matchesType;
    }).toList();
  }

  bool get _canApproveReject {
    final auth = context.watch<AuthProvider>();
    final finProv = context.read<FinancialProvider>();
    if (!auth.isAuthenticated) return false;
    return auth.hasPermission('إدارة النظام والموارد البشرية', finProv.jobRoles);
  }

  void _showNewRequestDialog(FinancialProvider finProv) {
    final employees = finProv.hrEmployees;
    if (employees.isEmpty) return;

    String selectedEmpId = employees.first['id'].toString();
    String selectedType = 'إجازة سنوية اعتيادية';
    DateTime startDate = DateTime.now().add(const Duration(days: 1));
    DateTime endDate = DateTime.now().add(const Duration(days: 5));
    final startDateCtrl = TextEditingController(text: SafeCast.formatDate(startDate));
    final endDateCtrl = TextEditingController(text: SafeCast.formatDate(endDate));
    final daysCtrl = TextEditingController(text: '5');
    String substituteEmp = employees.length > 1
        ? employees[1]['name'].toString()
        : employees.first['name'].toString();
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [startDateCtrl, endDateCtrl, daysCtrl, reasonCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          final selectedEmp = employees.firstWhere(
            (e) => e['id'].toString() == selectedEmpId,
            orElse: () => employees.first,
          );
          final int remaining = SafeCast.toInt(selectedEmp['remainingDays']);
          final int requested = int.tryParse(daysCtrl.text.trim()) ?? 0;
          final bool isExceeded = requested > remaining && selectedType == 'إجازة سنوية اعتيادية';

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
                    child: const Icon(Icons.post_add_rounded, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('تقديم طلب إجازة جديد للموظف', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('اختر الموظف مقدم الطلب:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: selectedEmpId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          fillColor: AppColors.inputBackground,
                          filled: true,
                        ),
                        items: employees
                            .map((e) => DropdownMenuItem(
                                  value: e['id'].toString(),
                                  child: Text(
                                    '${e['name']} - ${e['systemRole']} (${e['branch']})',
                                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedEmpId = val);
                        },
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isExceeded ? Colors.red.shade50 : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isExceeded ? Colors.red : Colors.blue.shade300),
                        ),
                        child: Row(
                          children: [
                            Icon(isExceeded ? Icons.warning_amber_rounded : Icons.info_outline,
                                color: isExceeded ? Colors.red : Colors.blue.shade800, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'الرصيد الحالي المتاح للموظف: $remaining يوم. ${isExceeded ? "⚠️ التنبيه: الطلب يتجاوز الرصيد المتاح!" : ""}',
                                style: TextStyle(
                                  fontFamily: 'TajawalB',
                                  fontSize: 12,
                                  color: isExceeded ? Colors.red.shade900 : Colors.blue.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('نوع الإجازة المطلوبة:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: selectedType,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          fillColor: AppColors.inputBackground,
                          filled: true,
                        ),
                        items: _typeOptions
                            .where((t) => t != 'الكل')
                            .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13))))
                            .toList(),
                        onChanged: (val) => setDialogState(() => selectedType = val!),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: startDateCtrl,
                              readOnly: true,
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: startDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2030),
                                );
                                if (picked != null) {
                                  setDialogState(() {
                                    startDate = picked;
                                    if (endDate.isBefore(startDate)) endDate = startDate;
                                    startDateCtrl.text = SafeCast.formatDate(startDate);
                                    endDateCtrl.text = SafeCast.formatDate(endDate);
                                    daysCtrl.text = '${endDate.difference(startDate).inDays + 1}';
                                  });
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'تاريخ بداية الإجازة',
                                suffixIcon: const Icon(Icons.calendar_today, size: 18),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                filled: true,
                                fillColor: AppColors.inputBackground,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: endDateCtrl,
                              readOnly: true,
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: endDate.isBefore(startDate) ? startDate : endDate,
                                  firstDate: startDate,
                                  lastDate: DateTime(2030),
                                );
                                if (picked != null) {
                                  setDialogState(() {
                                    endDate = picked;
                                    endDateCtrl.text = SafeCast.formatDate(endDate);
                                    daysCtrl.text = '${endDate.difference(startDate).inDays + 1}';
                                  });
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'تاريخ انتهاء الإجازة',
                                suffixIcon: const Icon(Icons.calendar_today, size: 18),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                filled: true,
                                fillColor: AppColors.inputBackground,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: daysCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setDialogState(() {}),
                        decoration: InputDecoration(
                          labelText: 'إجمالي عدد أيام الإجازة',
                          suffixText: 'يوم',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: AppColors.inputBackground,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('الموظف البديل (المغطي للمهام):', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: substituteEmp,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          fillColor: AppColors.inputBackground,
                          filled: true,
                        ),
                        items: employees
                            .map((e) => DropdownMenuItem(
                                  value: e['name'].toString(),
                                  child: Text(e['name'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13), overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (val) => setDialogState(() => substituteEmp = val!),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: reasonCtrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'سبب الإجازة وملاحظات أخرى',
                          hintText: 'اكتب تبرير الطلب...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: AppColors.inputBackground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    final sParsed = DateTime.tryParse(startDateCtrl.text.trim());
                    final eParsed = DateTime.tryParse(endDateCtrl.text.trim());
                    if (sParsed != null && eParsed != null && eParsed.isBefore(sParsed)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تاريخ الانتهاء لا يمكن أن يسبق تاريخ البداية'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    final days = int.tryParse(daysCtrl.text.trim()) ?? 0;
                    if (days <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال عدد أيام صحيح أكبر من الصفر'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    try {
                      finProv.submitLeaveRequest(
                        empId: selectedEmpId,
                        leaveType: selectedType,
                        startDate: startDateCtrl.text.trim(),
                        endDate: endDateCtrl.text.trim(),
                        totalDays: days,
                        substituteEmp: substituteEmp,
                        reason: reasonCtrl.text,
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تقديم طلب الإجازة وإرساله إلى الإدارة للتحقق والاعتماد'),
                          backgroundColor: Color(0xFF0F6224),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text('إرسال الطلب', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showProcessApprovalDialog(FinancialProvider finProv, Map<String, dynamic> req, bool isApprove) {
    final noteCtrl = TextEditingController();
    final isUnpaid = req['leaveType'] == 'إجازة بدون راتب';
    bool addBonusOrDeduction = isUnpaid;
    String adjType = isUnpaid ? 'خصم جزاء/إجازة غير مدفوعة' : 'مكافأة انضباط وتغطية';
    // احتساب الخصم التناسبي للإجازة بدون راتب = (الراتب الشهري / 30) × عدد الأيام
    double defaultAmount = 350.0;
    if (isUnpaid) {
      final empId = req['empId']?.toString() ?? '';
      final days = SafeCast.toInt(req['totalDays'], 1).clamp(1, 365);
      final emp = finProv.hrEmployees.where((e) => e['id'] == empId).firstOrNull;
      final salary = emp != null ? SafeCast.toDouble(emp['salary']) : 0.0;
      if (salary > 0) {
        defaultAmount = SafeCast.roundMoney((salary / 30.0) * days);
      }
    }
    final amountCtrl = TextEditingController(text: defaultAmount.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [noteCtrl, amountCtrl],
        child: StatefulBuilder(
          builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Icon(isApprove ? Icons.check_circle_outline : Icons.cancel_outlined,
                      color: isApprove ? Colors.green : Colors.red, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isApprove ? 'اعتماد طلب الإجازة' : 'رفض طلب الإجازة',
                      style: const TextStyle(fontFamily: 'TajawalB', fontSize: 16),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6F8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('رقم الطلب: ${req['id']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                            Text('الموظف: ${req['empName']} (${req['role']})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                            Text('النوع: ${req['leaveType']} | الفترة: ${req['startDate']} إلى ${req['endDate']} (${req['totalDays']} يوم)',
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.primary)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(isApprove ? 'ملاحظات الاعتماد والتعليمات للموارد البشرية:' : 'سبب الرفض:',
                          style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: noteCtrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: isApprove ? 'اكتب ملاحظات الموافقة...' : 'اكتب سبب الرفض بالتفصيل للموظف...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: AppColors.inputBackground,
                        ),
                      ),
                      if (isApprove) ...[
                        const SizedBox(height: 14),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: addBonusOrDeduction,
                          title: const Text('ربط الطلب بتعديل في كشف المرتبات (بونص أو خصم)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                          subtitle: const Text('سيتم ترحيل المبلغ إلى الشاشة المالية لكشف المرتبات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          onChanged: (val) => setDialogState(() => addBonusOrDeduction = val ?? false),
                          activeColor: AppColors.primary,
                        ),
                        if (addBonusOrDeduction) ...[
                          DropdownButtonFormField<String>(
                            value: adjType,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'نوع المعاملة المالية',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              fillColor: AppColors.inputBackground,
                              filled: true,
                            ),
                            items: ['خصم جزاء/إجازة غير مدفوعة', 'مكافأة انضباط وتغطية', 'بونص عمل إضافي']
                                .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                                .toList(),
                            onChanged: (val) => setDialogState(() => adjType = val!),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'القيمة المالية (ر.س)',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              filled: true,
                              fillColor: AppColors.inputBackground,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isApprove ? const Color(0xFF0F6224) : Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    final adjAmt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                    if (isApprove && addBonusOrDeduction && adjAmt <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال قيمة مالية موجبة صالحة'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    try {
                      finProv.processLeaveRequest(
                        reqId: req['id'].toString(),
                        approve: isApprove,
                        approverNote: noteCtrl.text,
                        addAdjustment: isApprove && addBonusOrDeduction,
                        adjustmentType: adjType,
                        adjustmentAmount: adjAmt,
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isApprove
                              ? 'تم اعتماد إجازة الموظف ${req['empName']} وتحديث الحضور والرصيد والكشف المالي'
                              : 'تم رفض طلب الإجازة وإشعار الموظف'),
                          backgroundColor: isApprove ? const Color(0xFF0F6224) : Colors.red.shade800,
                        ),
                      );
                    } catch (e) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: Text(isApprove ? 'تأكيد الاعتماد' : 'تأكيد الرفض',
                      style: const TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = context.watch<FinancialProvider>();
    final allRequests = finProv.leaveRequests;
    final filtered = _filteredRequests(finProv);
    final linkedPayrollCount = allRequests.where((r) => r['linkedDeductionBonus'] != null).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['الموارد البشرية', 'إدارة الإجازات', 'طلبات وتصاريح الإجازات'],
            addButtonLabel: 'تقديم طلب إجازة جديد',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (val) => setState(() => _searchQuery = val),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () => _showNewRequestDialog(finProv),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.admin_panel_settings, color: AppColors.primary, size: 22),
                            ),
                            const SizedBox(width: 10),
                            const Text('مستوى الصلاحيات النشط:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                          ],
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _currentUserRolePermission,
                              isExpanded: true,
                              items: _userRoles
                                  .map((r) => DropdownMenuItem(
                                        value: r,
                                        child: Text(r, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: AppColors.primary), overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (val) => setState(() => _currentUserRolePermission = val!),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _canApproveReject ? Colors.green.shade50 : Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _canApproveReject ? Colors.green : Colors.amber),
                          ),
                          child: Text(
                            _canApproveReject ? 'يتوفر زر الاعتماد والرفض' : 'عرض وتصفح فقط',
                            style: TextStyle(
                              fontFamily: 'TajawalB',
                              fontSize: 11,
                              color: _canApproveReject ? Colors.green.shade800 : Colors.amber.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  LayoutBuilder(builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 600;
                    final isTablet = constraints.maxWidth < 900;
                    final cards = [
                      _buildRequestKpiCard('طلبات بانتظار الاعتماد', '${allRequests.where((r) => r['status'] == 'بانتظار الاعتماد').length} طلبات', Icons.pending_actions, Colors.orange.shade700),
                      _buildRequestKpiCard('إجازات معتمدة', '${allRequests.where((r) => r['status'] == 'معتمدة').length} طلبات', Icons.task_alt, Colors.green.shade700),
                      _buildRequestKpiCard('طلبات مرفوضة', '${allRequests.where((r) => r['status'] == 'مرفوضة').length} طلبات', Icons.block, Colors.red.shade700),
                      _buildRequestKpiCard('ربط تلقائي كشف المرتبات', '$linkedPayrollCount إجازات', Icons.account_balance_wallet_outlined, Colors.purple.shade700),
                    ];
                    if (isMobile) {
                      return Column(
                        children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)).toList(),
                      );
                    }
                    if (isTablet) {
                      return Column(
                        children: [
                          Row(children: [Expanded(child: cards[0]), const SizedBox(width: 12), Expanded(child: cards[1])]),
                          const SizedBox(height: 12),
                          Row(children: [Expanded(child: cards[2]), const SizedBox(width: 12), Expanded(child: cards[3])]),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 12),
                        Expanded(child: cards[1]),
                        const SizedBox(width: 12),
                        Expanded(child: cards[2]),
                        const SizedBox(width: 12),
                        Expanded(child: cards[3]),
                      ],
                    );
                  }),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedStatusFilter,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'حالة الطلب',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              fillColor: AppColors.inputBackground,
                              filled: true,
                            ),
                            items: _statusOptions
                                .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                                .toList(),
                            onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedTypeFilter,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'نوع الإجازة',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              fillColor: AppColors.inputBackground,
                              filled: true,
                            ),
                            items: _typeOptions
                                .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                                .toList(),
                            onChanged: (val) => setState(() => _selectedTypeFilter = val!),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
                        columns: const [
                          DataColumn(label: Text('رقم الطلب والموظف', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                          DataColumn(label: Text('نوع الإجازة والفترة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                          DataColumn(label: Text('الموظف البديل المغطي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                          DataColumn(label: Text('رصيد الموظف قبل الطلب', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                          DataColumn(label: Text('ربط المرتبات/الخصم', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                          DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                          DataColumn(label: Text('الاعتماد والإجراءات', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                        ],
                        rows: filtered.map((req) {
                          final String status = req['status']?.toString() ?? '';
                          return DataRow(cells: [
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                    child: const Icon(Icons.person_outline, color: AppColors.primary, size: 20),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(req['empName'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                      Text('${req['id']} | ${req['role']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(req['leaveType'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.primary)),
                                  Text('${req['startDate']} ➔ ${req['endDate']} (${req['totalDays']} يوم)',
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark)),
                                ],
                              ),
                            ),
                            DataCell(
                              Row(
                                children: [
                                  const Icon(Icons.swap_horiz, size: 16, color: Colors.blue),
                                  const SizedBox(width: 4),
                                  Text(req['substituteEmp'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                ],
                              ),
                            ),
                            DataCell(
                              Text('${req['remainingBalanceBefore']} يوم متاح', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                            ),
                            DataCell(
                              req['linkedDeductionBonus'] != null
                                  ? Chip(
                                      avatar: const Icon(Icons.attach_money, size: 14, color: Colors.white),
                                      label: Text(req['linkedDeductionBonus'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10, color: Colors.white)),
                                      backgroundColor: Colors.purple.shade700,
                                      padding: EdgeInsets.zero,
                                    )
                                  : const Text('لا يوجد تأثير', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                            ),
                            DataCell(_buildStatusBadge(status)),
                            DataCell(
                              Row(
                                children: [
                                  if (_canApproveReject && status == 'بانتظار الاعتماد') ...[
                                    IconButton(
                                      icon: const Icon(Icons.check_circle, color: Color(0xFF0F6224)),
                                      tooltip: 'اعتماد الطلب',
                                      onPressed: () => _showProcessApprovalDialog(finProv, req, true),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.cancel, color: Colors.red),
                                      tooltip: 'رفض الطلب',
                                      onPressed: () => _showProcessApprovalDialog(finProv, req, false),
                                    ),
                                  ],
                                  IconButton(
                                    icon: const Icon(Icons.info_outline, color: AppColors.textGray),
                                    tooltip: 'عرض تفاصيل الطلب',
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => Directionality(
                                          textDirection: TextDirection.rtl,
                                          child: AlertDialog(
                                            title: Text('تفاصيل طلب الإجازة ${req['id']}', style: const TextStyle(fontFamily: 'TajawalB')),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text('الموظف: ${req['empName']}', style: const TextStyle(fontFamily: 'TajawalR')),
                                                Text('الفرع: ${req['branch']}', style: const TextStyle(fontFamily: 'TajawalR')),
                                                Text('السبب: ${req['reason']}', style: const TextStyle(fontFamily: 'TajawalR')),
                                                Text('تاريخ التقديم: ${req['requestDate']}', style: const TextStyle(fontFamily: 'TajawalR')),
                                                if ((req['approverNote'] ?? '').toString().isNotEmpty) ...[
                                                  const SizedBox(height: 8),
                                                  Text('ملاحظة الاعتماد: ${req['approverNote']}',
                                                      style: const TextStyle(fontFamily: 'TajawalB', color: AppColors.primary)),
                                                ],
                                              ],
                                            ),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ]);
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

  Widget _buildRequestKpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: AppColors.textDark)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;
    switch (status) {
      case 'معتمدة':
        bg = Colors.green.shade50;
        fg = Colors.green.shade800;
        break;
      case 'بانتظار الاعتماد':
        bg = Colors.orange.shade50;
        fg = Colors.orange.shade900;
        break;
      case 'مرفوضة':
        bg = Colors.red.shade50;
        fg = Colors.red.shade800;
        break;
      default:
        bg = Colors.grey.shade100;
        fg = Colors.grey.shade800;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg),
      ),
      child: Text(status, style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: fg)),
    );
  }
}
