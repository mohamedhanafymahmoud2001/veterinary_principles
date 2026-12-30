import 'package:flutter_test/flutter_test.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/services/invoice_settlement_service.dart';

void main() {
  late InvoiceSettlementService settlement;
  late String id;

  const cash = 'خزينة الفرع الثاني';
  const bank = 'مصرف الراجحي';

  double balance(String name) {
    return ([
              ...settlement.financial.treasuries,
              ...settlement.financial.bankAccounts,
            ].firstWhere((row) => row['name'] == name)['currentBalance']
            as num)
        .toDouble();
  }

  setUp(() {
    settlement = InvoiceSettlementService(
      auth: AuthProvider()..authenticateAdminForTest(),
      veterinary: VeterinaryProvider(),
      accounting: AccountingProvider(),
      financial: FinancialProvider(),
      lab: LabProvider(),
    );
    id = settlement.veterinary.createDirectInvoice(
      clientName: 'عميل التحصيل',
      phone: '',
      animalName: '',
      species: '',
      serviceType: 'كشف بيطري',
      items: [
        {'total': 100.0},
      ],
      taxRate: 0,
    );
  });

  test(
    'overpayment after a partial collection leaves the ledger unchanged',
    () {
      settlement.collect(
        invoiceId: id,
        amount: 60,
        method: 'كاش',
        depositAccount: cash,
      );
      final journalCount = settlement.accounting.journalEntries.length;
      final voucherCount = settlement.financial.vouchersHistory.length;
      expect(
        () => settlement.collect(invoiceId: id, amount: 50, method: 'كاش'),
        throwsException,
      );
      expect(settlement.veterinary.findInvoiceById(id)?['remainingAmount'], 40);
      expect(settlement.accounting.journalEntries.length, journalCount);
      expect(settlement.financial.vouchersHistory.length, voucherCount);
    },
  );

  test(
    'cancelling a split payment refunds both original accounts and reverses both entries once',
    () {
      final cashBefore = balance(cash);
      final bankBefore = balance(bank);
      settlement.collect(
        invoiceId: id,
        amount: 60,
        method: 'كاش',
        depositAccount: cash,
      );
      settlement.collect(
        invoiceId: id,
        amount: 40,
        method: 'تحويل بنكي',
        depositAccount: bank,
      );
      expect(balance(cash), cashBefore + 60);
      expect(balance(bank), bankBefore + 40);
      expect(
        settlement.veterinary.findInvoiceById(id)?['paymentStatus'],
        'مدفوعة',
      );

      settlement.cancel(id);
      expect(
        settlement.veterinary.findInvoiceById(id)?['paymentStatus'],
        'ملغاة',
      );
      expect(balance(cash), cashBefore);
      expect(balance(bank), bankBefore);
      expect(
        settlement.accounting.journalEntries.where(
          (e) => e.entryNumber.startsWith('JE-REV-JE-REC-$id'),
        ),
        hasLength(2),
      );
      expect(() => settlement.cancel(id), throwsException);
    },
  );

  test(
    'cancellation with insufficient funds keeps the invoice and journals intact',
    () {
      settlement.collect(
        invoiceId: id,
        amount: 100,
        method: 'تحويل بنكي',
        depositAccount: bank,
      );
      settlement.financial.addPaymentVoucher(
        account: bank,
        amount: balance(bank),
        party: '',
        notes: '',
      );
      final journalCount = settlement.accounting.journalEntries.length;
      final voucherCount = settlement.financial.vouchersHistory.length;

      expect(() => settlement.cancel(id), throwsException);
      expect(
        settlement.veterinary.findInvoiceById(id)?['paymentStatus'],
        'مدفوعة',
      );
      expect(settlement.accounting.journalEntries.length, journalCount);
      expect(settlement.financial.vouchersHistory.length, voucherCount);
    },
  );

  test(
    'deferring a partially paid invoice keeps its actual payment status',
    () {
      settlement.collect(invoiceId: id, amount: 25, method: 'كاش');
      final journals = settlement.accounting.journalEntries.length;
      settlement.collect(
        invoiceId: id,
        amount: 0,
        method: 'آجل',
        dueDate: DateTime(2030, 2, 5),
      );

      final invoice = settlement.veterinary.findInvoiceById(id);
      expect(invoice?['paymentStatus'], 'مدفوعة جزئياً');
      expect(invoice?['paymentDueDate'], '2030-02-05');
      expect(settlement.accounting.journalEntries.length, journals);
    },
  );

  test('signed-out accounts cannot collect or cancel payments', () {
    settlement.auth.logout();
    expect(
      () => settlement.collect(invoiceId: id, amount: 10, method: 'كاش'),
      throwsException,
    );
    expect(() => settlement.cancel(id), throwsException);
    expect(settlement.veterinary.findInvoiceById(id)?['paidAmount'], 0);
  });

  test(
    'cancelling pharmacy lines keeps the clinic invoice and its payment credit',
    () {
      final orderId = settlement.veterinary.addPharmacyOrderFromVisit(
        bookingNo: 'BK-CREDIT',
        clientName: 'عميل التحصيل',
        phone: '',
        animalName: 'حيوان 1',
        species: 'الإبل',
        breed: '',
        diagnosis: '',
        existingInvoiceId: id,
        medicines: [
          {'name': 'صنف صيدلي', 'qty': 1, 'price': 25.0, 'total': 25.0},
        ],
      );
      final invoice = settlement.veterinary.findInvoiceById(id)!;
      settlement.collect(
        invoiceId: id,
        amount: invoice['remainingAmount'] as double,
        method: 'كاش',
      );
      final cashBefore = balance('خزينة الفرع الرئيسي');

      expect(settlement.cancelPharmacyOrder(orderId), 25);
      expect(invoice['paymentStatus'], 'مدفوعة');
      expect(invoice['grandTotal'], 100);
      expect(invoice['creditBalance'], 25);
      expect(balance('خزينة الفرع الرئيسي'), cashBefore);
      expect(
        settlement.veterinary.pharmacyOrdersList.first['paymentStatus'],
        'ملغاة',
      );
    },
  );
}
