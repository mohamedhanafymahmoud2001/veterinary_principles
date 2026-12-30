import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';

class AccountingDashboardScreen extends StatelessWidget {
  final void Function(String route)? onNavigate;

  const AccountingDashboardScreen({super.key, this.onNavigate});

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
                  // 1. PAGE HEADER & FILTERS BAR
                  // ─────────────────────────────────────────────────────────────────
                  _buildHeaderAndFilters(context, accProv, isDesktop, isTablet, isMobile, headerFontSize),
                  const SizedBox(height: 20),

                  // ─────────────────────────────────────────────────────────────────
                  // 2. 9 FINANCIAL KPI CARDS
                  // ─────────────────────────────────────────────────────────────────
                  _buildKpiGrid(context, accProv, isDesktop, isTablet, isMobile),
                  const SizedBox(height: 24),

                  // ─────────────────────────────────────────────────────────────────
                  // 3. CHARTS & ANALYTICS SECTION
                  // ─────────────────────────────────────────────────────────────────
                  _buildChartsSection(context, accProv, isDesktop, isTablet, isMobile),
                  const SizedBox(height: 24),

                  // ─────────────────────────────────────────────────────────────────
                  // 4. ALERTS & PENDING FINANCIAL ACTIONS
                  // ─────────────────────────────────────────────────────────────────
                  _buildAlertsSection(context, isDesktop, isTablet, isMobile),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HEADER & FILTERS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildHeaderAndFilters(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double headerFontSize) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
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
                    child: const Icon(Icons.analytics_outlined, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'لوحة التحكم المالية والمحاسبية',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: headerFontSize,
                            color: AppColors.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'نظام المبادئ البيطري ERP - المؤشرات المالية الموحدة',
                          style: TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: headerFontSize - 6,
                            color: AppColors.textGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => onNavigate?.call('journal_entries'),
                icon: const Icon(Icons.add, size: 18),
                label: Text('قيد يومي جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 11 : 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12, vertical: isDesktop ? 12 : 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
          // Filters Row
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildFilterDropdown('الفترة الزمنية', accProv.selectedPeriod, ['هذا الشهر', 'الربع الحالي', 'السنة المالية ${DateTime.now().year}', 'الكل'], (val) => accProv.setFilterPeriod(val!), isMobile),
              _buildFilterDropdown('الفرع', accProv.selectedBranch, ['الكل', 'الفرع الرئيسي', 'فرع حي الصناعية', 'العيادة المتنقلة'], (val) => accProv.setFilterBranch(val!), isMobile),
              _buildFilterDropdown('مركز التكلفة', accProv.selectedCostCenter, ['الكل', 'الإدارة العامة', 'قسم العيادات', 'الصيدلية المركزية', 'المختبر البيطري LIS Hub'], (val) => accProv.setFilterCostCenter(val!), isMobile),
              _buildFilterDropdown('نوع النشاط', accProv.selectedActivity, ['الكل', 'العيادات', 'الصيدلية', 'المختبر', 'العمليات'], (val) => accProv.setFilterActivity(val!), isMobile),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged, bool isMobile) {
    final safeValue = items.contains(value) ? value : items.first;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text('$label: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: isMobile ? 10 : 11, color: AppColors.textGray)),
          DropdownButton<String>(
            value: safeValue,
            underline: const SizedBox.shrink(),
            style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 11 : 12, color: AppColors.textDark),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  List<JournalEntry> _filteredPostedEntries(AccountingProvider accProv) {
    final now = DateTime.now();
    return accProv.journalEntries.where((je) {
      if (je.status != EntryStatus.posted) return false;
      if (accProv.selectedBranch != 'الكل' && !je.branch.contains(accProv.selectedBranch)) {
        return false;
      }
      if (accProv.selectedCostCenter != 'الكل') {
        final ccKey = accProv.selectedCostCenter;
        final matchesJe = (je.costCenter ?? '').contains(ccKey) ||
            je.lines.any((l) => (l.costCenterName ?? '').contains(ccKey) || (l.costCenterId ?? '').contains(ccKey));
        if (!matchesJe) return false;
      }
      if (accProv.selectedPeriod == 'هذا الشهر') {
        if (je.date.year != now.year || je.date.month != now.month) return false;
      } else if (accProv.selectedPeriod == 'الربع الحالي') {
        final currQ = ((now.month - 1) ~/ 3) + 1;
        final jeQ = ((je.date.month - 1) ~/ 3) + 1;
        if (je.date.year != now.year || jeQ != currQ) return false;
      } else if (accProv.selectedPeriod.startsWith('السنة المالية')) {
        final yr = int.tryParse(accProv.selectedPeriod.replaceAll(RegExp(r'[^0-9]'), '')) ?? now.year;
        if (je.date.year != yr) return false;
      }
      if (accProv.selectedActivity != 'الكل') {
        final act = accProv.selectedActivity;
        final matchesAct = je.statement.contains(act) ||
            je.lines.any((l) =>
                (act == 'العيادات' && (l.accountCode == '410' || l.accountName.contains('العياد'))) ||
                (act == 'الصيدلية' && (l.accountCode == '420' || l.accountName.contains('الصيدل'))) ||
                (act == 'المختبر' && (l.accountCode == '430' || l.accountName.contains('المختبر'))) ||
                (act == 'العمليات' && (l.accountCode == '440' || l.accountName.contains('الجراح'))));
        if (!matchesAct) return false;
      }
      return true;
    }).toList();
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 9 KPI CARDS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildKpiGrid(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile) {
    int crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);
    final pnl = accProv.dynamicIncomeStatement;
    final bs = accProv.dynamicBalanceSheet;
    final bool hasFilter = accProv.selectedBranch != 'الكل' ||
        accProv.selectedCostCenter != 'الكل' ||
        accProv.selectedActivity != 'الكل' ||
        (accProv.selectedPeriod != 'الكل' && !accProv.selectedPeriod.startsWith('السنة المالية'));

    double rev = SafeCast.toDouble(pnl['totalRevenues']);
    double exp = SafeCast.toDouble(pnl['totalExpenses']);
    double cogs = SafeCast.toDouble(pnl['totalCogs']);
    double gross = SafeCast.toDouble(pnl['grossProfit']);
    double netProfit = SafeCast.toDouble(pnl['netProfit']);

    if (hasFilter) {
      final filtered = _filteredPostedEntries(accProv);
      rev = 0.0;
      exp = 0.0;
      cogs = 0.0;
      for (final je in filtered) {
        for (final l in je.lines) {
          final acc = accProv.getAccountById(l.accountId) ?? accProv.getAccountByCode(l.accountCode);
          if (acc == null) continue;
          if (acc.accountType == AccountType.revenue) rev += (l.credit - l.debit);
          if (acc.accountType == AccountType.expense) exp += (l.debit - l.credit);
          if (acc.accountType == AccountType.cogs) cogs += (l.debit - l.credit);
        }
      }
      gross = rev - cogs;
      final op = gross - exp;
      netProfit = op > 0 ? SafeCast.roundMoney(op * 0.975) : SafeCast.roundMoney(op);
    }

    final marginPct = rev > 0 ? ((gross / rev) * 100).toStringAsFixed(1) : '0.0';
    final cash = SafeCast.toDouble(bs['cash']);
    final banks = SafeCast.toDouble(bs['banks']);
    final ar = SafeCast.toDouble(bs['receivables']);
    final ap = SafeCast.toDouble(bs['payables']);

    final kpis = [
      {'title': 'إجمالي الإيرادات', 'value': '${rev.toStringAsFixed(2)} ر.س', 'subtitle': hasFilter ? 'حسب الفلتر النشط' : 'من واقع دليل الحسابات', 'icon': Icons.trending_up, 'color': Colors.green, 'route': 'income_statement'},
      {'title': 'إجمالي المصروفات', 'value': '${exp.toStringAsFixed(2)} ر.س', 'subtitle': 'تشغيلية وإدارية', 'icon': Icons.trending_down, 'color': Colors.red, 'route': 'expenses'},
      {'title': 'تكلفة المبيعات (COGS)', 'value': '${cogs.toStringAsFixed(2)} ر.س', 'subtitle': 'أدوية ومستلزمات مختبر', 'icon': Icons.shopping_cart_outlined, 'color': Colors.orange, 'route': 'income_statement'},
      {'title': 'مجمل الربح (Gross Profit)', 'value': '${gross.toStringAsFixed(2)} ر.س', 'subtitle': 'هامش الربح الإجمالي $marginPct%', 'icon': Icons.account_balance_wallet_outlined, 'color': Colors.teal, 'route': 'income_statement'},
      {'title': 'صافي الربح النهائي', 'value': '${netProfit.toStringAsFixed(2)} ر.س', 'subtitle': 'بعد مخصص الزكاة التقديري 2.5%', 'icon': Icons.monetization_on_outlined, 'color': Colors.blue, 'route': 'income_statement'},
      {'title': 'رصيد الخزائن النقدية', 'value': '${cash.toStringAsFixed(2)} ر.س', 'subtitle': 'خزائن الفروع والصيدلية', 'icon': Icons.payments_outlined, 'color': Colors.purple, 'route': 'treasury_banks'},
      {'title': 'رصيد الحسابات البنكية', 'value': '${banks.toStringAsFixed(2)} ر.س', 'subtitle': 'الأهلي والراجحي والرياض', 'icon': Icons.account_balance_outlined, 'color': Colors.indigo, 'route': 'treasury_banks'},
      {'title': 'مستحقات العملاء (الذمم)', 'value': '${ar.toStringAsFixed(2)} ر.س', 'subtitle': 'ذمم العملاء المسجلة', 'icon': Icons.people_alt_outlined, 'color': Colors.amber.shade800, 'route': 'customers_accounting'},
      {'title': 'مستحقات الموردين (الدائنون)', 'value': '${ap.toStringAsFixed(2)} ر.س', 'subtitle': 'شركات الأدوية والمستلزمات', 'icon': Icons.local_shipping_outlined, 'color': Colors.deepOrange, 'route': 'suppliers_accounting'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: isMobile ? 132 : 128,
      ),
      itemCount: kpis.length,
      itemBuilder: (context, index) {
        final item = kpis[index];
        final color = item['color'] as Color;

        return InkWell(
          onTap: () => onNavigate?.call(item['route'] as String),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF1F5F9)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item['title'] as String,
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textGray),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(item['icon'] as IconData, color: color, size: 18),
                    ),
                  ],
                ),
                Text(
                  item['value'] as String,
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  item['subtitle'] as String,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CHARTS & BREAKDOWN
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildChartsSection(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile) {
    bool useRowLayout = isDesktop || isTablet;

    return Column(
      children: [
        if (useRowLayout)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildRevenueVsExpensesCard(accProv)),
              const SizedBox(width: 16),
              Expanded(child: _buildRevenueByActivityCard(accProv)),
            ],
          )
        else ...[
          _buildRevenueVsExpensesCard(accProv),
          const SizedBox(height: 16),
          _buildRevenueByActivityCard(accProv),
        ],
        const SizedBox(height: 16),
        if (useRowLayout)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildRevenueByBranchCard(accProv)),
              const SizedBox(width: 16),
              Expanded(child: _buildExpensesByCostCenterCard(accProv)),
            ],
          )
        else ...[
          _buildRevenueByBranchCard(accProv),
          const SizedBox(height: 16),
          _buildExpensesByCostCenterCard(accProv),
        ],
      ],
    );
  }

  Widget _buildRevenueVsExpensesCard(AccountingProvider accProv) {
    final pnl = accProv.dynamicIncomeStatement;
    final currentRev = SafeCast.toDouble(pnl['totalRevenues']);
    final currentExp = SafeCast.toDouble(pnl['totalExpenses']);
    final maxVal = [currentRev, currentExp, 1.0].reduce((a, b) => a > b ? a : b);

    final byMonth = <String, ({double rev, double exp})>{};
    for (final je in _filteredPostedEntries(accProv)) {
      final key = '${je.date.year}-${je.date.month.toString().padLeft(2, '0')}';
      double r = 0.0, e = 0.0;
      for (final l in je.lines) {
        final acc = accProv.getAccountById(l.accountId) ?? accProv.getAccountByCode(l.accountCode);
        if (acc?.accountType == AccountType.revenue) r += (l.credit - l.debit);
        if (acc?.accountType == AccountType.expense) e += (l.debit - l.credit);
      }
      final prev = byMonth[key] ?? (rev: 0.0, exp: 0.0);
      byMonth[key] = (rev: prev.rev + r, exp: prev.exp + e);
    }

    final monthEntries = byMonth.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
    final chartRows = [
      ('الإجمالي التراكمي بدليل الحسابات', currentRev, currentExp, maxVal),
      ...monthEntries.take(4).map((m) {
        final mMax = [m.value.rev, m.value.exp, maxVal].reduce((a, b) => a > b ? a : b);
        return ('قيود شهر ${m.key}', m.value.rev, m.value.exp, mMax);
      }),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('مقارنة الإيرادات والمصروفات الحية 📈', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
          const SizedBox(height: 16),
          ...chartRows.map((row) => _buildBarRow(row.$1, row.$2, row.$3, row.$4)),
        ],
      ),
    );
  }

  Widget _buildBarRow(String month, double rev, double exp, double maxVal) {
    final safeMax = maxVal > 0 ? maxVal : 1.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(month, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(height: 10, decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(5))),
                    FractionallySizedBox(
                      widthFactor: (rev / safeMax).clamp(0.0, 1.0),
                      child: Container(height: 10, decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(5))),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text('${(rev / 1000).toStringAsFixed(1)} ألف', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(height: 10, decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(5))),
                    FractionallySizedBox(
                      widthFactor: (exp / safeMax).clamp(0.0, 1.0),
                      child: Container(height: 10, decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(5))),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text('${(exp / 1000).toStringAsFixed(1)} ألف', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.redAccent)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueByActivityCard(AccountingProvider accProv) {
    final pnl = accProv.dynamicIncomeStatement;
    final total = SafeCast.toDouble(pnl['totalRevenues']);
    final clinic = SafeCast.toDouble(pnl['clinicRev']);
    final lab = SafeCast.toDouble(pnl['labRev']);
    final pharm = SafeCast.toDouble(pnl['pharmRev']);
    final surgery = SafeCast.toDouble(pnl['surgeryRev']);
    final other = SafeCast.toDouble(pnl['otherRev']);
    final safeTotal = total > 0 ? total : 1.0;

    final activities = [
      {'name': 'العيادات البيطرية', 'amount': clinic, 'ratio': (clinic / safeTotal).clamp(0.0, 1.0), 'color': AppColors.primary},
      {'name': 'المختبر البيطري (LIS)', 'amount': lab, 'ratio': (lab / safeTotal).clamp(0.0, 1.0), 'color': Colors.teal},
      {'name': 'الصيدلية البيطرية', 'amount': pharm, 'ratio': (pharm / safeTotal).clamp(0.0, 1.0), 'color': Colors.blue},
      {'name': 'العمليات الجراحية', 'amount': surgery, 'ratio': (surgery / safeTotal).clamp(0.0, 1.0), 'color': Colors.deepPurple},
      {'name': 'استشارات وإيرادات أخرى', 'amount': other, 'ratio': (other / safeTotal).clamp(0.0, 1.0), 'color': Colors.amber.shade700},
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('توزيع الإيرادات حسب النشاط 📊', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
          const SizedBox(height: 16),
          ...activities.map((act) {
            final color = act['color'] as Color;
            final ratio = act['ratio'] as double;
            final amt = act['amount'] as double;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(act['name'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 8),
                      Text('${amt.toStringAsFixed(0)} ر.س (${(ratio * 100).toStringAsFixed(0)}%)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: color)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF1F5F9),
                      color: color,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRevenueByBranchCard(AccountingProvider accProv) {
    final posted = _filteredPostedEntries(accProv);
    final branchTotals = <String, double>{};
    for (final je in posted) {
      double rev = 0.0;
      for (final l in je.lines) {
        final acc = accProv.getAccountById(l.accountId) ?? accProv.getAccountByCode(l.accountCode);
        if (acc?.accountType == AccountType.revenue) rev += (l.credit - l.debit);
      }
      if (rev > 0) {
        branchTotals[je.branch] = (branchTotals[je.branch] ?? 0.0) + rev;
      }
    }
    if (branchTotals.isEmpty) {
      final totalRev = SafeCast.toDouble(accProv.dynamicIncomeStatement['totalRevenues']);
      branchTotals[ClinicIdentity.mainBranchName] = totalRev;
    }
    final grand = branchTotals.values.fold(0.0, (s, v) => s + v);
    final colors = [Colors.indigo, Colors.purple, Colors.teal, Colors.orange];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الإيرادات حسب الفرع (من القيود المرحلة) 🏢', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
          const SizedBox(height: 14),
          ...branchTotals.entries.toList().asMap().entries.map((item) {
            final ratio = grand > 0 ? (item.value.value / grand).clamp(0.0, 1.0) : 0.0;
            return _buildBranchRow(item.value.key, item.value.value, ratio, colors[item.key % colors.length]);
          }),
        ],
      ),
    );
  }

  Widget _buildBranchRow(String name, double val, double ratio, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.storefront, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
              Text('${val.toStringAsFixed(0)} ر.س (${(ratio * 100).toStringAsFixed(0)}%)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: color)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: ratio, minHeight: 5, backgroundColor: const Color(0xFFF1F5F9), color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesByCostCenterCard(AccountingProvider accProv) {
    final ccs = accProv.costCenters.where((c) => !c.isGroup).toList();
    final Map<String, double> dynamicCcExp = {};
    for (final je in accProv.journalEntries.where((e) => e.status == EntryStatus.posted)) {
      for (final l in je.lines) {
        if (!l.accountCode.startsWith('5') && !l.accountCode.startsWith('6')) continue;
        final net = (l.debit - l.credit);
        if (net <= 0) continue;
        final ccKey = (l.costCenterId ?? je.costCenter ?? '').trim();
        if (ccKey.isEmpty) continue;
        dynamicCcExp[ccKey] = (dynamicCcExp[ccKey] ?? 0.0) + net;
      }
    }
    double resolveExp(CostCenterModel cc) =>
        dynamicCcExp[cc.id] ?? dynamicCcExp[cc.code] ?? dynamicCcExp[cc.nameAr] ?? cc.totalExpenses;
    final totalCcExp = ccs.fold(0.0, (s, c) => s + resolveExp(c));
    final colors = [Colors.redAccent, Colors.orange, Colors.amber.shade800, Colors.blue, Colors.purple];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('المصروفات حسب مراكز التكلفة 🎯', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
          const SizedBox(height: 14),
          ...ccs.asMap().entries.map((entry) {
            final cc = entry.value;
            final expVal = resolveExp(cc);
            final ratio = totalCcExp > 0 ? (expVal / totalCcExp).clamp(0.0, 1.0) : 0.0;
            return _buildCostCenterProgress(cc.nameAr, expVal, ratio, colors[entry.key % colors.length]);
          }),
        ],
      ),
    );
  }

  Widget _buildCostCenterProgress(String name, double val, double ratio, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(name, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Text('${val.toStringAsFixed(0)} ر.س (${(ratio * 100).toStringAsFixed(0)}%)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: color)),
            ],
          ),
          const SizedBox(height: 3),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: ratio, minHeight: 5, backgroundColor: const Color(0xFFF1F5F9), color: color),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ALERTS SECTION
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildAlertsSection(BuildContext context, bool isDesktop, bool isTablet, bool isMobile) {
    final accProv = Provider.of<AccountingProvider>(context, listen: false);
    final draftCount = accProv.journalEntries.where((e) => e.status == EntryStatus.draft || e.status == EntryStatus.pendingApproval).length;
    final openPeriods = accProv.periods.where((p) => p.status != PeriodStatus.closed).map((p) => p.name).toList();
    final arBalance = SafeCast.toDouble(accProv.dynamicBalanceSheet['receivables']);
    final apBalance = SafeCast.toDouble(accProv.dynamicBalanceSheet['payables']);

    final alerts = [
      if (draftCount > 0)
        {'title': 'قيود بانتظار الاعتماد والترحيل 📝', 'desc': 'يوجد $draftCount قيد يومي بحالة مسودة أو قيد المراجعة يحتاج اعتماداً.', 'color': Colors.indigo.shade800, 'route': 'journal_entries'},
      if (arBalance > 0)
        {'title': 'أرصدة عملاء وذمم مدينة 💰', 'desc': 'إجمالي ذمم العملاء المفتوحة بدليل الحسابات: ${arBalance.toStringAsFixed(2)} ر.س.', 'color': Colors.amber.shade900, 'route': 'customers_accounting'},
      if (apBalance > 0)
        {'title': 'مستحقات موردين قائمة 🚛', 'desc': 'إجمالي أرصدة الموردين الدائنة: ${apBalance.toStringAsFixed(2)} ر.س.', 'color': Colors.red.shade800, 'route': 'suppliers_accounting'},
      if (openPeriods.isNotEmpty)
        {'title': 'فترات مالية مفتوحة للإقفال 🔒', 'desc': 'الفترات المفتوحة حالياً: ${openPeriods.join('، ')}.', 'color': Colors.teal.shade800, 'route': 'period_closing'},
      if (!accProv.isTrialBalanceBalanced)
        {'title': 'تنبيه: عدم توازن ميزان المراجعة ⚠️', 'desc': 'يوجد فرق بين إجمالي المدين وإجمالي الدائن يتطلب المراجعة.', 'color': Colors.red, 'route': 'trial_balance'},
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notifications_active_outlined, color: Colors.orange, size: 20),
              SizedBox(width: 8),
              Expanded(child: Text('التنبيهات المالية والإجراءات المطلوبة 🔔', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 14),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: alerts.length,
            separatorBuilder: (_, __) => const Divider(height: 16, color: Color(0xFFF1F5F9)),
            itemBuilder: (context, index) {
              final alert = alerts[index];
              return InkWell(
                onTap: () => onNavigate?.call(alert['route'] as String),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 36,
                        decoration: BoxDecoration(color: alert['color'] as Color, borderRadius: BorderRadius.circular(4)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(alert['title'] as String, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: alert['color'] as Color)),
                            Text(alert['desc'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textGray),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}