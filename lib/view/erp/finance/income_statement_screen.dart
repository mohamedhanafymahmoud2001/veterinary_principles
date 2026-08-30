import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';

class IncomeStatementScreen extends StatelessWidget {
  const IncomeStatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final data = finProv.incomeStatementData;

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
                      '2. قائمة الدخل (Income Statement / P&L)',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'أهم صفحة في القوائم المالية لمتابعة الإيرادات، تكلفة المبيعات، الأرباح، والمصروفات التشغيلية',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('جاري تصدير قائمة الدخل بصيغة PDF...'), backgroundColor: AppColors.primary),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf, size: 18),
                  label: const Text('تصدير PDF', style: TextStyle(fontFamily: 'TajawalM')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Financial Statement Main Table Container
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. الإيرادات Section
                  _buildSectionHeader('الإيرادات (Revenues)', Icons.arrow_circle_up_rounded, const Color(0xFF2E7D32)),
                  _buildLineItem('إيرادات العيادات البيطرية', (data['vetRevenues'] as num).toDouble()),
                  _buildLineItem('إيرادات الصيدلية البيطرية', (data['pharmacyRevenues'] as num).toDouble()),
                  _buildLineItem('إيرادات المعمل والمختبر', (data['labRevenues'] as num).toDouble()),
                  _buildLineItem('إيرادات الخدمات الأخرى', (data['otherRevenues'] as num).toDouble()),
                  _buildTotalLine('إجمالي الإيرادات', (data['totalRevenues'] as num).toDouble(), color: const Color(0xFF2E7D32)),
                  const SizedBox(height: 16),

                  // 2. تكلفة المبيعات Section
                  _buildSectionHeader('تكلفة المبيعات (Cost of Goods Sold - COGS)', Icons.shopping_cart_outlined, Colors.deepOrange),
                  _buildLineItem('تكلفة الأدوية والمستحضرات المباعة', (data['medicinesCost'] as num).toDouble()),
                  _buildLineItem('تكلفة مستلزمات وكواشف المعمل', (data['labSuppliesCost'] as num).toDouble()),
                  _buildLineItem('تكلفة الخدمات والتجهيزات المباشرة', (data['servicesCost'] as num).toDouble()),
                  _buildTotalLine('إجمالي تكلفة البيع', (data['totalCogs'] as num).toDouble(), color: Colors.deepOrange),
                  const SizedBox(height: 16),

                  // 3. مجمل الربح Section
                  _buildHighlightBox(
                    'مجمل الربح (Gross Profit)',
                    'إجمالي الإيرادات - إجمالي تكلفة البيع',
                    (data['grossProfit'] as num).toDouble(),
                    AppColors.primary,
                  ),
                  const SizedBox(height: 20),

                  // 4. المصروفات التشغيلية Section
                  _buildSectionHeader('المصروفات التشغيلية (Operating Expenses)', Icons.bar_chart_rounded, const Color(0xFFD32F2F)),
                  _buildLineItem('رواتب ومستحقات الكادر الطبي والإداري', (data['salariesExp'] as num).toDouble()),
                  _buildLineItem('إيجارات الفروع والمرافق', (data['rentExp'] as num).toDouble()),
                  _buildLineItem('كهرباء ومياه ومرافق', (data['utilitiesExp'] as num).toDouble()),
                  _buildLineItem('صيانة الأجهزة والمعدات البيطرية', (data['maintenanceExp'] as num).toDouble()),
                  _buildLineItem('تسويق وإعلانات حقلية', (data['marketingExp'] as num).toDouble()),
                  _buildLineItem('إنترنت واتصالات', (data['internetExp'] as num).toDouble()),
                  _buildLineItem('مصروفات إدارية وعومية', (data['adminExp'] as num).toDouble()),
                  _buildLineItem('مصروفات أخرى متنوعة', (data['otherExp'] as num).toDouble()),
                  _buildTotalLine('إجمالي المصروفات التشغيلية', (data['totalOperatingExpenses'] as num).toDouble(), color: const Color(0xFFD32F2F)),
                  const SizedBox(height: 16),

                  // 5. صافي الربح التشغيلي Section
                  _buildHighlightBox(
                    'صافي الربح التشغيلي (Operating Profit)',
                    'مجمل الربح - إجمالي المصروفات التشغيلية',
                    (data['operatingProfit'] as num).toDouble(),
                    Colors.teal.shade700,
                  ),
                  const SizedBox(height: 16),

                  // 6. الضريبة والربح النهائي Section
                  _buildLineItem('خصم ضريبة القيمة المضافة 15%', (data['taxAmount'] as num).toDouble(), isNegative: true),
                  const Divider(height: 20, thickness: 1.5),

                  // 7. صافي الربح بعد الضريبة
                  _buildHighlightBox(
                    'صافي الربح بعد الضريبة (Net Profit After Tax)',
                    'الربح النهائي القابل للتوزيع أو الاحتجاز',
                    (data['netProfitAfterTax'] as num).toDouble(),
                    const Color(0xFF2E7D32),
                    isGrandFinal: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildLineItem(String title, double val, {bool isNegative = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textDark)),
          Text(
            '${isNegative ? "- " : ""}${val.toStringAsFixed(2)} ر.س',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12.5,
              color: isNegative ? Colors.red : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalLine(String label, double val, {required Color color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          Text(
            '${val.toStringAsFixed(2)} ر.س',
            style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightBox(String title, String subtitle, double val, Color color, {bool isGrandFinal = false}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3), width: isGrandFinal ? 2 : 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: isGrandFinal ? 15 : 13.5,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
            ],
          ),
          Text(
            '${val.toStringAsFixed(2)} ر.س',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: isGrandFinal ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
