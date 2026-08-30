import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';

class PayrollAccountingScreen extends StatefulWidget {
  const PayrollAccountingScreen({super.key});

  @override
  State<PayrollAccountingScreen> createState() => _PayrollAccountingScreenState();
}

class _PayrollAccountingScreenState extends State<PayrollAccountingScreen> {
  void _openApprovePayrollModal(BuildContext context, Map<String, dynamic> item) {
    final finProv = Provider.of<FinancialProvider>(context, listen: false);
    final allAccounts = [
      ...finProv.treasuries.map((t) => t['name'] as String),
      ...finProv.bankAccounts.map((b) => b['name'] as String),
    ];
    String selectedAccount = allAccounts.first;

    final empId = item['empId'] as String;
    final name = item['name'] as String;
    final netSalary = (item['netSalary'] as num).toDouble();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('اعتماد صرف الراتب وإنشاء القيد الآلي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الموظف / الطبيب: $name', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('صافي المستحق: ${netSalary.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.bold)),
                const Divider(height: 20),
                const Text('اختر الحساب المحول منه (الخزينة / البنك):', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: selectedAccount,
                  items: allAccounts.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                  onChanged: (val) {
                    if (val != null) setModalState(() => selectedAccount = val);
                  },
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'سيتم توليد قيد مالي تلقائي في المصروفات وخصم المبلغ فورياً من الحساب المحدد.',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
            ElevatedButton(
              onPressed: () {
                finProv.approveAndPaySalary(empId, selectedAccount);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم اعتماد راتب $name وإنشاء القيد المحاسبي التلقائي بنجاح'), backgroundColor: Colors.green),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: const Text('تأكيد الاعتماد والقيد', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final payrollList = finProv.payrollItems;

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
                      '8. ربط الرواتب والقيود الآلية (Payroll Accounting)',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'ربط كشوف المرتبات بالحسابات وتوليد القيد المالي التلقائي في الخزينة والبنك فور الاعتماد',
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
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 16, color: Colors.green),
                      SizedBox(width: 6),
                      Text('نظام القيد الآلي التلقائي مفعل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.green)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Table of Payroll & Journal Integration
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  // Table Header (الأساسي، البدلات، الخصومات، العمولة، السلف، صافي الراتب، المدفوع، المتبقي - كما بالصفحة 7)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Row(
                      children: const [
                        Expanded(flex: 3, child: Text('الموظف / الطبيب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('الأساسي', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('البدلات', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('الخصومات', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('العمولة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('السلف', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('صافي الراتب', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 2, child: Text('الحالة / القيد الآلي', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),

                  // Table Body Rows
                  ...payrollList.map((p) {
                    final String name = p['name'] ?? '';
                    final String role = p['role'] ?? '';
                    final double basic = (p['basicSalary'] as num).toDouble();
                    final double allow = (p['allowances'] as num).toDouble();
                    final double ded = (p['deductions'] as num).toDouble();
                    final double comm = (p['commission'] as num).toDouble();
                    final double adv = (p['advances'] as num).toDouble();
                    final double net = (p['netSalary'] as num).toDouble();
                    final String status = p['status'] ?? '';

                    final bool isApproved = status.contains('تم الاعتماد');

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.grey.shade200))),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold)),
                                Text(role, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                          Expanded(flex: 1, child: Text(basic.toStringAsFixed(0), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5))),
                          Expanded(flex: 1, child: Text('+${allow.toStringAsFixed(0)}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.green))),
                          Expanded(flex: 1, child: Text('-${ded.toStringAsFixed(0)}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.red))),
                          Expanded(flex: 1, child: Text('+${comm.toStringAsFixed(0)}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.blue))),
                          Expanded(flex: 1, child: Text('-${adv.toStringAsFixed(0)}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.orange))),
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${net.toStringAsFixed(0)} ر.س',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Align(
                              alignment: Alignment.center,
                              child: isApproved
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
                                      child: const Text('تم القيد التلقائي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                                    )
                                  : ElevatedButton.icon(
                                      onPressed: () => _openApprovePayrollModal(context, p),
                                      icon: const Icon(Icons.check_circle_outline, size: 14),
                                      label: const Text('اعتماد وإنشاء القيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        elevation: 0,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
