import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedMonth = 'أغسطس 2026';
  String _selectedStatusFilter = 'الكل';
  String _selectedBranchFilter = 'الكل';

  final List<String> _statusOptions = ['الكل', 'تم الصرف', 'قيد المعالجة', 'بانتظار الاعتماد'];
  final List<String> _branchOptions = ['الكل', 'فرع الرياض الرئيسي', 'فرع جدة', 'فرع الدمام'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _availableMonths(AccountingProvider accProv) {
    final set = <String>{
      ...accProv.periods.map((p) => p.name),
      'أغسطس 2026',
      'سبتمبر 2026',
      'أكتوبر 2026',
      'نوفمبر 2026',
      'ديسمبر 2026',
      'يوليو 2026',
      'يونيو 2026',
    };
    return set.toList();
  }

  String _safeInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'م';
    if (trimmed.length == 1) return trimmed;
    return trimmed.substring(0, 2);
  }

  DateTime _resolvePeriodDate(String monthLabel) {
    const months = {
      'يناير': 1, 'فبراير': 2, 'مارس': 3, 'أبريل': 4, 'مايو': 5, 'يونيو': 6,
      'يوليو': 7, 'أغسطس': 8, 'سبتمبر': 9, 'أكتوبر': 10, 'نوفمبر': 11, 'ديسمبر': 12,
    };
    final parts = monthLabel.trim().split(RegExp(r'\s+'));
    int? m;
    int? y;
    for (final p in parts) {
      if (months.containsKey(p)) m = months[p];
      final yr = int.tryParse(p);
      if (yr != null && yr >= 2020 && yr <= 2100) y = yr;
    }
    if (m != null && y != null) return DateTime(y, m, 15);
    return DateTime.now();
  }

  Future<void> _postPayrollToAccounting() async {
    final accProv = context.read<AccountingProvider>();
    final finProv = context.read<FinancialProvider>();
    final periodDate = _resolvePeriodDate(_selectedMonth);
    if (accProv.isPeriodClosed(periodDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('الفترة المالية ($_selectedMonth) مغلقة — لا يمكن ترحيل مسير الرواتب'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final cleanMonth = _selectedMonth.trim();
    final pending = finProv.hrPayrollItems.where((item) {
      if (_selectedBranchFilter != 'الكل' && item['branch'] != _selectedBranchFilter) {
        return false;
      }
      final paidPeriods = (item['paidPeriods'] as List?)?.map((e) => e.toString()).toList() ?? const [];
      if (paidPeriods.isNotEmpty) {
        return !paidPeriods.contains(cleanMonth);
      }
      if (item['status'] != 'تم الصرف') return true;
      final lastPaid = (item['lastPaidPeriod'] ?? 'أغسطس 2026').toString().trim();
      return lastPaid.isNotEmpty && lastPaid != cleanMonth;
    }).toList();

    if (pending.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('جميع الرواتب المحددة لفترة $_selectedMonth مصروفة ومرحلة مسبقاً'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final allAccounts = [
      ...finProv.bankAccounts.map((b) => b['name'].toString()),
      ...finProv.treasuries.map((t) => t['name'].toString()),
    ];
    if (allAccounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد حساب بنكي أو خزينة متاحة للصرف'), backgroundColor: Colors.red),
      );
      return;
    }

    String selectedAccount = allAccounts.first;
    final totalNet = SafeCast.roundMoney(
      pending.fold<double>(0.0, (s, i) => s + SafeCast.toDouble(i['netSalary'])),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('تأكيد صرف وترحيل مسير الرواتب', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
            content: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الفترة: $_selectedMonth | عدد الموظفين غير المصروف لهم: ${pending.length}'),
                  const SizedBox(height: 6),
                  Text(
                    'إجمالي صافي الصرف: ${totalNet.toStringAsFixed(2)} ر.س',
                    style: const TextStyle(fontFamily: 'TajawalB', color: AppColors.primary, fontSize: 14),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: selectedAccount,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'الحساب البنكي / الخزينة للصرف', border: OutlineInputBorder()),
                    items: allAccounts.map((a) => DropdownMenuItem(value: a, child: Text(a, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (val) => setDialogState(() => selectedAccount = val!),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('تأكيد الصرف والترحيل'),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    final Map<String, double> analyticDistribution = {};
    for (final item in pending) {
      final dept = item['role'].toString();
      analyticDistribution[dept] = (analyticDistribution[dept] ?? 0.0) + SafeCast.toDouble(item['netSalary']);
    }

    try {
      final branchLabel = _selectedBranchFilter == 'الكل' ? ClinicIdentity.mainBranchName : _selectedBranchFilter;
      if (accProv.isPeriodClosed(periodDate)) {
        throw Exception('الفترة المحاسبية ($_selectedMonth) مغلقة — تعذر صرف وترحيل مسير الرواتب');
      }
      // التحقق من عدم تكرار ترحيل مسير هذا الفرع مسبقاً قبل خصم النقدية
      if (accProv.journalEntries.any((e) =>
          e.source == EntrySource.payroll &&
          e.status != EntryStatus.cancelled &&
          !accProv.isJournalEntryReversed(e.entryNumber) &&
          e.statement.contains('فترة ${_selectedMonth.trim()}') &&
          e.statement.contains('مسير رواتب') &&
          e.branch.trim() == branchLabel.trim())) {
        throw Exception('تم ترحيل قيد مسير رواتب فترة $_selectedMonth ($branchLabel) مسبقاً');
      }

      // خصم الخزينة/البنك أولاً لضمان توفر السيولة قبل اعتماد القيد، ثم ترحيل قيدي الاستحقاق والصرف النقدي
      final settledItems = finProv.settleHrPayroll(
        accountUsed: selectedAccount,
        onlyBranch: _selectedBranchFilter,
        periodName: _selectedMonth,
      );
      accProv.createPayrollJournalEntry(
        periodName: _selectedMonth,
        payrollItems: settledItems,
        branch: branchLabel,
        costCenter: 'CC-200',
        createdBy: 'HR System',
        analyticDistribution: analyticDistribution,
        paidFromAccount: selectedAccount,
        entryDate: periodDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم صرف وترحيل مسير رواتب ($_selectedMonth) بمبلغ ${totalNet.toStringAsFixed(2)} ر.س بنجاح'),
            backgroundColor: const Color(0xFF0F6224),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<Map<String, dynamic>> _filteredPayroll(FinancialProvider finProv) {
    final q = _searchQuery.trim().toLowerCase();
    return finProv.hrPayrollItems.where((item) {
      final matchesSearch = q.isEmpty ||
          item['empName'].toString().toLowerCase().contains(q) ||
          item['empId'].toString().toLowerCase().contains(q) ||
          item['role'].toString().toLowerCase().contains(q);
      final matchesStatus = _selectedStatusFilter == 'الكل' || item['status'] == _selectedStatusFilter;
      final matchesBranch = _selectedBranchFilter == 'الكل' || item['branch'] == _selectedBranchFilter;
      return matchesSearch && matchesStatus && matchesBranch;
    }).toList();
  }

  void _showAddAdjustmentDialog(FinancialProvider finProv) {
    final payrollItems = finProv.hrPayrollItems;
    if (payrollItems.isEmpty) return;

    String selectedEmpName = payrollItems.first['empName'].toString();
    String type = 'بونص مكافأة';
    String category = 'تميز وإنجاز عمل';
    final amountCtrl = TextEditingController(text: '300');
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [amountCtrl, reasonCtrl], child: StatefulBuilder(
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
                    child: const Icon(Icons.stars, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('إضافة بونص أو خصم مالية جديد للموظف', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: selectedEmpName,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'اختر الموظف', border: OutlineInputBorder()),
                        items: payrollItems
                            .map((p) => DropdownMenuItem(
                                  value: p['empName'].toString(),
                                  child: Text(p['empName'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13), overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (val) => setDialogState(() => selectedEmpName = val!),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: type,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'نوع العملية', border: OutlineInputBorder()),
                              items: ['بونص مكافأة', 'خصم جزاء']
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13))))
                                  .toList(),
                              onChanged: (val) => setDialogState(() => type = val!),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: amountCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'المبلغ (ر.س)', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: category,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'تصنيف المعاملة', border: OutlineInputBorder()),
                        items: ['تميز وإنجاز عمل', 'تغطية إجازات بديلة', 'تأخير حضور', 'غياب بدون عذر', 'خصم إجازة غير مدفوعة']
                            .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13))))
                            .toList(),
                        onChanged: (val) => setDialogState(() => category = val!),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: reasonCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'ملاحظات وتفاصيل القرار الإداري', border: OutlineInputBorder()),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                    if (amount <= 0 || !amount.isFinite) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال مبلغ صحيح أكبر من الصفر'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    try {
                      finProv.applyHrAdjustment(
                        empName: selectedEmpName,
                        isBonus: type == 'بونص مكافأة',
                        amount: amount,
                        category: category,
                        notes: reasonCtrl.text.trim().isEmpty ? 'معاملة مالية جديدة' : reasonCtrl.text.trim(),
                        periodName: _selectedMonth,
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('تمت إضافة $type للموظف $selectedEmpName بنجاح وتحديث الكشف'),
                          backgroundColor: const Color(0xFF0F6224),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString().replaceAll('Exception: ', '')),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text('حفظ واحتساب', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showAdjustmentsLedgerDialog(FinancialProvider finProv) {
    final ledger = finProv.hrAdjustmentsLedger;
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.history_edu, color: AppColors.primary, size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text('سجل وتفاصيل البونص والخصومات المرتبطة بالإجازات والحضور', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
              ),
            ],
          ),
          content: SizedBox(
            width: 700,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
                  columns: const [
                    DataColumn(label: Text('الموظف والمعاملة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('النوع والتصنيف', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('المبلغ', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('السبب والتفاصيل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                  ],
                  rows: ledger.map((adj) {
                    final bool isBonus = adj['type'] == 'بونص مكافأة';
                    return DataRow(cells: [
                      DataCell(Text(adj['empName'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isBonus ? Colors.green.shade50 : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: isBonus ? Colors.green : Colors.red),
                          ),
                          child: Text(
                            '${adj['type']} (${adj['category']})',
                            style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: isBonus ? Colors.green.shade800 : Colors.red.shade800),
                          ),
                        ),
                      ),
                      DataCell(Text('${adj['amount']} ر.س', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: isBonus ? Colors.green.shade800 : Colors.red))),
                      DataCell(Text(adj['date'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                      DataCell(Text(adj['notes'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
          ],
        ),
      ),
    );
  }

  Future<void> _exportPayrollRegister(List<Map<String, dynamic>> items) async {
    try {
      final todayStr = SafeCast.formatDate(DateTime.now());
      final totalNet = items.fold<double>(0.0, (s, i) => s + SafeCast.toDouble(i['netSalary']));
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'payroll_register_${DateTime.now().millisecondsSinceEpoch}',
        docTitle: 'كشف مسير الرواتب الشهري - $_selectedMonth',
        bannerTitle: 'مسير رواتب العاملين المعتمد - WPS Payroll Register',
        docNumber: 'PAY-${DateTime.now().year}',
        rightColumnPairs: [
          MapEntry('الشهر / الفترة', _selectedMonth),
          MapEntry('الفرع', _selectedBranchFilter),
        ],
        leftColumnPairs: [
          MapEntry('تاريخ الإصدار', todayStr),
          MapEntry('عدد الموظفين', '${items.length}'),
        ],
        sections: [
          OfficialDocumentSection(
            title: 'تفاصيل مسير الرواتب (Salary Sheet)',
            headers: const ['الرقم', 'الموظف', 'الأساسي والبدلات', 'الإضافي والبونص', 'الاستقطاعات', 'الصافي (ر.س)', 'الحالة'],
            rows: items
                .map((it) => [
                      it['empId'].toString(),
                      it['empName'].toString(),
                      (SafeCast.toDouble(it['basicSalary']) + SafeCast.toDouble(it['allowances'])).toStringAsFixed(2),
                      (SafeCast.toDouble(it['overtime']) + SafeCast.toDouble(it['bonus'])).toStringAsFixed(2),
                      SafeCast.toDouble(it['deductions']).toStringAsFixed(2),
                      SafeCast.toDouble(it['netSalary']).toStringAsFixed(2),
                      it['status'].toString(),
                    ])
                .toList(),
          ),
        ],
        summaryRows: [
          MapEntry('إجمالي صافي الرواتب', '${totalNet.toStringAsFixed(2)} ر.س'),
        ],
        directorLabel: 'إدارة الموارد البشرية والمالية',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم تصدير مسير الرواتب للطباعة/WPS: $path'), backgroundColor: const Color(0xFF0F6224)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تصدير المسير: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showPayslipDialog(Map<String, dynamic> item) {
    final basic = SafeCast.toDouble(item['basicSalary']);
    final allowances = SafeCast.toDouble(item['allowances']);
    final overtime = SafeCast.toDouble(item['overtime']);
    final bonus = SafeCast.toDouble(item['bonus']);
    final deductions = SafeCast.toDouble(item['deductions']);
    final net = SafeCast.toDouble(item['netSalary']);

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
                child: const Icon(Icons.receipt_long, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('قسيمة راتب موظف (Payslip)',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
                    Text('مسير شهر: $_selectedMonth',
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            _safeInitials(item['empName'].toString()),
                            style: const TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['empName'].toString(),
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                              Text('${item['role']} - ${item['empId']}',
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                              Text(item['branch'].toString(),
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('تفاصيل المستحقات والبونص (Earnings):',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F6224))),
                  const SizedBox(height: 8),
                  _buildPayslipLine('الراتب الأساسي', '${basic.toStringAsFixed(2)} ريال'),
                  _buildPayslipLine('بدلات السكن والنقل', '${allowances.toStringAsFixed(2)} ريال'),
                  _buildPayslipLine('ساعات العمل الإضافية', '${overtime.toStringAsFixed(2)} ريال'),
                  if (bonus > 0)
                    _buildPayslipLine('البونص ومكافآت الانضباط والتغطية', '+ ${bonus.toStringAsFixed(2)} ريال', isPositive: true),
                  const Divider(height: 24),
                  const Text('تفاصيل الاستقطاعات والخصومات (Deductions):',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red)),
                  const SizedBox(height: 8),
                  _buildPayslipLine('تأمينات اجتماعية / استقطاعات وقيد جزاءات الإجازات', '- ${deductions.toStringAsFixed(2)} ريال', isNegative: true),
                  const Divider(height: 24, thickness: 1.5),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'صافي الراتب المستحق للصرف:',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                        Text(
                          '${net.toStringAsFixed(2)} ريال',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  final dateStr = SafeCast.formatDate(DateTime.now());
                  final empId = item['empId']?.toString() ?? 'EMP';
                  final path = await LabExportService.exportOfficialDocumentHtml(
                    filePrefix: 'payslip_$empId',
                    docTitle: 'قسيمة راتب - ${item['empName']}',
                    bannerTitle: 'قسيمة راتب موظف - Employee Salary Payslip',
                    docNumber: 'PAY-$empId',
                    rightColumnPairs: [
                      MapEntry('اسم الموظف', item['empName']?.toString() ?? '-'),
                      MapEntry('المسمى الوظيفي', item['role']?.toString() ?? '-'),
                      MapEntry('الفرع', item['branch']?.toString() ?? '-'),
                    ],
                    leftColumnPairs: [
                      MapEntry('الرقم الوظيفي', empId),
                      MapEntry('الشهر', _selectedMonth),
                      MapEntry('تاريخ الإصدار', dateStr),
                    ],
                    sections: [
                      OfficialDocumentSection(
                        title: 'تفاصيل المستحقات والاستقطاعات (Earnings & Deductions)',
                        headers: const ['البند', 'النوع', 'المبلغ (ر.س)'],
                        rows: [
                          ['الراتب الأساسي', 'استحقاق', basic.toStringAsFixed(2)],
                          ['بدلات السكن والنقل', 'استحقاق', allowances.toStringAsFixed(2)],
                          ['ساعات العمل الإضافية', 'استحقاق', overtime.toStringAsFixed(2)],
                          ['البونص والمكافآت', 'استحقاق', bonus.toStringAsFixed(2)],
                          ['تأمينات واستقطاعات', 'استقطاع', '-${deductions.toStringAsFixed(2)}'],
                        ],
                      ),
                    ],
                    summaryRows: [
                      MapEntry('صافي الراتب المستحق للصرف', '${net.toStringAsFixed(2)} ر.س'),
                    ],
                    directorLabel: 'إدارة الموارد البشرية / المدير المالي',
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم تصدير قسيمة الراتب للطباعة/PDF: $path'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تعذر تصدير القسيمة: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              icon: const Icon(Icons.print_outlined, size: 16, color: AppColors.primary),
              label: const Text('طباعة القسيمة', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayslipLine(String title, String amount, {bool isNegative = false, bool isPositive = false}) {
    Color amountColor = AppColors.textDark;
    if (isNegative) amountColor = Colors.red;
    if (isPositive) amountColor = const Color(0xFF0F6224);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textDark))),
          Text(amount, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: amountColor)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = context.watch<FinancialProvider>();
    final accProv = context.watch<AccountingProvider>();
    final months = _availableMonths(accProv);
    if (!months.contains(_selectedMonth) && months.isNotEmpty) {
      _selectedMonth = months.first;
    }

    final filtered = _filteredPayroll(finProv);
    final double totalBasic = filtered.fold(0.0, (sum, i) => sum + SafeCast.toDouble(i['basicSalary']));
    final double totalAllowances = filtered.fold(0.0, (sum, i) => sum + SafeCast.toDouble(i['allowances']));
    final double totalOvertime = filtered.fold(0.0, (sum, i) => sum + SafeCast.toDouble(i['overtime']));
    final double totalBonus = filtered.fold(0.0, (sum, i) => sum + SafeCast.toDouble(i['bonus']));
    final double totalDeductions = filtered.fold(0.0, (sum, i) => sum + SafeCast.toDouble(i['deductions']));
    final double totalNet = filtered.fold(0.0, (sum, i) => sum + SafeCast.toDouble(i['netSalary']));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['الموارد البشرية', 'كشف المرتبات والخصومات والبونص'],
            addButtonLabel: 'تصدير مسير الرواتب',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () => _exportPayrollRegister(filtered),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            color: const Color(0xFFF4F6F8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F6224),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                icon: const Icon(Icons.account_balance_outlined, size: 18),
                label: const Text('ترحيل مسير الرواتب للمحاسبة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                onPressed: _postPayrollToAccounting,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.stars, color: AppColors.primary, size: 24),
                            SizedBox(width: 10),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('نظام إدارة البونص والخصومات المرتبط بالحضور والإجازات', style: TextStyle(fontFamily: 'TajawalB', fontSize: 14)),
                                  Text('يمكنك إضافة مكافآت تميز أو جزاءات خصم وتنعكس مباشرة على صافي المرتبات.', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary)),
                              onPressed: () => _showAdjustmentsLedgerDialog(finProv),
                              icon: const Icon(Icons.history, color: AppColors.primary, size: 18),
                              label: const Text('سجل البونص والخصومات', style: TextStyle(fontFamily: 'TajawalB', color: AppColors.primary, fontSize: 12)),
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                              onPressed: () => _showAddAdjustmentDialog(finProv),
                              icon: const Icon(Icons.add, color: Colors.white, size: 18),
                              label: const Text('إضافة بونص / خصم', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 12)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 700;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildKpiCard(
                          title: 'إجمالي الأساسيات والبدلات',
                          value: '${(totalBasic + totalAllowances).toStringAsFixed(0)} ر.س',
                          icon: Icons.account_balance_outlined,
                          color: const Color(0xFF1976D2),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'إجمالي البونص والإضافي',
                          value: '${(totalOvertime + totalBonus).toStringAsFixed(0)} ر.س',
                          icon: Icons.add_chart_outlined,
                          color: const Color(0xFF2E7D32),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'إجمالي الخصومات والجزاءات',
                          value: '${totalDeductions.toStringAsFixed(0)} ر.س',
                          icon: Icons.remove_circle_outline,
                          color: Colors.red,
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'صافي كشف المرتبات النهائي',
                          value: '${totalNet.toStringAsFixed(0)} ر.س',
                          icon: Icons.monetization_on_outlined,
                          color: AppColors.primary,
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: LayoutBuilder(
                      builder: (context, barConstraints) {
                        final isNarrow = barConstraints.maxWidth < 520;
                        final monthPicker = SizedBox(
                          width: isNarrow ? barConstraints.maxWidth : 280,
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_month_outlined, size: 18, color: AppColors.primary),
                              const SizedBox(width: 8),
                              const Text('مسير شهر: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                              Expanded(
                                child: DropdownButton<String>(
                                  value: _selectedMonth,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                  items: months
                                      .map((m) => DropdownMenuItem(
                                            value: m,
                                            child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis),
                                          ))
                                      .toList(),
                                  onChanged: (val) => setState(() => _selectedMonth = val!),
                                ),
                              ),
                            ],
                          ),
                        );
                        final branchFilter = SizedBox(
                          width: isNarrow ? barConstraints.maxWidth : 220,
                          child: Row(
                            children: [
                              const Text('الفرع: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                              Expanded(
                                child: DropdownButton<String>(
                                  value: _selectedBranchFilter,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                                  items: _branchOptions
                                      .map((b) => DropdownMenuItem(
                                            value: b,
                                            child: Text(b, maxLines: 1, overflow: TextOverflow.ellipsis),
                                          ))
                                      .toList(),
                                  onChanged: (val) => setState(() => _selectedBranchFilter = val!),
                                ),
                              ),
                            ],
                          ),
                        );
                        final statusFilter = SizedBox(
                          width: isNarrow ? barConstraints.maxWidth : 220,
                          child: Row(
                            children: [
                              const Text('حالة المسير: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                              Expanded(
                                child: DropdownButton<String>(
                                  value: _selectedStatusFilter,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                                  items: _statusOptions
                                      .map((s) => DropdownMenuItem(
                                            value: s,
                                            child: Text(s, maxLines: 1, overflow: TextOverflow.ellipsis),
                                          ))
                                      .toList(),
                                  onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                                ),
                              ),
                            ],
                          ),
                        );
                        return Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            monthPicker,
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [branchFilter, statusFilter],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                        horizontalMargin: 16,
                        columnSpacing: 24,
                        columns: const [
                          DataColumn(label: Text('الموظف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الوظيفة والفرع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الأساسي + البدلات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('البونص / الإضافي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الخصومات والجزاءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('صافي الراتب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                        ],
                        rows: filtered.map((item) {
                          Color badgeColor;
                          if (item['status'] == 'تم الصرف') {
                            badgeColor = const Color(0xFF2E7D32);
                          } else if (item['status'] == 'قيد المعالجة') {
                            badgeColor = const Color(0xFFED6C02);
                          } else {
                            badgeColor = AppColors.primary;
                          }

                          final basicPlusAllowances = SafeCast.toDouble(item['basicSalary']) + SafeCast.toDouble(item['allowances']);
                          final bonusPlusOt = SafeCast.toDouble(item['overtime']) + SafeCast.toDouble(item['bonus']);
                          final deductions = SafeCast.toDouble(item['deductions']);
                          final netSalary = SafeCast.toDouble(item['netSalary']);

                          return DataRow(
                            cells: [
                              DataCell(
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['empName'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13)),
                                    Text(item['empId'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  ],
                                ),
                              ),
                              DataCell(
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['role'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                    Text(item['branch'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  ],
                                ),
                              ),
                              DataCell(Text('${basicPlusAllowances.toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                              DataCell(
                                Text(
                                  '+ ${bonusPlusOt.toStringAsFixed(0)} ر.س',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF0F6224)),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '- ${deductions.toStringAsFixed(0)} ر.س',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '${netSalary.toStringAsFixed(0)} ر.س',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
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
                                    item['status'].toString(),
                                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: badgeColor, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              DataCell(
                                IconButton(
                                  icon: const Icon(Icons.receipt_long_outlined, color: AppColors.primary),
                                  tooltip: 'عرض قسيمة الراتب',
                                  onPressed: () => _showPayslipDialog(item),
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
                Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
