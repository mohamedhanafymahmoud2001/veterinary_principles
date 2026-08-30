import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';
import '../erp_shared_widgets.dart';

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedMonth = 'أغسطس 2026';
  String _selectedStatusFilter = 'الكل';

  final List<String> _months = [
    'أغسطس 2026',
    'يوليو 2026',
    'يونيو 2026',
    'مايو 2026',
    'أبريل 2026',
  ];

  final List<String> _statusOptions = ['الكل', 'تم الصرف', 'قيد المعالجة', 'بانتظار الاعتماد'];

  // Dummy Payroll Items
  final List<Map<String, dynamic>> _payrollItems = [
    {
      'empId': 'EMP-101',
      'empName': 'د. أحمد محمود السالم',
      'role': 'طبيب بيطري أول',
      'branch': 'فرع الرياض الرئيسي',
      'basicSalary': 14500.0,
      'allowances': 3000.0, // Housing + Trans
      'overtime': 750.0,
      'deductions': 1305.0, // GOSI / Tax
      'netSalary': 16945.0,
      'status': 'تم الصرف',
      'paymentDate': '2026-08-01',
    },
    {
      'empId': 'EMP-102',
      'empName': 'د. سارة فهد القحطاني',
      'role': 'أخصائية مختبرات بيطرية',
      'branch': 'فرع الرياض الرئيسي',
      'basicSalary': 12000.0,
      'allowances': 2500.0,
      'overtime': 0.0,
      'deductions': 1080.0,
      'netSalary': 13420.0,
      'status': 'تم الصرف',
      'paymentDate': '2026-08-01',
    },
    {
      'empId': 'EMP-103',
      'empName': 'م. خالد عبدالله الدوسري',
      'role': 'مدير الفرع',
      'branch': 'فرع جدة',
      'basicSalary': 16500.0,
      'allowances': 4000.0,
      'overtime': 1200.0,
      'deductions': 1485.0,
      'netSalary': 20215.0,
      'status': 'تم الصرف',
      'paymentDate': '2026-08-01',
    },
    {
      'empId': 'EMP-104',
      'empName': 'عمر عبد الرحمن الشمري',
      'role': 'موظف استقبال وتنسيق',
      'branch': 'فرع الرياض الرئيسي',
      'basicSalary': 6500.0,
      'allowances': 1200.0,
      'overtime': 0.0,
      'deductions': 585.0,
      'netSalary': 7115.0,
      'status': 'قيد المعالجة',
      'paymentDate': '--',
    },
    {
      'empId': 'EMP-105',
      'empName': 'د. ياسر طارق الغامدي',
      'role': 'جراح بيطري متخصص',
      'branch': 'فرع الدمام',
      'basicSalary': 15800.0,
      'allowances': 3500.0,
      'overtime': 950.0,
      'deductions': 1422.0,
      'netSalary': 18828.0,
      'status': 'بانتظار الاعتماد',
      'paymentDate': '--',
    },
    {
      'empId': 'EMP-106',
      'empName': 'ريم محمد المطيري',
      'role': 'محاسبة صيدلية ومستودع',
      'branch': 'فرع جدة',
      'basicSalary': 8500.0,
      'allowances': 1800.0,
      'overtime': 300.0,
      'deductions': 765.0,
      'netSalary': 9835.0,
      'status': 'تم الصرف',
      'paymentDate': '2026-08-01',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredPayroll {
    return _payrollItems.where((item) {
      final matchesSearch = item['empName'].toString().contains(_searchQuery) ||
          item['empId'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item['role'].toString().contains(_searchQuery);

      final matchesStatus = _selectedStatusFilter == 'الكل' || item['status'] == _selectedStatusFilter;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _showPayslipDialog(Map<String, dynamic> item) {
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
                child: const Icon(Icons.receipt_long, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('قسيمة راتب موظف (Payslip)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
                  Text('مسير شهر: $_selectedMonth',
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                ],
              ),
            ],
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Employee Card Summary inside Payslip
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            item['empName'].toString().substring(0, 2),
                            style: const TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['empName'],
                                  style: const TextStyle(
                                      fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold)),
                              Text('${item['role']} - ${item['empId']}',
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                              Text(item['branch'],
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text('تفاصيل المستحقات (Earnings):',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F6224))),
                  const SizedBox(height: 8),
                  _buildPayslipLine('الراتب الأساسي', '${item['basicSalary']} ريال'),
                  _buildPayslipLine('بدلات السكن والنقل', '${item['allowances']} ريال'),
                  _buildPayslipLine('ساعات العمل الإضافية', '${item['overtime']} ريال'),

                  const Divider(height: 24),

                  const Text('تفاصيل الاستقطاعات (Deductions):',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red)),
                  const SizedBox(height: 8),
                  _buildPayslipLine('تأمينات اجتماعية / استقطاع', '- ${item['deductions']} ريال', isNegative: true),

                  const Divider(height: 24, thickness: 1.5),

                  // Net Payable Result Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'صافي الراتب المستحق للصرف:',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                        Text(
                          '${item['netSalary']} ريال',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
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
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.print_outlined, size: 16, color: AppColors.primary),
              label: const Text('طباعة القسيمة', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayslipLine(String label, String value, {bool isNegative = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textDark)),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: isNegative ? Colors.red : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPayroll;

    // Calculate totals
    double totalGross = 0;
    double totalAllowances = 0;
    double totalDeductions = 0;
    double totalNet = 0;

    for (var item in _payrollItems) {
      totalGross += (item['basicSalary'] as double);
      totalAllowances += (item['allowances'] as double) + (item['overtime'] as double);
      totalDeductions += (item['deductions'] as double);
      totalNet += (item['netSalary'] as double);
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Header Bar
          ErpScreenHeader(
            breadcrumbItems: const ['الموارد البشرية', 'كشف المرتبات'],
            addButtonLabel: 'اعتماد مسير الراتب',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم إرسال مسير الراتب للاعتماد بنجاح', style: TextStyle(fontFamily: 'TajawalM')),
                  backgroundColor: Color(0xFF0F6224),
                ),
              );
            },
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Financial Metric Cards
                  LayoutBuilder(builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 700;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildKpiCard(
                          title: 'إجمالي المرتبات الأساسية',
                          value: '${totalGross.toStringAsFixed(0)} ريال',
                          icon: Icons.account_balance_wallet_outlined,
                          color: const Color(0xFF1E88E5),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'البدلات والمكافآت الإضافية',
                          value: '${totalAllowances.toStringAsFixed(0)} ريال',
                          icon: Icons.card_giftcard_outlined,
                          color: const Color(0xFF00897B),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'إجمالي الاستقطاعات والخصم',
                          value: '${totalDeductions.toStringAsFixed(0)} ريال',
                          icon: Icons.remove_circle_outline,
                          color: Colors.red,
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                        _buildKpiCard(
                          title: 'صافي المسير المستحق',
                          value: '${totalNet.toStringAsFixed(0)} ريال',
                          icon: Icons.monetization_on_outlined,
                          color: const Color(0xFF2E7D32),
                          width: isMobile ? double.infinity : (constraints.maxWidth - 36) / 4,
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 20),

                  // Month & Status Selector Row
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.date_range, size: 20, color: AppColors.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'مسير شهر: ',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        DropdownButton<String>(
                          value: _selectedMonth,
                          underline: const SizedBox(),
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.bold),
                          items: _months.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                          onChanged: (val) => setState(() => _selectedMonth = val!),
                        ),
                        const Spacer(),
                        const Text('حالة الصرف: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                        DropdownButton<String>(
                          value: _selectedStatusFilter,
                          underline: const SizedBox(),
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                          items: _statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Payroll DataTable
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                        horizontalMargin: 16,
                        columnSpacing: 22,
                        columns: const [
                          DataColumn(label: Text('الموظف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الفرع والوظيفة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الراتب الأساسي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('البدلات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الإضافي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الاستقطاعات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('صافي الراتب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                        ],
                        rows: filtered.map((item) {
                          Color badgeColor;
                          if (item['status'] == 'تم الصرف') {
                            badgeColor = const Color(0xFF2E7D32);
                          } else if (item['status'] == 'قيد المعالجة') {
                            badgeColor = const Color(0xFF0288D1);
                          } else {
                            badgeColor = const Color(0xFFED6C02);
                          }

                          return DataRow(
                            cells: [
                              DataCell(
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['empName'], style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13)),
                                    Text(item['empId'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  ],
                                ),
                              ),
                              DataCell(
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['role'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                    Text(item['branch'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  ],
                                ),
                              ),
                              DataCell(Text('${item['basicSalary']} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                              DataCell(Text('${item['allowances']} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                              DataCell(Text('${item['overtime']} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                              DataCell(Text('- ${item['deductions']} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.red))),
                              DataCell(
                                Text(
                                  '${item['netSalary']} ر.س',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F6224)),
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item['status'],
                                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: badgeColor, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              DataCell(
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    side: const BorderSide(color: AppColors.primary),
                                  ),
                                  onPressed: () => _showPayslipDialog(item),
                                  icon: const Icon(Icons.description_outlined, size: 14, color: AppColors.primary),
                                  label: const Text('قسيمة الراتب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary)),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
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
                Text(
                  title,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
