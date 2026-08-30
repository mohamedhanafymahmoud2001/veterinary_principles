import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';

class FinancialDashboardScreen extends StatefulWidget {
  const FinancialDashboardScreen({super.key});

  @override
  State<FinancialDashboardScreen> createState() => _FinancialDashboardScreenState();
}

class _FinancialDashboardScreenState extends State<FinancialDashboardScreen> {
  String _selectedPeriod = 'هذا الشهر';
  String _selectedBranch = 'جميع الفروع';
  String _selectedDept = 'جميع الأقسام';
  String _selectedActivity = 'جميع الأنشطة';

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final income = finProv.incomeStatementData;
    final totalTreasury = finProv.totalTreasuryBalance;
    final totalBank = finProv.totalBankBalance;
    final supplierPayables = finProv.totalSupplierPayables;

    final double totalRev = (income['totalRevenues'] as num).toDouble();
    final double totalExp = finProv.totalExpenses + (income['totalOperatingExpenses'] as num).toDouble();
    final double netProfit = totalRev - totalExp;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '1. لوحة التحكم المالية (Financial Dashboard)',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'ملخص المؤشرات المالية السريعة، أرصدة الخزائن والبنوك، وتوزيع الإيرادات والمصروفات',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 16, color: AppColors.primary),
                      SizedBox(width: 6),
                      Text('إدارة التدفقات المالية للشركة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Filters Bar (الفترة | الفرع | القسم | نوع النشاط)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.filter_list_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  const Text('الفلاتر: ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _buildFilterDropdown(
                            label: 'الفترة',
                            value: _selectedPeriod,
                            options: ['اليوم', 'هذا الأسبوع', 'هذا الشهر', 'الربع الحالي', 'السنة المالية'],
                            onChanged: (v) => setState(() => _selectedPeriod = v!),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterDropdown(
                            label: 'الفرع',
                            value: _selectedBranch,
                            options: ['جميع الفروع', 'الفرع الرئيسي - حفر الباطن', 'فرع حي الصناعية', 'فرع الصيدلية'],
                            onChanged: (v) => setState(() => _selectedBranch = v!),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterDropdown(
                            label: 'القسم',
                            value: _selectedDept,
                            options: ['جميع الأقسام', 'قسم الإدارة', 'قسم العيادات', 'قسم المختبر', 'قسم الصيدلية'],
                            onChanged: (v) => setState(() => _selectedDept = v!),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterDropdown(
                            label: 'نوع النشاط',
                            value: _selectedActivity,
                            options: ['جميع الأنشطة', 'عيادة بيطرية', 'صيدلية', 'معمل ومختبر (LIS)'],
                            onChanged: (v) => setState(() => _selectedActivity = v!),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 9 KPI Dashboard Cards (كما ورد في الصفحة الأولى بالوثيقة)
            LayoutBuilder(
              builder: (context, constraints) {
                final bool isNarrow = constraints.maxWidth < 900;
                return GridView.count(
                  crossAxisCount: isNarrow ? 2 : 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: isNarrow ? 2.1 : 2.4,
                  children: [
                    _buildKpiCard('إجمالي الإيرادات', '${totalRev.toStringAsFixed(0)} ر.س', Icons.trending_up_rounded, const Color(0xFF2E7D32)),
                    _buildKpiCard('إجمالي المصروفات', '${totalExp.toStringAsFixed(0)} ر.س', Icons.trending_down_rounded, const Color(0xFFD32F2F)),
                    _buildKpiCard('صافي الربح', '${netProfit.toStringAsFixed(0)} ر.س', Icons.account_balance_wallet_rounded, const Color(0xFF0288D1)),
                    _buildKpiCard('المبيعات', '355,000 ر.س', Icons.point_of_sale_rounded, Colors.teal),
                    _buildKpiCard('المشتريات', '88,000 ر.س', Icons.shopping_bag_outlined, Colors.indigo),
                    _buildKpiCard('المبالغ المستحقة للعملاء', '45,000 ر.س', Icons.people_outline, Colors.orange.shade800),
                    _buildKpiCard('المبالغ المستحقة للموردين', '${supplierPayables.toStringAsFixed(0)} ر.س', Icons.local_shipping_outlined, Colors.deepOrange),
                    _buildKpiCard('رصيد الخزينة', '${totalTreasury.toStringAsFixed(0)} ر.س', Icons.savings_outlined, Colors.purple),
                    _buildKpiCard('رصيد الحسابات البنكية', '${totalBank.toStringAsFixed(0)} ر.س', Icons.account_balance_outlined, Colors.blue.shade800),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Charts Section (الرسوم البيانية)
            const Text(
              'الرسوم البيانية والتحليل المالي:',
              style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Chart 1: الإيرادات والمصروفات خلال الشهر
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('الإيرادات والمصروفات خلال الشهر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildBarChartMockup(
                          series1Label: 'الإيرادات',
                          series1Val: totalRev,
                          series1Color: const Color(0xFF2E7D32),
                          series2Label: 'المصروفات',
                          series2Val: totalExp,
                          series2Color: const Color(0xFFD32F2F),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Chart 2: الإيرادات حسب النشاط (عيادة / صيدلية / معمل)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('الإيرادات حسب النشاط: عيادة / صيدلية / معمل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildActivityBreakdownProgress(income),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark),
          onChanged: onChanged,
          items: options.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: color), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChartMockup({
    required String series1Label,
    required double series1Val,
    required Color series1Color,
    required String series2Label,
    required double series2Val,
    required Color series2Color,
  }) {
    final maxVal = series1Val > series2Val ? series1Val : series2Val;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(children: [Container(width: 12, height: 12, color: series1Color), const SizedBox(width: 6), Text(series1Label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))]),
            const SizedBox(width: 20),
            Row(children: [Container(width: 12, height: 12, color: series2Color), const SizedBox(width: 6), Text(series2Label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))]),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 140,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildBarGroup('الأسبوع 1', 65000, 22000, maxVal, series1Color, series2Color),
              _buildBarGroup('الأسبوع 2', 88000, 31000, maxVal, series1Color, series2Color),
              _buildBarGroup('الأسبوع 3', 110000, 45000, maxVal, series1Color, series2Color),
              _buildBarGroup('الأسبوع 4', series1Val * 0.3, series2Val * 0.3, maxVal, series1Color, series2Color),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBarGroup(String label, double v1, double v2, double maxVal, Color c1, Color c2) {
    final h1 = (v1 / maxVal * 100).clamp(10.0, 100.0);
    final h2 = (v2 / maxVal * 100).clamp(10.0, 100.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(width: 14, height: h1, decoration: BoxDecoration(color: c1, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))),
            const SizedBox(width: 4),
            Container(width: 14, height: h2, decoration: BoxDecoration(color: c2, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))),
          ],
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
      ],
    );
  }

  Widget _buildActivityBreakdownProgress(Map<String, dynamic> income) {
    final double vet = (income['vetRevenues'] as num).toDouble();
    final double pharm = (income['pharmacyRevenues'] as num).toDouble();
    final double lab = (income['labRevenues'] as num).toDouble();
    final double other = (income['otherRevenues'] as num).toDouble();
    final double total = (income['totalRevenues'] as num).toDouble();

    return Column(
      children: [
        _buildProgressLine('إيرادات العيادات البيطرية', vet, total, Colors.teal),
        const SizedBox(height: 12),
        _buildProgressLine('إيرادات الصيدلية البيطرية', pharm, total, Colors.blue),
        const SizedBox(height: 12),
        _buildProgressLine('إيرادات المعمل والمختبر (LIS)', lab, total, Colors.purple),
        const SizedBox(height: 12),
        _buildProgressLine('إيرادات الخدمات الأخرى', other, total, Colors.orange),
      ],
    );
  }

  Widget _buildProgressLine(String title, double val, double total, Color color) {
    final pct = total > 0 ? (val / total) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark)),
            Text('${val.toStringAsFixed(0)} ر.س (${(pct * 100).toStringAsFixed(1)}%)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: color.withValues(alpha: 0.1),
            color: color,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
