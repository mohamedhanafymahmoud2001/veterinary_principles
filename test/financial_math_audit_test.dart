import 'package:flutter_test/flutter_test.dart';
import 'package:veterinary_principles/compnanet/invoice_journey_tracker.dart';
import 'package:veterinary_principles/core/clinic_identity.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';

void main() {
  group('Seeded Invoices & Accounting Mathematical Integrity Audit', () {
    test('Every seeded invoice has exact item sum == subtotal, 15% VAT, grandTotal, and paid + remaining == grandTotal', () {
      final vetProv = VeterinaryProvider();

      for (final inv in vetProv.invoicesList) {
        if (inv['paymentStatus'] == 'ملغاة') continue;
        final id = inv['id'];
        final items = (inv['items'] as List).whereType<Map>().toList();
        final itemSum = SafeCast.roundMoney(
          items.fold<double>(0.0, (s, it) => s + SafeCast.toDouble(it['total'])),
        );
        final subtotal = SafeCast.toDouble(inv['subtotal']);
        final discount = SafeCast.toDouble(inv['discount']);
        final taxRate = inv['taxRate'] != null ? SafeCast.toDouble(inv['taxRate']) : 0.15;
        final taxAmount = SafeCast.toDouble(inv['taxAmount']);
        final grandTotal = SafeCast.toDouble(inv['grandTotal']);
        final paidAmount = SafeCast.toDouble(inv['paidAmount']);
        final remainingAmount = SafeCast.toDouble(inv['remainingAmount']);

        expect(itemSum, closeTo(subtotal, 0.02), reason: 'Invoice $id items sum mismatch');
        final expectedTaxable = SafeCast.roundMoney((subtotal - discount).clamp(0.0, double.infinity));
        final expectedVat = SafeCast.roundMoney(expectedTaxable * taxRate);
        final expectedGrand = SafeCast.roundMoney(expectedTaxable + expectedVat);

        expect(taxAmount, closeTo(expectedVat, 0.02), reason: 'Invoice $id VAT mismatch');
        expect(grandTotal, closeTo(expectedGrand, 0.02), reason: 'Invoice $id grandTotal mismatch');
        expect(SafeCast.roundMoney(paidAmount + remainingAmount), closeTo(grandTotal, 0.02),
            reason: 'Invoice $id paid+remaining mismatch');
      }
    });

    test('AccountingProvider Trial Balance, Balance Sheet, Income Statement, and VAT Summary are balanced', () {
      final accProv = AccountingProvider();

      expect(accProv.isTrialBalanceBalanced, isTrue);

      final bs = accProv.dynamicBalanceSheet;
      expect(bs['isBalanced'], isTrue);
      expect((bs['difference'] as double).abs(), lessThan(0.05));

      final pnl = accProv.dynamicIncomeStatement;
      final expectedGross = SafeCast.roundMoney((pnl['totalRevenues'] as double) - (pnl['totalCogs'] as double));
      expect(pnl['grossProfit'], closeTo(expectedGross, 0.02));
      final expectedOp = SafeCast.roundMoney(expectedGross - (pnl['totalExpenses'] as double));
      expect(pnl['operatingProfit'], closeTo(expectedOp, 0.02));

      final vat = accProv.vatSummaryReport;
      expect(
        vat['netVatPayable'],
        closeTo(SafeCast.roundMoney((vat['outputVat'] as double) - (vat['inputVat'] as double)), 0.01),
      );
    });
  });

  group('Cross-module Accounting & Invoice Math Fixes', () {
    test('Pre-paid pharmacy order still posts revenue + VAT when no prior sales entry exists (no negative AR)', () {
      final accProv = AccountingProvider();
      final vetProv = VeterinaryProvider();

      final initialAr = accProv.getAccountByCode('11301')!.balance;
      final initialPharmRev = accProv.getAccountByCode('420')!.balance;
      final initialVat = accProv.getAccountByCode('251')!.balance;

      // 1. فاتورة صيدلية فقط بمبلغ 200 صافي + 30 ضريبة = 230
      final invId = vetProv.createDirectInvoice(
        clientName: 'عميل سداد مسبق',
        phone: '0551110000',
        animalName: 'ناقة',
        species: 'إبل',
        serviceType: 'خدمة الصيدلية',
        items: const [],
      );
      final orderId = vetProv.ensurePharmacyOrderForReservation(
        bookingNo: '#5001',
        clientName: 'عميل سداد مسبق',
        phone: '0551110000',
        animalName: 'ناقة',
        species: 'إبل',
        linkedInvoiceId: invId,
        isPharmacyOnly: true,
      );
      vetProv.addMedicineToPharmacyOrder(orderId, {
        'name': 'علاج اختباري',
        'qty': 2,
        'unitPrice': 100.0,
        'total': 200.0,
      });

      // 2. الاستقبال يحصّل 230 قبل أن يصرف الصيدلي
      vetProv.collectInvoicePayment(invId, 230.0, 'كاش');
      accProv.recordInvoicePaymentEntry(
        invoiceId: invId,
        clientName: 'عميل سداد مسبق',
        amount: 230.0,
        paymentMethod: 'كاش',
        createdBy: 'موظف الاستقبال',
      );

      // قبل الصرف لم يُرحّل قيد إيراد بعد
      expect(accProv.hasSalesRevenueEntryForReference(invoiceId: invId, orderId: orderId), isFalse);

      // 3. الصيدلي يصرف -> يرحّل استحقاق المبيعات + الضريبة + COGS لأن قيد الإيراد لم يُرحّل مسبقاً
      accProv.recordPharmacySaleEntry(
        orderId: orderId,
        clientName: 'عميل سداد مسبق',
        totalInclusiveOrNet: 200.0,
        includesVat: false,
        cogsAmount: 90.0,
        paymentMethod: 'آجل',
        isPaid: false,
        createdBy: 'صيدلي الفرع',
      );

      expect(accProv.hasSalesRevenueEntryForReference(invoiceId: invId, orderId: orderId), isTrue);
      // ذمم العملاء عادت بالضبط للرصيد الابتدائي (صفر أثر متبقي) والإيراد +200 والضريبة +30
      expect(accProv.getAccountByCode('11301')!.balance, closeTo(initialAr, 0.01));
      expect(accProv.getAccountByCode('420')!.balance, closeTo(initialPharmRev + 200.0, 0.01));
      expect(accProv.getAccountByCode('251')!.balance, closeTo(initialVat + 30.0, 0.01));
      expect(accProv.isTrialBalanceBalanced, isTrue);
      expect(accProv.dynamicBalanceSheet['isBalanced'], isTrue);
    });

    test('Deleting an invoice item returns accurate netDelta & vatDelta and keeps discount/rounding exact', () {
      final vetProv = VeterinaryProvider();
      final invId = vetProv.createDirectInvoice(
        clientName: 'عميل عيادة',
        phone: '0552223333',
        animalName: 'حصان',
        species: 'خيل',
        serviceType: 'كشف عيادة',
        items: [
          {'name': 'كشف أولي', 'qty': 1, 'unitPrice': 100.0, 'total': 100.0},
          {'name': 'تطعيم خاص', 'qty': 1, 'unitPrice': 33.33, 'total': 33.33},
        ],
        discount: -10.0, // خصم سالب يجب تقييده بصفر
      );

      final inv = vetProv.findInvoiceById(invId)!;
      expect(inv['discount'], 0.0);
      expect(inv['subtotal'], 133.33);
      expect(inv['taxAmount'], 20.0);
      expect(inv['grandTotal'], 153.33);

      final rem = vetProv.removeInvoiceItemByMatchWithDelta(invId, itemName: 'تطعيم خاص');
      expect(rem['removed'], isTrue);
      expect(rem['netDelta'], closeTo(-33.33, 0.01));
      expect(rem['vatDelta'], closeTo(-5.0, 0.01));

      expect(inv['subtotal'], 100.0);
      expect(inv['taxAmount'], 15.0);
      expect(inv['grandTotal'], 115.0);
    });

    test('InvoiceJourneySnapshot separates client billed amount from internal COGS and reagent cost accurately', () {
      final vetProv = VeterinaryProvider();
      final labProv = LabProvider();
      final accProv = AccountingProvider();

      // فاتورة متعددة الخدمات بإجمالي 3105.00 ر.س (عيادة 575 + عملية 1380 + مختبر 575 + صيدلية 575)
      final invId = vetProv.createDirectInvoice(
        clientName: 'حنفي',
        phone: '0559998888',
        animalName: 'قطيع خيل عربي (10 رأس)',
        species: 'خيول',
        serviceType: 'عيادة + عمليات + مختبر + صيدلية',
        items: [
          {'name': 'كشف وتشخيص طبي', 'qty': 1, 'unitPrice': 500.0, 'total': 500.0},
          {'name': 'عملية ولادة قيصرية', 'qty': 1, 'unitPrice': 1200.0, 'total': 1200.0},
          {'name': 'تحاليل مختبر', 'qty': 1, 'unitPrice': 500.0, 'total': 500.0},
        ],
      );
      final orderId = vetProv.ensurePharmacyOrderForReservation(
        bookingNo: '#1021',
        clientName: 'حنفي',
        phone: '0559998888',
        animalName: 'قطيع خيل عربي',
        species: 'خيول',
        linkedInvoiceId: invId,
      );
      vetProv.addMedicineToPharmacyOrder(orderId, {
        'name': 'علاج خيل',
        'qty': 10,
        'unitPrice': 50.0,
        'total': 500.0,
      });

      accProv.recordInvoiceCreationEntry(
        invoiceId: invId,
        clientName: 'حنفي',
        serviceType: 'كشف وتشخيص طبي بالعيادة',
        netSubtotal: 500.0,
        vatAmount: 75.0,
        createdBy: 'طبيب العيادة',
      );
      accProv.recordInvoiceCreationEntry(
        invoiceId: invId,
        clientName: 'حنفي',
        serviceType: 'عملية / ولادة: قيصرية',
        netSubtotal: 1200.0,
        vatAmount: 180.0,
        createdBy: 'طبيب العيادة',
      );
      accProv.recordInvoiceCreationEntry(
        invoiceId: invId,
        clientName: 'حنفي',
        serviceType: 'تحاليل المختبر',
        netSubtotal: 500.0,
        vatAmount: 75.0,
        createdBy: 'المختبر',
      );
      // قيد صيدلية مركب: مبيعات 575 (500 + 75 ضريبة) + تكلفة مخزون COGS 1500
      accProv.recordPharmacySaleEntry(
        orderId: orderId,
        clientName: 'حنفي',
        totalInclusiveOrNet: 500.0,
        includesVat: false,
        cogsAmount: 1500.0,
        paymentMethod: 'آجل',
        isPaid: false,
        createdBy: 'صيدلي الفرع',
      );

      final inv = vetProv.findInvoiceById(invId)!;
      expect(inv['grandTotal'], 3105.0);

      final snap = InvoiceJourneySnapshot.fromProviders(
        invoice: inv,
        vetProv: vetProv,
        labProv: labProv,
        accProv: accProv,
      );

      // مجموع قيود الفاتورة المحمّلة على العميل يجب أن يطابق إجمالي الفاتورة تماماً (3105) بدون خلطه بتكلفة COGS (1500)
      expect(snap.totalBilledFromEntries, closeTo(3105.0, 0.01));
      expect(snap.totalInternalCostFromEntries, closeTo(1500.0, 0.01));
    });
  });
}
