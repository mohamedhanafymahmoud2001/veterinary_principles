import 'package:flutter_test/flutter_test.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/models/lab_models_enhanced.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/services/invoice_settlement_service.dart';
import 'package:veterinary_principles/services/lab_erp_workflow.dart';
import 'package:veterinary_principles/services/lab_sample_plan.dart';

void main() {
  late AccountingProvider accounting;
  late VeterinaryProvider veterinary;
  late LabProvider lab;
  late LabErpWorkflow workflow;
  late String invoiceId;
  late LabSampleOrder sample;

  TestResultParameter recordedResult() => TestResultParameter(
    code: 'MEASURED',
    nameAr: 'قراءة اختبار',
    nameEn: 'Measured',
    value: 1.25,
    unit: 'unit',
    minRef: 0,
    maxRef: 0,
  );

  setUp(() {
    accounting = AccountingProvider();
    veterinary = VeterinaryProvider();
    lab = LabProvider();
    workflow = LabErpWorkflow(
      lab: lab,
      veterinary: veterinary,
      accounting: accounting,
    );
    invoiceId = veterinary.createDirectInvoice(
      clientName: 'عميل الاختبار',
      phone: '',
      animalName: 'حيوان الاختبار',
      species: 'الإبل',
      serviceType: 'كشف بيطري',
      taxRate: 0,
      items: [
        {'name': 'كشف بيطري', 'category': 'عيادة', 'total': 40.0},
      ],
    );
    sample = LabSampleOrder(
      id: 'SAMPLE-ERP',
      barcode: 'BC-SAMPLE-ERP',
      invoiceId: invoiceId,
      patientName: 'حيوان الاختبار',
      speciesOrType: 'الإبل',
      doctorName: 'المراجع',
      testCategory: 'تحليل اختبار',
      deviceName: 'يدوي',
      orderDate: DateTime.now(),
      results: [],
      testPrice: 60.0,
    );
    lab.addOrder(sample, paymentStatus: 'غير مدفوعة');
  });

  test(
    'intake updates lab lines and the ledger once, using the invoice tax rate',
    () {
      final revenue = accounting.getAccountByCode('430')!.balance;
      workflow.syncBilling(invoiceId, reviewer: 'الاستقبال');
      workflow.syncBilling(invoiceId, reviewer: 'الاستقبال');
      final invoice = veterinary.findInvoiceById(invoiceId)!;
      expect(invoice['grandTotal'], 100);
      expect(invoice['taxAmount'], 0);
      expect((invoice['items'] as List).map((row) => row['category']), [
        'عيادة',
        'المختبر البيطري',
      ]);
      expect(accounting.getAccountByCode('430')!.balance, revenue + 60);
      expect(
        accounting.journalEntries.where(
          (entry) => entry.statement.contains(invoiceId),
        ),
        hasLength(1),
      );
    },
  );

  test(
    'simulation and failed accounting preparation leave the sample and stock unchanged',
    () {
      workflow.syncBilling(invoiceId, reviewer: 'الاستقبال');
      lab.addReagent(
        LabReagent(
          id: 'ERP-REAGENT',
          code: 'ERP-REAGENT',
          name: 'كاشف اختبار',
          manufacturer: '',
          lotNumber: 'TEST-LOT',
          expiryDate: DateTime.now().add(const Duration(days: 60)),
          quantityOnHand: 10,
          reorderLevel: 1,
          costPerTest: 3.5,
          compatibleDevices: const [],
          testCodes: const [],
          storageCondition: '',
        ),
      );
      final materials = [
        {'kind': 'reagent', 'id': 'ERP-REAGENT', 'uses': 2},
      ];
      sample.simulatedResults = true;
      sample.results = [recordedResult()];
      expect(
        () => workflow.approve(
          sampleId: sample.id,
          reviewer: 'المراجع',
          notes: '',
          materials: materials,
        ),
        throwsException,
      );

      lab.saveRecordedResults(sample.id, [recordedResult()]);
      final journalCount = accounting.journalEntries.length;
      accounting.toggleAccountStatus(accounting.getAccountByCode('520')!.id);
      expect(
        () => workflow.approve(
          sampleId: sample.id,
          reviewer: 'المراجع',
          notes: '',
          materials: materials,
          price: 70,
        ),
        throwsException,
      );
      expect(sample.status, SampleStatus.pendingApproval);
      expect(sample.testPrice, 60);
      expect(lab.availableReagentUses('ERP-REAGENT'), 10);
      expect(accounting.journalEntries.length, journalCount);

      accounting.toggleAccountStatus(accounting.getAccountByCode('520')!.id);
      final approval = workflow.approve(
        sampleId: sample.id,
        reviewer: 'المراجع',
        notes: '',
        materials: materials,
        price: 70,
      );
      expect(approval['consumedCost'], 7);
      expect(sample.status, SampleStatus.approved);
      expect(lab.availableReagentUses('ERP-REAGENT'), 8);
      expect(veterinary.findInvoiceById(invoiceId)?['grandTotal'], 110);

      InvoiceSettlementService(
        auth: AuthProvider()..authenticateAdminForTest(),
        veterinary: veterinary,
        accounting: accounting,
        financial: FinancialProvider(),
        lab: lab,
      ).cancel(invoiceId);
      expect(lab.availableReagentUses('ERP-REAGENT'), 8);
      expect(
        accounting.journalEntries.any(
          (entry) => entry.entryNumber == 'JE-REV-JE-LAB-${sample.barcode}',
        ),
        isFalse,
      );
    },
  );

  test(
    'recollection restores billing and invalidates the rejected reading',
    () {
      workflow.syncBilling(invoiceId, reviewer: 'الاستقبال');
      lab.saveRecordedResults(sample.id, [recordedResult()]);
      workflow.reject(sample.id, 'المراجع', 'لا تصلح العينة');
      expect(veterinary.findInvoiceById(invoiceId)?['grandTotal'], 40);
      workflow.reopen(sample.id, 'المراجع');
      expect(veterinary.findInvoiceById(invoiceId)?['grandTotal'], 100);
      expect(sample.status, SampleStatus.pendingDevice);
      expect(sample.results, isEmpty);
      expect(sample.approvedAt, isNull);
    },
  );

  test(
    'lab follows central payment changes and cancellation without manual refresh',
    () {
      final linked = LabProvider(veterinary: veterinary);
      addTearDown(linked.dispose);
      linked.addOrder(sample, paymentStatus: 'غير مدفوعة');
      LabInvoiceLink invoice() =>
          linked.invoices.singleWhere((i) => i.invoiceId == invoiceId);
      final revenue = linked.kpis.revenue;
      veterinary.setInvoiceDeferredPayment(invoiceId, deferred: true);
      expect(invoice().paymentStatus, 'آجل / سداد لاحق');
      veterinary.setInvoiceDeferredPayment(invoiceId, deferred: false);
      expect(invoice().paymentStatus, 'غير مدفوعة');
      veterinary.cancelInvoice(invoiceId);
      veterinary.setInvoiceDeferredPayment(invoiceId, deferred: true);
      expect(invoice().paymentStatus, 'ملغاة');
      expect(linked.kpis.revenue, closeTo(revenue - sample.testPrice, .001));
    },
  );

  test(
    'doctor request uses the same invoice and must be collected exactly once',
    () {
      final request = LabSampleOrder(
        id: 'REF-1',
        barcode: 'BAR-1',
        invoiceId: invoiceId,
        patientName: 'حيوان',
        speciesOrType: 'إبل',
        doctorName: 'العيادة',
        testCategory: 'ALT',
        deviceName: 'يدوي',
        orderDate: DateTime.now(),
        results: [],
        testPrice: 10.35,
        intakeDetails: const {'awaitingCollection': true},
      );
      void submit() => workflow.registerOrders(
        [request],
        owner: 'عميل الاختبار',
        phone: '',
        source: 'العيادة',
      );
      final revenue = accounting.getAccountByCode('430')!;
      accounting.toggleAccountStatus(revenue.id);
      expect(submit, throwsException);
      expect(lab.orders.contains(request), isFalse);
      expect(veterinary.findInvoiceById(invoiceId)!['grandTotal'], 40);
      accounting.toggleAccountStatus(revenue.id);
      submit();
      expect(submit, throwsException);
      final entries = accounting.journalEntries.length;
      expect(veterinary.findInvoiceById(invoiceId)!['grandTotal'], 110.35);
      expect(
        () => lab.saveRecordedResults(request.id, [recordedResult()]),
        throwsException,
      );
      expect(
        () => workflow.approve(
          sampleId: request.id,
          reviewer: 'طبيب',
          notes: '',
          materials: [],
          results: [recordedResult()],
        ),
        throwsException,
      );
      final received = DateTime.now();
      void collect(DateTime drawn) => workflow.receiveRequest(
        request.id,
        collectedAt: drawn,
        receivedAt: received,
        specimen: 'مصل',
        priority: 'مستعجل',
      );
      expect(
        () => collect(received.add(const Duration(minutes: 1))),
        throwsException,
      );
      collect(received);
      expect(() => collect(received), throwsException);
      expect(request.intakeDetails['specimen'], 'مصل');
      lab.saveRecordedResults(request.id, [recordedResult()]);
      workflow.approve(
        sampleId: request.id,
        reviewer: 'طبيب',
        notes: '',
        materials: [],
      );
      expect(accounting.journalEntries.length, entries);
      expect(veterinary.findInvoiceById(invoiceId)!['grandTotal'], 110.35);
      expect(
        () => workflow.validateOwner(invoiceId, 'مالك مختلف', ''),
        throwsException,
      );
    },
  );

  test(
    'multiple tests per animal use independent labels and preserve halalas',
    () {
      final rows = LabSamplePlan.build(
        barcode: 'ABC',
        individuals: 500,
        testPrices: {'ALT': 5, 'CBC': 10},
        total: 3.22,
      );
      expect(rows.length, 1000);
      expect(rows.map((r) => r.barcode).toSet(), hasLength(1000));
      expect(rows.first.barcode, 'ABC-001-T1');
      expect(rows.last.barcode, 'ABC-500-T2');
      expect(rows.every((r) => r.price >= 0), isTrue);
      expect(rows.fold<int>(0, (sum, r) => sum + (r.price * 100).round()), 322);
    },
  );

  test(
    'consuming a split pack over three visits clears the exact inventory value',
    () {
      final before = accounting.getAccountByCode('520')!.balance;
      lab.receiveLabSupplyOrder([
        {
          'sku': 'SPLIT',
          'kind': 'reagent',
          'name': 'كاشف',
          'qty': 1,
          'usesPerUnit': 3,
          'costPrice': 1,
          'batchNo': 'ABC',
          'expiryDate': DateTime.now()
              .add(const Duration(days: 60))
              .toIso8601String(),
        },
      ], orderId: 'SPLIT');
      final lot = lab.reagents.singleWhere((r) => r.code == 'SPLIT');
      for (int i = 0; i < 3; i++) {
        final o = LabSampleOrder(
          id: 'C-$i',
          barcode: 'USE-$i',
          invoiceId: invoiceId,
          patientName: 'حيوان',
          speciesOrType: 'إبل',
          doctorName: 'العيادة',
          testCategory: 'ALT',
          deviceName: 'يدوي',
          orderDate: DateTime.now(),
          results: [recordedResult()],
          status: SampleStatus.pendingApproval,
        );
        lab.addOrder(o);
        workflow.approve(
          sampleId: o.id,
          reviewer: 'طبيب',
          notes: '',
          materials: [
            {'kind': 'reagent', 'id': lot.id, 'uses': 1},
          ],
        );
      }
      expect(
        accounting.getAccountByCode('520')!.balance,
        closeTo(before + 1, .0001),
      );
      expect(lab.availableReagentUses('SPLIT'), 0);
    },
  );

  test(
    'warehouse dispatch preserves FEFO lots, exact cost and one-time lab receipt',
    () {
      const sku = 'ERP-LOT';
      final openDate = DateTime.now().add(const Duration(days: 60));
      final laterDate = openDate.add(const Duration(days: 30));
      veterinary.addMainWarehouseItem(
        name: 'كاشف الشحنة',
        category: 'مختبر',
        activeIngredients: '',
        sku: sku,
        mainQty: 3,
        minStockLevel: 0,
        unit: 'عبوة',
        costPrice: 10,
        sellingPrice: 0,
        supplier: '',
        batchNo: 'LOT-1',
        expiryDate: openDate.toIso8601String(),
      );
      final item = veterinary.mainWarehouseInventoryList.firstWhere(
        (row) => row['sku'] == sku,
      );
      final lots = [
        {
          'batchNo': 'LOT-2',
          'qty': 2,
          'expiryDate': laterDate.toIso8601String(),
          'costPrice': 11.0,
        },
        {
          'batchNo': 'LOT-1',
          'qty': 1,
          'expiryDate': openDate.toIso8601String(),
          'costPrice': 10.0,
        },
      ];
      item['batches'] = lots;
      const orderId = 'ERP-SUPPLY-LOTS';
      veterinary.addSupplyOrder(orderId, 'مختبر', '', '', [
        {
          'kind': 'reagent',
          'sku': sku,
          'name': 'كاشف الشحنة',
          'qty': 3,
          'usesPerUnit': 10,
        },
      ], department: 'lab');

      expect(
        () => veterinary.dispatchSupplyOrder(
          orderId,
          postTransfer: (_) => throw Exception('لم يرحّل'),
        ),
        throwsException,
      );
      expect(item['mainQty'], 3);
      final order = veterinary.supplyOrdersList.firstWhere(
        (row) => row['id'] == orderId,
      );
      expect(order['status'], 'معلق');
      expect(
        veterinary.dispatchSupplyOrder(
          orderId,
          postTransfer: (cost) {
            expect(cost, 32);
            accounting.recordWarehouseTransferEntry(
              referenceId: orderId,
              summary: 'إمداد المختبر',
              totalCost: cost,
              createdBy: 'المخزن',
            );
          },
        ),
        isNull,
      );
      expect(item['mainQty'], 0);
      expect(
        () => veterinary.confirmSupplyOrderReceipt(orderId),
        throwsException,
      );
      expect(order['status'], 'تم الصرف');
      expect(
        () => veterinary.confirmSupplyOrderReceipt(
          orderId,
          receiveLabItems: (_) => throw Exception('تعذر الاستلام'),
        ),
        throwsException,
      );
      expect(order['status'], 'تم الصرف');
      final receipt = veterinary.confirmSupplyOrderReceipt(
        orderId,
        receiveLabItems: (items) =>
            lab.receiveLabSupplyOrder(items, orderId: orderId),
      );
      expect(receipt, isNotNull);
      final received = lab.reagents.where((row) => row.code == sku).toList();
      expect(received.map((row) => row.lotNumber), ['LOT-1', 'LOT-2']);
      expect(lab.availableReagentUses(sku), 30);
      expect(
        lab.receiveLabSupplyOrder(
          (receipt!['items'] as List).cast<Map<String, dynamic>>(),
          orderId: orderId,
        ),
        0,
      );
      expect(lab.availableReagentUses(sku), 30);
    },
  );
}
