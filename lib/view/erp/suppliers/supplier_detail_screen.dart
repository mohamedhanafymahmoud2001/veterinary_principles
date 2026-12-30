import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class SupplierDetailScreen extends StatefulWidget {
  final Map<String, dynamic> supplierData;
  final VoidCallback onBack;

  const SupplierDetailScreen({
    super.key,
    required this.supplierData,
    required this.onBack,
  });

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  int _currentPage = 1;
  final int _perPage = 9;
  int _activeTab = 0; // 0 = المنتجات والدفعات الموفرة, 1 = كشف الحساب المالي
  late String _activeSupplierName;

  @override
  void initState() {
    super.initState();
    _activeSupplierName = (widget.supplierData['name'] ?? '').toString().trim();
  }

  List<Map<String, dynamic>> _buildSuppliedProducts(VeterinaryProvider vetProv, String supplierName) {
    final List<Map<String, dynamic>> result = [];
    if (supplierName.isEmpty) return result;
    final cleanTarget = supplierName.trim().toLowerCase();

    for (final item in vetProv.mainWarehouseInventoryList) {
      if ((item['supplier'] ?? '').toString().trim().toLowerCase() != cleanTarget) continue;
      final batches = item['batches'];
      if (batches is List && batches.isNotEmpty) {
        for (final b in batches) {
          if (b is! Map) continue;
          result.add({
            'name': (item['name'] ?? '').toString(),
            'activeIngredient': (item['activeIngredients'] ?? 'المخزن الرئيسي').toString(),
            'batchNo': (b['batchNo'] ?? item['batchNo'] ?? '-').toString(),
            'batchQty': '${SafeCast.toInt(b['qty'])} ${item['unit'] ?? ''}'.trim(),
            'sku': (item['sku'] ?? '-').toString(),
            'expiryDate': (b['expiryDate'] ?? item['expiryDate'] ?? '-').toString(),
            'source': 'المخزن الرئيسي',
          });
        }
      } else {
        result.add({
          'name': (item['name'] ?? '').toString(),
          'activeIngredient': (item['activeIngredients'] ?? 'المخزن الرئيسي').toString(),
          'batchNo': (item['batchNo'] ?? '-').toString(),
          'batchQty': '${SafeCast.toInt(item['mainQty'])} ${item['unit'] ?? ''}'.trim(),
          'sku': (item['sku'] ?? '-').toString(),
          'expiryDate': (item['expiryDate'] ?? '-').toString(),
          'source': 'المخزن الرئيسي',
        });
      }
    }

    for (final pr in vetProv.purchaseRequisitionsList) {
      final prId = (pr['poNumber'] ?? pr['id'] ?? '-').toString();
      final items = (pr['items'] as List?) ?? const [];
      for (final raw in items) {
        if (raw is! Map) continue;
        if ((raw['supplier'] ?? '').toString().trim().toLowerCase() != cleanTarget) continue;
        result.add({
          'name': (raw['name'] ?? '').toString(),
          'activeIngredient': 'أمر شراء ($prId • ${pr['status'] ?? ''})',
          'batchNo': (raw['batchNo']?.toString().trim().isNotEmpty == true ? raw['batchNo'] : prId).toString(),
          'batchQty': '${SafeCast.toInt(raw['receivedQty'] ?? raw['requestedQty'])} وحدة',
          'sku': (raw['sku'] ?? '-').toString(),
          'expiryDate': (raw['expiryDate']?.toString().trim().isNotEmpty == true ? raw['expiryDate'] : (pr['date'] ?? '-')).toString(),
          'source': prId,
        });
      }
    }

    return result;
  }

  List<Map<String, dynamic>> _filtered(List<Map<String, dynamic>> all) {
    if (_searchQuery.isEmpty) return all;
    final q = _searchQuery.toLowerCase();
    return all
        .where((p) =>
            (p['name'] ?? '').toString().toLowerCase().contains(q) ||
            (p['activeIngredient'] ?? '').toString().toLowerCase().contains(q) ||
            (p['batchNo'] ?? '').toString().toLowerCase().contains(q) ||
            (p['sku'] ?? '').toString().toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleBlockSupplier(VeterinaryProvider vetProv, int supIdx, Map<String, dynamic> supplier) async {
    if (supIdx == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('المورد غير مدرج في سجل الموردين الأساسي')),
      );
      return;
    }
    final isBlocked = supplier['status'] == 'محظور';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text(
            isBlocked ? 'تفعيل المورد' : 'تأكيد حظر المورد',
            style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold),
          ),
          content: Text(
            isBlocked
                ? 'هل تريد فك الحظر عن المورد "${supplier['name']}" وإعادة تفعيله؟'
                : 'هل تريد حظر المورد "${supplier['name']}" مؤقتاً من أوامر الشراء الجديدة؟',
            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isBlocked ? const Color(0xFF0F6224) : const Color(0xFF7A0C0C),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(isBlocked ? 'فك الحظر' : 'تأكيد الحظر'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    vetProv.toggleSupplierStatus(supIdx);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isBlocked ? 'تم فك الحظر عن المورد بنجاح' : 'تم حظر المورد مؤقتاً'),
        backgroundColor: isBlocked ? const Color(0xFF0F6224) : const Color(0xFF7A0C0C),
      ),
    );
  }

  void _showEditSupplierDialog(VeterinaryProvider vetProv, int supIdx, Map<String, dynamic> supplier) {
    if (supIdx == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('المورد غير مدرج في سجل الموردين الأساسي')),
      );
      return;
    }
    final nameCtrl = TextEditingController(text: (supplier['name'] ?? '').toString());
    final companyCtrl = TextEditingController(text: (supplier['company'] ?? '').toString());
    final phoneCtrl = TextEditingController(text: (supplier['phone'] ?? '').toString());
    final emailCtrl = TextEditingController(text: (supplier['email'] ?? '').toString());
    final addressCtrl = TextEditingController(text: (supplier['address'] ?? '').toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [nameCtrl, companyCtrl, phoneCtrl, emailCtrl, addressCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.all(22),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'تعديل بيانات المورد',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      ErpDialogField(
                        controller: nameCtrl,
                        hint: 'اسم المورد *',
                        validator: (v) => (v ?? '').trim().isEmpty ? 'الاسم مطلوب' : null,
                      ),
                      const SizedBox(height: 10),
                      ErpDialogField(controller: companyCtrl, hint: 'الشركة', prefixIcon: Icons.business),
                      const SizedBox(height: 10),
                      ErpDialogField(controller: phoneCtrl, hint: 'رقم الجوال', keyboardType: TextInputType.phone, prefixIcon: Icons.phone),
                      const SizedBox(height: 10),
                      ErpDialogField(
                        controller: emailCtrl,
                        hint: 'البريد الإلكتروني',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isNotEmpty && !val.contains('@')) return 'صيغة بريد غير صحيحة';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      ErpDialogField(controller: addressCtrl, hint: 'العنوان', prefixIcon: Icons.location_on_outlined),
                      const SizedBox(height: 20),
                      Center(
                        child: ErpDialogSubmitButton(
                          onPressed: () {
                            if (!(formKey.currentState?.validate() ?? false)) return;
                            final oldName = (supplier['name'] ?? '').toString().trim();
                            final newName = nameCtrl.text.trim();
                            vetProv.updateSupplier(
                              supIdx,
                              newName,
                              companyCtrl.text.trim(),
                              phoneCtrl.text.trim(),
                              emailCtrl.text.trim(),
                              address: addressCtrl.text.trim(),
                              status: supplier['status']?.toString(),
                            );
                            if (oldName != newName) {
                              context.read<FinancialProvider>().renameSupplierInLedger(
                                    oldName,
                                    newName,
                                    company: companyCtrl.text.trim(),
                                  );
                            }
                            setState(() => _activeSupplierName = newName);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم تحديث بيانات المورد ومزامنة كشف الحساب بنجاح'), backgroundColor: Color(0xFF0F6224)),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showPaySupplierDialog(Map<String, dynamic> supplier, double currentBalance) {
    if (currentBalance <= 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد رصيد مستحق لهذا المورد حالياً'), backgroundColor: Colors.orange),
      );
      return;
    }
    final accProv = context.read<AccountingProvider>();
    final finProv = context.read<FinancialProvider>();
    final cashBankList = accProv.accounts
        .where((a) => !a.isGroup && a.isActive && (a.code.startsWith('111') || a.code.startsWith('112')))
        .toList();
    if (cashBankList.isEmpty) return;
    Account selectedAcc = cashBankList.firstWhere((a) => a.code == '11201', orElse: () => cashBankList.first);
    final supName = (supplier['name'] ?? '').toString();
    final amtCtrl = TextEditingController(text: currentBalance.toStringAsFixed(2));
    final noteCtrl = TextEditingController(text: 'سداد دفعة من رصيد المورد $supName');

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [amtCtrl, noteCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (ctx, setDlg) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              title: Text('سداد دفعة للمورد: $supName', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('الرصيد المستحق: ${currentBalance.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Color(0xFF7A0C0C))),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: amtCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'مبلغ السداد (ر.س)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Account>(
                      initialValue: selectedAcc,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'الصرف من (خزينة / بنك)', border: OutlineInputBorder()),
                      items: cashBankList
                          .map((a) => DropdownMenuItem(value: a, child: Text('${a.code} - ${a.nameAr}', overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDlg(() => selectedAcc = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(labelText: 'البيان', border: OutlineInputBorder()),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                  onPressed: () {
                    final amt = SafeCast.roundMoney(double.tryParse(normalizeAsciiDigits(amtCtrl.text)) ?? 0.0);
                    if (amt <= 0 || amt > currentBalance + 0.01) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('يجب أن يكون المبلغ بين 0.01 و ${currentBalance.toStringAsFixed(2)} ر.س'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    if (accProv.isPeriodClosed(DateTime.now())) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('الفترة المحاسبية الحالية مغلقة ولا يمكن السداد'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    try {
                      finProv.recordSupplierPayment(
                        supplierName: supName,
                        billId: UniqueIdGenerator.next('SUP-PAY'),
                        amount: amt,
                        accountUsed: selectedAcc.nameAr,
                      );
                      accProv.addVoucher(
                        FinancialVoucher(
                          id: UniqueIdGenerator.next('VOU'),
                          voucherNumber: UniqueIdGenerator.next('PAY'),
                          type: VoucherType.payment,
                          partyName: supName,
                          partyType: 'مورد',
                          amount: amt,
                          paymentMethod: selectedAcc.nameAr.contains('بنك') || selectedAcc.nameAr.contains('مصرف') ? 'تحويل بنكي' : 'خزينة',
                          accountUsed: selectedAcc.nameAr,
                          accountId: selectedAcc.id,
                          date: DateTime.now(),
                          statement: noteCtrl.text.trim(),
                          createdBy: 'إدارة الموردين',
                        ),
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('تم سداد ${amt.toStringAsFixed(2)} ر.س للمورد $supName وترحيل القيد بنجاح'),
                          backgroundColor: const Color(0xFF0F6224),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text('تأكيد السداد'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _exportStatementPdf(
    Map<String, dynamic> supplier,
    List<Map<String, dynamic>> txs,
    double currentBalance,
  ) async {
    try {
      final supName = (supplier['name'] ?? '-').toString();
      final nowStr = DateTime.now().toIso8601String().split('T').first;
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'supplier_statement_${supName}_$nowStr',
        docTitle: 'كشف حساب مورد: $supName',
        bannerTitle: 'كشف حساب مورد وتفاصيل التوريدات - Supplier Account Statement',
        docNumber: 'SUP-$nowStr',
        rightColumnPairs: [
          MapEntry('اسم المورد', supName),
          MapEntry('الشركة', (supplier['company'] ?? '-').toString()),
          MapEntry('الهاتف', (supplier['phone'] ?? '-').toString()),
        ],
        leftColumnPairs: [
          MapEntry('تاريخ الكشف', nowStr),
          MapEntry('عدد الحركات المالية', '${txs.length}'),
          MapEntry('الرصيد المستحق للمورد', '${currentBalance.toStringAsFixed(2)} ر.س'),
        ],
        sections: [
          OfficialDocumentSection(
            title: 'حركات كشف الحساب (AP Ledger)',
            headers: const ['المرجع', 'النوع', 'التاريخ', 'له (دائن)', 'عليه (مدين)', 'الرصيد'],
            rows: txs
                .map((t) => [
                      (t['id'] ?? '-').toString(),
                      (t['type'] ?? '-').toString(),
                      (t['date'] ?? '-').toString(),
                      SafeCast.toDouble(t['credit']).toStringAsFixed(2),
                      SafeCast.toDouble(t['debit']).toStringAsFixed(2),
                      SafeCast.toDouble(t['balance']).toStringAsFixed(2),
                    ])
                .toList(),
          ),
        ],
        directorLabel: 'الإدارة المالية والحسابات',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تصدير كشف حساب المورد بنجاح: $path'), backgroundColor: const Color(0xFF0F6224)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير الكشف: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vetProv = context.watch<VeterinaryProvider>();
    final finProv = context.watch<FinancialProvider>();

    final supIdx = vetProv.suppliersList.indexWhere(
      (e) => (e['name'] ?? '').trim().toLowerCase() == _activeSupplierName.toLowerCase(),
    );
    final Map<String, dynamic> s = supIdx != -1
        ? Map<String, dynamic>.from(vetProv.suppliersList[supIdx])
        : Map<String, dynamic>.from(widget.supplierData);
    final supName = (s['name'] ?? _activeSupplierName).toString();

    final suppliedAll = _buildSuppliedProducts(vetProv, supName);
    final filteredProducts = _filtered(suppliedAll);

    final supLedger = finProv.supplierTransactions.firstWhere(
      (st) => (st['supplierName'] ?? '').toString().trim().toLowerCase() == supName.trim().toLowerCase(),
      orElse: () => {},
    );
    final List<Map<String, dynamic>> txs = supLedger.isNotEmpty
        ? ((supLedger['transactions'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : const [];
    final double currentBalance = txs.isNotEmpty ? SafeCast.toDouble(txs.last['balance']) : 0.0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: Column(
          children: [
            // Top Bar Breadcrumb
            _buildTopBar(vetProv, supIdx, s, txs, currentBalance),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 800;
                  if (isMobile) {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildSupplierInfoPanel(s, currentBalance),
                          _buildRightWorkspace(filteredProducts, txs, currentBalance),
                        ],
                      ),
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildRightWorkspace(filteredProducts, txs, currentBalance)),
                      _buildSupplierInfoPanel(s, currentBalance),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Top Bar Breadcrumb
  Widget _buildTopBar(
    VeterinaryProvider vetProv,
    int supIdx,
    Map<String, dynamic> supplier,
    List<Map<String, dynamic>> txs,
    double currentBalance,
  ) {
    final isBlocked = supplier['status'] == 'محظور';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: widget.onBack,
                child: const Icon(Icons.arrow_forward_ios,
                    size: 14, color: AppColors.textGray),
              ),
              const SizedBox(width: 6),
              const Text('المخزن الرئيسي',
                  style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 12,
                      color: AppColors.textGray)),
              const Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              const Text('الموردين',
                  style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 12,
                      color: AppColors.textGray)),
              const Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              const Text('تفاصيل المورد',
                  style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (currentBalance > 0.01)
                ElevatedButton.icon(
                  onPressed: () => _showPaySupplierDialog(supplier, currentBalance),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6224),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.payments_outlined, size: 14),
                  label: const Text('سداد دفعة للمورد', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11)),
                ),
              OutlinedButton.icon(
                onPressed: () => _exportStatementPdf(supplier, txs, currentBalance),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F6224),
                  side: const BorderSide(color: Color(0xFF0F6224)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 14),
                label: const Text('كشف الحساب PDF', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
              ),
              OutlinedButton.icon(
                onPressed: () => _toggleBlockSupplier(vetProv, supIdx, supplier),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isBlocked ? const Color(0xFF0F6224) : const Color(0xFF7A0C0C),
                  side: BorderSide(color: isBlocked ? const Color(0xFF0F6224) : const Color(0xFF7A0C0C), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: Icon(isBlocked ? Icons.check_circle_outline : Icons.block, size: 14),
                label: Text(
                  isBlocked ? 'فك حظر المورد' : 'حظر المندوب',
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showEditSupplierDialog(vetProv, supIdx, supplier),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7A0C0C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.edit, size: 14),
                label: const Text('تعديل البيانات',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Right Panel: Supplier Profile
  Widget _buildSupplierInfoPanel(Map<String, dynamic> s, double currentBalance) {
    final isBlocked = s['status'] == 'محظور';
    final addressVal = (s['address'] ?? '').toString().trim();
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'تفاصيل المورد :',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 14,
                      color: Color(0xFF5C0606),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isBlocked ? Colors.red.shade50 : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isBlocked ? 'محظور' : 'نشط',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 10.5,
                      color: isBlocked ? Colors.red.shade800 : Colors.green.shade800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Profile Avatar Circle
            Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: const Icon(Icons.storefront_outlined, size: 40, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 14),

            // Balance Badge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: currentBalance > 0 ? Colors.orange.shade50 : Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: currentBalance > 0 ? Colors.orange.shade200 : Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الرصيد المستحق للمورد (AP):', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                  const SizedBox(height: 2),
                  Text(
                    '${currentBalance.toStringAsFixed(2)} ر.س',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: currentBalance > 0 ? Colors.orange.shade900 : Colors.green.shade800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // البيانات الأساسية للمورد
            const Text(
              'البيانات الأساسية للمورد :',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 12,
                color: Color(0xFF7A0C0C),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _infoField('اسم المورد :', (s['name']?.toString().isNotEmpty == true ? s['name'] : '-').toString()),
            const SizedBox(height: 10),
            _infoField('رقم الجوال :', (s['phone']?.toString().isNotEmpty == true ? s['phone'] : 'غير مسجل').toString()),
            const SizedBox(height: 10),
            _infoField('الإيميل :', (s['email']?.toString().isNotEmpty == true ? s['email'] : 'غير مسجل').toString()),
            const SizedBox(height: 10),
            _infoField('الشركة التابع لها :', (s['company']?.toString().isNotEmpty == true ? s['company'] : 'غير مسجل').toString()),
            const SizedBox(height: 10),
            _infoFieldLocation('العنوان :', addressVal.isNotEmpty ? addressVal : 'غير مسجل'),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _infoField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 11,
            color: Color(0xFF7A0C0C),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: Color(0xFF333333),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoFieldLocation(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 11,
            color: Color(0xFF7A0C0C),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on, size: 14, color: Colors.amber),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 11.5,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Left Area: Tabs for Real Supplied Products & Financial Ledger
  Widget _buildRightWorkspace(
    List<Map<String, dynamic>> filteredProducts,
    List<Map<String, dynamic>> txs,
    double currentBalance,
  ) {
    final totalPages = filteredProducts.isEmpty ? 1 : (filteredProducts.length / _perPage).ceil();
    final safePage = _currentPage.clamp(1, totalPages);
    final start = (safePage - 1) * _perPage;
    final end = (start + _perPage).clamp(0, filteredProducts.length);
    final paged = start < filteredProducts.length ? filteredProducts.sublist(start, end) : <Map<String, dynamic>>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ChoiceChip(
                    label: Text('المنتجات والدفعات الموفرة (${filteredProducts.length})', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                    selected: _activeTab == 0,
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    onSelected: (_) => setState(() => _activeTab = 0),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('كشف الحساب المالي (${txs.length})', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                    selected: _activeTab == 1,
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    onSelected: (_) => setState(() => _activeTab = 1),
                  ),
                ],
              ),
              if (_activeTab == 0)
                Container(
                  width: 220,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    textDirection: TextDirection.rtl,
                    onChanged: (v) => setState(() {
                      _searchQuery = v.trim();
                      _currentPage = 1;
                    }),
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'بحث بالمنتج أو SKU أو الباتش...',
                      hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                      prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.textGray),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 15),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _currentPage = 1;
                                });
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          if (_activeTab == 1)
            _buildSupplierLedgerTable(txs, currentBalance)
          else ...[
            _buildProductsGrid(paged),
            const SizedBox(height: 16),
            _buildPagination(safePage, totalPages),
          ],
        ],
      ),
    );
  }

  Widget _buildSupplierLedgerTable(List<Map<String, dynamic>> txs, double currentBalance) {
    if (txs.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: const Center(
          child: Text('لا توجد حركات مالية مسجلة لهذا المورد في دفتر الأستاذ بعد', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
        ),
      );
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 680),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
            columns: const [
              DataColumn(label: Text('المرجع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('البيان / النوع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('له (مشتريات)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('عليه (مدفوعات)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الرصيد المتراكم', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
            ],
            rows: txs.map((t) {
              return DataRow(
                cells: [
                  DataCell(Text((t['id'] ?? '-').toString(), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataCell(Text((t['type'] ?? '-').toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                  DataCell(Text((t['date'] ?? '-').toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                  DataCell(Text('${SafeCast.toDouble(t['credit']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red))),
                  DataCell(Text('${SafeCast.toDouble(t['debit']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF0F6224)))),
                  DataCell(Text('${SafeCast.toDouble(t['balance']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildProductsGrid(List<Map<String, dynamic>> products) {
    if (products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Text(
            'لا توجد منتجات موفرة لهذا المورد',
            style: TextStyle(
                fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
          ),
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      int cols = 3;
      if (constraints.maxWidth < 600) {
        cols = 1;
      } else if (constraints.maxWidth < 900) {
        cols = 2;
      }

      final double spacing = 12;
      final cardWidth =
          (constraints.maxWidth - (cols - 1) * spacing) / cols;

      final List<Widget> rows = [];
      for (int i = 0; i < products.length; i += cols) {
        final sub = products.sublist(i, (i + cols).clamp(0, products.length));
        rows.add(Row(
          children: [
            ...sub.map((p) => SizedBox(
                  width: cardWidth,
                  child: _buildProductBatchCard(p),
                )),
            if (sub.length < cols)
              ...List.generate(
                  cols - sub.length, (_) => SizedBox(width: cardWidth)),
          ].expand((w) sync* {
            yield w;
            yield SizedBox(width: spacing);
          }).toList()
            ..removeLast(),
        ));
        if (i + cols < products.length) rows.add(SizedBox(height: spacing));
      }

      return Column(children: rows);
    });
  }

  Widget _buildProductBatchCard(Map<String, dynamic> p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.line_weight_outlined,
                  size: 16, color: AppColors.textGray),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      p['name'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    Text(
                      p['activeIngredient'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 10,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _batchField('رقم الدفعة :', p['batchNo']),
          const SizedBox(height: 6),
          _batchFieldDouble('كمية الدفعة :', p['batchQty'], 'كود SKU :', p['sku']),
          const SizedBox(height: 6),
          _batchField('تاريخ إنتهاء الصلاحية :', p['expiryDate']),
        ],
      ),
    );
  }

  Widget _batchField(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 11,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _batchFieldDouble(
      String label1, String value1, String label2, String value2) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label1 ',
                  style: const TextStyle(
                      fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
                ),
                TextSpan(
                  text: value1,
                  style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 10.5,
                      color: Color(0xFF333333),
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label2 ',
                  style: const TextStyle(
                      fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
                ),
                TextSpan(
                  text: value2,
                  style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 10,
                      color: Color(0xFF333333),
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(int safePage, int totalPages) {
    if (totalPages <= 1) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        TextButton(
          onPressed: safePage < totalPages
              ? () => setState(() => _currentPage = safePage + 1)
              : null,
          child: const Text('التالي',
              style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
        ),
        const SizedBox(width: 8),
        ...List.generate(totalPages, (i) {
          final p = i + 1;
          final active = p == safePage;
          return GestureDetector(
            onTap: () => setState(() => _currentPage = p),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? AppColors.primary : Colors.transparent,
                border: Border.all(
                    color: active ? AppColors.primary : const Color(0xFFDDDDDD)),
              ),
              child: Center(
                child: Text('$p',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 11,
                      color: active ? Colors.white : AppColors.textDark,
                    )),
              ),
            ),
          );
        }),
        const SizedBox(width: 8),
        TextButton(
          onPressed:
              safePage > 1 ? () => setState(() => _currentPage = safePage - 1) : null,
          child: const Text('السابق',
              style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
        ),
        ],
      ),
    );
  }
}
