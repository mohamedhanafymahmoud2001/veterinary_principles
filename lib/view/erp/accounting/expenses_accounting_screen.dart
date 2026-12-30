import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/accounting_provider.dart';

import '../erp_shared_widgets.dart';

class ExpensesAccountingScreen extends StatefulWidget {
  const ExpensesAccountingScreen({super.key});

  @override
  State<ExpensesAccountingScreen> createState() => _ExpensesAccountingScreenState();
}

class _ExpensesAccountingScreenState extends State<ExpensesAccountingScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'الكل';
  String _selectedBranch = 'الكل';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final accProv = Provider.of<AccountingProvider>(context);
    final normQ = _searchQuery.trim().toLowerCase();

    final expenses = finProv.expenses.where((e) {
      final matchesCategory = _selectedCategory == 'الكل' || e['category'] == _selectedCategory;
      final matchesBranch = _selectedBranch == 'الكل' || (e['branch']?.toString() ?? '') == _selectedBranch;
      final stmt = (e['statement']?.toString() ?? '').toLowerCase();
      final id = (e['id']?.toString() ?? '').toLowerCase();
      final matchesSearch = normQ.isEmpty || stmt.contains(normQ) || id.contains(normQ);
      return matchesCategory && matchesBranch && matchesSearch;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, finProv, accProv),
              const SizedBox(height: 16),
              _buildFiltersBar(finProv),
              const SizedBox(height: 16),
              _buildExpensesTable(context, expenses, accProv),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, FinancialProvider finProv, AccountingProvider accProv) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.money_off_csred_outlined, color: Colors.redAccent, size: 24),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إدارة المصروفات والقيود المحاسبية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, color: AppColors.textDark)),
                    Text('إجمالي المصروفات المسجلة: ${finProv.totalExpenses.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                  ],
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () => _showAddExpenseDialog(context, finProv, accProv),
            icon: const Icon(Icons.add, size: 18, color: Colors.white),
            label: const Text('تسجيل مصروف جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersBar(FinancialProvider finProv) {
    const categories = ['الكل', 'كهرباء ومياه', 'رواتب', 'صيانة', 'إيجارات', 'تسويق', 'إنترنت واتصالات', 'إهلاك', 'مصروفات إدارية'];
    final branches = ['الكل', ClinicIdentity.mainBranchName, 'فرع حي الصناعية', 'المعمل المركزي', 'العيادة المتنقلة'];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 220, maxWidth: 420),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'بحث في بيان المصروف، رقم الفاتورة...',
                hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 16),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                fillColor: const Color(0xFFF8FAFC),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
          ),
          DropdownButton<String>(
            value: categories.contains(_selectedCategory) ? _selectedCategory : 'الكل',
            underline: const SizedBox.shrink(),
            items: categories.map((c) => DropdownMenuItem(value: c, child: Text('التصنيف: $c', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)))).toList(),
            onChanged: (val) => setState(() => _selectedCategory = val ?? 'الكل'),
          ),
          DropdownButton<String>(
            value: branches.contains(_selectedBranch) ? _selectedBranch : 'الكل',
            underline: const SizedBox.shrink(),
            items: branches.map((b) => DropdownMenuItem(value: b, child: Text('الفرع: $b', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)))).toList(),
            onChanged: (val) => setState(() => _selectedBranch = val ?? 'الكل'),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesTable(BuildContext context, List<Map<String, dynamic>> list, AccountingProvider accProv) {
    if (list.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: const Center(child: Text('لا توجد مصروفات مسجلة مطابقة للبحث', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray))),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
          columns: const [
            DataColumn(label: Text('رقم المصروف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
            DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
            DataColumn(label: Text('البيان والوصف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
            DataColumn(label: Text('التصنيف المحاسبي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
            DataColumn(label: Text('الفرع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
            DataColumn(label: Text('المبلغ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
            DataColumn(label: Text('طريقة الدفع والحساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
            DataColumn(label: Text('المرفقات والقيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
          ],
          rows: list.map((exp) {
            final stmt = exp['statement']?.toString() ?? '';
            final amt = SafeCast.toDouble(exp['amount']);
            final hasJe = accProv.journalEntries.any((j) =>
                j.statement.contains(stmt) && (j.totalDebit - amt).abs() < 0.05);
            return DataRow(
              cells: [
                DataCell(Text(exp['id']?.toString() ?? '-', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary))),
                DataCell(Text(exp['date']?.toString() ?? '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                DataCell(Text(stmt, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                    child: Text(exp['category']?.toString() ?? '-', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                  ),
                ),
                DataCell(Text(exp['branch']?.toString() ?? '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                DataCell(Text('${amt.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red))),
                DataCell(Text('${exp['paymentMethod'] ?? '-'} - ${exp['accountUsed'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                DataCell(
                  Row(
                    children: [
                      if (exp['hasAttachment'] == true)
                        const Icon(Icons.attach_file, size: 16, color: Colors.blue)
                      else
                        const Icon(Icons.link_off, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: (hasJe ? Colors.green : Colors.orange).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          hasJe ? 'قيد آلي مرحل' : 'مسجل بالمصروفات',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 9, color: hasJe ? Colors.green : Colors.orange.shade800),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, FinancialProvider finProv, AccountingProvider accProv) {
    final statementCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String category = 'كهرباء ومياه';
    String branch = ClinicIdentity.mainBranchName;
    final accounts = [
      ...finProv.treasuries.map((t) => t['name'].toString()),
      ...finProv.bankAccounts.map((b) => b['name'].toString()),
    ];
    String accountUsed = accounts.isNotEmpty ? accounts.first : 'البنك الأهلي السعودي (SNB)';
    bool includeVat = false;

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [statementCtrl, amountCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setDlgState) => AlertDialog(
            title: const Text('تسجيل قيد مصروف جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: statementCtrl, decoration: const InputDecoration(labelText: 'بيان المصروف (مثال: فاتورة كهرباء الفرع)', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ الإجمالي (ر.س)', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'تصنيف المصروف المحاسبي', border: OutlineInputBorder()),
                    items: const ['كهرباء ومياه', 'رواتب', 'صيانة', 'إيجارات', 'تسويق', 'إنترنت واتصالات', 'إهلاك', 'مصروفات إدارية']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setDlgState(() => category = v!),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: branch,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'الفرع', border: OutlineInputBorder()),
                    items: [ClinicIdentity.mainBranchName, 'فرع حي الصناعية', 'المعمل المركزي', 'العيادة المتنقلة']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setDlgState(() => branch = v!),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: accounts.contains(accountUsed) ? accountUsed : accounts.firstOrNull,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'الحساب المخصوم منه (خزينة/بنك)', border: OutlineInputBorder()),
                    items: accounts.map((a) => DropdownMenuItem(value: a, child: Text(a, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setDlgState(() => accountUsed = v ?? accountUsed),
                  ),
                  const SizedBox(height: 6),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: includeVat,
                    title: const Text('شامل ضريبة مدخلات 15%', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                    onChanged: (v) => setDlgState(() => includeVat = v ?? false),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  final amt = SafeCast.toDouble(amountCtrl.text);
                  if (statementCtrl.text.trim().isEmpty || amt <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('يرجى إدخال بيان المصروف ومبلغ أكبر من الصفر'), backgroundColor: Colors.red),
                    );
                    return;
                  }
                  try {
                    if (accProv.isPeriodClosed(DateTime.now())) {
                      throw Exception('الفترة المحاسبية الحالية مغلقة — لا يمكن تسجيل مصروف جديد');
                    }
                    accProv.recordExpenseEntry(
                      statement: statementCtrl.text.trim(),
                      category: category,
                      amount: amt,
                      accountUsed: accountUsed,
                      branch: branch,
                      createdBy: 'المحاسب المسؤول',
                      vatRate: includeVat ? 0.15 : 0.0,
                      includesVat: includeVat,
                    );
                    finProv.addExpense(
                      statement: statementCtrl.text.trim(),
                      category: category,
                      amount: amt,
                      date: SafeCast.formatDate(DateTime.now()),
                      branch: branch,
                      paymentMethod: accountUsed.contains('خزينة') ? 'خزينة' : 'تحويل بنكي',
                      accountUsed: accountUsed,
                    );
                    Navigator.pop(ctx);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                    );
                  }
                },
                child: const Text('تسجيل القيد والاعتماد'),
              ),
            ],
          ),
        ),
      )),
    );
  }
}
