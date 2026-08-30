import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';

class BalanceSheetScreen extends StatelessWidget {
  const BalanceSheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final data = finProv.balanceSheetData;

    final double totalAssets = (data['totalAssets'] as num).toDouble();
    final double totalLiab = (data['totalLiabilities'] as num).toDouble();
    final double totalEquity = (data['totalEquity'] as num).toDouble();
    final double totalLiabEquity = (data['totalLiabilitiesAndEquity'] as num).toDouble();
    final bool isBalanced = data['isBalanced'] as bool;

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
                      '3. الميزانية العمومية (Balance Sheet)',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'صفحة تبيّن المركز المالي للمشروع وموازنة الأصول مع الالتزامات وحقوق الملكية',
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
                    color: isBalanced ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isBalanced ? Colors.green : Colors.red),
                  ),
                  child: Row(
                    children: [
                      Icon(isBalanced ? Icons.check_circle : Icons.warning, size: 16, color: isBalanced ? Colors.green : Colors.red),
                      const SizedBox(width: 6),
                      Text(
                        isBalanced ? 'الميزانية متزنة (الأصول = الالتزامات + الملكية)' : 'غير متزنة',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: isBalanced ? Colors.green.shade800 : Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Two Column Layout (Assets vs Liabilities & Equity)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Right Side: الأصول (Assets)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildGroupHeader('الأصول (Assets)', Icons.account_balance_rounded, const Color(0xFF2E7D32)),
                        const SizedBox(height: 12),

                        // الأصول المتداولة
                        _buildSubHeader('الأصول المتداولة (Current Assets)'),
                        _buildItem('الخزينة (نقداً بالخزائن)', (data['cashTreasury'] as num).toDouble()),
                        _buildItem('البنوك (الحسابات المصرفية)', (data['cashBanks'] as num).toDouble()),
                        _buildItem('العملاء (مستحقات ذمم عملاء)', (data['receivables'] as num).toDouble()),
                        _buildItem('المخزون (أدوية ومستلزمات ومواد)', (data['inventory'] as num).toDouble()),
                        _buildItem('مستحقات وأصول متداولة أخرى', (data['otherCurrentAssets'] as num).toDouble()),
                        _buildSubTotal('إجمالي الأصول المتداولة', (data['totalCurrentAssets'] as num).toDouble()),
                        const SizedBox(height: 16),

                        // الأصول الثابتة
                        _buildSubHeader('الأصول الثابتة (Fixed Assets)'),
                        _buildItem('أجهزة ومعدات تشغيلية', (data['fixedEquipment'] as num).toDouble()),
                        _buildItem('أثاث وتجهيزات مكاتب وفروع', (data['fixedFurniture'] as num).toDouble()),
                        _buildItem('سيارات ونقل ميداني', (data['fixedVehicles'] as num).toDouble()),
                        _buildItem('أجهزة طبية ومخبرية (LIS / CBC)', (data['fixedMedicalDevices'] as num).toDouble()),
                        _buildItem('أجهزة كمبيوتر وتقنية', (data['fixedComputers'] as num).toDouble()),
                        _buildSubTotal('إجمالي الأصول الثابتة', (data['totalFixedAssets'] as num).toDouble()),
                        const SizedBox(height: 20),

                        // إجمالي الأصول النهائي
                        _buildGrandTotalBox('إجمالي الأصول (Total Assets)', totalAssets, const Color(0xFF2E7D32)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Left Side: الالتزامات وحقوق الملكية (Liabilities & Equity)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildGroupHeader('الالتزامات وحقوق الملكية (Liabilities & Equity)', Icons.balance_rounded, AppColors.primary),
                        const SizedBox(height: 12),

                        // الالتزامات
                        _buildSubHeader('الالتزامات (Liabilities)'),
                        _buildItem('الموردين (ذمم ومستحقات شركات)', (data['suppliersPayable'] as num).toDouble()),
                        _buildItem('رواتب مستحقة غير مدفوعة', (data['salariesPayable'] as num).toDouble()),
                        _buildItem('مصروفات ومرافق مستحقة', (data['expensesPayable'] as num).toDouble()),
                        _buildItem('قروض والتزامات تمويلية', (data['loansPayable'] as num).toDouble()),
                        _buildItem('التزامات أخرى', (data['otherLiabilities'] as num).toDouble()),
                        _buildSubTotal('إجمالي الالتزامات', totalLiab, color: Colors.red.shade700),
                        const SizedBox(height: 16),

                        // حقوق الملكية
                        _buildSubHeader('حقوق الملكية (Equity)'),
                        _buildItem('رأس المال (Capital)', (data['capital'] as num).toDouble()),
                        _buildItem('الأرباح المحتجزة (Retained Earnings)', (data['retainedEarnings'] as num).toDouble()),
                        _buildItem('صافي أرباح الفترة الحالية', (data['periodProfit'] as num).toDouble()),
                        _buildSubTotal('إجمالي حقوق الملكية', totalEquity, color: AppColors.primary),
                        const SizedBox(height: 20),

                        // إجمالي الالتزامات + حقوق الملكية
                        _buildGrandTotalBox('إجمالي الالتزامات + حقوق الملكية', totalLiabEquity, AppColors.primary),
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

  Widget _buildGroupHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildSubHeader(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(title, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
    );
  }

  Widget _buildItem(String label, double val) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark)),
          Text('${val.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark)),
        ],
      ),
    );
  }

  Widget _buildSubTotal(String label, double val, {Color? color}) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? AppColors.primary).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: color ?? AppColors.primary)),
          Text('${val.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: color ?? AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildGrandTotalBox(String label, double val, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, fontWeight: FontWeight.bold, color: color)),
          Text('${val.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
