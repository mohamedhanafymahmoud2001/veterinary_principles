import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/al_mabadi_document_frame.dart';
import '../../../compnanet/app_colors.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../services/lab_export_service.dart';

class FinancialReportsViewsScreen extends StatefulWidget {
  final int initialReportTab; // 0: Trial Balance, 1: General Ledger, 2: Income Statement, 3: Balance Sheet, 4: Cash Flow
  const FinancialReportsViewsScreen({super.key, this.initialReportTab = 0});

  @override
  State<FinancialReportsViewsScreen> createState() => _FinancialReportsViewsScreenState();
}

class _FinancialReportsViewsScreenState extends State<FinancialReportsViewsScreen> {
  late int _activeTab;
  String _selectedLedgerAccountId = 'ALL';
  String _ledgerSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialReportTab;
  }

  @override
  void didUpdateWidget(covariant FinancialReportsViewsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialReportTab != widget.initialReportTab) {
      setState(() => _activeTab = widget.initialReportTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accProv = Provider.of<AccountingProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isDesktop = constraints.maxWidth >= 900;
          final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
          final bool isMobile = constraints.maxWidth < 600;
          final double horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
          final double headerFontSize = isDesktop ? 18 : (isTablet ? 16 : 14);

          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─────────────────────────────────────────────────────────────────
                  // HEADER & NAVIGATION TABS
                  // ─────────────────────────────────────────────────────────────────
                  _buildHeader(isDesktop, isTablet, isMobile, headerFontSize),
                  const SizedBox(height: 16),
                  _buildTabsBar(),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // REPORT VIEW CONTENT
                  // ─────────────────────────────────────────────────────────────────
                  if (_activeTab == 0) _buildTrialBalanceView(accProv, isDesktop, isTablet, isMobile),
                  if (_activeTab == 1) _buildGeneralLedgerView(accProv, isDesktop, isTablet, isMobile),
                  if (_activeTab == 2) _buildIncomeStatementView(accProv, isDesktop, isTablet, isMobile),
                  if (_activeTab == 3) _buildBalanceSheetView(accProv, isDesktop, isTablet, isMobile),
                  if (_activeTab == 4) _buildCashFlowView(accProv, isDesktop, isTablet, isMobile),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(bool isDesktop, bool isTablet, bool isMobile, double headerFontSize) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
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
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.assessment_outlined, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التقارير والقوائم المالية الختامية (Financial Reports)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      'ميزان المراجعة، الأستاذ العام، قائمة الدخل P&L، الميزانية العمومية Balance Sheet، والتدفقات النقدية',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: headerFontSize - 6, color: AppColors.textGray),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showPrintPreviewDialog(isPdf: false),
                icon: const Icon(Icons.print, size: 16),
                label: Text('طباعة التقرير', style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 10 : 12)),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _showPrintPreviewDialog(isPdf: true),
                icon: const Icon(Icons.picture_as_pdf, size: 16),
                label: Text('تصدير PDF', style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 10 : 12)),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12, vertical: isDesktop ? 12 : 10)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabsBar() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildTabBtn(0, 'ميزان المراجعة (Trial Balance)', Icons.balance_outlined),
            const SizedBox(width: 6),
            _buildTabBtn(1, 'الأستاذ العام (General Ledger)', Icons.menu_book_outlined),
            const SizedBox(width: 6),
            _buildTabBtn(2, 'قائمة الدخل (P&L)', Icons.analytics_outlined),
            const SizedBox(width: 6),
            _buildTabBtn(3, 'الميزانية العمومية', Icons.account_balance_outlined),
            const SizedBox(width: 6),
            _buildTabBtn(4, 'التدفقات النقدية', Icons.payments_outlined),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBtn(int index, String label, IconData icon) {
    final selected = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: selected ? Colors.white : AppColors.textGray),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal, color: selected ? Colors.white : AppColors.textDark)),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 1. TRIAL BALANCE VIEW (ميزان المراجعة)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildTrialBalanceView(AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile) {
    final report = accProv.trialBalanceReport;
    final isBalanced = accProv.isTrialBalanceBalanced;

    double totalDebitSum = report.fold(0.0, (s, r) => s + (r['debit'] as double));
    double totalCreditSum = report.fold(0.0, (s, r) => s + (r['credit'] as double));

    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ميزان المراجعة بالأرصدة والحركات (Trial Balance)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: isDesktop ? 14 : 12, color: AppColors.textDark)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isBalanced ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isBalanced ? '✓ ميزان المراجعة متوازن (Balanced)' : '⚠️ انحراف غير متوازن (Unbalanced)',
                  style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: isMobile ? 9 : 11, color: isBalanced ? Colors.green : Colors.red),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Responsive: DataTable on desktop, Card list on mobile
          if (isDesktop || isTablet)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('كود الحساب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('اسم الحساب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الجانب المدين', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الجانب الدائن', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('رصيد الإغلاق النهائي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                ],
                rows: [
                  ...report.map((r) {
                    return DataRow(cells: [
                      DataCell(Text(r['code'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                      DataCell(Text(r['name'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                      DataCell(Text((r['debit'] as double) > 0 ? '${(r['debit'] as double).toStringAsFixed(2)} ر.س' : '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green))),
                      DataCell(Text((r['credit'] as double) > 0 ? '${(r['credit'] as double).toStringAsFixed(2)} ر.س' : '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.red))),
                      DataCell(Text('${(r['balance'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                    ]);
                  }),
                  // Total Summary Row
                  DataRow(
                    color: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                    cells: [
                      const DataCell(Text('الإجمالي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                      const DataCell(Text('إجمالي ميزان المراجعة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                      DataCell(Text('${totalDebitSum.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green))),
                      DataCell(Text('${totalCreditSum.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red))),
                      DataCell(Text('${(totalDebitSum - totalCreditSum).abs().toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                    ],
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                ...report.map((r) => _buildTrialBalanceCard(r)),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الإجمالي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('${totalDebitSum.toStringAsFixed(2)} ر.س / ${totalCreditSum.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTrialBalanceCard(Map<String, dynamic> r) {
    final isDebit = (r['debit'] as double) > 0;
    final isCredit = (r['credit'] as double) > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(r['code'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12)),
              Text('${(r['balance'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          Text(r['name'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textGray)),
          const SizedBox(height: 4),
          Row(
            children: [
              if (isDebit) Text('مدين: ${(r['debit'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green)),
              if (isCredit) Text('دائن: ${(r['credit'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.red)),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. INTERACTIVE GENERAL LEDGER VIEW (الأستاذ العام التفاعلي)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildGeneralLedgerView(AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile) {
    final leafAccounts = accProv.accounts.where((a) => !a.isGroup).toList();

    // Collect all lines matching selected account
    List<Map<String, dynamic>> ledgerRows = [];
    double totalDebits = 0.0;
    double totalCredits = 0.0;

    for (var je in accProv.journalEntries.reversed) {
      if (je.status != EntryStatus.posted) continue;
      for (var line in je.lines) {
        final matchesAcc = _selectedLedgerAccountId == 'ALL' ||
            line.accountId == _selectedLedgerAccountId ||
            line.accountCode == _selectedLedgerAccountId;
        final matchesSearch = _ledgerSearchQuery.isEmpty ||
            je.statement.contains(_ledgerSearchQuery) ||
            je.entryNumber.contains(_ledgerSearchQuery) ||
            line.accountName.contains(_ledgerSearchQuery);

        if (matchesAcc && matchesSearch) {
          totalDebits += line.debit;
          totalCredits += line.credit;
          ledgerRows.add({
            'date': '${je.date.year}-${je.date.month.toString().padLeft(2, '0')}-${je.date.day.toString().padLeft(2, '0')}',
            'entryNo': je.entryNumber,
            'source': je.source,
            'account': '${line.accountCode} - ${line.accountName}',
            'statement': line.notes?.isNotEmpty == true ? line.notes! : je.statement,
            'debit': line.debit,
            'credit': line.credit,
          });
        }
      }
    }

    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('دفتر الأستاذ العام الموحد (General Ledger)', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 14 : 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              Text('إجمالي العمليات: ${ledgerRows.length}', style: TextStyle(fontFamily: 'TajawalR', fontSize: isMobile ? 10 : 12, color: AppColors.textGray)),
            ],
          ),
          const SizedBox(height: 12),
          // Filter Bar - responsive Wrap
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedLedgerAccountId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'تصفية حسب الحساب', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                  items: [
                    const DropdownMenuItem(value: 'ALL', child: Text('جميع الحسابات (شامل)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                    ...leafAccounts.map((a) => DropdownMenuItem(value: a.id, child: Text('${a.code} - ${a.nameAr}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis))),
                  ],
                  onChanged: (v) => setState(() => _selectedLedgerAccountId = v!),
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: TextField(
                  onChanged: (val) => setState(() => _ledgerSearchQuery = val),
                  decoration: const InputDecoration(labelText: 'بحث بالبيان أو رقم القيد...', prefixIcon: Icon(Icons.search, size: 18), border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // KPI Summary - responsive Row/Column
          if (isDesktop || isTablet)
            Row(
              children: [
                Expanded(child: _buildKpiCard('إجمالي المدين بالدفتر', '${totalDebits.toStringAsFixed(2)} ر.س', Colors.green)),
                const SizedBox(width: 12),
                Expanded(child: _buildKpiCard('إجمالي الدائن بالدفتر', '${totalCredits.toStringAsFixed(2)} ر.س', Colors.red)),
                const SizedBox(width: 12),
                Expanded(child: _buildKpiCard('صافي حركة الفترة', '${(totalDebits - totalCredits).abs().toStringAsFixed(2)} ر.س', Colors.blue)),
              ],
            )
          else
            Column(
              children: [
                _buildKpiCard('إجمالي المدين بالدفتر', '${totalDebits.toStringAsFixed(2)} ر.س', Colors.green),
                const SizedBox(height: 8),
                _buildKpiCard('إجمالي الدائن بالدفتر', '${totalCredits.toStringAsFixed(2)} ر.س', Colors.red),
                const SizedBox(height: 8),
                _buildKpiCard('صافي حركة الفترة', '${(totalDebits - totalCredits).abs().toStringAsFixed(2)} ر.س', Colors.blue),
              ],
            ),
          const SizedBox(height: 16),
          // General Ledger Table
          if (ledgerRows.isEmpty)
            Container(
              padding: const EdgeInsets.all(30),
              alignment: Alignment.center,
              child: Text('لا توجد حركات مسجلة مطابقة لمعايير البحث', style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 11 : 13, color: AppColors.textGray)),
            )
          else if (isDesktop || isTablet)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('رقم القيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('المصدر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('الحساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('البيان والوصف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('مدين (Debit)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('دائن (Credit)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                ],
                rows: ledgerRows.map((r) {
                  final sourceLabel = r['source'] is EntrySource
                      ? (r['source'] as EntrySource).labelAr
                      : r['source'].toString();
                  return DataRow(cells: [
                    DataCell(Text(r['date'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text(r['entryNo'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary))),
                    DataCell(Text(sourceLabel, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text(r['account'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                    DataCell(Text(r['statement'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                    DataCell(Text((r['debit'] as num).toDouble() > 0 ? '${(r['debit'] as num).toDouble().toStringAsFixed(2)} ر.س' : '-', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.green))),
                    DataCell(Text((r['credit'] as num).toDouble() > 0 ? '${(r['credit'] as num).toDouble().toStringAsFixed(2)} ر.س' : '-', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.red))),
                  ]);
                }).toList(),
              ),
            )
          else
            Column(
              children: ledgerRows.map((r) => _buildLedgerCard(r)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: color)),
          Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildLedgerCard(Map<String, dynamic> r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(r['date'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
              Text(r['entryNo'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          Text('المصدر: ${r['source'] is EntrySource ? (r['source'] as EntrySource).labelAr : r['source']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
          Text(r['account'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
          Text(r['statement'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('مدين: ${(r['debit'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.green)),
              Text('دائن: ${(r['credit'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.red)),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 3. LIVE DYNAMIC INCOME STATEMENT VIEW (قائمة الدخل التفاعلية)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildIncomeStatementView(AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile) {
    final data = accProv.dynamicIncomeStatement;

    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('قائمة الدخل والأرباح والخسائر المباشرة (Live P&L)', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 14 : 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: Text('مربوط مباشرة بشجرة الحسابات والقيود', style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 8 : 10, color: Colors.green)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildPnlSection('إجمالي الإيرادات التشغيلية', (data['totalRevenues'] as num).toDouble(), isHeader: true, color: Colors.green, isDesktop: isDesktop, isMobile: isMobile, children: [
            _buildPnlRow(' - إيرادات العيادات البيطرية', (data['clinicRev'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - إيرادات الصيدلية البيطرية', (data['pharmRev'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - إيرادات المختبر LIS', (data['labRev'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - إيرادات العمليات الجراحية', (data['surgeryRev'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - إيرادات أخرى واستشارات', (data['otherRev'] as num).toDouble(), indent: 1),
          ]),
          const Divider(height: 16),
          _buildPnlSection('إجمالي تكلفة المبيعات (COGS)', (data['totalCogs'] as num).toDouble(), isHeader: true, color: Colors.orange, isDesktop: isDesktop, isMobile: isMobile, children: [
            _buildPnlRow(' - تكلفة الأدوية والعلاجات', (data['medCogs'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - تكلفة المحاليل المخبرية', (data['labCogs'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - تكلفة الخدمات البيطرية', (data['servCogs'] as num).toDouble(), indent: 1),
          ]),
          const Divider(height: 16),
          _buildPnlRow('مجمل الربح التشغيلي (Gross Profit)', (data['grossProfit'] as num).toDouble(), isHeader: true, isHighlight: true, color: Colors.teal),
          const Divider(height: 16),
          _buildPnlSection('إجمالي المصروفات التشغيلية والإدارية', (data['totalExpenses'] as num).toDouble(), isHeader: true, color: Colors.red, isDesktop: isDesktop, isMobile: isMobile, children: [
            _buildPnlRow(' - الرواتب والأجور', (data['salariesExp'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - الإيجارات', (data['rentExp'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - الكهرباء والمياه', (data['utilExp'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - الصيانة والمعايرة', (data['maintExp'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - التسويق والدعاية', (data['mktExp'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - الاتصالات والإنترنت', (data['commExp'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - إهلاك الأصول الثابتة', (data['deprecExp'] as num).toDouble(), indent: 1),
            _buildPnlRow(' - مصروفات عمومية وإدارية', (data['adminExp'] as num).toDouble(), indent: 1),
          ]),
          const Divider(height: 16),
          _buildPnlRow('صافي الربح قبل الزكاة والضريبة', data['operatingProfit'] as double, isHeader: true, color: Colors.blue),
          _buildPnlRow('مخصص الزكاة التقديري (2.5%)', data['taxAmount'] as double, indent: 1, color: Colors.red),
          const Divider(height: 20, thickness: 2),
          _buildPnlRow('صافي الربح النهائي بعد الزكاة (Net Profit)', data['netProfit'] as double, isHeader: true, isHighlight: true, color: AppColors.primary),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 4. LIVE DYNAMIC BALANCE SHEET VIEW (الميزانية العمومية التفاعلية)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildBalanceSheetView(AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile) {
    final data = accProv.dynamicBalanceSheet;
    final vatData = accProv.vatSummaryReport;
    final isBalanced = data['isBalanced'] as bool;
    final diff = ((data['difference'] as num?)?.toDouble() ?? 0.0).abs();

    final otherCurrentAssets = (data['otherCurrentAssets'] as num?)?.toDouble() ?? 0.0;
    final partnersCurrent = (data['partnersCurrent'] as num?)?.toDouble() ?? 0.0;
    final otherLiabilities = (data['otherLiabilities'] as num?)?.toDouble() ?? 0.0;
    final otherEquity = (data['otherEquity'] as num?)?.toDouble() ?? 0.0;

    final assetRows = [
      _buildPnlRow('النقدية بالخزائن', (data['cash'] as num).toDouble()),
      _buildPnlRow('الحسابات البنكية', (data['banks'] as num).toDouble()),
      _buildPnlRow('العملاء والذمم المدينة', (data['receivables'] as num).toDouble()),
      _buildPnlRow('مخزون الأدوية والمستلزمات', (data['inventory'] as num).toDouble()),
      _buildPnlRow('ضريبة المدخلات (مستردة)', (data['inputVat'] as num).toDouble()),
      _buildPnlRow('مصروفات مدفوعة مقدماً', (data['prepaidExpenses'] as num?)?.toDouble() ?? 0.0),
      if (otherCurrentAssets.abs() > 0.005) _buildPnlRow('أصول متداولة أخرى', otherCurrentAssets),
      _buildPnlRow('صافي الأصول الثابتة', (data['netFixedAssets'] as num).toDouble()),
    ];
    final liabilityEquityRows = [
      _buildPnlRow('الموردون والدائنون', (data['payables'] as num).toDouble()),
      _buildPnlRow('الرواتب والمصروفات المستحقة', ((data['salariesPayable'] as num).toDouble()) + ((data['accrualsPayable'] as num).toDouble())),
      _buildPnlRow('القروض والتسهيلات', (data['loansPayable'] as num).toDouble()),
      _buildPnlRow('الضرائب والزكاة المستحقة', (data['taxesPayable'] as num).toDouble()),
      _buildPnlRow('ضريبة المخرجات (251)', (data['outputVat'] as num?)?.toDouble() ?? 0.0),
      _buildPnlRow('إيرادات مؤجلة / غير محققة', (data['deferredRevenue'] as num?)?.toDouble() ?? 0.0),
      if (otherLiabilities.abs() > 0.005) _buildPnlRow('التزامات أخرى', otherLiabilities),
      _buildPnlRow('رأس المال المدفوع', (data['capital'] as num).toDouble()),
      if (partnersCurrent.abs() > 0.005) _buildPnlRow('جاري الشركاء', partnersCurrent),
      _buildPnlRow('الأرباح المحتجزة والمدورة', (data['retainedEarnings'] as num).toDouble()),
      if (otherEquity.abs() > 0.005) _buildPnlRow('حسابات حقوق ملكية أخرى', otherEquity),
      _buildPnlRow('صافي أرباح الفترة التشغيلية', (data['currentProfit'] as num).toDouble()),
    ];

    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Text('قائمة المركز المالي والميزانية العمومية الحية (Live Balance Sheet)', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 14 : 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: isBalanced ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(
                  isBalanced ? '✓ الأصول = الالتزامات + حقوق الملكية' : '⚠️ غير متزنة (فرق: ${diff.toStringAsFixed(2)} ر.س)',
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 9 : 11, fontWeight: FontWeight.bold, color: isBalanced ? Colors.green : Colors.red),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isDesktop || isTablet)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildBalanceSheetColumn('الأصول (Assets):', assetRows, totalLabel: 'إجمالي الأصول', totalValue: (data['totalAssets'] as num).toDouble(), totalColor: Colors.green)),
                const SizedBox(width: 20),
                Expanded(child: _buildBalanceSheetColumn('الالتزامات وحقوق الملكية (Liabilities & Equity):', liabilityEquityRows, totalLabel: 'إجمالي الالتزامات وحقوق الملكية', totalValue: (data['totalLiabilitiesAndEquity'] as num).toDouble(), totalColor: Colors.purple)),
              ],
            )
          else
            Column(
              children: [
                _buildBalanceSheetColumn('الأصول (Assets):', assetRows, totalLabel: 'إجمالي الأصول', totalValue: (data['totalAssets'] as num).toDouble(), totalColor: Colors.green),
                const SizedBox(height: 16),
                _buildBalanceSheetColumn('الالتزامات وحقوق الملكية (Liabilities & Equity):', liabilityEquityRows, totalLabel: 'إجمالي الالتزامات وحقوق الملكية', totalValue: (data['totalLiabilitiesAndEquity'] as num).toDouble(), totalColor: Colors.purple),
              ],
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.receipt_long, color: AppColors.primary, size: 18),
                    SizedBox(width: 8),
                    Text('موقف ضريبة القيمة المضافة (ZATCA VAT Summary):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                Text('المخرجات: ${(vatData['outputVat'] as double).toStringAsFixed(2)} ر.س | المدخلات: ${(vatData['inputVat'] as double).toStringAsFixed(2)} ر.س | صافي المستحق: ${(vatData['netVatPayable'] as double).toStringAsFixed(2)} ر.س',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceSheetColumn(String title, List<Widget> rows, {required String totalLabel, required double totalValue, required Color totalColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
        ...rows,
        const Divider(),
        _buildPnlRow(totalLabel, totalValue, isHeader: true, color: totalColor),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 5. CASH FLOW VIEW (التدفقات النقدية)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildCashFlowView(AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile) {
    final data = accProv.dynamicCashFlowStatement;

    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('قائمة التدفقات النقدية (Cash Flow Statement)', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 14 : 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 14),
          _buildPnlSection('الأنشطة التشغيلية (Operating Activities)', (data['operatingCashFlow'] as num).toDouble(), isHeader: true, color: Colors.teal, isDesktop: isDesktop, isMobile: isMobile, children: [
            _buildPnlRow(' - مقبوضات وتحصيلات العملاء', (data['clientReceipts'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - مدفوعات الموردين', (data['supplierPayments'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - الرواتب والأجور المنصرفة', (data['salariesPayments'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - الإيجارات المدفوعة', (data['rentPayments'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - مصروفات تشغيلية أخرى', (data['operatingExpensesPayments'] as num?)?.toDouble() ?? 0.0, indent: 1),
          ]),
          const Divider(height: 14),
          _buildPnlSection('الأنشطة الاستثمارية (Investing Activities)', (data['investingCashFlow'] as num).toDouble(), isHeader: true, color: Colors.orange, isDesktop: isDesktop, isMobile: isMobile, children: [
            _buildPnlRow(' - شراء معدات وتجهيزات', (data['purchaseEquipment'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - شراء أجهزة مخبرية وطبية', (data['purchaseMedicalDevices'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - متحصلات بيع أصول', (data['saleOfAssets'] as num?)?.toDouble() ?? 0.0, indent: 1),
          ]),
          const Divider(height: 14),
          _buildPnlSection('الأنشطة التمويلية (Financing Activities)', (data['financingCashFlow'] as num).toDouble(), isHeader: true, color: Colors.blue, isDesktop: isDesktop, isMobile: isMobile, children: [
            _buildPnlRow(' - قروض وتسهيلات مستلمة', (data['newLoans'] as num?)?.toDouble() ?? 0.0, indent: 1),
            _buildPnlRow(' - سداد قروض وتوزيعات', ((data['loanRepayment'] as num?)?.toDouble() ?? 0.0) + ((data['dividendsPaid'] as num?)?.toDouble() ?? 0.0), indent: 1),
          ]),
          const Divider(height: 20),
          _buildPnlRow('صافي التغير في النقدية خلال الفترة', (data['netCashChange'] as num).toDouble(), isHeader: true, isHighlight: true, color: AppColors.primary),
          _buildPnlRow('رصيد النقدية في بداية الفترة', (data['startPeriodCash'] as num).toDouble()),
          _buildPnlRow('رصيد النقدية في نهاية الفترة (الخزائن + البنوك)', (data['endPeriodCash'] as num).toDouble(), isHeader: true, color: Colors.green),
        ],
      ),
    );
  }

  Widget _buildPnlSection(String label, double amount, {bool isHeader = false, Color? color, required bool isDesktop, required bool isMobile, List<Widget>? children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPnlRow(label, amount, isHeader: isHeader, color: color),
        if (children != null) ...children,
      ],
    );
  }

  Widget _buildPnlRow(String label, double amount, {bool isHeader = false, bool isHighlight = false, int indent = 0, Color? color}) {
    return Padding(
      padding: EdgeInsets.only(right: indent * 16.0, top: 4, bottom: 4),
      child: Container(
        padding: isHighlight ? const EdgeInsets.all(10) : EdgeInsets.zero,
        decoration: isHighlight ? BoxDecoration(color: (color ?? AppColors.primary).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)) : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: isHeader ? 13 : 12, fontWeight: isHeader ? FontWeight.bold : FontWeight.normal, color: color ?? AppColors.textDark))),
            const SizedBox(width: 8),
            Text('${amount.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: isHeader ? 13 : 12, fontWeight: FontWeight.bold, color: color ?? AppColors.textDark)),
          ],
        ),
      ),
    );
  }

  void _showPrintPreviewDialog({required bool isPdf}) {
    final accProv = Provider.of<AccountingProvider>(context, listen: false);
    final today = DateTime.now();
    final dateStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final title = _activeTab == 0
        ? 'ميزان المراجعة بالأرصدة - Trial Balance'
        : _activeTab == 1
            ? 'دفتر الأستاذ العام الموحد - General Ledger'
            : _activeTab == 2
                ? 'قائمة الدخل والأرباح والخسائر - Income Statement'
                : _activeTab == 3
                    ? 'قائمة المركز المالي والميزانية - Balance Sheet'
                    : 'قائمة التدفقات النقدية - Cash Flow Statement';
    final docNo = 'FIN-${_activeTab + 1}-$dateStr';

    final sections = <OfficialDocumentSection>[];
    final summaryRows = <MapEntry<String, String>>[];

    if (_activeTab == 0) {
      final report = accProv.trialBalanceReport;
      double totalDebit = 0;
      double totalCredit = 0;
      final rows = report.map((r) {
        final d = (r['debit'] as num).toDouble();
        final c = (r['credit'] as num).toDouble();
        final b = (r['balance'] as num).toDouble();
        totalDebit += d;
        totalCredit += c;
        return [
          r['code'].toString(),
          r['name'].toString(),
          d.toStringAsFixed(2),
          c.toStringAsFixed(2),
          b.toStringAsFixed(2),
        ];
      }).toList();
      sections.add(OfficialDocumentSection(
        title: 'أرصدة وحركات الحسابات (Trial Balance)',
        headers: const ['الكود', 'اسم الحساب', 'مدين', 'دائن', 'الرصيد'],
        rows: rows,
      ));
      summaryRows.addAll([
        MapEntry('إجمالي الجانب المدين', '${totalDebit.toStringAsFixed(2)} ر.س'),
        MapEntry('إجمالي الجانب الدائن', '${totalCredit.toStringAsFixed(2)} ر.س'),
        MapEntry('حالة التوازن', accProv.isTrialBalanceBalanced ? 'متوازن' : 'غير متوازن'),
      ]);
    } else if (_activeTab == 1) {
      final rows = <List<String>>[];
      double totalDeb = 0;
      double totalCred = 0;
      final glQ = _ledgerSearchQuery.trim().toLowerCase();
      for (final je in accProv.journalEntries.reversed) {
        if (je.status != EntryStatus.posted) continue;
        for (final line in je.lines) {
          final matchesAccount = _selectedLedgerAccountId == 'ALL' ||
              line.accountId == _selectedLedgerAccountId ||
              line.accountCode == _selectedLedgerAccountId;
          final matchesQuery = glQ.isEmpty ||
              je.entryNumber.toLowerCase().contains(glQ) ||
              je.statement.toLowerCase().contains(glQ) ||
              line.accountName.toLowerCase().contains(glQ) ||
              (line.notes ?? '').toLowerCase().contains(glQ);
          if (matchesAccount && matchesQuery) {
            totalDeb += line.debit;
            totalCred += line.credit;
            rows.add([
              '${je.date.year}-${je.date.month.toString().padLeft(2, '0')}-${je.date.day.toString().padLeft(2, '0')}',
              je.entryNumber,
              '${line.accountCode} - ${line.accountName}',
              line.notes?.isNotEmpty == true ? line.notes! : je.statement,
              line.debit.toStringAsFixed(2),
              line.credit.toStringAsFixed(2),
            ]);
          }
        }
      }
      sections.add(OfficialDocumentSection(
        title: 'حركات دفتر الأستاذ العام (General Ledger)',
        headers: const ['التاريخ', 'رقم القيد', 'الحساب', 'البيان', 'مدين', 'دائن'],
        rows: rows,
      ));
      summaryRows.addAll([
        MapEntry('عدد الحركات', '${rows.length}'),
        MapEntry('إجمالي المدين', '${totalDeb.toStringAsFixed(2)} ر.س'),
        MapEntry('إجمالي الدائن', '${totalCred.toStringAsFixed(2)} ر.س'),
      ]);
    } else if (_activeTab == 2) {
      final d = accProv.dynamicIncomeStatement;
      sections.add(OfficialDocumentSection(
        title: 'ملخص قائمة الدخل الحية (Live P&L)',
        headers: const ['البند', 'المبلغ (ر.س)'],
        rows: [
          ['إجمالي الإيرادات التشغيلية', (d['totalRevenues'] as num).toStringAsFixed(2)],
          ['تكلفة المبيعات (COGS)', (d['totalCogs'] as num).toStringAsFixed(2)],
          ['مجمل الربح التشغيلي', (d['grossProfit'] as num).toStringAsFixed(2)],
          ['إجمالي المصروفات التشغيلية', (d['totalExpenses'] as num).toStringAsFixed(2)],
          ['صافي الربح التشغيلي', (d['operatingProfit'] as num).toStringAsFixed(2)],
          ['مخصص الزكاة التقديري (2.5%)', (d['taxAmount'] as num).toStringAsFixed(2)],
        ],
      ));
      summaryRows.add(MapEntry('صافي الربح النهائي', '${(d['netProfit'] as num).toStringAsFixed(2)} ر.س'));
    } else if (_activeTab == 3) {
      final d = accProv.dynamicBalanceSheet;
      final otherCurrAssets = (d['otherCurrentAssets'] as num?)?.toDouble() ?? 0.0;
      final partnersCurr = (d['partnersCurrent'] as num?)?.toDouble() ?? 0.0;
      final otherLiab = (d['otherLiabilities'] as num?)?.toDouble() ?? 0.0;
      final otherEq = (d['otherEquity'] as num?)?.toDouble() ?? 0.0;
      sections.add(OfficialDocumentSection(
        title: 'الأصول (Assets)',
        headers: const ['البند', 'المبلغ (ر.س)'],
        rows: [
          ['النقدية بالخزائن', (d['cash'] as num).toStringAsFixed(2)],
          ['الحسابات البنكية', (d['banks'] as num).toStringAsFixed(2)],
          ['العملاء والذمم المدينة', (d['receivables'] as num).toStringAsFixed(2)],
          ['المخزون', (d['inventory'] as num).toStringAsFixed(2)],
          ['ضريبة المدخلات', (d['inputVat'] as num).toStringAsFixed(2)],
          ['مصروفات مدفوعة مقدماً', ((d['prepaidExpenses'] as num?) ?? 0).toStringAsFixed(2)],
          if (otherCurrAssets.abs() > 0.005) ['أصول متداولة أخرى', otherCurrAssets.toStringAsFixed(2)],
          ['صافي الأصول الثابتة', (d['netFixedAssets'] as num).toStringAsFixed(2)],
        ],
      ));
      sections.add(OfficialDocumentSection(
        title: 'الالتزامات وحقوق الملكية (Liabilities & Equity)',
        headers: const ['البند', 'المبلغ (ر.س)'],
        rows: [
          ['الموردون والدائنون', (d['payables'] as num).toStringAsFixed(2)],
          ['الرواتب والمصروفات المستحقة', ((d['salariesPayable'] as num) + (d['accrualsPayable'] as num)).toStringAsFixed(2)],
          ['القروض والتسهيلات', (d['loansPayable'] as num).toStringAsFixed(2)],
          ['الضرائب والزكاة المستحقة', (d['taxesPayable'] as num).toStringAsFixed(2)],
          ['ضريبة المخرجات (251)', ((d['outputVat'] as num?) ?? 0).toStringAsFixed(2)],
          ['إيرادات مؤجلة', ((d['deferredRevenue'] as num?) ?? 0).toStringAsFixed(2)],
          if (otherLiab.abs() > 0.005) ['التزامات أخرى', otherLiab.toStringAsFixed(2)],
          ['رأس المال المدفوع', (d['capital'] as num).toStringAsFixed(2)],
          if (partnersCurr.abs() > 0.005) ['جاري الشركاء', partnersCurr.toStringAsFixed(2)],
          ['الأرباح المحتجزة', (d['retainedEarnings'] as num).toStringAsFixed(2)],
          if (otherEq.abs() > 0.005) ['حقوق ملكية أخرى', otherEq.toStringAsFixed(2)],
          ['صافي أرباح الفترة', (d['currentProfit'] as num).toStringAsFixed(2)],
        ],
      ));
      summaryRows.addAll([
        MapEntry('إجمالي الأصول', '${(d['totalAssets'] as num).toStringAsFixed(2)} ر.س'),
        MapEntry('إجمالي الالتزامات وحقوق الملكية', '${(d['totalLiabilitiesAndEquity'] as num).toStringAsFixed(2)} ر.س'),
      ]);
    } else {
      final d = accProv.dynamicCashFlowStatement;
      sections.add(OfficialDocumentSection(
        title: 'قائمة التدفقات النقدية (Cash Flow)',
        headers: const ['النشاط', 'صافي التدفق (ر.س)'],
        rows: [
          ['الأنشطة التشغيلية', (d['operatingCashFlow'] as num).toStringAsFixed(2)],
          ['الأنشطة الاستثمارية', (d['investingCashFlow'] as num).toStringAsFixed(2)],
          ['الأنشطة التمويلية', (d['financingCashFlow'] as num).toStringAsFixed(2)],
        ],
      ));
      summaryRows.addAll([
        MapEntry('صافي التغير في النقدية', '${(d['netCashChange'] as num).toStringAsFixed(2)} ر.س'),
        MapEntry('نقدية بداية الفترة', '${(d['startPeriodCash'] as num).toStringAsFixed(2)} ر.س'),
        MapEntry('نقدية نهاية الفترة', '${(d['endPeriodCash'] as num).toStringAsFixed(2)} ر.س'),
      ]);
    }

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(maxWidth: 820, maxHeight: MediaQuery.of(context).size.height * 0.9),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: AlMabadiDocumentFrame(
                      bannerTitle: title,
                      barcodeValue: docNo,
                      qrData: 'ALMABADI|FIN:$docNo|DATE:$dateStr',
                      rightColumnPairs: [
                        const MapEntry('الإدارة', 'الإدارة المالية والمحاسبة'),
                        MapEntry('اسم التقرير', title),
                        MapEntry('تاريخ الإصدار', dateStr),
                      ],
                      leftColumnPairs: [
                        MapEntry('رقم المستند', docNo),
                        const MapEntry('العملة', 'ريال سعودي (SAR)'),
                        const MapEntry('المعد', 'المحاسب المسؤول'),
                      ],
                      directorLabel: 'المدير المالي / المعتمد',
                      notesText: 'تقرير مالي رسمي معتمد مستخرج من النظام المحاسبي لمختبر وعيادة المبادئ البيطري.',
                      body: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...sections.map((sec) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      color: AlMabadiPalette.maroon,
                                      child: Text(
                                        sec.title,
                                        style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Colors.white),
                                      ),
                                    ),
                                    Table(
                                      border: TableBorder.all(color: Colors.grey.shade400),
                                      children: [
                                        TableRow(
                                          decoration: const BoxDecoration(color: AlMabadiPalette.tableHeaderBg),
                                          children: sec.headers
                                              .map((h) => Padding(
                                                    padding: const EdgeInsets.all(6),
                                                    child: Text(h, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11), textAlign: TextAlign.center),
                                                  ))
                                              .toList(),
                                        ),
                                        ...sec.rows.map((r) => TableRow(
                                              children: r
                                                  .map((c) => Padding(
                                                        padding: const EdgeInsets.all(6),
                                                        child: Text(c, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5), textAlign: TextAlign.center),
                                                      ))
                                                  .toList(),
                                            )),
                                      ],
                                    ),
                                  ],
                                ),
                              )),
                          if (summaryRows.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AlMabadiPalette.tableHeaderBg,
                                border: Border.all(color: AlMabadiPalette.maroon),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Wrap(
                                spacing: 18,
                                runSpacing: 6,
                                children: summaryRows
                                    .map((e) => Text('${e.key}: ${e.value}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AlMabadiPalette.maroon)))
                                    .toList(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          final path = await LabExportService.exportOfficialDocumentHtml(
                            filePrefix: 'financial_report_${_activeTab + 1}',
                            docTitle: title,
                            bannerTitle: title,
                            docNumber: docNo,
                            rightColumnPairs: [
                              const MapEntry('الإدارة', 'الإدارة المالية والمحاسبة'),
                              MapEntry('اسم التقرير', title),
                              MapEntry('تاريخ الإصدار', dateStr),
                            ],
                            leftColumnPairs: [
                              MapEntry('رقم المستند', docNo),
                              const MapEntry('العملة', 'ريال سعودي (SAR)'),
                              const MapEntry('المعد', 'المحاسب المسؤول'),
                            ],
                            sections: sections,
                            summaryRows: summaryRows,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('✓ تم تصدير وفتح التقرير الرسمي (${isPdf ? "PDF" : "طباعة"}): $path'),
                                backgroundColor: AlMabadiPalette.green,
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('تعذر التصدير: $e'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                      icon: Icon(isPdf ? Icons.picture_as_pdf : Icons.print, size: 16, color: Colors.white),
                      label: Text(isPdf ? 'تصدير PDF الرسمي' : 'طباعة الآن', style: const TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(backgroundColor: AlMabadiPalette.maroon),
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
}