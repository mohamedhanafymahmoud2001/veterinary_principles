import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class PayrollJournalEntriesScreen extends StatefulWidget {
  final void Function(String route)? onNavigate;

  const PayrollJournalEntriesScreen({super.key, this.onNavigate});

  @override
  State<PayrollJournalEntriesScreen> createState() => _PayrollJournalEntriesScreenState();
}

class _PayrollJournalEntriesScreenState extends State<PayrollJournalEntriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedPeriod = 'الكل';
  String _selectedBranch = 'الكل';
  String _selectedStatus = 'الكل';

  final List<String> _branches = [
    'الكل',
    'الفرع الرئيسي',
    'فرع حي الصناعية',
    'المعمل المركزي',
  ];

  final List<String> _statuses = [
    'الكل',
    'مرحل',
    'معتمد',
    'بانتظار الاعتماد',
    'مسودة',
    'ملغي',
  ];

  List<String> _buildPeriodsList(List<JournalEntry> entries) {
    final periods = <String>{'الكل'};
    for (final e in entries) {
      periods.add(_getPeriodFromDate(e.date));
    }
    return periods.toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getPeriodFromDate(DateTime date) {
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _getStatusString(EntryStatus status) {
    switch (status) {
      case EntryStatus.draft:
        return 'مسودة';
      case EntryStatus.pendingApproval:
        return 'بانتظار الاعتماد';
      case EntryStatus.approved:
        return 'معتمد';
      case EntryStatus.posted:
        return 'مرحل';
      case EntryStatus.cancelled:
        return 'ملغي';
    }
  }

  Map<String, double> _calculateTotals(List<JournalEntry> entries) {
    double basic = 0, allowances = 0, overtime = 0, bonus = 0, deductions = 0, net = 0;

    for (final entry in entries) {
      if (entry.status == EntryStatus.cancelled || entry.entryNumber.startsWith('JE-REV-')) {
        continue;
      }
      for (final line in entry.lines) {
        final accountCode = line.accountCode;
        if (line.debit > 0) {
          if (accountCode.startsWith('611')) {
            basic += line.debit;
          } else if (accountCode.startsWith('612')) {
            allowances += line.debit;
          } else if (accountCode.startsWith('613')) {
            overtime += line.debit;
          } else if (accountCode.startsWith('614')) {
            bonus += line.debit;
          }
        } else if (line.credit > 0) {
          if (accountCode.startsWith('222') || accountCode.startsWith('223')) {
            deductions += line.credit;
          } else if (accountCode.startsWith('221')) {
            net += line.credit;
          }
        }
      }
    }

    return {
      'basic': basic,
      'allowances': allowances,
      'overtime': overtime,
      'bonus': bonus,
      'deductions': deductions,
      'net': net,
    };
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'مرحل':
        return const Color(0xFF2E7D32);
      case 'معتمد':
        return const Color(0xFF1976D2);
      case 'مسودة':
        return const Color(0xFFED6C02);
      case 'ملغي':
        return Colors.red;
      default:
        return AppColors.textGray;
    }
  }

  void _showEntryDetailsDialog(JournalEntry entry) {
    final totals = _calculateTotals([entry]);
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
                child: const Icon(Icons.receipt_long, color: AppColors.primary, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('تفاصيل قيد الرواتب', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                    Text('مسير شهر: ${_getPeriodFromDate(entry.date)}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                  ],
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow('رقم القيد', entry.entryNumber),
                        _buildInfoRow('التاريخ', '${entry.date.day}/${entry.date.month}/${entry.date.year}'),
                        _buildInfoRow('الفترة', _getPeriodFromDate(entry.date)),
                        _buildInfoRow('الفرع', entry.branch),
                        _buildInfoRow('الحالة', _getStatusString(entry.status), valueColor: _getStatusColor(_getStatusString(entry.status))),
                        _buildInfoRow('المنشئ', entry.createdBy),
                        _buildInfoRow('المعتمد', entry.approvedBy ?? '—'),
                        _buildInfoRow('المرحل', entry.postedBy ?? '—'),
                        _buildInfoRow('البيان', entry.statement),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Summary KPIs
                  const Text('ملخص المسير المالي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: AppColors.primary)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildSummaryCard('إجمالي الأساسيات', '${totals['basic']!.toStringAsFixed(2)} ر.س', Icons.account_balance_outlined, const Color(0xFF1976D2)),
                      _buildSummaryCard('إجمالي البدلات', '${totals['allowances']!.toStringAsFixed(2)} ر.س', Icons.add_chart_outlined, const Color(0xFF2E7D32)),
                      _buildSummaryCard('إجمالي الإضافي', '${totals['overtime']!.toStringAsFixed(2)} ر.س', Icons.access_time_outlined, const Color(0xFFED6C02)),
                      _buildSummaryCard('إجمالي المكافآت', '${totals['bonus']!.toStringAsFixed(2)} ر.س', Icons.stars_outlined, const Color(0xFF8E24AA)),
                      _buildSummaryCard('إجمالي الخصومات', '${totals['deductions']!.toStringAsFixed(2)} ر.س', Icons.remove_circle_outline, Colors.red),
                      _buildSummaryCard('صافي المسير', '${totals['net']!.toStringAsFixed(2)} ر.س', Icons.monetization_on_outlined, AppColors.primary),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Journal Entry Lines Table
                  const Text('سطور القيد المحاسبي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: AppColors.primary)),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
                        columns: const [
                          DataColumn(label: Text('الحساب', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                          DataColumn(label: Text('مدين', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                          DataColumn(label: Text('دائن', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                          DataColumn(label: Text('البيان', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                        ],
                        rows: entry.lines.map((line) {
                          return DataRow(cells: [
                            DataCell(Text('${line.accountCode} - ${line.accountName}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                            DataCell(Text(line.debit > 0 ? '${line.debit.toStringAsFixed(2)} ر.س' : '—', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Color(0xFF2E7D32)))),
                            DataCell(Text(line.credit > 0 ? '${line.credit.toStringAsFixed(2)} ر.س' : '—', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.red))),
                            DataCell(Text(line.notes ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Balance Check
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: entry.isBalanced ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: entry.isBalanced ? const Color(0xFF2E7D32) : Colors.red),
                    ),
                    child: Row(
                      children: [
                        Icon(entry.isBalanced ? Icons.check_circle_outline : Icons.error_outline,
                            color: entry.isBalanced ? const Color(0xFF2E7D32) : Colors.red, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.isBalanced ? 'القيد متوازن ✓' : 'تنبيه: القيد غير متوازن ⚠️',
                                style: TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: entry.isBalanced ? const Color(0xFF2E7D32) : Colors.red),
                              ),
                              Text(
                                'إجمالي المدين: ${entry.totalDebit.toStringAsFixed(2)} ر.س  |  '
                                'إجمالي الدائن: ${entry.totalCredit.toStringAsFixed(2)} ر.س',
                                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: entry.isBalanced ? const Color(0xFF2E7D32) : Colors.red),
                              ),
                            ],
                          ),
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
                  final dateStr = '${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')}';
                  final path = await LabExportService.exportOfficialDocumentHtml(
                    filePrefix: 'payroll_je_${entry.entryNumber}',
                    docTitle: 'قيد مسير رواتب ${entry.entryNumber}',
                    bannerTitle: 'سند قيد مسير رواتب - Payroll Journal Voucher',
                    docNumber: entry.entryNumber,
                    rightColumnPairs: [
                      MapEntry('رقم القيد', entry.entryNumber),
                      MapEntry('الفرع', entry.branch),
                      MapEntry('البيان', entry.statement),
                    ],
                    leftColumnPairs: [
                      MapEntry('التاريخ', dateStr),
                      MapEntry('الحالة', _getStatusString(entry.status)),
                      MapEntry('المنشئ', entry.createdBy),
                    ],
                    sections: [
                      OfficialDocumentSection(
                        title: 'سطور القيد المحاسبي (Journal Lines)',
                        headers: const ['الحساب', 'مدين (ر.س)', 'دائن (ر.س)', 'ملاحظات'],
                        rows: entry.lines
                            .map((l) => [
                                  '${l.accountCode} - ${l.accountName}',
                                  l.debit.toStringAsFixed(2),
                                  l.credit.toStringAsFixed(2),
                                  l.notes ?? '',
                                ])
                            .toList(),
                      ),
                    ],
                    summaryRows: [
                      MapEntry('إجمالي المدين', '${entry.totalDebit.toStringAsFixed(2)} ر.س'),
                      MapEntry('إجمالي الدائن', '${entry.totalCredit.toStringAsFixed(2)} ر.س'),
                    ],
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم تصدير سند القيد للطباعة/PDF: $path'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تعذر تصدير السند: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              icon: const Icon(Icons.print_outlined, size: 16, color: AppColors.primary),
              label: const Text('طباعة القيد', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
          ),
          Expanded(child: Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: valueColor ?? AppColors.textDark))),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: color), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accProv = Provider.of<AccountingProvider>(context);
    // Filter journal entries to only show payroll entries
    final payrollEntries = accProv.journalEntries.where((e) => e.source == EntrySource.payroll).toList();

    final periodsList = _buildPeriodsList(payrollEntries);
    final safePeriod = periodsList.contains(_selectedPeriod) ? _selectedPeriod : 'الكل';

    // Filter by search and dropdown filters
    final filtered = payrollEntries.where((entry) {
      final matchesSearch = entry.entryNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          entry.statement.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          entry.branch.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesPeriod = safePeriod == 'الكل' || _getPeriodFromDate(entry.date) == safePeriod;
      final matchesBranch = _selectedBranch == 'الكل' || entry.branch.contains(_selectedBranch);
      final matchesStatus = _selectedStatus == 'الكل' || _getStatusString(entry.status) == _selectedStatus;
      return matchesSearch && matchesPeriod && matchesBranch && matchesStatus;
    }).toList();

    // Calculate totals from actual journal entries
    final totals = _calculateTotals(filtered);
    final double totalBasic = totals['basic']!;
    final double totalAllowances = totals['allowances']!;
    final double totalOvertime = totals['overtime']!;
    final double totalBonus = totals['bonus']!;
    final double totalDeductions = totals['deductions']!;
    final double totalNet = totals['net']!;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['المحاسبة', 'قيود الرواتب'],
            addButtonLabel: 'ترحيل مسير رواتب جديد',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () {
              // Navigate to HR Payroll Screen to create new payroll
              widget.onNavigate?.call('payroll');
            },
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Period & Branch Filter Bar
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(Icons.filter_list_outlined, size: 20, color: AppColors.primary),
                        const Text('فلترة: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
                        SizedBox(
                          width: 180,
                          child: DropdownButtonFormField<String>(
                            initialValue: safePeriod,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'الفترة', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                            items: periodsList.map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)))).toList(),
                            onChanged: (val) => setState(() => _selectedPeriod = val!),
                          ),
                        ),
                        SizedBox(
                          width: 180,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedBranch,
                            decoration: const InputDecoration(labelText: 'الفرع', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                            items: _branches.map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)))).toList(),
                            onChanged: (val) => setState(() => _selectedBranch = val!),
                          ),
                        ),
                        SizedBox(
                          width: 140,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedStatus,
                            decoration: const InputDecoration(labelText: 'الحالة', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                            items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)))).toList(),
                            onChanged: (val) => setState(() => _selectedStatus = val!),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Summary KPI Cards
                  LayoutBuilder(builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 700;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildKpiCard(
                          title: 'إجمالي الأساسيات',
                          value: '${totalBasic.toStringAsFixed(0)} ر.س',
                          icon: Icons.account_balance_outlined,
                          color: const Color(0xFF1976D2),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'إجمالي البدلات والإضافي والمكافآت',
                          value: '${(totalAllowances + totalOvertime + totalBonus).toStringAsFixed(0)} ر.س',
                          icon: Icons.add_chart_outlined,
                          color: const Color(0xFF2E7D32),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'إجمالي الخصومات',
                          value: '${totalDeductions.toStringAsFixed(0)} ر.س',
                          icon: Icons.remove_circle_outline,
                          color: Colors.red,
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'صافي المسير الكلي',
                          value: '${totalNet.toStringAsFixed(0)} ر.س',
                          icon: Icons.monetization_on_outlined,
                          color: AppColors.primary,
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 20),

                  // Payroll Journal Entries Table
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: filtered.isEmpty
                        ? Container(
                            padding: const EdgeInsets.all(40),
                            child: const Center(
                              child: Column(
                                children: [
                                  Icon(Icons.receipt_long_outlined, size: 64, color: AppColors.textGray),
                                  SizedBox(height: 16),
                                  Text('لا توجد قيود رواتب مطابقة للفلترة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, color: AppColors.textGray)),
                                  SizedBox(height: 8),
                                  Text('قم بتعديل الفلاتر أو أضف قيد رواتب جديد', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray)),
                                ],
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                              horizontalMargin: 16,
                              columnSpacing: 20,
                              columns: const [
                                DataColumn(label: Text('رقم القيد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('الفترة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('الفرع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('الموظفين', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('الأساسيات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('البدلات + الإضافي + المكافآت', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('الخصومات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('صافي المسير', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                              ],
                              rows: filtered.map((entry) {
                                final totals = _calculateTotals([entry]);
                                final statusColor = _getStatusColor(_getStatusString(entry.status));
                                return DataRow(cells: [
                                  DataCell(Text(entry.entryNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                  DataCell(Text('${entry.date.day}/${entry.date.month}/${entry.date.year}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                  DataCell(Text(_getPeriodFromDate(entry.date), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary))),
                                  DataCell(Text(entry.branch, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                  DataCell(Text('${entry.lines.where((l) => l.accountCode.startsWith('611')).isNotEmpty ? entry.lines.where((l) => l.accountCode.startsWith('611')).length : 1}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary))),
                                  DataCell(Text('${totals['basic']!.toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                  DataCell(Text('${(totals['allowances']! + totals['overtime']! + totals['bonus']!).toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: const Color(0xFF2E7D32)))),
                                  DataCell(Text('${totals['deductions']!.toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red))),
                                  DataCell(Text('${totals['net']!.toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary))),
                                  DataCell(
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: statusColor),
                                      ),
                                      child: Text(
                                        _getStatusString(entry.status),
                                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: statusColor, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    IconButton(
                                      icon: const Icon(Icons.visibility_outlined, color: AppColors.primary),
                                      tooltip: 'عرض التفاصيل',
                                      onPressed: () => _showEntryDetailsDialog(entry),
                                    ),
                                  ),
                                ]);
                              }).toList(),
                            ),
                          ),
                  ),

                  const SizedBox(height: 20),

                  // Totals Row
                  if (filtered.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4F8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD0D8E0)),
                      ),
                      child: Column(
                        children: [
                          const Text('إجمالي المصفى', style: TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AppColors.primary)),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 24,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _buildTotalChip('الأساسيات', totalBasic, const Color(0xFF1976D2)),
                              _buildTotalChip('البدلات + الإضافي + المكافآت', totalAllowances + totalOvertime + totalBonus, const Color(0xFF2E7D32)),
                              _buildTotalChip('الخصومات', totalDeductions, Colors.red),
                              _buildTotalChip('صافي المسير', totalNet, AppColors.primary),
                            ],
                          ),
                        ],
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

  Widget _buildTotalChip(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: color.withValues(alpha: 0.8))),
          Text('${value.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}