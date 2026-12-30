import '../core/clinic_identity.dart';
import '../prov/accounting_provider.dart';
import '../prov/auth_provider.dart';
import '../prov/financial_provider.dart';
import '../prov/lab_provider.dart';
import '../prov/veterinary_provider.dart';

class InvoiceSettlementService {
  const InvoiceSettlementService({
    required this.auth,
    required this.veterinary,
    required this.accounting,
    required this.financial,
    required this.lab,
  });

  final AuthProvider auth;
  final VeterinaryProvider veterinary;
  final AccountingProvider accounting;
  final FinancialProvider financial;
  final LabProvider lab;

  double collect({
    required String invoiceId,
    required double amount,
    required String method,
    String? depositAccount,
    String notes = '',
    DateTime? dueDate,
  }) {
    _requirePaymentPermission();
    final invoice = _activeInvoice(invoiceId);
    final remaining = SafeCast.roundMoney(
      SafeCast.toDouble(invoice['remainingAmount']),
    );
    if (remaining <= 0) {
      throw Exception('لا يوجد رصيد متبقٍ للتحصيل');
    }

    final defer = method == 'آجل';
    final payment = SafeCast.roundMoney(amount);
    if (method.trim().isEmpty ||
        !amount.isFinite ||
        amount < 0 ||
        (payment == 0 && (!defer || amount > 0))) {
      throw Exception('يرجى إدخال مبلغ تحصيل صالح');
    }
    if (payment > remaining) {
      throw Exception(
        'الرصيد المتبقي الحالي ${remaining.toStringAsFixed(2)} ر.س',
      );
    }

    if (payment > 0) {
      final client = (invoice['clientName'] ?? 'عميل').toString();
      final branch = (invoice['branch'] ?? 'الفرع الرئيسي').toString();
      final paymentMethod = defer ? 'كاش' : method;
      final account =
          depositAccount ?? _defaultAccount(paymentMethod, branch: branch);
      final deposit = _findAccount(account);
      final ledgerAccount = accounting.resolveCashOrBankAccount(account);
      final isRiyadBankAlias =
          deposit['id'] == 'BK-03' && ledgerAccount.code == '11203';
      if (!isRiyadBankAlias && ledgerAccount.nameAr != account) {
        throw Exception(
          'اربط حساب $account بحساب مطابق في دليل الحسابات قبل التحصيل',
        );
      }
      final cashier = '${auth.currentUserName} (${auth.currentUserRole})';
      accounting.recordInvoicePaymentEntry(
        invoiceId: invoiceId,
        clientName: client,
        amount: payment,
        paymentMethod: paymentMethod,
        accountUsed: account,
        createdBy: cashier,
        branch: branch,
      );
      financial.addReceiptVoucher(
        account: account,
        amount: payment,
        party: client,
        notes: 'تحصيل فاتورة $invoiceId${notes.isEmpty ? '' : ' ($notes)'}',
      );
      veterinary.collectInvoicePayment(
        invoiceId,
        payment,
        paymentMethod,
        notes: notes,
        cashier: cashier,
        depositAccount: account,
      );
    }

    if (defer && payment < remaining) {
      veterinary.setInvoiceDeferredPayment(
        invoiceId,
        deferred: true,
        dueDate: dueDate == null ? null : SafeCast.formatDate(dueDate),
        note: notes.isEmpty ? 'مؤجل للسداد على نفس الفاتورة' : notes,
      );
    }
    lab.updateInvoicePaymentStatus(
      invoiceId,
      invoice['paymentStatus'].toString(),
    );
    return payment;
  }

  void cancel(String invoiceId) {
    _requirePaymentPermission();
    final invoice = _activeInvoice(invoiceId);
    _cancelInvoice(invoiceId, invoice);
  }

  double cancelPharmacyOrder(String orderId) {
    if (!auth.hasPermission('إدارة مخزون الصيدلية', financial.jobRoles) &&
        !auth.canCollectPayments(financial.jobRoles)) {
      throw Exception('الحساب الحالي لا يملك صلاحية إلغاء طلب الصيدلية');
    }
    final order = veterinary.pharmacyOrdersList
        .where((row) => row['id'] == orderId)
        .firstOrNull;
    if (order == null || order['status'] == 'ملغاة') {
      throw Exception('طلب الصيدلية غير موجود أو ملغى');
    }
    final invoiceId = order['linkedInvoiceId']?.toString();
    final invoice = invoiceId == null
        ? null
        : veterinary.findInvoiceById(invoiceId);
    if (invoice != null &&
        invoice['paymentStatus'] != 'ملغاة' &&
        !veterinary.pharmacyCancellationKeepsInvoice(order, invoice)) {
      if (SafeCast.toDouble(invoice['paidAmount']) > 0)
        _requirePaymentPermission();
      _cancelInvoice(invoiceId!, invoice);
      return 0;
    }
    if (accounting.isPeriodClosed(DateTime.now())) {
      throw Exception('الفترة المحاسبية الحالية مقفلة');
    }

    accounting.reverseEntriesForReference(
      referenceId: orderId,
      userId: '${auth.currentUserName} (${auth.currentUserRole})',
      reason: 'إلغاء طلب الصيدلية $orderId',
    );
    final result = veterinary.cancelPharmacyOrder(orderId);
    if (invoiceId != null && invoice != null) {
      lab.updateInvoicePaymentStatus(
        invoiceId,
        invoice['paymentStatus'].toString(),
      );
    }
    // Keep excess payment on a shared invoice as a customer credit.
    return SafeCast.toDouble(result['paidAmount']);
  }

  void _cancelInvoice(String invoiceId, Map<String, dynamic> invoice) {
    if (accounting.isPeriodClosed(DateTime.now())) {
      throw Exception('الفترة المحاسبية الحالية مقفلة');
    }

    final refunds = _refundsByAccount(invoiceId, invoice);
    for (final refund in refunds.entries) {
      final available = SafeCast.toDouble(
        _findAccount(refund.key)['currentBalance'],
      );
      if (available < refund.value) {
        throw Exception(
          'رصيد ${refund.key} غير كافٍ لرد ${refund.value.toStringAsFixed(2)} ر.س',
        );
      }
    }

    final orderIds = veterinary.pharmacyOrdersList
        .where(
          (order) =>
              order['linkedInvoiceId'] == invoiceId ||
              order['id'] == invoice['linkedOrderId'],
        )
        .map((order) => order['id'].toString());
    accounting.reverseEntriesForReference(
      referenceId: invoiceId,
      additionalReferences: orderIds,
      preserveLabConsumption: true,
      userId: '${auth.currentUserName} (${auth.currentUserRole})',
      reason: 'إلغاء الفاتورة $invoiceId',
    );
    for (final refund in refunds.entries) {
      financial.addPaymentVoucher(
        account: refund.key,
        amount: refund.value,
        party: (invoice['clientName'] ?? 'عميل').toString(),
        notes: 'رد تحصيل الفاتورة $invoiceId',
      );
    }
    veterinary.cancelInvoice(invoiceId);
    lab.updateInvoicePaymentStatus(invoiceId, 'ملغاة');
  }

  Map<String, double> _refundsByAccount(
    String invoiceId,
    Map<String, dynamic> invoice,
  ) {
    final history =
        (invoice['paymentHistory'] as List?)?.whereType<Map>().toList() ?? [];
    final reference = RegExp(
      '(^|[^A-Za-z0-9_-])${RegExp.escape(invoiceId)}(?=[^A-Za-z0-9_-]|\$)',
    );
    final vouchers = financial.vouchersHistory
        .where(
          (row) =>
              row['type'] == 'سند قبض' &&
              reference.hasMatch(row['notes']?.toString() ?? ''),
        )
        .toList();
    final refunds = <String, double>{};
    var left = SafeCast.roundMoney(SafeCast.toDouble(invoice['paidAmount']));

    for (final receipt in history.reversed) {
      final amount = SafeCast.roundMoney(SafeCast.toDouble(receipt['amount']));
      if (left <= 0 || amount <= 0) continue;
      final date = receipt['date']?.toString() ?? '';
      final index = vouchers.indexWhere(
        (row) =>
            SafeCast.toDouble(row['amount']) == amount &&
            date.startsWith(row['date'].toString()),
      );
      final voucher = index == -1 ? null : vouchers.removeAt(index);
      final method = (receipt['method'] ?? 'كاش').toString();
      final account =
          (receipt['depositAccount'] ?? voucher?['account'])?.toString() ??
          _defaultAccount(method);
      final applied = amount.clamp(0.0, left);
      refunds.update(
        account,
        (total) => SafeCast.roundMoney(total + applied),
        ifAbsent: () => applied,
      );
      left = SafeCast.roundMoney(left - applied);
    }
    if (left > 0) {
      final method = (invoice['paymentMethod'] ?? 'كاش').toString();
      final account = _defaultAccount(method);
      refunds.update(
        account,
        (total) => SafeCast.roundMoney(total + left),
        ifAbsent: () => left,
      );
    }
    return refunds;
  }

  void _requirePaymentPermission() {
    if (!auth.canCollectPayments(financial.jobRoles)) {
      throw Exception('الحساب الحالي لا يملك صلاحية إدارة تحصيل الفواتير');
    }
  }

  Map<String, dynamic> _activeInvoice(String id) {
    final invoice = veterinary.findInvoiceById(id);
    if (invoice == null || invoice['paymentStatus'] == 'ملغاة') {
      throw Exception('الفاتورة غير موجودة أو ملغاة');
    }
    return invoice;
  }

  Map<String, dynamic> _findAccount(String account) {
    final row = [
      ...financial.treasuries,
      ...financial.bankAccounts,
    ].where((row) => row['name'] == account).firstOrNull;
    if (row == null) throw Exception('الحساب المالي $account غير مسجل');
    return row;
  }

  String _defaultAccount(String method, {String? branch}) {
    if (method.contains('بنك') ||
        method.contains('مدى') ||
        method.contains('شبكة') ||
        method == 'شيك') {
      return 'البنك الأهلي السعودي (SNB)';
    }
    return financial.treasuries
            .where((row) => row['branch'] == branch)
            .firstOrNull?['name']
            ?.toString() ??
        'خزينة الفرع الرئيسي';
  }
}
