import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/models/accounting_models.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/models/lab_models_enhanced.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/language_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/services/accounting_engine.dart';
import 'package:veterinary_principles/view/erp/erp_layout.dart';

void main() {
  group('Phase 1 (P0) Audit Fixes Regression Tests', () {
    test('1. Fatoora invoice entry does not double-subtract line discount', () {
      final acc = AccountingProvider();
      final invoice = acc.createFatooraInvoice(
        invoiceType: 'فاتورة ضريبية',
        customerName: 'عميل اختبار فاتورة',
        customerVatNumber: '310123456700003',
        customerAddress: 'الرياض',
        lines: [
          FatooraInvoiceLine(
            id: 'LINE-1',
            productName: 'تحليل شامل',
            quantity: 1,
            unitPrice: 1000.0,
            discount: 100.0,
            netAmount: 900.0,
            vatRate: 15.0,
            vatAmount: 135.0,
          ),
        ],
        invoiceDate: DateTime(2026, 8, 25),
        createdBy: 'محاسب',
      );
      expect(invoice.subtotal, 900.0);
      expect(invoice.totalDiscount, 100.0);
      expect(invoice.totalAmount, 1035.0);

      final je = AccountingEngine.createFatooraInvoiceEntry(
        invoice: invoice,
        receivableAccountId: 'ACC-113',
        receivableAccountCode: '113',
        receivableAccountName: 'العملاء',
        revenueAccountId: 'ACC-410',
        revenueAccountCode: '410',
        revenueAccountName: 'إيرادات',
        vatAccountId: 'ACC-213',
        vatAccountCode: '213',
        vatAccountName: 'ضريبة القيمة المضافة',
        createdBy: 'محاسب',
        branch: 'الفرع الرئيسي',
      );
      expect(je.totalDebit, 1035.0);
      expect(je.totalCredit, 1035.0);
      expect(je.isBalanced, isTrue);
    });

    test('2. Single-employee payroll JE stays balanced when deductions exceed gross', () {
      final acc = AccountingProvider();
      final beforeCount = acc.journalEntries.length;
      acc.createEmployeePayrollJournalEntry(
        periodName: 'سبتمبر 2026',
        payrollItem: {
          'empId': 'EMP-TEST-99',
          'empName': 'موظف خصم زائد',
          'basicSalary': 4000.0,
          'allowances': 1000.0,
          'overtime': 0.0,
          'bonus': 0.0,
          'socialInsurance': 450.0,
          'deductions': 6000.0,
          'netSalary': 0.0,
        },
        branch: 'الفرع الرئيسي',
        createdBy: 'المحاسب',
      );
      expect(acc.journalEntries.length, beforeCount + 1);
      final je = acc.journalEntries.first;
      expect(je.isBalanced, isTrue);
      expect(je.totalDebit, 5000.0);
      expect(je.totalCredit, 5000.0);
    });

    test('3. cancelPharmacyOrder propagates partialInvoiceAdjustment on multi-service invoice', () {
      final vet = VeterinaryProvider();
      final invId = vet.createDirectInvoice(
        clientName: 'عميل متعدد الخدمات',
        phone: '0551112233',
        animalName: 'جمل 1',
        species: 'إبل',
        serviceType: 'كشف + صيدلية',
        items: [
          {'name': 'كشف سريري بيطري', 'qty': 1, 'unitPrice': 200.0, 'total': 200.0, 'category': 'عيادة'},
        ],
        paymentMethod: 'كاش',
        paidAmount: 0.0,
      );
      final orderId = vet.addPharmacyOrderFromVisit(
        bookingNo: 'BK-TEST-99',
        clientName: 'عميل متعدد الخدمات',
        phone: '0551112233',
        animalName: 'جمل 1',
        species: 'إبل',
        breed: 'مجاهيم',
        diagnosis: 'فحص عام',
        existingInvoiceId: invId,
        medicines: [
          {'name': 'بانادول إكسترا', 'qty': 1, 'price': 50.0, 'total': 50.0},
        ],
      );
      final res = vet.cancelPharmacyOrder(orderId);
      expect(res['ok'], isTrue);
      expect(res['partialInvoiceAdjustment'], isTrue);
      expect((res['removedGrossAmount'] as num).toDouble(), greaterThan(0));
    });

    test('4. Procurement state machine blocks re-issuing or rejecting received PO', () {
      final vet = VeterinaryProvider();
      vet.addPurchaseRequisition(
        'اختبار حالة',
        [
          {'name': 'أموكسيسيلين', 'qty': 10, 'unit': 'علبة', 'estimatedCost': 25.0, 'supplier': 'محمد خالد أبو السعود'},
        ],
      );
      final prId = vet.purchaseRequisitionsList.first['id'].toString();
      vet.approvePurchaseRequisitionByManager(
        prId,
        List<Map<String, dynamic>>.from(vet.purchaseRequisitionsList.first['items']),
      );
      vet.issuePurchaseOrderAccountant(prId);
      expect(() => vet.issuePurchaseOrderAccountant(prId), throwsException);
      vet.receiveAndStockPurchaseShipment(prId, [
        {'name': 'أموكسيسيلين', 'receivedQty': 10, 'unitCost': 25.0, 'sellingPrice': 40.0, 'supplier': 'محمد خالد أبو السعود'},
      ]);
      expect(() => vet.rejectPurchaseRequisition(prId, rejectedBy: 'المدير', reason: 'متأخر'), throwsException);
      expect(() => vet.approvePurchaseRequisitionByManager(prId, const []), throwsException);
    });

    test('5. updateClient cascades customerName on reservations', () {
      final vet = VeterinaryProvider();
      final res = vet.reservationsVisitsList.firstWhere(
        (r) => (r['customerName'] ?? '').toString().isNotEmpty &&
            vet.clientsList.any((c) => c['phone'] == r['phone']),
      );
      final targetClient = vet.clientsList.firstWhere((c) => c['phone'] == res['phone']);
      final clientId = targetClient['id'].toString();
      final resId = res['id'];
      vet.updateClient(
        clientId: clientId,
        name: 'اسم عميل محدث بالكامل',
        phone: targetClient['phone'].toString(),
        email: 'updated@vet.sa',
        branch: 'فرع الرياض الرئيسي',
        nationalId: '1010101010',
      );
      final updatedRes = vet.reservationsVisitsList.firstWhere((r) => r['id'] == resId);
      expect(updatedRes['customerName'], 'اسم عميل محدث بالكامل');
    });

    test('6. Lab numeric-formatted textResult evaluates range, blocks approved edits & prevents double deduction', () {
      final param = TestResultParameter(
        code: 'LIV',
        nameAr: 'نسبة الحيوية',
        nameEn: 'Live Sperm',
        value: 49.35,
        unit: '%',
        minRef: 60.0,
        maxRef: 100.0,
        textResult: '49.35%',
      );
      expect(param.status, ParameterStatus.low);

      final criticalLow = TestResultParameter(
        code: 'HGB',
        nameAr: 'الهيموجلوبين',
        nameEn: 'Hemoglobin',
        value: 4.0,
        unit: 'g/dL',
        minRef: 12.0,
        maxRef: 18.0,
      );
      expect(criticalLow.status, ParameterStatus.critical);

      final lab = LabProvider();
      final reviewOrder = lab.orders.firstWhere((o) => o.status == SampleStatus.pendingApproval);
      final beforeTotalUses = lab.reagents.fold<int>(0, (s, r) => s + r.availableQuantity);
      lab.approveSampleOrder(reviewOrder.id, 'د. فاحص', 'سليم');
      final afterFirstApprove = lab.reagents.fold<int>(0, (s, r) => s + r.availableQuantity);
      expect(afterFirstApprove, lessThanOrEqualTo(beforeTotalUses));

      if (reviewOrder.results.isNotEmpty) {
        expect(
          () => lab.updateParameterValue(reviewOrder.id, reviewOrder.results.first.code, 99.0),
          throwsException,
        );
      }

      lab.reopenSampleForDevice(reviewOrder.id);
      lab.approveSampleOrder(reviewOrder.id, 'د. فاحص', 'إعادة اعتماد');
      final afterSecondApprove = lab.reagents.fold<int>(0, (s, r) => s + r.availableQuantity);
      expect(afterSecondApprove, afterFirstApprove);
    });

    test('7. Westgard R:4s requires opposite sides of mean', () {
      final lab = LabProvider();
      final mat = lab.qcMaterials.first;
      final deviceId = lab.devices.first.id;
      lab.recordQCResult(
        deviceId,
        QCResult(
          id: 'QC-TEST-1',
          deviceId: deviceId,
          qcMaterialId: mat.id,
          runDateTime: DateTime.now().add(const Duration(minutes: 10)),
          value: mat.targetMean + (0.2 * mat.targetSD),
          techId: 'TECH-1',
        ),
      );
      lab.recordQCResult(
        deviceId,
        QCResult(
          id: 'QC-TEST-2',
          deviceId: deviceId,
          qcMaterialId: mat.id,
          runDateTime: DateTime.now().add(const Duration(minutes: 15)),
          value: mat.targetMean + (4.5 * mat.targetSD),
          techId: 'TECH-1',
        ),
      );
      final latest = lab.getQCResults(deviceId).first;
      expect(latest.violatedRules.contains(QCRule.rule1_3s), isTrue);
      expect(latest.violatedRules.contains(QCRule.ruleR_4s), isFalse);
    });

    testWidgets('8. ErpLayout blocks unauthenticated access', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => LanguageProvider()),
            ChangeNotifierProvider(create: (_) => VeterinaryProvider()),
            ChangeNotifierProvider(create: (_) => LabProvider()),
            ChangeNotifierProvider(create: (_) => FinancialProvider()),
            ChangeNotifierProvider(create: (_) => AccountingProvider()),
            ChangeNotifierProvider(create: (_) => WebsiteSettingsProvider()),
          ],
          child: const MaterialApp(home: ErpLayout()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('صلاحية غير متوفرة لهذه الشاشة'), findsOneWidget);
    });
  });
}
