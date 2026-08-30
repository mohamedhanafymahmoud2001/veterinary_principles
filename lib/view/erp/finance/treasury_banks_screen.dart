import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';

class TreasuryBanksScreen extends StatefulWidget {
  const TreasuryBanksScreen({super.key});

  @override
  State<TreasuryBanksScreen> createState() => _TreasuryBanksScreenState();
}

class _TreasuryBanksScreenState extends State<TreasuryBanksScreen> {
  void _openVoucherDialog(BuildContext context, String voucherType) {
    final finProv = Provider.of<FinancialProvider>(context, listen: false);
    final allAccounts = [
      ...finProv.treasuries.map((t) => t['name'] as String),
      ...finProv.bankAccounts.map((b) => b['name'] as String),
    ];

    String selectedAccount = allAccounts.first;
    final amountController = TextEditingController();
    final partyController = TextEditingController();
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('إضافة $voucherType', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedAccount,
                    items: allAccounts.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedAccount = val);
                    },
                    decoration: const InputDecoration(
                      labelText: 'الحساب / الخزينة',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'المبلغ (ر.س)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    validator: (v) => (v == null || double.tryParse(v) == null || double.parse(v) <= 0) ? 'مبلغ غير صحيح' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: partyController,
                    decoration: const InputDecoration(
                      labelText: 'الطرف المستلم / المودع',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'البيان / ملاحظات',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final amt = double.parse(amountController.text);
                if (voucherType == 'سند قبض') {
                  finProv.addReceiptVoucher(
                    account: selectedAccount,
                    amount: amt,
                    party: partyController.text.trim(),
                    notes: notesController.text.trim(),
                  );
                } else {
                  finProv.addPaymentVoucher(
                    account: selectedAccount,
                    amount: amt,
                    party: partyController.text.trim(),
                    notes: notesController.text.trim(),
                  );
                }
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم إضافة $voucherType بمبلغ $amt ر.س بنجاح'), backgroundColor: Colors.green),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: const Text('حفظ السند', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  void _openTransferDialog(BuildContext context, String transferMode) {
    // transferMode: 'treasury_to_treasury', 'treasury_to_bank', 'bank_to_bank'
    final finProv = Provider.of<FinancialProvider>(context, listen: false);

    List<String> sourceList = [];
    List<String> targetList = [];

    if (transferMode == 'treasury_to_treasury') {
      sourceList = finProv.treasuries.map((t) => t['name'] as String).toList();
      targetList = List.from(sourceList);
    } else if (transferMode == 'treasury_to_bank') {
      sourceList = finProv.treasuries.map((t) => t['name'] as String).toList();
      targetList = finProv.bankAccounts.map((b) => b['name'] as String).toList();
    } else {
      sourceList = finProv.bankAccounts.map((b) => b['name'] as String).toList();
      targetList = List.from(sourceList);
    }

    String fromAccount = sourceList.first;
    String toAccount = targetList.length > 1 ? targetList[1] : targetList.first;
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    String title;
    switch (transferMode) {
      case 'treasury_to_treasury':
        title = 'تحويل بين الخزائن';
        break;
      case 'treasury_to_bank':
        title = 'تحويل من خزينة إلى بنك';
        break;
      default:
        title = 'تحويل بين الحسابات البنكية';
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text(title, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: fromAccount,
                    items: sourceList.map((a) => DropdownMenuItem(value: a, child: Text('من: $a'))).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => fromAccount = val);
                    },
                    decoration: const InputDecoration(labelText: 'الحساب المحول منه', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: toAccount,
                    items: targetList.map((a) => DropdownMenuItem(value: a, child: Text('إلى: $a'))).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => toAccount = val);
                    },
                    decoration: const InputDecoration(labelText: 'الحساب المحول إليه', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'المبلغ المحول (ر.س)', border: OutlineInputBorder()),
                    validator: (v) => (v == null || double.tryParse(v) == null || double.parse(v) <= 0) ? 'مبلغ غير صحيح' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: notesController,
                    decoration: const InputDecoration(labelText: 'البيان / ملاحظات التحويل', border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                if (fromAccount == toAccount) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('لا يمكن التحويل لنفس الحساب'), backgroundColor: Colors.red),
                  );
                  return;
                }
                final amt = double.parse(amountController.text);
                finProv.executeFinancialTransfer(
                  fromAccount: fromAccount,
                  toAccount: toAccount,
                  amount: amt,
                  transferType: title,
                  notes: notesController.text.trim(),
                );
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم تنفيذ $title بمبلغ $amt ر.س بنجاح'), backgroundColor: Colors.green),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: const Text('تأكيد التحويل', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final treasuries = finProv.treasuries;
    final bankAccounts = finProv.bankAccounts;
    final history = finProv.vouchersHistory;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header & Quick Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '5. الخزينة والبنوك (Treasury & Banks)',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'إدارة أرصدة الخزائن النقدية والحسابات البنكية، وإضافة سندات القبض والصرف والتحويلات المتبادلة',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _openVoucherDialog(context, 'سند قبض'),
                        icon: const Icon(Icons.add_circle_outline, size: 16),
                        label: const Text('إضافة قبض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton.icon(
                        onPressed: () => _openVoucherDialog(context, 'سند صرف'),
                        icon: const Icon(Icons.remove_circle_outline, size: 16),
                        label: const Text('إضافة صرف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), foregroundColor: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      PopupMenuButton<String>(
                        tooltip: 'عمليات التحويل',
                        onSelected: (val) => _openTransferDialog(context, val),
                        itemBuilder: (ctx) => const [
                          PopupMenuItem(value: 'treasury_to_treasury', child: Text('تحويل بين الخزائن', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                          PopupMenuItem(value: 'treasury_to_bank', child: Text('تحويل من خزينة إلى بنك', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                          PopupMenuItem(value: 'bank_to_bank', child: Text('تحويل بين الحسابات البنكية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                          child: const Row(
                            children: [
                              Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 18),
                              SizedBox(width: 4),
                              Text('التحويلات المالية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.white)),
                              Icon(Icons.arrow_drop_down, color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Treasuries Section (الخزائن)
            const Text('الخزائن النقدية (Cash Treasuries):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.8,
              ),
              itemCount: treasuries.length,
              itemBuilder: (ctx, idx) => _buildAccountCard(treasuries[idx], isBank: false),
            ),
            const SizedBox(height: 24),

            // Bank Accounts Section (الحسابات البنكية)
            const Text('الحسابات البنكية (Bank Accounts):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.8,
              ),
              itemCount: bankAccounts.length,
              itemBuilder: (ctx, idx) => _buildAccountCard(bankAccounts[idx], isBank: true),
            ),
            const SizedBox(height: 24),

            // History Log of Vouchers & Transfers
            const Text('سجل السندات والتحويلات المالية:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: history.map((item) {
                  final String type = item['type'] ?? '';
                  Color typeColor = AppColors.primary;
                  if (type.contains('قبض')) typeColor = Colors.green;
                  if (type.contains('صرف')) typeColor = Colors.red;

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade100))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                              child: Text(type, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: typeColor, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${item['id']} • ${item['account']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                                Text('الطرف / البيان: ${item['party']} | ${item['notes']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${(item['amount'] as num).toDouble().toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: typeColor)),
                            Text(item['date'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(Map<String, dynamic> acc, {required bool isBank}) {
    final name = acc['name'] as String;
    final balance = (acc['currentBalance'] as num).toDouble();
    final receipts = (acc['totalReceipts'] as num).toDouble();
    final payments = (acc['totalPayments'] as num).toDouble();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(isBank ? Icons.account_balance_rounded : Icons.savings_rounded, color: isBank ? Colors.blue.shade700 : Colors.purple, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الرصيد الحالي:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
              Text(
                '${balance.toStringAsFixed(2)} ر.س',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('المقبوضات: ${receipts.toStringAsFixed(0)}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green)),
              Text('المدفوعات: ${payments.toStringAsFixed(0)}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.red)),
            ],
          ),
        ],
      ),
    );
  }
}
