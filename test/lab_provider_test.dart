import 'package:flutter_test/flutter_test.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/models/lab_models_enhanced.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/services/lab_export_service.dart';

void main() {
  group('LabProvider & LabExportService Tests', () {
    late LabProvider provider;

    setUp(() {
      provider = LabProvider();
    });

    test('1. Initial seed state has devices, orders, tests, reagents, branches, and audit logs', () {
      expect(provider.devices.length, greaterThanOrEqualTo(4));
      expect(provider.orders, isNotEmpty);
      expect(provider.testDefinitions, isNotEmpty);
      expect(provider.qcMaterials, isNotEmpty);
      expect(provider.reagents, isNotEmpty);
      expect(provider.consumables, isNotEmpty);
      expect(provider.branches, isNotEmpty);
      expect(provider.auditLogs, isNotEmpty);
    });

    test('2. Dynamic invoices include newly added orders with custom metadata', () {
      final order = LabSampleOrder(
        id: 'LAB-NEW-1',
        barcode: 'SMP-NEW-001',
        invoiceId: 'INV-CUSTOM-999',
        patientName: 'فهد',
        speciesOrType: 'كلاب - هاسكي',
        doctorName: 'د. عمر',
        testCategory: 'صورة دم كاملة (CBC)',
        deviceName: 'Mindray BC-5000 Vet',
        orderDate: DateTime.now(),
        results: const [],
        testPrice: 185.0,
      );

      provider.addOrder(
        order,
        customerName: 'سلمان الدوسري',
        customerPhone: '0500001122',
        referenceVetClinic: 'عيادة الرياض',
      );

      final linked = provider.invoices.where((i) => i.invoiceId == 'INV-CUSTOM-999').toList();
      expect(linked.length, equals(1));
      expect(linked.first.customerName, equals('سلمان الدوسري'));
      expect(linked.first.totalAmount, equals(185.0));
      expect(linked.first.labOrders.length, equals(1));
    });

    test('3. Reject and reopen sample lifecycle updates status and audit logs', () {
      final target = provider.pendingApprovalOrders.first;
      provider.rejectSampleOrder(target.id, 'عينة متخثرة', 'د. سارة');

      final rejected = provider.getOrder(target.id);
      expect(rejected.status, equals(SampleStatus.rejected));
      expect(rejected.pathologistNotes, contains('عينة متخثرة'));
      expect(provider.rejectedOrders.any((o) => o.id == target.id), isTrue);

      provider.reopenSampleForDevice(target.id);
      expect(provider.getOrder(target.id).status, equals(SampleStatus.pendingDevice));
    });

    test('4. QC Westgard evaluation flags 1:3s violation and rejects run', () {
      final mat = provider.qcMaterials.first; // mean: 7.5, sd: 0.5
      provider.recordQCResult(
        'DEV-CPC-01',
        QCResult(
          id: 'QC-TEST-VIOL',
          qcMaterialId: mat.id,
          deviceId: 'DEV-CPC-01',
          runDateTime: DateTime.now(),
          value: 10.0, // z = +5 SD -> violates 1:3s
        ),
      );

      final recorded = provider.getQCResults('DEV-CPC-01').first;
      expect(recorded.violatedRules, contains(QCRule.rule1_3s));
      expect(recorded.isAccepted, isFalse);
    });

    test('5. Device simulation supports hormone and urine devices', () {
      provider.toggleDeviceStatus('DEV-URINE-03'); // connect urine analyzer
      provider.simulateDeviceDataStream('DEV-URINE-03');
      expect(provider.consoleLogs.first, contains('Pushed to Vet Doctor Review'));

      provider.simulateDeviceDataStream('DEV-HORM-04');
      expect(provider.consoleLogs.any((l) => l.contains('Immulite-Hormone')), isTrue);
    });

    test('6. Test definitions, reagents, and branches CRUD persist in provider', () {
      final initialCount = provider.testDefinitions.length;
      const customTest = LabTestDefinition(
        id: 'TEST-CUSTOM',
        code: 'BRUC',
        nameAr: 'فحص البروسيلا',
        nameEn: 'Brucella Test',
        category: TestCategory.serology,
        specimenType: SpecimenType.serum,
        supportedDevices: const ['DEV-CHEM-02'],
        basePrice: 95.0,
        speciesPricing: const {'إبل': 95.0},
        referenceRanges: const [],
      );
      provider.addTestDefinition(customTest);
      expect(provider.testDefinitions.length, equals(initialCount + 1));

      provider.deleteTestDefinition('TEST-CUSTOM');
      expect(provider.testDefinitions.length, equals(initialCount));

      final r = provider.reagents.first;
      final prevQty = r.quantityOnHand;
      provider.restockReagent(r.id, 10);
      expect(provider.reagents.firstWhere((e) => e.id == r.id).quantityOnHand, equals(prevQty + 10));
    });

    test('7. Export builders produce valid HTML and HL7 output', () {
      final inv = provider.invoices.firstWhere(
        (i) => i.labOrders.any((o) => o.results.isNotEmpty),
      );
      final html = LabExportService.buildInvoiceHtml(inv);
      final hl7 = LabExportService.buildHl7ForOrders(inv.labOrders);

      expect(html, contains('dir="rtl"'));
      expect(html, contains(inv.invoiceId));
      expect(hl7, contains('MSH|^~\\&|ALMABADI_LIS'));
      expect(hl7, contains('OBX|'));
    });

    test('8. Updating ERP invoice payment status synchronizes LabProvider invoices', () {
      const targetInvoice = 'INV-2026-0885';
      expect(
        provider.invoices.firstWhere((i) => i.invoiceId == targetInvoice).paymentStatus,
        equals('قيد الدفع'),
      );

      provider.updateInvoicePaymentStatus(targetInvoice, 'مدفوعة');
      expect(
        provider.invoices.firstWhere((i) => i.invoiceId == targetInvoice).paymentStatus,
        equals('مدفوعة'),
      );
      expect(provider.auditLogs.first.entityId, equals(targetInvoice));
    });

    test('9. addHerdBatchOrders groups per-head herd samples under one unified invoice & updates source lists', () {
      const invId = 'INV-BATCH-HERD-50';
      final batch = List<LabSampleOrder>.generate(3, (idx) {
        final no = '0${idx + 1}';
        return LabSampleOrder(
          id: 'LAB-B-$no',
          barcode: 'SMP-2026-900-$no',
          invoiceId: invId,
          patientName: 'قطيع أغنام حري #$no',
          speciesOrType: 'الأغنام والماعز',
          doctorName: 'د. ناصر السبيعي',
          testCategory: 'صورة دم كاملة CBC',
          deviceName: 'Mindray BC-5000 Vet',
          orderDate: DateTime(2026, 9, 10),
          status: SampleStatus.pendingDevice,
          results: const [],
          testPrice: 120.0,
          patientInfo: VetPatientInfo(
            animalName: 'قطيع أغنام حري #$no',
            species: 'الأغنام والماعز',
            breed: 'حري',
            age: '2 سنة',
            gender: 'أنثى',
            weight: '45',
            chipNumber: no,
            region: 'حفر الباطن',
          ),
        );
      });

      provider.addHerdBatchOrders(
        batch,
        customerName: 'مزرعة الشمال',
        customerPhone: '0551112233',
        referenceVetClinic: 'عيادة رماح البيطرية',
        region: 'حفر الباطن',
        sourceMode: 'مزود خدمة خارجي',
      );

      final groupedInv = provider.invoices.firstWhere((i) => i.invoiceId == invId);
      expect(groupedInv.labOrders.length, equals(3));
      expect(groupedInv.totalAmount, equals(360.0));
      expect(groupedInv.sourceMode, equals('مزود خدمة خارجي'));
      expect(provider.knownDoctors, contains('د. ناصر السبيعي'));
      expect(provider.knownExternalProviders, contains('عيادة رماح البيطرية'));
    });

    test('10. Doctor adjusts lab test price & VeterinaryProvider invoice syncs subtotal/VAT cleanly', () {
      final vetProv = VeterinaryProvider();
      final invId = vetProv.createDirectInvoice(
        clientName: 'سعد الدوسري',
        phone: '0509988776',
        animalName: 'قطيع إبل (10 رؤوس)',
        species: 'الإبل',
        serviceType: 'تحاليل مختبر',
        items: [
          {'name': 'تحليل دم CBC (10 رؤوس)', 'qty': 10, 'unitPrice': 100.0, 'total': 1000.0},
        ],
        animalScope: 'herd',
        headCount: 10,
      );

      final order = LabSampleOrder(
        id: 'LAB-PRICE-10',
        barcode: 'SMP-P-10',
        invoiceId: invId,
        patientName: 'قطيع إبل (10 رؤوس)',
        speciesOrType: 'الإبل',
        doctorName: 'د. خالد',
        testCategory: 'تحليل دم CBC',
        deviceName: 'Mindray BC-5000 Vet',
        orderDate: DateTime(2026, 9, 15),
        status: SampleStatus.pendingApproval,
        results: const [],
        testPrice: 1000.0,
        patientInfo: const VetPatientInfo(
          animalName: 'قطيع إبل',
          species: 'الإبل',
          breed: 'مجاهيم',
          age: '10 رأس',
          gender: 'قطيع',
          weight: '-',
          animalScope: 'herd',
          headCount: 10,
        ),
      );
      provider.addOrder(order, customerName: 'سعد الدوسري', customerPhone: '0509988776');

      // Doctor gives custom herd pricing: 75 SAR/head -> 750 SAR total
      provider.updateOrderTestPrice('LAB-PRICE-10', 750.0);
      vetProv.updateInvoiceLabCharge(invId, 750.0);

      final updatedOrder = provider.orders.firstWhere((o) => o.id == 'LAB-PRICE-10');
      expect(updatedOrder.testPrice, equals(750.0));
      final updatedInv = vetProv.findInvoiceById(invId)!;
      expect((updatedInv['subtotal'] as num).toDouble(), closeTo(750.0, 0.01));
      expect((updatedInv['taxAmount'] as num).toDouble(), closeTo(112.5, 0.01));
      expect((updatedInv['grandTotal'] as num).toDouble(), closeTo(862.5, 0.01));
    });
  });
}
