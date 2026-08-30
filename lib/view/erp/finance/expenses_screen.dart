import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _selectedCategoryFilter = 'الكل';

  void _openAddExpenseModal(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context, listen: false);
    final formKey = GlobalKey<FormState>();

    final statementController = TextEditingController();
    final amountController = TextEditingController();
    final supplierController = TextEditingController();
    final notesController = TextEditingController();
    final dateController = TextEditingController(text: '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}');

    String category = 'مصروفات إدارية';
    String branch = 'الفرع الرئيسي';
    String paymentMethod = 'تحويل بنكي';
    String accountUsed = finProv.bankAccounts.first['name'] as String;

    final categories = ['رواتب', 'إيجارات', 'كهرباء ومياه', 'صيانة', 'تسويق', 'إنترنت واتصالات', 'مصروفات إدارية', 'مصروفات أخرى'];
    final branches = ['الفرع الرئيسي', 'فرع حي الصناعية', 'المعمل المركزي', 'قسم الصيدلية'];
    final allAccounts = [
      ...finProv.bankAccounts.map((b) => b['name'] as String),
      ...finProv.treasuries.map((t) => t['name'] as String),
    ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Row(
            children: const [
              Icon(Icons.add_card_rounded, color: AppColors.primary),
              SizedBox(width: 8),
              Text('إضافة مصروف جديد (Add Expense)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
            ],
          ),
          content: SizedBox(
            width: 520,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: statementController,
                      decoration: const InputDecoration(labelText: 'بيان المصروف (السبب / الوصف) *', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: category,
                            items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                            onChanged: (v) => setModalState(() => category = v!),
                            decoration: const InputDecoration(labelText: 'نوع المصروف *', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: amountController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'المبلغ (ر.س) *', border: OutlineInputBorder()),
                            validator: (v) => (v == null || double.tryParse(v) == null || double.parse(v) <= 0) ? 'مبلغ غير صحيح' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: dateController,
                            decoration: const InputDecoration(labelText: 'التاريخ *', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: branch,
                            items: branches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                            onChanged: (v) => setModalState(() => branch = v!),
                            decoration: const InputDecoration(labelText: 'الفرع *', border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: paymentMethod,
                            items: ['كاش', 'تحويل بنكي', 'شبكة'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                            onChanged: (v) => setModalState(() => paymentMethod = v!),
                            decoration: const InputDecoration(labelText: 'طريقة الدفع *', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: accountUsed,
                            items: allAccounts.map((a) => DropdownMenuItem(value: a, child: Text(a, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (v) => setModalState(() => accountUsed = v!),
                            decoration: const InputDecoration(labelText: 'الحساب / الخزينة *', border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: supplierController,
                      decoration: const InputDecoration(labelText: 'المورد إن وجد', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: notesController,
                      decoration: const InputDecoration(labelText: 'ملاحظات وتفاصيل إضافية', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرفاق فاتورة المصروف')));
                      },
                      icon: const Icon(Icons.attach_file, size: 18),
                      label: const Text('إرفاق صورة/ملف الفاتورة', style: TextStyle(fontFamily: 'TajawalM')),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                finProv.addExpense(
                  statement: statementController.text.trim(),
                  category: category,
                  amount: double.parse(amountController.text),
                  date: dateController.text.trim(),
                  branch: branch,
                  paymentMethod: paymentMethod,
                  accountUsed: accountUsed,
                  supplier: supplierController.text.trim(),
                  notes: notesController.text.trim(),
                );
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تسجيل المصروف والخصم من الحساب بنجاح'), backgroundColor: Colors.green),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: const Text('حفظ المصروف', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final expensesList = finProv.expenses;

    final filtered = expensesList.where((e) {
      if (_selectedCategoryFilter == 'الكل') return true;
      return e['category'] == _selectedCategoryFilter;
    }).toList();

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
                      '6. إدارة المصروفات (Expenses Management)',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'سجل المصروفات التشغيلية للمرافق والرواتب والصيانة والتسويق مع خيارات الخصم الآلي',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _openAddExpenseModal(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('إضافة مصروف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Filter Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
              child: Row(
                children: [
                  const Text('تصفية حسب نوع المصروف: ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                  const SizedBox(width: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['الكل', 'رواتب', 'إيجارات', 'كهرباء ومياه', 'صيانة', 'تسويق', 'مصروفات إدارية'].map((cat) {
                        final isSel = _selectedCategoryFilter == cat;
                        return ChoiceChip(
                          label: Text(cat, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: isSel ? Colors.white : AppColors.textDark)),
                          selected: isSel,
                          selectedColor: AppColors.primary,
                          onSelected: (_) => setState(() => _selectedCategoryFilter = cat),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Expenses Table (طريقة الدفع | القيمة | الفرع | النوع | البيان | التاريخ - كما في الصفحة 6)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Row(
                      children: const [
                        Expanded(flex: 1, child: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 3, child: Text('البيان / الوصف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('النوع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 2, child: Text('الفرع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('القيمة (ر.س)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 2, child: Text('طريقة الدفع الحساب', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),

                  // Table Body
                  ...filtered.map((item) {
                    final date = item['date'] ?? '';
                    final stmt = item['statement'] ?? '';
                    final cat = item['category'] ?? '';
                    final branch = item['branch'] ?? '';
                    final amount = (item['amount'] as num).toDouble();
                    final method = item['paymentMethod'] ?? '';
                    final acc = item['accountUsed'] ?? '';

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.grey.shade200))),
                      child: Row(
                        children: [
                          Expanded(flex: 1, child: Text(date, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5))),
                          Expanded(flex: 3, child: Text(stmt, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                          Expanded(
                            flex: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                              child: Text(cat, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11), overflow: TextOverflow.ellipsis),
                            ),
                          ),
                          Expanded(flex: 2, child: Text(branch, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray))),
                          Expanded(
                            flex: 1,
                            child: Text(
                              amount.toStringAsFixed(2),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.red),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text('$method ($acc)', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11), overflow: TextOverflow.ellipsis),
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
