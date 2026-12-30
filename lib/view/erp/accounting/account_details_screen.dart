import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../services/lab_export_service.dart';

class AccountDetailsScreen extends StatefulWidget {
  final Account? account;
  final VoidCallback? onBack;

  const AccountDetailsScreen({super.key, this.account, this.onBack});

  @override
  State<AccountDetailsScreen> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<AccountDetailsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedBranch = 'الكل';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accProv = Provider.of<AccountingProvider>(context);
    final availableAccounts = accProv.accounts.where((a) => !a.isGroup).toList();
    final targetAccount = widget.account == null
        ? (availableAccounts.isNotEmpty
            ? availableAccounts.first
            : (accProv.accounts.isNotEmpty ? accProv.accounts.first : null))
        : accProv.accounts.firstWhere(
            (a) => a.id == widget.account!.id,
            orElse: () => widget.account!,
          );

    if (targetAccount == null) {
      return const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: Text('لا توجد حسابات مسجلة في الدليل المحاسبي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14)),
          ),
        ),
      );
    }

    final branches = <String>{
      'الكل',
      'الفرع الرئيسي',
      'فرع حي الصناعية',
      'المعمل المركزي',
      'العيادة المتنقلة',
      ...accProv.journalEntries.map((je) => je.branch).where((b) => b.trim().isNotEmpty),
    }.toList();
    if (!branches.contains(_selectedBranch)) {
      _selectedBranch = 'الكل';
    }

    // Build ledger entries from posted matching journal entry lines
    final postedForAccount = accProv.journalEntries.where((je) {
      return je.status == EntryStatus.posted &&
          je.lines.any((l) => l.accountId == targetAccount.id || l.accountCode == targetAccount.code);
    }).toList();

    double postedNet = 0.0;
    for (final je in postedForAccount) {
      for (final l in je.lines) {
        if (l.accountId == targetAccount.id || l.accountCode == targetAccount.code) {
          postedNet += targetAccount.nature == AccountNature.debit
              ? (l.debit - l.credit)
              : (l.credit - l.debit);
        }
      }
    }

    final queryLower = _searchQuery.trim().toLowerCase();
    final matchingEntries = postedForAccount.where((je) {
      final matchesBranch = _selectedBranch == 'الكل' || je.branch == _selectedBranch;
      final matchesSearch = queryLower.isEmpty ||
          je.statement.toLowerCase().contains(queryLower) ||
          je.entryNumber.toLowerCase().contains(queryLower) ||
          je.lines.any((l) => (l.notes ?? '').toLowerCase().contains(queryLower));
      return matchesBranch && matchesSearch;
    }).toList();

    final bool isUnfiltered = _selectedBranch == 'الكل' && queryLower.isEmpty;
    double runningBalance = isUnfiltered ? (targetAccount.balance - postedNet) : 0.0;
    double totalDebit = 0.0;
    double totalCredit = 0.0;

    List<Map<String, dynamic>> ledgerRows = [];
    for (var je in matchingEntries.reversed) {
      for (var line in je.lines) {
        if (line.accountId == targetAccount.id || line.accountCode == targetAccount.code) {
          totalDebit += line.debit;
          totalCredit += line.credit;

          if (targetAccount.nature == AccountNature.debit) {
            runningBalance += (line.debit - line.credit);
          } else {
            runningBalance += (line.credit - line.debit);
          }

          ledgerRows.add({
            'date': '${je.date.year}-${je.date.month.toString().padLeft(2, '0')}-${je.date.day.toString().padLeft(2, '0')}',
            'ref': je.entryNumber,
            'source': je.source.labelAr,
            'statement': (line.notes?.trim().isNotEmpty == true) ? line.notes! : je.statement,
            'debit': line.debit,
            'credit': line.credit,
            'runningBalance': runningBalance,
            'originalEntry': je,
          });
        }
      }
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isDesktop = constraints.maxWidth >= 900;
          final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
          final bool isMobile = constraints.maxWidth < 600;
          final double horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
          final double headerFontSize = isDesktop ? 18 : (isTablet ? 16 : 14);
          final double cardPadding = isDesktop ? 18 : (isTablet ? 16 : 14);
          final double kpiSpacing = isDesktop ? 16 : (isTablet ? 14 : 12);

          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER WITH BACK BUTTON
                  _buildHeader(
                    context,
                    targetAccount,
                    ledgerRows,
                    isDesktop,
                    isTablet,
                    isMobile,
                    headerFontSize,
                    cardPadding,
                    onPrint: () async {
                      try {
                        final today = DateTime.now();
                        final dateStr =
                            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
                        final path = await LabExportService.exportOfficialDocumentHtml(
                          filePrefix: 'account_ledger_${targetAccount.code}',
                          docTitle: 'كشف حساب: ${targetAccount.nameAr}',
                          bannerTitle: 'كشف حساب أستاذ - Account Ledger (${targetAccount.code})',
                          docNumber: 'ACC-${targetAccount.code}-$dateStr',
                          rightColumnPairs: [
                            MapEntry('اسم الحساب', targetAccount.nameAr),
                            MapEntry('كود الحساب', targetAccount.code),
                            MapEntry('الطبيعة', targetAccount.nature.labelAr),
                          ],
                          leftColumnPairs: [
                            MapEntry('الفرع', _selectedBranch),
                            MapEntry('عدد الحركات', '${ledgerRows.length}'),
                            MapEntry('تاريخ الكشف', dateStr),
                          ],
                          sections: [
                            OfficialDocumentSection(
                              title: 'سجل حركات الحساب (Account Statement)',
                              headers: const ['التاريخ', 'رقم القيد', 'البيان', 'مدين', 'دائن', 'الرصيد'],
                              rows: ledgerRows
                                  .map((r) => [
                                        r['date'].toString(),
                                        r['ref'].toString(),
                                        r['statement'].toString(),
                                        SafeCast.toDouble(r['debit']).toStringAsFixed(2),
                                        SafeCast.toDouble(r['credit']).toStringAsFixed(2),
                                        SafeCast.toDouble(r['runningBalance']).toStringAsFixed(2),
                                      ])
                                  .toList(),
                            ),
                          ],
                          summaryRows: [
                            MapEntry('إجمالي المدين', '${totalDebit.toStringAsFixed(2)} ر.س'),
                            MapEntry('إجمالي الدائن', '${totalCredit.toStringAsFixed(2)} ر.س'),
                            MapEntry('الرصيد النهائي', '${(isUnfiltered ? targetAccount.balance : runningBalance).toStringAsFixed(2)} ر.س'),
                          ],
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('تم تصدير كشف الحساب للطباعة/PDF: $path'), backgroundColor: AppColors.primary),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('تعذر تصدير الكشف: $e'), backgroundColor: Colors.red),
                        );
                      }
                    },
                  ),
                  SizedBox(height: isDesktop ? 24 : 20),

                  // ACCOUNT KPIS SUMMARY
                  _buildAccountKpis(
                    targetAccount,
                    totalDebit,
                    totalCredit,
                    ledgerRows.length,
                    isDesktop,
                    isTablet,
                    isMobile,
                    kpiSpacing,
                    constraints.maxWidth - (horizontalPadding * 2),
                  ),
                  SizedBox(height: isDesktop ? 24 : 20),

                  // FILTERS & EXPORT ACTIONS BAR
                  _buildFiltersAndActionsBar(context, branches, isDesktop, isTablet, isMobile, cardPadding),
                  SizedBox(height: isDesktop ? 20 : 16),

                  // LEDGER TABLE (دفتر الأستاذ)
                  _buildLedgerTable(context, ledgerRows, isDesktop, isTablet, isMobile, cardPadding),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    Account acc,
    List<Map<String, dynamic>> ledgerRows,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
    double headerFontSize,
    double cardPadding, {
    required VoidCallback onPrint,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.onBack != null)
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, size: 20, color: AppColors.primary),
                  tooltip: 'العودة لدليل الحسابات',
                  onPressed: widget.onBack,
                ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.receipt_long_outlined, color: AppColors.primary, size: 24),
              ),
              SizedBox(width: isDesktop ? 14 : 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'كشف حساب أستاذ: ${acc.nameAr}',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      'كود الحساب: ${acc.code} | الطبيعة: ${acc.nature.labelAr} | ${acc.nameEn}',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: isMobile ? 11 : 12, color: AppColors.textGray),
                    ),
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
                onPressed: () async {
                  try {
                    final csv = StringBuffer('\uFEFFالتاريخ,رقم القيد,المصدر,البيان,مدين,دائن,الرصيد\r\n');
                    for (final r in ledgerRows) {
                      final stmt = r['statement'].toString().replaceAll('"', '""');
                      csv.writeln(
                        '"${r['date']}","${r['ref']}","${r['source']}","$stmt",${SafeCast.toDouble(r['debit']).toStringAsFixed(2)},${SafeCast.toDouble(r['credit']).toStringAsFixed(2)},${SafeCast.toDouble(r['runningBalance']).toStringAsFixed(2)}',
                      );
                    }
                    final path = await LabExportService.saveRawFile(
                      fileName: 'account_ledger_${acc.code}_${DateTime.now().millisecondsSinceEpoch}.csv',
                      content: csv.toString(),
                      mimeType: 'text/csv;charset=utf-8',
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم تصدير ملف CSV بنجاح: $path'), backgroundColor: Colors.green),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تعذر التصدير: $e'), backgroundColor: Colors.red),
                    );
                  }
                },
                icon: const Icon(Icons.table_view, size: 16, color: Colors.green),
                label: Text('تصدير CSV', style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 11 : 12)),
                style: OutlinedButton.styleFrom(padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12, vertical: isDesktop ? 12 : 10)),
              ),
              ElevatedButton.icon(
                onPressed: onPrint,
                icon: const Icon(Icons.print, size: 16),
                label: Text('طباعة الكشف', style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 11 : 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12, vertical: isDesktop ? 12 : 10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAccountKpis(
    Account acc,
    double debitSum,
    double creditSum,
    int count,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
    double kpiSpacing,
    double availableWidth,
  ) {
    final kpis = [
      {'title': 'الرصيد الحالي كشف الأستاذ', 'value': '${acc.balance.toStringAsFixed(2)} ر.س', 'icon': Icons.account_balance_wallet, 'color': Colors.blue},
      {'title': 'إجمالي الحركات المدينة', 'value': '${debitSum.toStringAsFixed(2)} ر.س', 'icon': Icons.arrow_upward, 'color': Colors.green},
      {'title': 'إجمالي الحركات الدائنة', 'value': '${creditSum.toStringAsFixed(2)} ر.س', 'icon': Icons.arrow_downward, 'color': Colors.red},
      {'title': 'عدد العمليات المسجلة', 'value': '$count عملية', 'icon': Icons.format_list_numbered, 'color': Colors.purple},
    ];

    if (isDesktop || isTablet) {
      return Row(
        children: kpis.asMap().entries.map((entry) {
          final item = entry.value;
          return Expanded(
            child: _buildKpiBox(item['title'] as String, item['value'] as String, item['icon'] as IconData, item['color'] as Color),
          );
        }).expand((widget) => [widget, SizedBox(width: kpiSpacing)]).toList()..removeLast(),
      );
    } else {
      final itemWidth = ((availableWidth - kpiSpacing) / 2).clamp(130.0, 400.0);
      return Wrap(
        spacing: kpiSpacing,
        runSpacing: kpiSpacing,
        children: kpis.map((item) => SizedBox(
          width: itemWidth,
          child: _buildKpiBox(item['title'] as String, item['value'] as String, item['icon'] as IconData, item['color'] as Color),
        )).toList(),
      );
    }
  }

  Widget _buildKpiBox(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: color, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersAndActionsBar(BuildContext context, List<String> branches, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'بحث في البيان أو رقم المرجع...',
              hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: isMobile ? 11 : 12),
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
              contentPadding: EdgeInsets.symmetric(vertical: isMobile ? 6 : 8, horizontal: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
          ),
          SizedBox(height: isMobile ? 8 : 12),
          Row(
            children: [
              Expanded(
                child: DropdownButton<String>(
                  value: _selectedBranch,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  items: branches.map((b) => DropdownMenuItem(value: b, child: Text('الفرع: $b', style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 11 : 12)))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedBranch = val);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerTable(BuildContext context, List<Map<String, dynamic>> rows, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    if (rows.isEmpty) {
      return Container(
        padding: EdgeInsets.all(cardPadding * 2),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: const Center(
          child: Text('لا توجد حركات مالية مسجلة لهذا الحساب خلال الفترة المحددة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray)),
        ),
      );
    }

    if (isMobile) {
      return _buildLedgerCardList(context, rows);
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
            DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            DataColumn(label: Text('رقم المرجع / القيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            DataColumn(label: Text('المصدر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            DataColumn(label: Text('البيان وتفاصيل الحركة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            DataColumn(label: Text('مدين (Debit)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            DataColumn(label: Text('دائن (Credit)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            DataColumn(label: Text('الرصيد التراكمي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            DataColumn(label: Text('المستند الأصلي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
          ],
          rows: rows.map((row) {
            final je = row['originalEntry'] as JournalEntry;
            final debit = SafeCast.toDouble(row['debit']);
            final credit = SafeCast.toDouble(row['credit']);
            final bal = SafeCast.toDouble(row['runningBalance']);
            return DataRow(
              cells: [
                DataCell(Text(row['date'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                DataCell(Text(row['ref'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary))),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                    child: Text(row['source'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                  ),
                ),
                DataCell(Text(row['statement'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                DataCell(Text(debit > 0 ? '${debit.toStringAsFixed(2)} ر.س' : '-', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green))),
                DataCell(Text(credit > 0 ? '${credit.toStringAsFixed(2)} ر.س' : '-', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red))),
                DataCell(Text('${bal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue))),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.open_in_browser, size: 18, color: AppColors.primary),
                    tooltip: 'فتح تفاصيل القيد والمستند الأصلي',
                    onPressed: () => _showEntryDetailsDialog(context, je),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLedgerCardList(BuildContext context, List<Map<String, dynamic>> rows) {
    return Column(
      children: rows.map((row) {
        final je = row['originalEntry'] as JournalEntry;
        final debit = SafeCast.toDouble(row['debit']);
        final credit = SafeCast.toDouble(row['credit']);
        final runningBalance = SafeCast.toDouble(row['runningBalance']);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(row['date'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                  Text(row['ref'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                    child: Text(row['source'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(row['statement'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (debit > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                      child: Text('مدين: ${debit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (credit > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                      child: Text('دائن: ${credit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const Spacer(),
                  Text('الرصيد: ${runningBalance.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _showEntryDetailsDialog(context, je),
                  icon: const Icon(Icons.open_in_browser, size: 16, color: AppColors.primary),
                  label: const Text('تفاصيل القيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary)),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _showEntryDetailsDialog(BuildContext context, JournalEntry je) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تفاصيل المستند والقيد رقم: ${je.entryNumber}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('البيان: ${je.statement}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                  Text('المصدر: ${je.source.labelAr} | الفرع: ${je.branch} | بواسطة: ${je.createdBy}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                  const Divider(height: 20),
                  const Text('سطور القيد اليومي:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...je.lines.map((l) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text('${l.accountCode} - ${l.accountName}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                            const SizedBox(width: 8),
                            Text('مدين: ${l.debit.toStringAsFixed(2)} | دائن: ${l.credit.toStringAsFixed(2)}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )),
                ],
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
}