import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/financial_provider.dart';

import '../erp_shared_widgets.dart';

class TreasuryBanksScreen extends StatefulWidget {
  const TreasuryBanksScreen({super.key});

  @override
  State<TreasuryBanksScreen> createState() => _TreasuryBanksScreenState();
}

class _TreasuryBanksScreenState extends State<TreasuryBanksScreen> {
  final TextEditingController _historySearchCtrl = TextEditingController();
  String _historyTypeFilter = 'الكل';

  @override
  void dispose() {
    _historySearchCtrl.dispose();
    super.dispose();
  }

  void _openVoucherDialog(BuildContext context, String voucherType) {
    final finProv = Provider.of<FinancialProvider>(context, listen: false);
    final allAccounts = [
      ...finProv.treasuries.map((t) => (t['name'] ?? '').toString()).where((n) => n.isNotEmpty),
      ...finProv.bankAccounts.map((b) => (b['name'] ?? '').toString()).where((n) => n.isNotEmpty),
    ];
    if (allAccounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد خزائن أو حسابات بنكية متاحة حالياً'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String selectedAccount = allAccounts.first;
    final isReceipt = voucherType == 'سند قبض';
    String selectedPartyType = isReceipt ? 'عميل' : 'مورد';
    final amountController = TextEditingController();
    final partyController = TextEditingController();
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [amountController, partyController, notesController], child: Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Text('إضافة $voucherType', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedAccount,
                        isExpanded: true,
                        items: allAccounts
                            .map((a) => DropdownMenuItem(value: a, child: Text(a, overflow: TextOverflow.ellipsis)))
                            .toList(),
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
                      DropdownButtonFormField<String>(
                        initialValue: selectedPartyType,
                        isExpanded: true,
                        items: const ['عميل', 'مورد', 'موظف', 'أخرى']
                            .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setModalState(() => selectedPartyType = val);
                        },
                        decoration: const InputDecoration(
                          labelText: 'تصنيف الطرف',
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
                        validator: (v) {
                          final parsed = double.tryParse(v?.trim() ?? '');
                          return (parsed == null || parsed <= 0) ? 'مبلغ غير صحيح' : null;
                        },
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
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  final amt = SafeCast.toDouble(amountController.text.trim());
                  final party = partyController.text.trim();
                  final notes = notesController.text.trim();
                  final accProv = Provider.of<AccountingProvider>(context, listen: false);
                  final matchedAcc = accProv.resolveCashOrBankAccount(selectedAccount);
                  final isTreasury = finProv.treasuries.any((t) => t['name'] == selectedAccount);
                  try {
                    if (accProv.isPeriodClosed(DateTime.now())) {
                      throw Exception('الفترة المحاسبية الحالية مغلقة، لا يمكن ترحيل السند');
                    }
                    // Validate & apply balance mutation before writing the accounting voucher/JE
                    if (isReceipt) {
                      finProv.addReceiptVoucher(
                        account: selectedAccount,
                        amount: amt,
                        party: party,
                        notes: notes,
                      );
                    } else {
                      finProv.addPaymentVoucher(
                        account: selectedAccount,
                        amount: amt,
                        party: party,
                        notes: notes,
                      );
                    }
                    accProv.addVoucher(
                      FinancialVoucher(
                        id: UniqueIdGenerator.next('VOU'),
                        voucherNumber: UniqueIdGenerator.next(isReceipt ? 'REC' : 'PAY'),
                        type: isReceipt ? VoucherType.receipt : VoucherType.payment,
                        partyName: party,
                        partyType: selectedPartyType,
                        amount: amt,
                        paymentMethod: isTreasury ? 'خزينة' : 'تحويل بنكي',
                        accountUsed: matchedAcc.nameAr,
                        accountId: matchedAcc.id,
                        date: DateTime.now(),
                        statement: notes.isNotEmpty ? notes : '$voucherType ($party)',
                        createdBy: 'أمين الخزينة',
                      ),
                    );
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم إضافة $voucherType بمبلغ ${amt.toStringAsFixed(2)} ر.س وترحيل القيد بنجاح'), backgroundColor: Colors.green),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                child: const Text('حفظ السند', style: TextStyle(fontFamily: 'TajawalM')),
              ),
            ],
          ),
        ),
      )),
    );
  }

  void _openTransferDialog(BuildContext context, String transferMode) {
    // transferMode: 'treasury_to_treasury', 'treasury_to_bank', 'bank_to_treasury', 'bank_to_bank'
    final finProv = Provider.of<FinancialProvider>(context, listen: false);

    List<String> sourceList = [];
    List<String> targetList = [];

    if (transferMode == 'treasury_to_treasury') {
      sourceList = finProv.treasuries.map((t) => (t['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList();
      targetList = List.from(sourceList);
    } else if (transferMode == 'treasury_to_bank') {
      sourceList = finProv.treasuries.map((t) => (t['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList();
      targetList = finProv.bankAccounts.map((b) => (b['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList();
    } else if (transferMode == 'bank_to_treasury') {
      sourceList = finProv.bankAccounts.map((b) => (b['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList();
      targetList = finProv.treasuries.map((t) => (t['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList();
    } else {
      sourceList = finProv.bankAccounts.map((b) => (b['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList();
      targetList = List.from(sourceList);
    }

    if (sourceList.isEmpty || targetList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد حسابات مصدر ووجهة كافية لإجراء هذا التحويل'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final isSamePool = transferMode == 'treasury_to_treasury' || transferMode == 'bank_to_bank';
    if (isSamePool && sourceList.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يلزم وجود حسابين مختلفين على الأقل لإجراء التحويل'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    String fromAccount = sourceList.first;
    final initialTargets = targetList.where((a) => a != fromAccount).toList();
    String toAccount = initialTargets.isNotEmpty ? initialTargets.first : targetList.first;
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
      case 'bank_to_treasury':
        title = 'تحويل من بنك إلى خزينة (سحب نقدي)';
        break;
      default:
        title = 'تحويل بين الحسابات البنكية';
    }

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [amountController, notesController], child: Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setModalState) {
            final selectableTargets = targetList.where((a) => a != fromAccount).toList();
            final effectiveTargets = selectableTargets.isNotEmpty ? selectableTargets : targetList;
            if (!effectiveTargets.contains(toAccount)) {
              toAccount = effectiveTargets.first;
            }
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              title: Text(title, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: fromAccount,
                          isExpanded: true,
                          items: sourceList
                              .map((a) => DropdownMenuItem(value: a, child: Text('من: $a', overflow: TextOverflow.ellipsis)))
                              .toList(),
                          onChanged: (val) {
                            if (val == null) return;
                            setModalState(() {
                              fromAccount = val;
                              final nextTargets = targetList.where((a) => a != val).toList();
                              if (toAccount == val && nextTargets.isNotEmpty) {
                                toAccount = nextTargets.first;
                              }
                            });
                          },
                          decoration: const InputDecoration(labelText: 'الحساب المحول منه', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: toAccount,
                          isExpanded: true,
                          items: effectiveTargets
                              .map((a) => DropdownMenuItem(value: a, child: Text('إلى: $a', overflow: TextOverflow.ellipsis)))
                              .toList(),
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
                          validator: (v) {
                            final parsed = double.tryParse(v?.trim() ?? '');
                            return (parsed == null || parsed <= 0) ? 'مبلغ غير صحيح' : null;
                          },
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
                    final amt = SafeCast.toDouble(amountController.text.trim());
                    final notes = notesController.text.trim();
                    final accProv = Provider.of<AccountingProvider>(context, listen: false);
                    try {
                      if (accProv.isPeriodClosed(DateTime.now())) {
                        throw Exception('الفترة المحاسبية الحالية مغلقة، لا يمكن ترحيل التحويل');
                      }
                      // Execute balance validation and transfer before writing ledger journal entry
                      finProv.executeFinancialTransfer(
                        fromAccount: fromAccount,
                        toAccount: toAccount,
                        amount: amt,
                        transferType: title,
                        notes: notes,
                      );
                      accProv.recordTreasuryTransferEntry(
                        fromAccount: fromAccount,
                        toAccount: toAccount,
                        amount: amt,
                        transferType: title,
                        notes: notes,
                        createdBy: 'أمين الخزينة',
                      );
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تم تنفيذ $title بمبلغ ${amt.toStringAsFixed(2)} ر.س وترحيل القيد بنجاح'), backgroundColor: Colors.green),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                  child: const Text('تأكيد التحويل', style: TextStyle(fontFamily: 'TajawalM')),
                ),
              ],
            );
          },
        ),
      )),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> item) {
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
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text(type, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: typeColor, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${item['id']} • ${item['account']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                      Text('الطرف / البيان: ${item['party']} | ${item['notes']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${SafeCast.toDouble(item['amount']).toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: typeColor)),
              Text((item['date'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    final String type = item['type'] ?? '';
    Color typeColor = AppColors.primary;
    if (type.contains('قبض')) typeColor = Colors.green;
    if (type.contains('صرف')) typeColor = Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                    child: Text(type, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: typeColor, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 8),
                Text((item['date'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
              ],
            ),
            const SizedBox(height: 8),
            Text('${item['id']} • ${item['account']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
            const SizedBox(height: 4),
            Text('الطرف / البيان: ${item['party']} | ${item['notes']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('${SafeCast.toDouble(item['amount']).toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: typeColor)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(Map<String, dynamic> acc, {required bool isBank}) {
    final name = (acc['name'] ?? '').toString();
    final balance = SafeCast.toDouble(acc['currentBalance']);
    final receipts = SafeCast.toDouble(acc['totalReceipts']);
    final payments = SafeCast.toDouble(acc['totalPayments']);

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
              Flexible(
                child: Text(
                  'المقبوضات: ${receipts.toStringAsFixed(0)}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'المدفوعات: ${payments.toStringAsFixed(0)}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.red),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openAddAccountDialog(BuildContext context, {required bool isBank}) {
    final finProv = Provider.of<FinancialProvider>(context, listen: false);
    final nameCtrl = TextEditingController();
    final detailCtrl = TextEditingController(text: isBank ? '' : 'الفرع الرئيسي');
    final ibanCtrl = TextEditingController();
    final openingCtrl = TextEditingController(text: '0');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [nameCtrl, detailCtrl, ibanCtrl, openingCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text(
            isBank ? 'إضافة حساب بنكي جديد' : 'إضافة خزينة نقدية جديدة',
            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: isBank ? 'اسم الحساب البنكي' : 'اسم الخزينة',
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: detailCtrl,
                      decoration: InputDecoration(
                        labelText: isBank ? 'اسم البنك' : 'الفرع التابع له',
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                    ),
                    if (isBank) ...[
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: ibanCtrl,
                        decoration: const InputDecoration(
                          labelText: 'رقم الآيبان (IBAN)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: openingCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'الرصيد الافتتاحي (ر.س)',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse((v ?? '').trim());
                        return (parsed == null || parsed < 0) ? 'قيمة غير صالحة' : null;
                      },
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
                final opening = SafeCast.toDouble(openingCtrl.text.trim());
                try {
                  if (isBank) {
                    finProv.addBankAccount(
                      name: nameCtrl.text.trim(),
                      bankName: detailCtrl.text.trim(),
                      iban: ibanCtrl.text.trim(),
                      openingBalance: opening,
                    );
                  } else {
                    finProv.addTreasury(
                      name: nameCtrl.text.trim(),
                      branch: detailCtrl.text.trim(),
                      openingBalance: opening,
                    );
                  }
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isBank ? 'تمت إضافة الحساب البنكي بنجاح' : 'تمت إضافة الخزينة بنجاح'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: const Text('حفظ', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      )),
    );
  }

  Widget _buildTransferMenuButton(BuildContext context, {bool fullWidth = false}) {
    return PopupMenuButton<String>(
      tooltip: 'عمليات التحويل',
      onSelected: (val) => _openTransferDialog(context, val),
      itemBuilder: (ctx) => const [
        PopupMenuItem(value: 'treasury_to_treasury', child: Text('تحويل بين الخزائن', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
        PopupMenuItem(value: 'treasury_to_bank', child: Text('تحويل من خزينة إلى بنك', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
        PopupMenuItem(value: 'bank_to_treasury', child: Text('تحويل من بنك إلى خزينة (سحب نقدي)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
        PopupMenuItem(value: 'bank_to_bank', child: Text('تحويل بين الحسابات البنكية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
      ],
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: fullWidth ? 12 : 8),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 18),
            SizedBox(width: 4),
            Flexible(
              child: Text(
                'التحويلات المالية',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.arrow_drop_down, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, {required bool isDesktop, required bool isTablet}) {
    final receiptBtn = ElevatedButton.icon(
      onPressed: () => _openVoucherDialog(context, 'سند قبض'),
      icon: const Icon(Icons.add_circle_outline, size: 16),
      label: const Text('إضافة قبض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
    );
    final paymentBtn = ElevatedButton.icon(
      onPressed: () => _openVoucherDialog(context, 'سند صرف'),
      icon: const Icon(Icons.remove_circle_outline, size: 16),
      label: const Text('إضافة صرف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), foregroundColor: Colors.white),
    );
    final addTreasuryBtn = OutlinedButton.icon(
      onPressed: () => _openAddAccountDialog(context, isBank: false),
      icon: const Icon(Icons.savings_outlined, size: 16),
      label: const Text('+ خزينة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
    );
    final addBankBtn = OutlinedButton.icon(
      onPressed: () => _openAddAccountDialog(context, isBank: true),
      icon: const Icon(Icons.account_balance_outlined, size: 16),
      label: const Text('+ حساب بنكي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
    );

    if (isDesktop || isTablet) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          receiptBtn,
          paymentBtn,
          _buildTransferMenuButton(context),
          addTreasuryBtn,
          addBankBtn,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        receiptBtn,
        const SizedBox(height: 8),
        paymentBtn,
        const SizedBox(height: 8),
        _buildTransferMenuButton(context, fullWidth: true),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: addTreasuryBtn),
            const SizedBox(width: 8),
            Expanded(child: addBankBtn),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final treasuries = finProv.treasuries;
    final bankAccounts = finProv.bankAccounts;
    final query = _historySearchCtrl.text.trim().toLowerCase();
    final history = finProv.vouchersHistory.where((item) {
      final type = (item['type'] ?? '').toString();
      if (_historyTypeFilter != 'الكل' && !type.contains(_historyTypeFilter)) return false;
      if (query.isEmpty) return true;
      final id = (item['id'] ?? '').toString().toLowerCase();
      final account = (item['account'] ?? '').toString().toLowerCase();
      final party = (item['party'] ?? '').toString().toLowerCase();
      final notes = (item['notes'] ?? '').toString().toLowerCase();
      return id.contains(query) ||
          account.contains(query) ||
          party.contains(query) ||
          notes.contains(query) ||
          type.toLowerCase().contains(query);
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 900;
            final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
            final double horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
            final double headerFontSize = isDesktop ? 20.0 : (isTablet ? 18.0 : 16.0);
            final double cardPadding = isDesktop ? 18.0 : (isTablet ? 16.0 : 14.0);
            final double filterSearchWidth = isDesktop
                ? 320.0
                : math.max(140.0, constraints.maxWidth - (horizontalPadding * 2) - (cardPadding * 2) - 2);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Page Header & Quick Action Buttons
                  Container(
                    padding: EdgeInsets.all(cardPadding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '5. الخزينة والبنوك (Treasury & Banks)',
                                    style: TextStyle(
                                      fontFamily: 'TajawalM',
                                      fontSize: headerFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'إدارة أرصدة الخزائن النقدية والحسابات البنكية، وإضافة سندات القبض والصرف والتحويلات المتبادلة',
                                    style: TextStyle(
                                      fontFamily: 'TajawalR',
                                      fontSize: isDesktop ? 12.5 : (isTablet ? 12 : 11.5),
                                      color: AppColors.textGray,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildActionButtons(context, isDesktop: isDesktop, isTablet: isTablet),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Treasuries Section (الخزائن)
                  Text('الخزائن النقدية (Cash Treasuries):', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 15 : (isTablet ? 14.5 : 14), fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 10),
                  if (treasuries.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: const Center(
                        child: Text('لا توجد خزائن نقدية مضافة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray)),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int count = constraints.maxWidth < 600 ? 1 : (constraints.maxWidth < 950 ? 2 : 3);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: count,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 126,
                          ),
                          itemCount: treasuries.length,
                          itemBuilder: (ctx, idx) => _buildAccountCard(treasuries[idx], isBank: false),
                        );
                      },
                    ),
                  const SizedBox(height: 24),

                  // Bank Accounts Section (الحسابات البنكية)
                  Text('الحسابات البنكية (Bank Accounts):', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 15 : (isTablet ? 14.5 : 14), fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 10),
                  if (bankAccounts.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: const Center(
                        child: Text('لا توجد حسابات بنكية مضافة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray)),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int count = constraints.maxWidth < 600 ? 1 : (constraints.maxWidth < 950 ? 2 : 3);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: count,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 126,
                          ),
                          itemCount: bankAccounts.length,
                          itemBuilder: (ctx, idx) => _buildAccountCard(bankAccounts[idx], isBank: true),
                        );
                      },
                    ),
                  const SizedBox(height: 24),

                  // History Log of Vouchers & Transfers
                  Text('سجل السندات والتحويلات المالية:', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 15 : (isTablet ? 14.5 : 14), fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 10),
                  Container(
                    padding: EdgeInsets.all(cardPadding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: filterSearchWidth,
                          child: TextField(
                            controller: _historySearchCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'بحث برقم السند أو الحساب أو الطرف...',
                              hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5),
                              prefixIcon: const Icon(Icons.search, size: 18),
                              suffixIcon: _historySearchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 18),
                                      onPressed: () {
                                        _historySearchCtrl.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          children: ['الكل', 'قبض', 'صرف', 'تحويل'].map((f) {
                            final selected = _historyTypeFilter == f;
                            return ChoiceChip(
                              label: Text(f, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: selected ? Colors.white : AppColors.textDark)),
                              selected: selected,
                              selectedColor: AppColors.primary,
                              onSelected: (_) => setState(() => _historyTypeFilter = f),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (isDesktop) ...[
                    // Desktop: Table/List style
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: history.map(_buildHistoryItem).toList(),
                      ),
                    ),
                  ] else ...[
                    // Tablet & Mobile: Card list
                    ...history.map(_buildHistoryCard),
                  ],
                  if (history.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      child: const Center(
                        child: Text('لا توجد حركات مطابقة في السجل', style: TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textGray)),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}