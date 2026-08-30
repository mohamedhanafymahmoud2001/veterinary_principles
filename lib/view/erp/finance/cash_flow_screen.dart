import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';

class CashFlowScreen extends StatelessWidget {
  const CashFlowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final data = finProv.cashFlowData;

    final double operating = (data['operatingCashFlow'] as num).toDouble();
    final double investing = (data['investingCashFlow'] as num).toDouble();
    final double financing = (data['financingCashFlow'] as num).toDouble();
    final double netChange = (data['netCashChange'] as num).toDouble();
    final double startCash = (data['startPeriodCash'] as num).toDouble();
    final double endCash = (data['endPeriodCash'] as num).toDouble();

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
                      '4. قائمة التدفقات النقدية (Cash Flow Statement)',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'تتبع الحركة النقدية الفعلية ومنابع واستخدامات الأموال في الأنشطة التشغيلية والاستثمارية والتمويلية',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'رصيد آخر الفترة: ${endCash.toStringAsFixed(2)} ر.س',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Cash Flow Categories Container
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. التدفقات من الأنشطة التشغيلية
                  _buildCategoryHeader('التدفقات النقدية من الأنشطة التشغيلية (Operating Activities)', Icons.local_activity_outlined, Colors.teal),
                  _buildFlowItem('تحصيلات المبيعات والخدمات من العملاء', (data['clientReceipts'] as num).toDouble()),
                  _buildFlowItem('مدفوعات المشتريات للموردين', (data['supplierPayments'] as num).toDouble()),
                  _buildFlowItem('مدفوعات رواتب الموظفين والأطباء', (data['salariesPayments'] as num).toDouble()),
                  _buildFlowItem('مدفوعات الإيجارات والمرافق', (data['rentPayments'] as num).toDouble()),
                  _buildFlowItem('مدفوعات المصروفات التشغيلية الأخرى', (data['operatingExpensesPayments'] as num).toDouble()),
                  _buildCategoryTotal('صافي التدفقات من الأنشطة التشغيلية', operating, Colors.teal),
                  const SizedBox(height: 20),

                  // 2. التدفقات من الأنشطة الاستثمارية
                  _buildCategoryHeader('التدفقات النقدية من الأنشطة الاستثمارية (Investing Activities)', Icons.inventory_2_outlined, Colors.indigo),
                  _buildFlowItem('شراء أجهزة ومعدات جديدة', (data['purchaseEquipment'] as num).toDouble()),
                  _buildFlowItem('شراء أجهزة طبية ومخبرية جديدة', (data['purchaseMedicalDevices'] as num).toDouble()),
                  _buildFlowItem('متحصلات بيع أصول قديمة', (data['saleOfAssets'] as num).toDouble()),
                  _buildCategoryTotal('صافي التدفقات من الأنشطة الاستثمارية', investing, Colors.indigo),
                  const SizedBox(height: 20),

                  // 3. التدفقات من الأنشطة التمويلية
                  _buildCategoryHeader('التدفقات النقدية من الأنشطة التمويلية (Financing Activities)', Icons.monetization_on_outlined, Colors.purple),
                  _buildFlowItem('إضافة رأس مال نقدية', (data['capitalAddition'] as num).toDouble()),
                  _buildFlowItem('متحصلات قروض جديدة', (data['newLoans'] as num).toDouble()),
                  _buildFlowItem('سداد أقساط وقروض بنكية', (data['loanRepayment'] as num).toDouble()),
                  _buildFlowItem('توزيعات أرباح على الشركاء', (data['dividendsPaid'] as num).toDouble()),
                  _buildCategoryTotal('صافي التدفقات من الأنشطة التمويلية', financing, Colors.purple),
                  const SizedBox(height: 24),

                  // 4. صافي التغير ورصيد أول وآخر الفترة (المعادلة النهائية بالصفحة 4)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow('رصيد النقدية أول الفترة:', '${startCash.toStringAsFixed(2)} ر.س'),
                        const SizedBox(height: 4),
                        _buildSummaryRow(
                          'صافي التغير في النقدية (التشغيلية + الاستثمارية + التمويلية):',
                          '${netChange >= 0 ? "+" : ""}${netChange.toStringAsFixed(2)} ر.س',
                          color: netChange >= 0 ? Colors.green : Colors.red,
                        ),
                        const Divider(height: 16),
                        _buildSummaryRow(
                          'رصيد النقدية آخر الفترة (رصيد أول الفترة + صافي التغير):',
                          '${endCash.toStringAsFixed(2)} ر.س',
                          isBold: true,
                          color: AppColors.primary,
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
    );
  }

  Widget _buildCategoryHeader(String title, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildFlowItem(String label, double val) {
    final bool isPositive = val >= 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark)),
          Text(
            '${val.toStringAsFixed(2)} ر.س',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12,
              color: val == 0 ? Colors.grey : (isPositive ? Colors.green.shade800 : Colors.red.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTotal(String label, double val, Color color) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: color)),
          Text('${val.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String val, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontFamily: isBold ? 'TajawalM' : 'TajawalR', fontSize: isBold ? 13 : 12, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(val, style: TextStyle(fontFamily: isBold ? 'TajawalM' : 'TajawalR', fontSize: isBold ? 14 : 12.5, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color ?? AppColors.textDark)),
      ],
    );
  }
}
