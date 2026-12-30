import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/invoice_settlement_service.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedAgingFilter = 'الكل';

  final List<String> _agingOptions = ['الكل', '0-30 يوم (حديث)', '31-60 يوم (متأخر)', '+60 يوم (حرج)'];

  List<Map<String, dynamic>> get _debtsList =>
      context.read<VeterinaryProvider>().openDebtRecords;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredDebts {
    return _debtsList.where((d) {
      final matchesSearch = d['clientName'].toString().contains(_searchQuery) ||
          d['clientId'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d['invoiceId'].toString().contains(_searchQuery);

      final matchesAging = _selectedAgingFilter == 'الكل' || d['agingCategory'] == _selectedAgingFilter;

      return matchesSearch && matchesAging;
    }).toList();
  }

  void _showCollectDebtDialog(Map<String, dynamic> debtData) {
    final double remaining = SafeCast.toDouble(debtData['remainingAmount']);
    final amountCtrl = TextEditingController(text: remaining.toStringAsFixed(2));
    final finProvInit = context.read<FinancialProvider>();
    final bankNames = finProvInit.bankAccounts.map((b) => b['name'].toString()).toList();
    final treasuryNames = finProvInit.treasuries.map((t) => t['name'].toString()).toList();
    final allAccounts = <String>{
      ...bankNames,
      ...treasuryNames,
      if (bankNames.isEmpty && treasuryNames.isEmpty) 'خزينة الفرع الرئيسي',
    }.toList();
    String method = 'بطاقة مدى / شبكة';
    String treasury = bankNames.isNotEmpty ? bankNames.first : allAccounts.first;

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [amountCtrl],
        child: StatefulBuilder(
          builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.payments, color: Color(0xFF0F6224)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('تحصيل دين العميل: ${debtData['clientName']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
                  ),
                ],
              ),
              scrollable: true,
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('رقم الفاتورة: ${debtData['invoiceId']} | الفرع: ${debtData['branch']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                          const SizedBox(height: 4),
                          Text('المبلغ المتبقي حالياً: ${remaining.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: Colors.red)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'مبلغ التحصيل (ر.س)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: method,
                      decoration: const InputDecoration(labelText: 'وسيلة الدفع', border: OutlineInputBorder()),
                      items: ['بطاقة مدى / شبكة', 'دفع نقدي (كاش)', 'تحويل بنكي مباشر', 'شيك']
                          .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        setDialogState(() {
                          method = val;
                          if (val.contains('نقدي') || val.contains('كاش')) {
                            if (treasuryNames.isNotEmpty) treasury = treasuryNames.first;
                          } else if (bankNames.isNotEmpty) {
                            treasury = bankNames.first;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: ValueKey(method),
                      initialValue: allAccounts.contains(treasury) ? treasury : allAccounts.first,
                      decoration: const InputDecoration(labelText: 'الحساب المودع فيه', border: OutlineInputBorder()),
                      items: allAccounts
                          .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                          .toList(),
                      onChanged: (val) => setDialogState(() => treasury = val!),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224)),
                  onPressed: () {
                    final messenger = ScaffoldMessenger.of(this.context);
                    final invId = debtData['invoiceId'].toString();
                    final double paid;
                    try {
                      paid = InvoiceSettlementService(
                        auth: this.context.read<AuthProvider>(),
                        veterinary: this.context.read<VeterinaryProvider>(),
                        accounting: this.context.read<AccountingProvider>(),
                        financial: this.context.read<FinancialProvider>(),
                        lab: this.context.read<LabProvider>(),
                      ).collect(
                        invoiceId: invId,
                        amount: double.tryParse(amountCtrl.text.trim()) ?? double.nan,
                        method: method,
                        depositAccount: treasury,
                        notes: 'تحصيل من شاشة الديون ($treasury)',
                      );
                    } on Exception catch (error) {
                      messenger.showSnackBar(SnackBar(
                        content: Text(error.toString().replaceFirst('Exception: ', '')),
                        backgroundColor: Colors.red,
                      ));
                      return;
                    }
                    Navigator.pop(ctx);
                    messenger.showSnackBar(SnackBar(
                      content: Text('تم ترحيل تحصيل ${paid.toStringAsFixed(2)} ر.س للفاتورة $invId'),
                      backgroundColor: const Color(0xFF0F6224),
                    ));
                  },
                  child: const Text('إصدار سند القبض', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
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
    final vetProv = context.watch<VeterinaryProvider>();
    final debts = vetProv.openDebtRecords;
    final filtered = _filteredDebts;
    final double totalRemaining = debts.fold(0.0, (sum, d) => sum + SafeCast.toDouble(d['remainingAmount']));
    final double totalCritical = debts
        .where((d) => SafeCast.toInt(d['agingDays']) > 30)
        .fold(0.0, (sum, d) => sum + SafeCast.toDouble(d['remainingAmount']));
    final int debtorCount = debts
        .where((d) => SafeCast.toDouble(d['remainingAmount']) > 0)
        .map((d) => (d['clientId']?.toString() ?? '').isNotEmpty && d['clientId'] != 'CL-WALK'
            ? d['clientId'].toString()
            : (d['clientName']?.toString().trim() ?? ''))
        .where((k) => k.isNotEmpty)
        .toSet()
        .length;
    final now = DateTime.now();
    final monthPrefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    double monthlyCollected = 0.0;
    for (final inv in vetProv.invoicesList) {
      if (inv['paymentStatus']?.toString() == 'ملغاة' || inv['status']?.toString() == 'ملغاة') continue;
      final history = (inv['paymentHistory'] as List?)?.whereType<Map>().toList() ?? const [];
      if (history.isNotEmpty) {
        for (final h in history) {
          if ((h['date']?.toString() ?? '').startsWith(monthPrefix)) {
            monthlyCollected += SafeCast.toDouble(h['amount']);
          }
        }
      } else if ((inv['date']?.toString() ?? '').startsWith(monthPrefix)) {
        monthlyCollected += SafeCast.toDouble(inv['paidAmount']);
      }
    }
    monthlyCollected = SafeCast.roundMoney(monthlyCollected);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['العملاء و الحيوانات', 'إدارة ومتابعة الديونات والتحصيل'],
            addButtonLabel: 'تصدير كشف الديونات',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () async {
              final today = DateTime.now();
              final dateStr =
                  '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
              final path = await LabExportService.exportOfficialDocumentHtml(
                filePrefix: 'clients_debts',
                docTitle: 'كشف متابعة ديون العملاء وأعمارها',
                bannerTitle: 'كشف متابعة ديون وتحصيل العملاء - Accounts Receivable Aging',
                docNumber: 'AR-$dateStr',
                rightColumnPairs: [
                  const MapEntry('القسم', 'التحصيل والائتمان'),
                  MapEntry('التصفية النشطة', _selectedAgingFilter),
                  MapEntry('عدد الحسابات', '${filtered.length}'),
                ],
                leftColumnPairs: [
                  MapEntry('رقم التقرير', 'AR-$dateStr'),
                  MapEntry('تاريخ الإصدار', dateStr),
                  const MapEntry('العملة', 'ريال سعودي (SAR)'),
                ],
                sections: [
                  OfficialDocumentSection(
                    title: 'تفاصيل المديونيات المستحقة (Client Receivables)',
                    headers: const ['المرجع', 'اسم العميل', 'رقم الفاتورة', 'أصل المبلغ', 'المدفوع', 'المتبقي', 'الحالة'],
                    rows: filtered
                        .map((d) => [
                              d['clientId']?.toString() ?? '-',
                              d['clientName']?.toString() ?? '-',
                              d['invoiceId']?.toString() ?? '-',
                              ((d['originalAmount'] as num?)?.toDouble() ?? 0).toStringAsFixed(2),
                              ((d['paidAmount'] as num?)?.toDouble() ?? 0).toStringAsFixed(2),
                              ((d['remainingAmount'] as num?)?.toDouble() ?? 0).toStringAsFixed(2),
                              d['status']?.toString() ?? '-',
                            ])
                        .toList(),
                  ),
                ],
                summaryRows: [
                  MapEntry('إجمالي المبالغ المتبقية', '${totalRemaining.toStringAsFixed(2)} ر.س'),
                  MapEntry('الديون المتأخرة (+30 يوم)', '${totalCritical.toStringAsFixed(2)} ر.س'),
                ],
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم تصدير كشف ديون العملاء الرسمي (PDF/Print): $path'),
                  backgroundColor: const Color(0xFF0F6224),
                ),
              );
            },
          ),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isDesktop = constraints.maxWidth >= 900;
                final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
                final horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // KPI Stat Cards - Responsive
                      _buildResponsiveKpiRow(totalRemaining, totalCritical, debtorCount, monthlyCollected, isDesktop),

                      const SizedBox(height: 20),

                      // Aging Bar - Responsive
                      _buildResponsiveAgingFilter(isDesktop),

                      const SizedBox(height: 16),

                      // Main Debts Table
                      if (filtered.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(40),
                          width: double.infinity,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                Text('لا توجد ديونات تطابق التصفية الحالية', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 16 : 14, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                        )
                      else if (isDesktop) ...[
                        // Desktop: DataTable with horizontal scroll
                        Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 1000),
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
                                columns: const [
                                  DataColumn(label: Text('العميل والفرع', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('رقم الفاتورة والتاريخ', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('الدين الأصلي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('المحصل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('المتبقي (الدين)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('عمر الدين والحالة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('التحصيل الفوري', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                ],
                                rows: filtered.map((d) {
                                  final double rem = SafeCast.toDouble(d['remainingAmount']);
                                  final int agingDays = SafeCast.toInt(d['agingDays']);
                                  return DataRow(cells: [
                                    DataCell(
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text((d['clientName'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5)),
                                          Text('${d['clientId']} | ${d['phone']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                        ],
                                      ),
                                    ),
                                    DataCell(
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text((d['invoiceId'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.primary)),
                                          Text('استحقاق: ${d['dueDate']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                        ],
                                      ),
                                    ),
                                    DataCell(Text('${SafeCast.toDouble(d['originalAmount']).toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                    DataCell(Text('${SafeCast.toDouble(d['paidAmount']).toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.green))),
                                    DataCell(Text('${rem.toStringAsFixed(0)} ر.س', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: rem > 0 ? Colors.red.shade900 : Colors.green))),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: agingDays > 30 ? Colors.red.shade50 : Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: agingDays > 30 ? Colors.red : Colors.green),
                                        ),
                                        child: Text('${d['status']} ($agingDays يوم)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: agingDays > 30 ? Colors.red.shade900 : Colors.green.shade900)),
                                      ),
                                    ),
                                    DataCell(
                                      rem > 0
                                          ? ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224)),
                                              onPressed: () => _showCollectDebtDialog(d),
                                              icon: const Icon(Icons.payments, size: 14, color: Colors.white),
                                              label: const Text('تحصيل مالي', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 11)),
                                            )
                                          : const Text('مسدد ✅', style: TextStyle(fontFamily: 'TajawalB', color: Colors.green)),
                                    ),
                                  ]);
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // Mobile/Tablet: Card list
                        ...filtered.map((d) {
                          final double rem = SafeCast.toDouble(d['remainingAmount']);
                          final int agingDays = SafeCast.toInt(d['agingDays']);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 1,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: AppColors.primary,
                                        child: Text(SafeCast.prefix(d['clientName'], 2, 'ع'), style: const TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 14)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text((d['clientName'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: AppColors.primary), maxLines: 1, overflow: TextOverflow.ellipsis),
                                            Text('${d['clientId']} | ${d['phone']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: agingDays > 30 ? Colors.red.shade50 : Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: agingDays > 30 ? Colors.red : Colors.green),
                                        ),
                                        child: Text('${d['status']} ($agingDays يوم)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: agingDays > 30 ? Colors.red.shade900 : Colors.green.shade900)),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('فاتورة: ${d['invoiceId']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.primary)),
                                          Text('استحقاق: ${d['dueDate']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text('الدين الأصلي: ${SafeCast.toDouble(d['originalAmount']).toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                          Text('محصل: ${SafeCast.toDouble(d['paidAmount']).toStringAsFixed(0)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green)),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text('المتبقي: ${rem.toStringAsFixed(0)} ر.س', style: TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: rem > 0 ? Colors.red.shade900 : Colors.green)),
                                  const SizedBox(height: 12),
                                  if (rem > 0)
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224)),
                                        onPressed: () => _showCollectDebtDialog(d),
                                        icon: const Icon(Icons.payments, size: 16, color: Colors.white),
                                        label: const Text('تحصيل مالي', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 12)),
                                      ),
                                    )
                                  else
                                    const Center(child: Text('مسدد ✅', style: TextStyle(fontFamily: 'TajawalB', color: Colors.green, fontSize: 14))),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Responsive Builders
  Widget _buildResponsiveKpiRow(double totalRemaining, double totalCritical, int debtorCount, double monthlyCollected, bool isDesktop) {
    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: _buildKpiCard('إجمالي الديون القائمة', '${totalRemaining.toStringAsFixed(0)} ر.س', Icons.account_balance_wallet, Colors.red.shade800, 'على كافة العملاء')),
          const SizedBox(width: 12),
          Expanded(child: _buildKpiCard('الديون المتأخرة (+30 يوم)', '${totalCritical.toStringAsFixed(0)} ر.س', Icons.warning_amber, Colors.orange.shade800, 'تستوجب متابعة التحصيل')),
          const SizedBox(width: 12),
          Expanded(child: _buildKpiCard('تحصيلات هذا الشهر', '${monthlyCollected.toStringAsFixed(0)} ر.س', Icons.verified, Colors.green.shade800, 'تحصيلات الشهر الحالي')),
          const SizedBox(width: 12),
          Expanded(child: _buildKpiCard('عدد العملاء المدينين', '$debtorCount عملاء', Icons.people_outline, Colors.blue.shade800, 'في مختلف الفروع')),
        ],
      );
    } else {
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _buildKpiCard('إجمالي الديون القائمة', '${totalRemaining.toStringAsFixed(0)} ر.س', Icons.account_balance_wallet, Colors.red.shade800, 'على كافة العملاء'),
          _buildKpiCard('الديون المتأخرة (+30 يوم)', '${totalCritical.toStringAsFixed(0)} ر.س', Icons.warning_amber, Colors.orange.shade800, 'تستوجب متابعة التحصيل'),
          _buildKpiCard('تحصيلات هذا الشهر', '${monthlyCollected.toStringAsFixed(0)} ر.س', Icons.verified, Colors.green.shade800, 'تحصيلات الشهر الحالي'),
          _buildKpiCard('عدد العملاء المدينين', '$debtorCount عملاء', Icons.people_outline, Colors.blue.shade800, 'في مختلف الفروع'),
        ],
      );
    }
  }

  Widget _buildResponsiveAgingFilter(bool isDesktop) {
    final fontSize = isDesktop ? 13.0 : 12.0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: LayoutBuilder(builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 600;
        if (isSmall) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.av_timer, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text('تصفية حسب عمر الدين (Aging Schedule):', style: TextStyle(fontFamily: 'TajawalB', fontSize: fontSize)),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedAgingFilter,
                  isExpanded: true,
                  items: _agingOptions.map((a) => DropdownMenuItem(value: a, child: Text(a, style: TextStyle(fontFamily: 'TajawalB', fontSize: fontSize, color: AppColors.primary)))).toList(),
                  onChanged: (val) => setState(() => _selectedAgingFilter = val!),
                ),
              ),
            ],
          );
        } else {
          return Row(
            children: [
              const Icon(Icons.av_timer, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              const Text('تصفية حسب عمر الدين (Aging Schedule):', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
              const SizedBox(width: 14),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedAgingFilter,
                    items: _agingOptions.map((a) => DropdownMenuItem(value: a, child: Text(a, style: TextStyle(fontFamily: 'TajawalB', fontSize: fontSize, color: AppColors.primary)))).toList(),
                    onChanged: (val) => setState(() => _selectedAgingFilter = val!),
                  ),
                ),
              ),
            ],
          );
        }
      }),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFEEEEEE))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                const SizedBox(height: 2),
                Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: AppColors.textDark)),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
