import 'package:flutter_test/flutter_test.dart';
import 'package:veterinary_principles/compnanet/invoice_journey_tracker.dart';
import 'package:veterinary_principles/models/accounting_models.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/models/lab_models_enhanced.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/services/lab_export_service.dart';

void main() {
  group('ERP Cross-Module Integration & Controls', () {
    late AccountingProvider accProv;
    late FinancialProvider finProv;
    late VeterinaryProvider vetProv;
    late LabProvider labProv;

    setUp(() {
      accProv = AccountingProvider();
      finProv = FinancialProvider();
      vetProv = VeterinaryProvider();
      labProv = LabProvider();
    });

    test('Point 5: Closed period blocks approve, post, and reverse', () {
      final draftEntry = JournalEntry(
        id: 'JE-DRAFT-AUG',
        entryNumber: 'JE-AUG-01',
        date: DateTime(2026, 8, 15),
        statement: 'قيد مسودة في أغسطس قبل الإقفال',
        status: EntryStatus.pendingApproval,
        createdBy: 'Tester',
        lines: [
          JournalEntryLine(accountId: 'ACC-111', accountCode: '11101', accountName: 'خزينة الفرع الرئيسي', debit: 300.0, credit: 0.0),
          JournalEntryLine(accountId: 'ACC-410', accountCode: '410', accountName: 'إيرادات العيادات البيطرية', debit: 0.0, credit: 300.0),
        ],
      );
      accProv.addJournalEntry(draftEntry);

      // إقفال فترة أغسطس 2026 (PER-03)
      accProv.closePeriod('PER-03');
      expect(accProv.isPeriodClosed(DateTime(2026, 8, 15)), isTrue);

      expect(() => accProv.approveJournalEntry('JE-DRAFT-AUG', 'Admin'), throwsException);
      expect(() => accProv.postJournalEntry('JE-DRAFT-AUG', 'Admin'), throwsException);

      // قيد مرحل سابقاً في أغسطس لا يمكن عكسه بعد إقفال الفترة
      expect(() => accProv.reverseJournalEntry('JE-1004', 'Admin', 'تجربة'), throwsException);
    });

    test('Point 3: Accounting expense, transfer, payroll settlement & FinancialProvider sync', () {
      final initialBankBal = accProv.getAccountByCode('11203')!.balance;
      accProv.recordExpenseEntry(
        statement: 'صيانة دورية',
        category: 'صيانة',
        amount: 500.0,
        accountUsed: 'حساب الشركة الرئيسي (بنك الرياض)',
        branch: 'الفرع الرئيسي',
        createdBy: 'Tester',
      );
      expect(accProv.getAccountByCode('11203')!.balance, equals(initialBankBal - 500.0));
      expect(accProv.isTrialBalanceBalanced, isTrue);

      accProv.recordTreasuryTransferEntry(
        fromAccount: 'خزينة الفرع الرئيسي',
        toAccount: 'البنك الأهلي السعودي (SNB)',
        amount: 1000.0,
        transferType: 'تحويل من خزينة إلى بنك',
        notes: 'إيداع يومي',
        createdBy: 'Tester',
      );
      expect(accProv.isTrialBalanceBalanced, isTrue);

      final beforeRiyadFin = (finProv.bankAccounts.firstWhere((b) => (b['name'] as String).contains('الرياض'))['currentBalance'] as num).toDouble();
      finProv.addExpense(
        statement: 'اختبار تطابق بنك الرياض',
        category: 'صيانة',
        amount: 250.0,
        date: '2026-08-29',
        branch: 'الفرع الرئيسي',
        paymentMethod: 'تحويل بنكي',
        accountUsed: 'بنك الرياض الرئيسي',
      );
      final afterRiyadFin = (finProv.bankAccounts.firstWhere((b) => (b['name'] as String).contains('الرياض'))['currentBalance'] as num).toDouble();
      expect(afterRiyadFin, equals(beforeRiyadFin - 250.0));
    });

    test('Point 4: Dispense & cancel pharmacy order restores stock and reverses invoice entries', () {
      final firstInvItem = vetProv.pharmacyInventoryList.first;
      final itemName = firstInvItem['name'].toString();
      final sku = firstInvItem['sku']?.toString();
      final initialQty = (firstInvItem['availableQty'] as num).toInt();

      final orderId = vetProv.addDirectPharmacyOrder(
        clientName: 'عميل اختبار الصيدلية',
        phone: '0500000000',
        animalName: 'صقر',
        species: 'طيور',
        medicines: [
          {'name': itemName, 'sku': sku, 'qty': 2, 'unitPrice': 100.0, 'total': 200.0},
        ],
      );

      final dispenseRes = vetProv.dispensePharmacyOrder(orderId);
      expect(dispenseRes['ok'], isTrue);
      final afterDispenseQty = (vetProv.pharmacyInventoryList.firstWhere((i) => i['sku'] == sku)['availableQty'] as num).toInt();
      expect(afterDispenseQty, equals(initialQty - 2));

      accProv.recordPharmacySaleEntry(
        orderId: orderId,
        clientName: 'عميل اختبار الصيدلية',
        totalInclusiveOrNet: (dispenseRes['totalSales'] as num).toDouble(),
        cogsAmount: (dispenseRes['totalCogs'] as num).toDouble(),
        createdBy: 'Tester',
      );

      final cancelInfo = vetProv.cancelPharmacyOrder(orderId);
      expect(cancelInfo['ok'], isTrue);
      expect(cancelInfo['restoredUnits'], equals(2));
      final restoredQty = (vetProv.pharmacyInventoryList.firstWhere((i) => i['sku'] == sku)['availableQty'] as num).toInt();
      expect(restoredQty, equals(initialQty));

      final reversedCount = accProv.reverseEntriesForReference(
        referenceId: orderId,
        userId: 'Tester',
        reason: 'إلغاء فاتورة الصيدلية',
      );
      expect(reversedCount, greaterThanOrEqualTo(1));
      expect(accProv.isTrialBalanceBalanced, isTrue);
    });

    test('Point 4: Warehouse & pharmacy manual qty adjustments trigger balanced accounting entry', () {
      final adj = vetProv.updateMainWarehouseQty(0, (vetProv.mainWarehouseInventoryList.first['mainQty'] as int) - 3);
      expect(adj, isNotNull);
      expect(adj!['isShortage'], isTrue);
      expect((adj['costAmount'] as double), greaterThan(0));

      accProv.addInventoryAdjustment(
        itemName: adj['itemName'] as String,
        amount: adj['costAmount'] as double,
        isShortage: adj['isShortage'] as bool,
        reason: 'جرد اختباري',
        userId: 'Tester',
      );
      expect(accProv.isTrialBalanceBalanced, isTrue);
    });

    test('Point 6: Lab reagent consumption, Loyalty redemption, and HR adjustments sync', () {
      final pendingOrder = labProv.pendingApprovalOrders.first;
      final totalBefore = labProv.reagents.fold<int>(0, (s, r) => s + r.quantityOnHand);
      final approvalRes = labProv.approveSampleOrder(pendingOrder.id, 'د. اختبار', 'سليم');
      final totalAfter = labProv.reagents.fold<int>(0, (s, r) => s + r.quantityOnHand);
      expect(totalAfter, equals(totalBefore - 1));
      expect((approvalRes?['consumedCost'] as double), greaterThan(0));

      accProv.recordLabConsumptionEntry(
        referenceId: pendingOrder.barcode,
        itemName: approvalRes!['reagentName'].toString(),
        totalCost: approvalRes['consumedCost'] as double,
        createdBy: 'Tester',
      );
      accProv.recordLabSupplyRestockEntry(
        itemName: 'ALT Reagent',
        quantity: 10,
        totalCost: 150.0,
        createdBy: 'Tester',
      );
      accProv.recordLoyaltyRedemptionEntry(
        clientName: 'عميل ولاء',
        points: 500,
        discountValue: 50.0,
        reason: 'خصم فاتورة',
        createdBy: 'Tester',
      );
      expect(accProv.isTrialBalanceBalanced, isTrue);

      final emp = finProv.hrPayrollItems.first;
      final empName = emp['empName'].toString();
      final beforeNet = (emp['netSalary'] as num).toDouble();
      finProv.applyHrAdjustment(
        empName: empName,
        isBonus: false,
        amount: 200.0,
        category: 'تأخير حضور',
        notes: 'خصم تأخير اختباري',
      );
      final updatedEmp = finProv.hrPayrollItems.firstWhere((e) => e['empName'] == empName);
      expect((updatedEmp['netSalary'] as num).toDouble(), equals(beforeNet - 200.0));
    });

    test('Lab Consumables multi-use deduction, doctor confirmation, supply order & low-stock alerts', () {
      // 1. Multi-use consumable deduction (PIPETTE-TIPS-1000 has usesPerUnit = 100, quantityOnHand = 8 -> 800 uses)
      final tipsBefore = labProv.consumables.firstWhere((c) => c.code == 'PIPETTE-TIPS-1000');
      expect(tipsBefore.usesPerUnit, equals(100));
      expect(tipsBefore.totalAvailableUses, equals(800));

      final pendingOrder = labProv.pendingApprovalOrders.first;
      final reagent = labProv.reagents.firstWhere((r) => r.code == 'ALT-REAG');
      final reagentQtyBefore = reagent.availableQuantity;

      // Doctor confirms 2 uses of reagent + 5 uses of pipette tips
      final approvalRes = labProv.approveSampleOrder(
        pendingOrder.id,
        'د. طارق',
        'معتمد',
        confirmedMaterials: [
          {'kind': 'reagent', 'id': reagent.id, 'uses': 2},
          {'kind': 'consumable', 'id': tipsBefore.id, 'uses': 5},
        ],
      );
      expect(approvalRes, isNotNull);
      expect((approvalRes!['consumedCost'] as double), greaterThan(0));

      final reagentAfter = labProv.reagents.firstWhere((r) => r.id == reagent.id);
      expect(reagentAfter.availableQuantity, equals(reagentQtyBefore - 2));

      final tipsAfter = labProv.consumables.firstWhere((c) => c.id == tipsBefore.id);
      expect(tipsAfter.totalAvailableUses, equals(795));
      expect(tipsAfter.quantityOnHand, equals(8)); // Still 8 packs, open pack has 95 uses left
      expect(tipsAfter.currentUnitRemainingUses, equals(95));

      // 2. Lab-to-Main-Warehouse supply order -> dispatch -> receive into Lab
      final mwBefore = vetProv.getMainWarehouseAvailableQty('CBC Lyse (محلل CBC)', sku: 'CBC-LYSE');
      const labOrderId = 'LAB-SUP-TEST-1';
      vetProv.addSupplyOrder(
        labOrderId,
        'المختبر البيطري المركزي',
        'حفر الباطن',
        '0593347161',
        [
          {'name': 'CBC Lyse (محلل CBC)', 'sku': 'CBC-LYSE', 'qty': 2, 'unit': 'عبوة'},
          {'name': 'أنابيب عادية 10 مل', 'sku': 'TUBE-PLAIN-10ML', 'qty': 10, 'unit': 'أنبوبة'},
        ],
        department: 'lab',
      );

      final err = vetProv.dispatchSupplyOrder(labOrderId);
      expect(err, isNull);
      expect(vetProv.getMainWarehouseAvailableQty('CBC Lyse (محلل CBC)', sku: 'CBC-LYSE'), equals(mwBefore - 2));

      final cost = vetProv.calculateSupplyOrderCost(labOrderId);
      accProv.recordWarehouseTransferEntry(
        referenceId: labOrderId,
        summary: 'إمداد المختبر',
        totalCost: cost,
        createdBy: 'أمين المخزن',
        targetCostCenterId: 'CC-23',
        targetCostCenterName: 'المختبر البيطري LIS Hub',
      );
      expect(accProv.isTrialBalanceBalanced, isTrue);

      final lyseBefore = labProv.availableReagentUses('CBC-LYSE');
      final plainBefore = labProv.consumables.firstWhere((c) => c.code == 'TUBE-PLAIN-10ML').quantityOnHand;
      final receipt = vetProv.confirmSupplyOrderReceipt(labOrderId,
          receiveLabItems: (items) => labProv.receiveLabSupplyOrder(items, orderId: labOrderId));
      expect(receipt, isNotNull);
      expect(receipt!['department'], equals('lab'));


      final lyseAfter = labProv.availableReagentUses('CBC-LYSE');
      final plainAfter = labProv.consumables.firstWhere((c) => c.code == 'TUBE-PLAIN-10ML').quantityOnHand;
      expect(lyseAfter, greaterThan(lyseBefore));
      expect(plainAfter, equals(plainBefore + 10));

      // 3. Low-stock alerts across Lab, Pharmacy, and Main Warehouse
      expect(labProv.totalSupplyAlertCount, greaterThan(0));
      expect(vetProv.lowStockMainWarehouseItems.isNotEmpty, isTrue);
    });

    test('End-to-end Lab consumables & reagents consumption per test, pack deduction, Lab-only warehouse supply, and doctor receipt confirmation', () {
      // 1. Seeded pharmacy supply orders must NOT pollute lab supply orders
      expect(vetProv.labSupplyOrders, isEmpty);

      // 2. Per-test consumption defined on LabTestDefinition (e.g. CBC) suggests both reagents & consumables
      final pendingCbc = labProv.pendingApprovalOrders.firstWhere(
        (o) => o.testCategory.toUpperCase().contains('CBC'),
      );
      final suggested = labProv.suggestMaterialsForOrder(pendingCbc);
      expect(suggested.any((m) => m['code'] == 'CBC-LYSE'), isTrue);
      expect(suggested.any((m) => m['code'] == 'TUBE-EDTA-3ML'), isTrue);
      expect(suggested.any((m) => m['code'] == 'PIPETTE-TIPS-1000'), isTrue);

      final lyseBefore = labProv.reagents.firstWhere((r) => r.code == 'CBC-LYSE');
      final lyseRemaining = lyseBefore.availableQuantity;
      expect(lyseBefore.packsOnHand, equals(1));
      final tipsBefore = labProv.consumables.firstWhere((c) => c.code == 'PIPETTE-TIPS-1000');
      expect(tipsBefore.quantityOnHand, equals(8)); // 8 packs x 100 = 800 uses

      // 3. Deduct remaining CBC-LYSE uses + 120 tips uses (opens next pack cleanly!)
      final approveRes = labProv.approveSampleOrder(
        pendingCbc.id,
        'د. طارق الحكيم',
        'اعتماد مع نفاد محلول CBC-LYSE وخصم عبوات التيبس',
        confirmedMaterials: [
          {'kind': 'reagent', 'id': lyseBefore.id, 'uses': lyseRemaining},
          {'kind': 'consumable', 'id': tipsBefore.id, 'uses': 120},
        ],
      );
      expect(approveRes?['depletedItems'], contains(lyseBefore.name));

      final lyseDepleted = labProv.reagents.firstWhere((r) => r.code == 'CBC-LYSE');
      expect(lyseDepleted.isOutOfStock, isTrue);
      expect(lyseDepleted.packsOnHand, equals(0));

      final tipsAfter = labProv.consumables.firstWhere((c) => c.code == 'PIPETTE-TIPS-1000');
      expect(tipsAfter.totalAvailableUses, equals(680));
      expect(tipsAfter.quantityOnHand, equals(7)); // 8 -> 7 packs
      expect(tipsAfter.currentUnitRemainingUses, equals(80));

      // 4. Build pack-based Lab supply request for depleted/low materials (only reagents & consumables)
      final requestItems = labProv.buildLabSupplyRequestItems();
      final lyseReq = requestItems.firstWhere((i) => i['sku'] == 'CBC-LYSE');
      expect(lyseReq['qty'], equals(lyseDepleted.suggestedSupplyPacks));
      expect(lyseReq['unit'], equals('عبوة'));
      expect(requestItems.any((i) => i['sku'] == 'ALT-REAG'), isFalse); // healthy stock not needlessly ordered

      // Ensure ALL lab catalog items can be dispatched cleanly from Main Warehouse without missing SKU errors
      final extraItems = [
        lyseReq,
        {'name': 'ALT Reagent (كاشف إنزيم ALT)', 'sku': 'ALT-REAG', 'qty': 1, 'unit': 'عبوة'},
        {'name': 'أنابيب جيل فاصل 5 مل', 'sku': 'TUBE-GEL-5ML', 'qty': 10, 'unit': 'أنبوبة'},
        {'name': 'أكواب VetScan (Rotor)', 'sku': 'CUVETTE-VETSCAN', 'qty': 5, 'unit': 'كأس'},
      ];
      final supId = 'LAB-E2E-1';
      vetProv.addSupplyOrder(
        supId,
        'المختبر البيطري المركزي',
        'حفر الباطن',
        '0593347161',
        extraItems,
        department: 'lab',
      );
      expect(vetProv.pendingLabSupplyOrders.length, equals(1));

      // 5. Main Warehouse dispatches supply order & deducts mainQty
      final mwAltBefore = vetProv.getMainWarehouseAvailableQty('ALT Reagent', sku: 'ALT-REAG');
      final mwGelBefore = vetProv.getMainWarehouseAvailableQty('أنابيب جيل فاصل 5 مل', sku: 'TUBE-GEL-5ML');
      final dispatchErr = vetProv.dispatchSupplyOrder(supId);
      expect(dispatchErr, isNull);
      expect(vetProv.getMainWarehouseAvailableQty('ALT Reagent', sku: 'ALT-REAG'), equals(mwAltBefore - 1));
      expect(vetProv.getMainWarehouseAvailableQty('أنابيب جيل فاصل 5 مل', sku: 'TUBE-GEL-5ML'), equals(mwGelBefore - 10));
      expect(vetProv.dispatchedLabSupplyOrders.length, equals(1));

      // 6. Lab Doctor confirms receipt -> Lab stock & packs increase, receipt signature recorded
      var restocked = 0;
      final receipt = vetProv.confirmSupplyOrderReceipt(supId, receivedBy: 'د. طارق الحكيم',
          receiveLabItems: (items) => restocked = labProv.receiveLabSupplyOrder(items, orderId: supId));
      expect(receipt, isNotNull);
      expect(receipt?['receivedBy'], equals('د. طارق الحكيم'));
      expect(vetProv.dispatchedLabSupplyOrders, isEmpty);


      expect(restocked, equals(4));

      final lyseRestocked = labProv.reagents.firstWhere((r) => r.code == 'CBC-LYSE' && r.availableQuantity > 0);
      expect(lyseRestocked.isOutOfStock, isFalse);
      expect(lyseRestocked.packsOnHand, equals(lyseReq['qty']));
      expect(lyseRestocked.availableQuantity, equals((lyseReq['qty'] as int) * lyseRestocked.safeUsesPerUnit));
    });

    test('Official Al-Mabadi PDF design across Lab templates, Tax Invoice, and ERP Reports', () {
      void assertOfficialFrame(String html) {
        expect(html, contains('مختبر المبادئ البيطري'));
        expect(html, contains('AL-MABADI VETERINARY LAB'));
        expect(html, contains('25/05/754411/360'));
        expect(html, contains('9001:2015'));
        expect(html, contains('class="sadu-strip"'));
        expect(html, contains('class="watermark"'));
        expect(html, contains('class="dir-lbl"'));
        expect(html, contains('055 802 8254'));
        expect(html, contains('<svg'));
      }

      // 1. Verify all 5 Lab report formats from official PDFs
      const basePatient = VetPatientInfo(
        animalName: 'رعد',
        species: 'إبل',
        breed: 'مجاهيم',
        age: '4 سنوات',
        gender: 'ذكر',
        weight: '420 كجم',
        region: 'حفر الباطن',
      );
      final cases = <Map<String, dynamic>>[
        {
          'tmpl': 'general_panel',
          'cat': 'الفحص الشامل',
          'banner': 'General Analysis Report',
          'results': [
            TestResultParameter(
              code: 'WBC',
              nameAr: 'كرات الدم البيضاء',
              nameEn: 'WBC',
              value: 20.5,
              unit: '10^9/L',
              minRef: 5.0,
              maxRef: 16.0,
              groupName: 'Hematology',
            ),
            TestResultParameter(
              code: 'AST',
              nameAr: 'إنزيم الكبد AST',
              nameEn: 'AST',
              value: 95.0,
              unit: 'U/L',
              minRef: 60.0,
              maxRef: 120.0,
              groupName: 'Liver - الكبد',
            ),
          ],
          'sd': null,
        },
        {
          'tmpl': 'brucella_elisa',
          'cat': 'فحص المالطية',
          'banner': 'Brucella Test Report',
          'results': const <TestResultParameter>[],
          'sd': {
            'samples': [
              {'sampleNo': '101', 'result': 'سليم', 'animalId': 'A-1', 'rate': '0.05'},
              {'sampleNo': '102', 'result': 'مصاب', 'animalId': 'A-2', 'rate': '1.85'},
            ],
          },
        },
        {
          'tmpl': 'semen',
          'cat': 'السائل المنوي',
          'banner': 'Semen Analysis',
          'results': const <TestResultParameter>[],
          'sd': {
            'sections': [
              {
                'title': 'الفحص العياني',
                'rows': [
                  {'label': 'الحجم', 'value': '5.5 مل'},
                ],
              },
            ],
          },
        },
        {
          'tmpl': 'culture',
          'cat': 'التزريع البكتيري',
          'banner': 'تقرير التزريع البكتيري',
          'results': const <TestResultParameter>[],
          'sd': {
            'sample': 'Swab',
            'organismA': 'E. coli',
            'resultType': 'Aerobic',
            'colonyCount': '>10,000 Bacterial/mL',
            'sensitive': ['Enrofloxacin'],
            'moderate': ['Amoxicillin'],
            'resistant': ['Oxytetracycline'],
          },
        },
        {
          'tmpl': 'urine',
          'cat': 'تحليل البول',
          'banner': 'Urine Examination',
          'results': [
            TestResultParameter(
              code: 'COLOR',
              nameAr: 'اللون',
              nameEn: 'Color',
              value: 0,
              unit: '-',
              minRef: 0,
              maxRef: 0,
              groupName: 'PHYSICAL EXAMINATION',
              textResult: 'Amber',
              statusLabel: 'سليمة',
            ),
          ],
          'sd': null,
        },
      ];

      for (final c in cases) {
        final tmpl = c['tmpl'] as String;
        final inv = LabInvoiceLink(
          invoiceId: 'INV-$tmpl',
          customerName: 'فهد المطيري',
          customerPhone: '0551234567',
          date: DateTime(2026, 8, 25),
          totalAmount: 250.0,
          region: 'حفر الباطن',
          labOrders: [
            LabSampleOrder(
              id: 'ORD-$tmpl',
              barcode: 'BC-$tmpl',
              invoiceId: 'INV-$tmpl',
              patientName: 'رعد',
              speciesOrType: 'إبل',
              doctorName: 'د. أحمد',
              testCategory: c['cat'] as String,
              deviceName: 'VetLab Analyzer',
              orderDate: DateTime(2026, 8, 25),
              status: SampleStatus.approved,
              results: c['results'] as List<TestResultParameter>,
              patientInfo: basePatient,
              reportTemplateType: tmpl,
              structuredData: c['sd'] as Map<String, dynamic>?,
            ),
          ],
        );
        final html = LabExportService.buildInvoiceHtml(inv);
        assertOfficialFrame(html);
        expect(html, contains('Lab Director'));
        expect(html, contains(c['banner'] as String));
      }

      // 2. Verify Simplified Tax Invoice HTML
      final taxHtml = LabExportService.buildTaxInvoiceHtml({
        'id': 'TAX-2026-999',
        'date': '2026-08-25',
        'clientName': 'خالد العنزي',
        'phone': '0500001122',
        'subtotal': 200.0,
        'discount': 0.0,
        'taxAmount': 30.0,
        'grandTotal': 230.0,
        'items': [
          {'name': 'كشف وخدمات مخبرية', 'qty': 1, 'unitPrice': 200.0, 'total': 200.0},
        ],
      });
      assertOfficialFrame(taxHtml);
      expect(taxHtml, contains('المسؤول المالي / أمين الصندوق'));
      expect(taxHtml, contains('فاتورة ضريبية مبسطة'));
      expect(taxHtml, contains('TAX-2026-999'));
      expect(taxHtml, contains('230.00'));

      // 3. Verify Generic ERP Official Document HTML
      final reportHtml = LabExportService.buildOfficialDocumentHtml(
        docTitle: 'ميزان المراجعة',
        bannerTitle: 'ميزان المراجعة بالأرصدة - Trial Balance',
        docNumber: 'FIN-TB-01',
        qrData: 'ALMABADI|FIN-TB-01',
        rightColumnPairs: const [MapEntry('الإدارة', 'المالية')],
        leftColumnPairs: const [MapEntry('الرقم', 'FIN-TB-01')],
        sections: const [
          OfficialDocumentSection(
            title: 'الأرصدة',
            headers: ['الحساب', 'مدين', 'دائن'],
            rows: [
              ['1101 الصندوق', '1500.00', '0.00'],
            ],
          ),
        ],
        summaryRows: const [MapEntry('الإجمالي', '1500.00 ر.س')],
      );
      assertOfficialFrame(reportHtml);
      expect(reportHtml, contains('المدير المالي / المعتمد'));
      expect(reportHtml, contains('FIN-TB-01'));
      expect(reportHtml, contains('1101 الصندوق'));
    });

    test('Herd & All-Client-Animals billing, pharmacy stock deduction, and lab consumable scaling', () {
      // 1. Shared clients list & total animals calculation (single animals + herd)
      final herdClient = vetProv.clientsList.firstWhere((c) => c['id'] == 'CL-1003');
      expect(vetProv.totalAnimalsCountForClient(herdClient), equals(40));

      // 2. Direct herd invoice & Tax Invoice HTML metadata
      const herdHeads = 12;
      final invId = vetProv.createDirectInvoice(
        clientName: herdClient['name'].toString(),
        phone: herdClient['phone'].toString(),
        animalName: 'قطيع أغنام حري',
        species: 'خراف',
        serviceType: 'كشف وتطعيم قطيع',
        items: [
          {'name': 'كشف وتطعيم الرأس', 'qty': herdHeads, 'unitPrice': 50.0, 'total': 600.0},
        ],
        animalScope: 'herd',
        headCount: herdHeads,
      );
      final createdInv = vetProv.invoicesList.firstWhere((i) => i['id'] == invId);
      expect(createdInv['animalScope'], equals('herd'));
      expect(createdInv['headCount'], equals(herdHeads));
      expect(createdInv['scopeLabel'], equals('قطيع (12 رأس)'));

      final taxHtml = LabExportService.buildTaxInvoiceHtml(createdInv);
      expect(taxHtml, contains('قطيع (12 رأس)'));
      expect(taxHtml, contains('12 رأس'));

      // 3. Pharmacy herd direct order & stock deduction scaled by herd size
      final medItem = vetProv.pharmacyInventoryList.firstWhere((e) => (e['availableQty'] as int) >= 20);
      final medName = medItem['name'].toString();
      final medSku = medItem['sku']?.toString();
      final beforeQty = vetProv.getPharmacyAvailableQty(medName, sku: medSku);
      const pharmHeads = 5;
      const perHeadDose = 2;
      const totalMedQty = pharmHeads * perHeadDose;

      final orderId = vetProv.addDirectPharmacyOrder(
        clientName: herdClient['name'].toString(),
        phone: herdClient['phone'].toString(),
        animalName: 'قطيع المزرعة',
        species: 'خراف',
        animalScope: 'herd',
        headCount: pharmHeads,
        medicines: [
          {
            'name': medName,
            'sku': medSku,
            'perHeadQty': perHeadDose,
            'qty': totalMedQty,
            'unitPrice': 40.0,
            'total': totalMedQty * 40.0,
          },
        ],
      );
      final order = vetProv.pharmacyOrdersList.firstWhere((o) => o['id'] == orderId);
      expect(order['headCount'], equals(pharmHeads));
      expect(order['scopeLabel'], equals('قطيع (5 رأس)'));

      final dispenseRes = vetProv.dispensePharmacyOrder(orderId);
      expect(dispenseRes['ok'], isTrue);
      expect(vetProv.getPharmacyAvailableQty(medName, sku: medSku), equals(beforeQty - totalMedQty));

      // 4. Lab herd order -> suggestMaterialsForOrder scales uses by headCount -> approve deducts scaled stock
      final simResults = labProv.buildSimulatedResultsForDevice(LabDeviceType.cpc);
      expect(simResults.length, greaterThanOrEqualTo(4));

      const labHeads = 6;
      final labOrder = LabSampleOrder(
        id: 'LAB-HERD-1',
        barcode: 'SMP-HERD-001',
        invoiceId: invId,
        patientName: 'قطيع أغنام ($labHeads رأس)',
        speciesOrType: 'خراف',
        doctorName: 'د. أحمد',
        testCategory: 'صورة دم كاملة CBC',
        deviceName: 'Mindray BC-5000 Vet',
        orderDate: DateTime(2026, 9, 1),
        status: SampleStatus.pendingApproval,
        results: simResults,
        testPrice: labHeads * 120.0,
        patientInfo: const VetPatientInfo(
          animalName: 'قطيع أغنام',
          species: 'خراف',
          breed: 'حري',
          age: '$labHeads رأس',
          gender: 'مختلط / قطيع',
          weight: '-',
          animalScope: 'herd',
          headCount: labHeads,
        ),
      );
      labProv.addOrder(
        labOrder,
        customerName: herdClient['name'].toString(),
        customerPhone: herdClient['phone'].toString(),
      );

      final suggested = labProv.suggestMaterialsForOrder(labOrder);
      final reagentEntry = suggested.firstWhere((m) => m['kind'] == 'reagent');
      final tipsEntry = suggested.firstWhere((m) => m['code'] == 'PIPETTE-TIPS-1000');
      expect(reagentEntry['uses'], equals(labHeads));
      expect(tipsEntry['uses'], equals(2 * labHeads));

      final reagentBefore = labProv.reagents.firstWhere((r) => r.id == reagentEntry['id']).availableQuantity;
      final tipsBefore = labProv.consumables.firstWhere((c) => c.code == 'PIPETTE-TIPS-1000').totalAvailableUses;

      labProv.approveSampleOrder(
        'LAB-HERD-1',
        'د. طارق الحكيم',
        'تم فحص القطيع بالكامل',
        confirmedMaterials: suggested,
      );

      final reagentAfter = labProv.reagents.firstWhere((r) => r.id == reagentEntry['id']).availableQuantity;
      final tipsAfter = labProv.consumables.firstWhere((c) => c.code == 'PIPETTE-TIPS-1000').totalAvailableUses;
      expect(reagentAfter, equals(reagentBefore - labHeads));
      expect(tipsAfter, equals(tipsBefore - (2 * labHeads)));

      final labInv = labProv.invoices.firstWhere((i) => i.invoiceId == invId);
      final labHtml = LabExportService.buildInvoiceHtml(labInv);
      expect(labHtml, contains('قطيع (6 رأس)'));
      expect(labHtml, contains('6 رأس'));
    });

    test('End-to-End Reception -> Clinic -> Lab -> Pharmacy -> Accounting invoice journey', () {
      // 1. Reception creates reservation and performs check-in -> single central invoice
      const resId = 909;
      final herdClient = vetProv.clientsList.firstWhere((c) => c['id'] == 'CL-1003');
      final invId = vetProv.createDirectInvoice(
        clientName: herdClient['name'].toString(),
        phone: herdClient['phone'].toString(),
        animalName: 'قطيع إبل (4 رؤوس)',
        species: 'إبل',
        serviceType: 'خدمة العيادة + خدمة المختبر + خدمة الصيدلية',
        items: [
          {'name': 'كشف استقبال أولي (4 رؤوس)', 'qty': 4, 'unitPrice': 150.0, 'total': 600.0},
        ],
        animalScope: 'herd',
        headCount: 4,
      );
      accProv.recordInvoiceCreationEntry(
        invoiceId: invId,
        clientName: herdClient['name'].toString(),
        serviceType: 'حجز استقبال',
        netSubtotal: 600.0,
        vatAmount: 90.0,
        createdBy: 'موظف الاستقبال',
      );
      vetProv.addReservationVisit({
        'id': resId,
        'customerName': herdClient['name'].toString(),
        'phone': herdClient['phone'].toString(),
        'status': 'معلق',
        'services': ['خدمة العيادة', 'خدمة المختبر', 'خدمة الصيدلية'],
        'animal': 'قطيع إبل (4 رؤوس)',
        'animalCount': 4,
        'selectionMode': 'herd',
        'linkedInvoiceId': invId,
      });
      vetProv.updateReservationCheckIn(
        reservationId: resId,
        services: ['خدمة العيادة', 'خدمة المختبر', 'خدمة الصيدلية'],
        linkedInvoiceId: invId,
      );

      // Before clinic/lab/pharmacy completion: snapshot tracks active/pending stages
      final initialInv = vetProv.findInvoiceById(invId)!;
      final midSnap = InvoiceJourneySnapshot.fromProviders(
        invoice: initialInv,
        vetProv: vetProv,
        labProv: labProv,
        accProv: accProv,
      );
      expect(midSnap.stages.firstWhere((s) => s.key == 'reception').state, equals(JourneyStageState.done));
      expect(midSnap.stages.firstWhere((s) => s.key == 'clinic').state, equals(JourneyStageState.active));
      expect(midSnap.stages.firstWhere((s) => s.key == 'lab').state, equals(JourneyStageState.pending));
      expect(midSnap.stages.firstWhere((s) => s.key == 'pharmacy').state, equals(JourneyStageState.pending));
      expect(midSnap.stages.firstWhere((s) => s.key == 'billing').state, equals(JourneyStageState.pending));

      // 2. Clinic appends clinical diagnosis + procedure to the SAME invoice
      final addedClinic = vetProv.appendInvoiceItems(
        invId,
        [
          {'name': 'تشخيص سريري بالعيادة', 'qty': 1, 'unitPrice': 100.0, 'total': 100.0},
        ],
        note: 'تشخيص العيادة',
      );
      expect(addedClinic['addedSubtotal'], equals(100.0));
      accProv.recordInvoiceCreationEntry(
        invoiceId: invId,
        clientName: herdClient['name'].toString(),
        serviceType: 'كشف العيادة',
        netSubtotal: 100.0,
        vatAmount: 15.0,
        createdBy: 'طبيب العيادة',
      );
      vetProv.recordVisitClinicalUpdate(
        visitId: resId,
        linkedInvoiceId: invId,
        diagnosesCount: 1,
        labTestsCount: 1,
        pharmacyCount: 1,
        latestDiagnosis: 'اشتباه طفيليات دم',
      );

      // 3. Lab order created on the SAME invoiceId and approved by doctor
      final simResults = labProv.buildSimulatedResultsForDevice(LabDeviceType.cpc);
      final labOrder = LabSampleOrder(
        id: 'LAB-E2E-909',
        barcode: 'SMP-E2E-909',
        invoiceId: invId,
        patientName: 'قطيع إبل (4 رؤوس)',
        speciesOrType: 'إبل',
        doctorName: 'طبيب العيادة',
        testCategory: 'صورة دم كاملة CBC',
        deviceName: 'Mindray BC-5000 Vet',
        orderDate: DateTime(2026, 9, 2),
        status: SampleStatus.pendingApproval,
        results: simResults,
        testPrice: 400.0,
        patientInfo: const VetPatientInfo(
          animalName: 'قطيع إبل',
          species: 'إبل',
          breed: 'مجاهيم',
          age: '4 رؤوس',
          gender: 'قطيع',
          weight: '-',
          animalScope: 'herd',
          headCount: 4,
        ),
      );
      labProv.addOrder(
        labOrder,
        customerName: herdClient['name'].toString(),
        customerPhone: herdClient['phone'].toString(),
      );
      labProv.approveSampleOrder(
        'LAB-E2E-909',
        'د. طارق الحكيم',
        'اعتماد النتائج النهائي',
      );

      // 4. Pharmacy prescription attached to the SAME existingInvoiceId & dispensed
      final medItem = vetProv.pharmacyInventoryList.firstWhere((e) => (e['availableQty'] as int) >= 10);
      final pharmOrderId = vetProv.addPharmacyOrderFromVisit(
        bookingNo: '$resId',
        clientName: herdClient['name'].toString(),
        phone: herdClient['phone'].toString(),
        animalName: 'قطيع إبل (4 رؤوس)',
        species: 'إبل',
        breed: 'مجاهيم',
        diagnosis: 'اشتباه طفيليات دم',
        existingInvoiceId: invId,
        animalScope: 'herd',
        headCount: 4,
        medicines: [
          {
            'id': 1,
            'name': medItem['name'].toString(),
            'sku': medItem['sku']?.toString(),
            'perHeadQty': 1,
            'qty': 4,
            'unitPrice': 50.0,
            'total': 200.0,
          },
        ],
      );
      // Verify it reused existingInvoiceId instead of creating a duplicate invoice
      final sameClientInvoices = vetProv.invoicesList.where((i) => i['id'] == invId).toList();
      expect(sameClientInvoices.length, equals(1));
      final updatedInv = sameClientInvoices.first;
      // Net subtotal = 600 (reception) + 100 (clinic) + 200 (pharmacy) = 900; grandTotal = 1035
      expect((updatedInv['subtotal'] as num).toDouble(), closeTo(900.0, 0.01));
      expect((updatedInv['grandTotal'] as num).toDouble(), closeTo(1035.0, 0.01));

      final pharmRes = vetProv.dispensePharmacyOrder(pharmOrderId);
      expect(pharmRes['ok'], isTrue);

      // 5. Cashier collects full payment + Accounting posts collection entry
      final grandTotal = (updatedInv['grandTotal'] as num).toDouble();
      vetProv.collectInvoicePayment(invId, grandTotal, 'مدى / شبكة');
      accProv.recordInvoicePaymentEntry(
        invoiceId: invId,
        clientName: herdClient['name'].toString(),
        amount: grandTotal,
        paymentMethod: 'مدى / شبكة',
        createdBy: 'أمين الصندوق',
      );

      // 6. Final InvoiceJourneySnapshot verifies all 5 stages DONE and Trial Balance balanced!
      final finalSnap = InvoiceJourneySnapshot.fromProviders(
        invoice: vetProv.findInvoiceById(invId)!,
        vetProv: vetProv,
        labProv: labProv,
        accProv: accProv,
      );
      expect(finalSnap.reservation?['id'], equals(resId));
      expect(finalSnap.labOrders.length, equals(1));
      expect(finalSnap.pharmacyOrders.length, equals(1));
      expect(finalSnap.accountingEntries.length, greaterThanOrEqualTo(2));
      for (final stage in finalSnap.stages) {
        expect(stage.state, equals(JourneyStageState.done), reason: 'Stage ${stage.key} should be done');
      }
      expect(accProv.isTrialBalanceBalanced, isTrue);
    });

    test('100-head herd per-head individual samples (100 barcodes) under 1 consolidated invoice & batch device/approval automation', () {
      const herdSize = 100;
      const perHeadPrice = 80.0;
      final client = vetProv.clientsList.first;

      // 1. Reception creates 1 consolidated invoice for 100-head herd + placeholder order
      final invId = vetProv.createDirectInvoice(
        clientName: client['name'].toString(),
        phone: client['phone'].toString(),
        animalName: 'قطيع أغنام (100 رأس)',
        species: 'الأغنام والماعز',
        serviceType: 'تحاليل وفحوصات مخبرية (استقبال مختبر)',
        items: [
          {'name': 'صورة دم كاملة (100 رأس)', 'qty': herdSize, 'unitPrice': perHeadPrice, 'total': herdSize * perHeadPrice},
        ],
        animalScope: 'herd',
        headCount: herdSize,
      );
      labProv.addOrder(
        LabSampleOrder(
          id: 'LAB-PLACEHOLDER-100',
          barcode: 'SMP-PLACEHOLDER-100',
          invoiceId: invId,
          patientName: 'قطيع أغنام (100 رأس)',
          speciesOrType: 'الأغنام والماعز',
          doctorName: 'د. الاستقبال',
          testCategory: 'تحاليل الحجز اليومي (LIS)',
          deviceName: 'Mindray BC-5000 Vet',
          orderDate: DateTime(2026, 9, 12),
          status: SampleStatus.pendingDevice,
          results: const [],
          testPrice: herdSize * perHeadPrice,
          patientInfo: const VetPatientInfo(
            animalName: 'قطيع أغنام',
            species: 'الأغنام والماعز',
            breed: 'حري',
            age: '100 رأس',
            gender: 'مختلط / قطيع',
            weight: '-',
            animalScope: 'herd',
            headCount: herdSize,
          ),
        ),
        customerName: client['name'].toString(),
        customerPhone: client['phone'].toString(),
      );

      // 2. Lab Reception replaces placeholder and generates all 100 individual samples (001..100) linked to same invId
      final removed = labProv.replacePlaceholderOrderForInvoice(invId);
      expect(removed, equals(1));

      final batch100 = List<LabSampleOrder>.generate(herdSize, (i) {
        final no = (i + 1).toString().padLeft(3, '0');
        return LabSampleOrder(
          id: 'LAB-100-$no',
          barcode: 'SMP-2026-100-$no',
          invoiceId: invId,
          patientName: 'قطيع أغنام #$no',
          speciesOrType: 'الأغنام والماعز',
          doctorName: 'استقبال مختبر المبادئ',
          testCategory: 'صورة دم كاملة CBC',
          deviceName: 'Mindray BC-5000 Vet',
          orderDate: DateTime(2026, 9, 12),
          status: SampleStatus.pendingDevice,
          results: const [],
          testPrice: perHeadPrice,
          patientInfo: VetPatientInfo(
            animalName: 'قطيع أغنام #$no',
            species: 'الأغنام والماعز',
            breed: 'حري',
            age: '2 سنة',
            gender: 'أنثى',
            weight: '40',
            chipNumber: no,
            region: 'حفر الباطن',
            animalScope: 'single',
            headCount: 1,
          ),
        );
      });
      labProv.addHerdBatchOrders(
        batch100,
        customerName: client['name'].toString(),
        customerPhone: client['phone'].toString(),
        region: 'حفر الباطن',
        sourceMode: 'استقبال مختبر',
      );

      // 3. Batch device stream & batch approval in 1 click each
      final simulatedCount = labProv.simulateDeviceBatchForInvoice(invId);
      expect(simulatedCount, equals(100));
      expect(labProv.approveInvoiceBatch(invId, 'د. طارق الحكيم', 'تجربة'), isNull);
      expect(labProv.invoices.firstWhere((invoice) => invoice.invoiceId == invId).canReleaseResults, isFalse);
      for (final order in labProv.orders.where((order) => order.invoiceId == invId)) {
        labProv.saveRecordedResults(order.id, [TestResultParameter(
          code: 'WBC', nameAr: 'WBC', nameEn: 'WBC', value: 8.0,
          unit: '10^9/L', minRef: 0, maxRef: 0,
        )]);
      }

      final batchRes = labProv.approveInvoiceBatch(
        invId,
        'د. طارق الحكيم',
        'اعتماد 100 رأس على الفاتورة المجمّعة',
      );
      expect(batchRes?['approvedCount'], equals(100));
      expect(batchRes?['totalHeads'], equals(100));

      // 4. Consolidated LabInvoiceLink sums all 100 samples under 1 invoice (8000 SAR)
      final matchingLabInvoices = labProv.invoices.where((i) => i.invoiceId == invId).toList();
      expect(matchingLabInvoices.length, equals(1));
      final groupedInv = matchingLabInvoices.first;
      expect(groupedInv.labOrders.length, equals(100));
      expect(groupedInv.totalHeadCount, equals(100));
      expect(groupedInv.scopeLabel, equals('قطيع (100 رأس)'));
      expect(groupedInv.totalAmount, equals(8000.0));
      expect(groupedInv.allApproved, isTrue);

      // 5. Export HTML includes unified batch summary table for all 100 barcodes under one report
      final html = LabExportService.buildInvoiceHtml(groupedInv);
      expect(html, contains('100 عينة'));
      expect(html, contains('SMP-2026-100-001'));
      expect(html, contains('SMP-2026-100-100'));
    });

    test('Pooled herd order (10 heads) expands per-animal rows (#01..#10) in both buildInvoiceHtml and buildOrderHtml', () {
      final pooledOrder = LabSampleOrder(
        id: 'LAB-POOLED-10',
        barcode: 'SMP-POOLED-10',
        invoiceId: 'INV-POOLED-10',
        patientName: 'قطيع أغنام نعيمي (10 رأس)',
        speciesOrType: 'الأغنام والماعز',
        doctorName: 'د. طارق الحكيم',
        testCategory: 'اختبار البروسيلا - Brucella',
        deviceName: 'ELISA Reader',
        orderDate: DateTime(2026, 9, 15),
        status: SampleStatus.approved,
        approvedBy: 'د. طارق الحكيم',
        testPrice: 500.0,
        results: [
          TestResultParameter(
            code: 'BRU',
            nameAr: 'البروسيلا',
            nameEn: 'Brucella Ab',
            value: 0.0,
            unit: 'S/P',
            minRef: 0,
            maxRef: 1,
            textResult: '(- VE) سلبية',
            statusLabel: 'سليمة',
          ),
        ],
        patientInfo: const VetPatientInfo(
          animalName: 'قطيع أغنام نعيمي',
          species: 'الأغنام والماعز',
          breed: 'نعيمي',
          age: '10 رأس',
          gender: 'مختلط / قطيع',
          weight: '-',
          region: 'حفر الباطن',
          animalScope: 'herd',
          headCount: 10,
        ),
      );

      final invLink = LabInvoiceLink(
        invoiceId: 'INV-POOLED-10',
        customerName: 'فهد العتيبي',
        customerPhone: '0551122334',
        date: DateTime(2026, 9, 15),
        totalAmount: 500.0,
        labOrders: [pooledOrder],
      );

      final orderRows = LabExportService.buildHerdAnimalRowsFromOrders([pooledOrder]);
      expect(orderRows.length, equals(10));
      expect(orderRows.first.animalLabel, contains('#01'));
      expect(orderRows.last.animalLabel, contains('#10'));

      final invoiceHtml = LabExportService.buildInvoiceHtml(invLink);
      expect(invoiceHtml, contains('تفاصيل ونتائج كل حيوان في القطيع'));
      expect(invoiceHtml, contains('SMP-POOLED-10-01'));
      expect(invoiceHtml, contains('SMP-POOLED-10-10'));

      final enhanced = LabSampleOrderEnhanced(
        id: 'LAB-POOLED-10',
        accessionNumber: 'ACCR-POOLED-10',
        barcode: 'SMP-POOLED-10',
        invoiceId: 'INV-POOLED-10',
        patientName: 'قطيع أغنام نعيمي (10 رأس)',
        species: 'الأغنام والماعز',
        doctorName: 'د. طارق الحكيم',
        requestingClinic: 'عيادة المبادئ',
        testCategory: 'اختبار البروسيلا - Brucella',
        testCodes: const ['BRU'],
        orderDate: DateTime(2026, 9, 15),
        status: SampleCollectionStatus.verified,
        results: pooledOrder.results,
        metadata: const {'headCount': 10, 'animalScope': 'herd'},
      );

      final enhancedRows = LabExportService.buildHerdAnimalRowsFromEnhanced(enhanced);
      expect(enhancedRows.length, equals(10));

      final orderHtml = LabExportService.buildOrderHtml(enhanced, template: ReportTemplate.standard);
      expect(orderHtml, contains('تفاصيل ونتائج كل حيوان في القطيع (10 رأس)'));
      expect(orderHtml, contains('#01'));
      expect(orderHtml, contains('#10'));
    });

    test('80-head herd multi-test matrix (CBC + Chemistry + Brucella), Reception invoice sync, and stage pending alerts', () {
      const herdSize = 80;
      final client = vetProv.clientsList.first;

      // 1. Reception books combined services (Clinic + Lab + Pharmacy) for an 80-head horse herd
      final invId = vetProv.createDirectInvoice(
        clientName: client['name'].toString(),
        phone: client['phone'].toString(),
        animalName: 'قطيع خيل عربي (عدد 80 رأس)',
        species: 'خيل',
        serviceType: 'خدمة العيادة + خدمة المختبر + خدمة الصيدلية',
        items: [
          {'name': 'كشف واستشارة عيادة بيطرية (80 رأس)', 'qty': 80, 'unitPrice': 50.0, 'total': 4000.0},
          {'name': 'خدمات المختبر (80 رأس)', 'qty': 80, 'unitPrice': 100.0, 'total': 8000.0, 'isLabItem': true},
        ],
        animalScope: 'herd',
        headCount: herdSize,
      );

      final resId = 777;
      vetProv.addReservationVisit({
        'id': resId,
        'customerName': client['name'].toString(),
        'phone': client['phone'].toString(),
        'status': 'لم يتم الحضور',
        'services': ['خدمة العيادة', 'خدمة المختبر', 'خدمة الصيدلية'],
        'animal': 'قطيع خيل عربي (عدد 80 رأس)',
        'animalCount': herdSize,
        'selectionMode': 'herd',
        'linkedInvoiceId': invId,
      });

      // Before any work is completed: alerts cover Reception, Clinic, Lab, Pharmacy, and Billing
      final snap0 = InvoiceJourneySnapshot.fromProviders(
        invoice: vetProv.findInvoiceById(invId)!,
        vetProv: vetProv,
        labProv: labProv,
        accProv: accProv,
      );
      expect(snap0.pendingAlerts.map((a) => a.stageKey), containsAll(['reception', 'clinic', 'lab', 'pharmacy', 'billing']));

      // 2. Reception checks in + Clinic completes examination + Pharmacy receives pending prescription
      vetProv.updateReservationCheckIn(
        reservationId: resId,
        services: ['خدمة العيادة', 'خدمة المختبر', 'خدمة الصيدلية'],
        linkedInvoiceId: invId,
      );
      vetProv.recordVisitClinicalUpdate(
        visitId: resId,
        linkedInvoiceId: invId,
        diagnosesCount: 1,
        latestDiagnosis: 'فحص قطيع شامل 80 رأس',
      );

      final med = vetProv.pharmacyInventoryList.firstWhere((e) => (e['availableQty'] as int) >= 5);
      final pharmOrderId = vetProv.addPharmacyOrderFromVisit(
        bookingNo: '$resId',
        clientName: client['name'].toString(),
        phone: client['phone'].toString(),
        animalName: 'قطيع خيل عربي (عدد 80 رأس)',
        species: 'خيل',
        breed: 'عربي',
        diagnosis: 'فحص قطيع شامل 80 رأس',
        existingInvoiceId: invId,
        animalScope: 'herd',
        headCount: herdSize,
        medicines: [
          {'id': 1, 'name': med['name'].toString(), 'sku': med['sku']?.toString(), 'qty': 2, 'unitPrice': 100.0, 'total': 200.0},
        ],
      );

      // 3. Register TWO pooled lab tests (CBC + Brucella) for the SAME 80-head herd under invId
      final cbcOrder = LabSampleOrder(
        id: 'LAB-80-CBC',
        barcode: 'SMP-80-CBC',
        invoiceId: invId,
        patientName: 'قطيع خيل عربي (عدد 80 رأس)',
        speciesOrType: 'خيل',
        doctorName: 'د. طارق الحكيم',
        testCategory: 'صورة دم كاملة CBC',
        deviceName: 'Mindray BC-5000 Vet',
        orderDate: DateTime(2026, 9, 20),
        status: SampleStatus.pendingApproval,
        testPrice: 12000.0, // adjusted by doctor
        results: [
          TestResultParameter(code: 'WBC', nameAr: 'كريات الدم البيضاء', nameEn: 'WBC', value: 14.8, unit: '10^9/L', minRef: 4, maxRef: 10),
          TestResultParameter(code: 'RBC', nameAr: 'كريات الدم الحمراء', nameEn: 'RBC', value: 6.2, unit: '10^12/L', minRef: 5.5, maxRef: 10),
        ],
        patientInfo: const VetPatientInfo(
          animalName: 'قطيع خيل عربي',
          species: 'خيل',
          breed: 'عربي',
          age: '80 رأس',
          gender: 'قطيع',
          weight: '-',
          animalScope: 'herd',
          headCount: herdSize,
        ),
      );
      final bruOrder = LabSampleOrder(
        id: 'LAB-80-BRU',
        barcode: 'SMP-80-BRU',
        invoiceId: invId,
        patientName: 'قطيع خيل عربي (عدد 80 رأس)',
        speciesOrType: 'خيل',
        doctorName: 'د. طارق الحكيم',
        testCategory: 'اختبار البروسيلا (ELISA)',
        deviceName: 'HumaReader ELISA',
        orderDate: DateTime(2026, 9, 20),
        status: SampleStatus.pendingApproval,
        testPrice: 6000.0,
        results: [
          TestResultParameter(code: 'BRU', nameAr: 'البروسيلا', nameEn: 'Brucella Ab', value: 0, unit: 'S/P', minRef: 0, maxRef: 1, textResult: '(- VE) سلبية', statusLabel: 'سليمة'),
        ],
        patientInfo: const VetPatientInfo(
          animalName: 'قطيع خيل عربي',
          species: 'خيل',
          breed: 'عربي',
          age: '80 رأس',
          gender: 'قطيع',
          weight: '-',
          animalScope: 'herd',
          headCount: herdSize,
        ),
      );
      labProv.addHerdBatchOrders([cbcOrder, bruOrder], customerName: client['name'].toString(), customerPhone: client['phone'].toString());

      // Approve both with per-head customization on #05 for Brucella
      final bruHeads = labProv.buildDefaultPerHeadSamples(bruOrder);
      bruHeads[4]['result'] = 'مصاب (Positive)';
      bruHeads[4]['isAbnormal'] = true;
      labProv.approveSampleOrder(cbcOrder.id, 'د. طارق الحكيم', 'اعتماد CBC لـ 80 رأس');
      labProv.approveSampleOrder(bruOrder.id, 'د. طارق الحكيم', 'اعتماد البروسيلا لـ 80 رأس', perHeadSamples: bruHeads);

      // Sync lab orders into central Reception invoice
      final syncedOrders = labProv.orders.where((o) => o.invoiceId == invId).toList();
      final syncRes = vetProv.syncLabOrdersIntoInvoice(invId, syncedOrders);
      expect(syncRes['changed'], isTrue);

      final updatedInv = vetProv.findInvoiceById(invId)!;
      // Subtotal = 4000 (clinic) + 200 (pharmacy) + 12000 (CBC 80) + 6000 (Brucella 80) = 22200
      expect((updatedInv['subtotal'] as num).toDouble(), closeTo(22200.0, 0.01));
      expect((updatedInv['grandTotal'] as num).toDouble(), closeTo(25530.0, 0.01));

      // Verify Per-Animal × Per-Test Matrix produces 80 rows and EACH row has BOTH tests!
      final matrix = LabExportService.buildHerdAnimalMatrix(syncedOrders);
      expect(matrix.length, equals(80));
      for (final row in matrix) {
        expect(row.tests.length, equals(2));
      }
      expect(matrix[4].isAbnormal, isTrue);

      final labHtml = LabExportService.buildInvoiceHtml(
        LabInvoiceLink(
          invoiceId: invId,
          customerName: client['name'].toString(),
          customerPhone: client['phone'].toString(),
          date: DateTime(2026, 9, 20),
          totalAmount: 18000.0,
          labOrders: syncedOrders,
        ),
      );
      expect(labHtml, contains('#01'));
      expect(labHtml, contains('#80'));
      expect(labHtml, contains('صورة دم كاملة CBC'));
      expect(labHtml, contains('اختبار البروسيلا (ELISA)'));

      final taxHtml = LabExportService.buildTaxInvoiceHtml(updatedInv, linkedLabOrders: syncedOrders);
      expect(taxHtml, contains('80 رأس × 2 تحليل'));
      expect(taxHtml, contains('مصاب (Positive)'));

      // Verify alerts now ONLY report Pharmacy (not dispensed) and Billing (unpaid) — Clinic & Lab cleared!
      final snapMid = InvoiceJourneySnapshot.fromProviders(
        invoice: updatedInv,
        vetProv: vetProv,
        labProv: labProv,
        accProv: accProv,
      );
      expect(snapMid.pendingAlerts.map((a) => a.stageKey), containsAll(['pharmacy', 'billing']));
      expect(snapMid.pendingAlerts.map((a) => a.stageKey), isNot(contains('clinic')));
      expect(snapMid.pendingAlerts.map((a) => a.stageKey), isNot(contains('lab')));

      // Complete Pharmacy dispense + Full payment -> 0 pending alerts!
      vetProv.dispensePharmacyOrder(pharmOrderId);
      vetProv.collectInvoicePayment(invId, (updatedInv['grandTotal'] as num).toDouble(), 'كاش');
      final snapDone = InvoiceJourneySnapshot.fromProviders(
        invoice: vetProv.findInvoiceById(invId)!,
        vetProv: vetProv,
        labProv: labProv,
        accProv: accProv,
      );
      expect(snapDone.pendingAlerts, isEmpty);
    });

    test('Open reservation has 0 initial price; clinic operation updates same invoice and supports multi-day deferred payment', () {
      final vetProv = VeterinaryProvider();
      final labProv = LabProvider();
      final accProv = AccountingProvider();

      final client = vetProv.clientsList.first;
      final invId = vetProv.createDirectInvoice(
        clientName: client['name'].toString(),
        phone: client['phone'].toString(),
        animalName: 'قطيع أغنام (10 رأس)',
        species: 'أغنام',
        headCount: 10,
        animalScope: 'herd',
        serviceType: 'خدمة العيادة البيطرية + العمليات والولادة البيطرية',
        items: const [],
      );

      final openInv = vetProv.findInvoiceById(invId)!;
      expect((openInv['subtotal'] as num).toDouble(), equals(0.0));
      expect((openInv['grandTotal'] as num).toDouble(), equals(0.0));
      expect(openInv['workflowStatus'], equals('قيد الخدمة'));

      final openSnap = InvoiceJourneySnapshot.fromProviders(
        invoice: openInv,
        vetProv: vetProv,
        labProv: labProv,
        accProv: accProv,
      );
      expect(openSnap.pendingAlerts.map((a) => a.stageKey), isNot(contains('billing')));

      final opId = vetProv.recordClinicOperation(
        existingInvoiceId: invId,
        clientName: client['name'].toString(),
        phone: client['phone'].toString(),
        animalName: 'قطيع أغنام (10 رأس)',
        species: 'أغنام',
        operationName: 'ولادة قيصرية',
        status: 'تمت العملية',
        headCount: 10,
        unitPrice: 500.0,
        totalPrice: 5000.0,
        animalScope: 'herd',
        deferPaymentToOtherDays: true,
        paymentDueDate: '2026-12-25',
        doctorName: 'د. سارة محمد',
      );
      expect(opId, isNotEmpty);

      final updatedInv = vetProv.findInvoiceById(invId)!;
      expect((updatedInv['subtotal'] as num).toDouble(), equals(5000.0));
      expect((updatedInv['grandTotal'] as num).toDouble(), equals(5750.0));
      expect(updatedInv['workflowStatus'], equals('جاهزة للتحصيل'));
      expect(updatedInv['deferredPaymentAllowed'], isTrue);
      expect(updatedInv['paymentDueDate'], equals('2026-12-25'));
      expect(updatedInv['paymentStatus'], equals('آجل / سداد لاحق'));
      expect(
        List<String>.from(updatedInv['completedActions'] as List),
        contains('تمت عملية: ولادة قيصرية (10 رأس)'),
      );

      // Day 1 partial payment
      vetProv.collectInvoicePayment(invId, 2000.0, 'تحويل بنكي');
      final afterDay1 = vetProv.findInvoiceById(invId)!;
      expect((afterDay1['paidAmount'] as num).toDouble(), equals(2000.0));
      expect((afterDay1['remainingAmount'] as num).toDouble(), equals(3750.0));
      expect(afterDay1['paymentStatus'], equals('مدفوعة جزئياً'));

      // Another day remaining payment
      vetProv.collectInvoicePayment(invId, 3750.0, 'كاش');
      final afterDay2 = vetProv.findInvoiceById(invId)!;
      expect((afterDay2['paidAmount'] as num).toDouble(), equals(5750.0));
      expect((afterDay2['remainingAmount'] as num).toDouble(), equals(0.0));
      expect(afterDay2['paymentStatus'], equals('مدفوعة'));
    });

    test('Arabian horse herd (10 heads) resolves horse species and excludes dog defaults', () {
      final profile = VeterinaryProvider.resolveVisitPatientProfile({
        'id': 1005,
        'customerName': 'hanafy',
        'phone': '01159353515',
        'animal': 'قطيع خيل عربي (عدد 10 رأس)',
        'animalCount': 10,
        'selectionMode': 'herd',
      }, vetProv: vetProv);

      expect(profile['species'], equals('خيل عربي'));
      expect(profile['isHerd'], isTrue);
      expect(profile['headCount'], equals(10));
      expect(profile['gender'], equals('مختلط / قطيع'));
      expect(profile['breed'], equals('عربي أصيل'));
      expect(profile['species'], isNot(equals('كلب')));
      expect(profile['breed'], isNot(equals('كلب بولدوغ')));

      // Even if a legacy/stale record passed 'كلب' while animal says Arabian horse herd, resolver heals it
      final healed = VeterinaryProvider.resolveVisitPatientProfile({
        'id': 1006,
        'customerName': 'hanafy',
        'animal': 'قطيع خيل عربي (عدد 10 رأس)',
        'species': 'كلب',
        'animalCount': 10,
      }, vetProv: vetProv);
      expect(healed['species'], equals('خيل عربي'));
    });

    test('Supplier barcode intake -> warehouse transfer -> multi-drug mixture & prescription -> scanner verification dispense -> stock deduction & balanced GL', () {
      const barcodeA = '6281009990011';
      const barcodeB = '6281009990028';

      // 1. Direct supplier delivery enrolled with full medicine details & barcodes
      final intakeSummary = vetProv.receiveDirectSupplierShipmentWithBarcodes(
        supplierName: 'شركة المبادئ للأدوية البيطرية',
        paymentTerms: 'آجل (ذمم دائنة)',
        items: [
          {
            'name': 'فلونكسين خيل 50 مل',
            'barcode': barcodeA,
            'sku': 'FLX-EQ-50',
            'activeIngredients': 'فلونكسين ميجلومين 50 ملغ/مل',
            'category': 'مسكنات ومضادات التهاب للخيل',
            'unit': 'زجاجة',
            'unitDosage': '50 مل',
            'receivedQty': 40,
            'purchaseCost': 75.0,
            'sellingPrice': 110.0,
            'batchNo': 'BATCH-FLX-01',
            'expiryDate': '2028-10-01',
          },
          {
            'name': 'أوكسي تتراسيكلين 20%',
            'barcode': barcodeB,
            'sku': 'OXY-VET-20',
            'activeIngredients': 'أوكسي تتراسيكلين طويل المفعول',
            'category': 'مضادات حيوية بيطرية',
            'unit': 'فيال 100 مل',
            'unitDosage': '100 مل',
            'receivedQty': 30,
            'purchaseCost': 50.0,
            'sellingPrice': 80.0,
            'batchNo': 'BATCH-OXY-02',
            'expiryDate': '2028-11-15',
          },
        ],
      );
      expect(intakeSummary['ok'], isTrue);
      expect(intakeSummary['enrolledCount'], equals(2));

      accProv.recordPurchaseShipmentEntry(
        requisitionId: intakeSummary['requisitionId'].toString(),
        supplierName: 'شركة المبادئ للأدوية البيطرية',
        subtotalCost: (intakeSummary['totalCost'] as num).toDouble(),
        createdBy: 'Warehouse Keeper',
      );

      // Lookup by barcode verifies complete treatment enrollment across modules
      final lookupA = vetProv.findMedicineByBarcode(barcodeA);
      expect(lookupA, isNotNull);
      expect(lookupA!['name'], equals('فلونكسين خيل 50 مل'));
      expect(lookupA['activeIngredients'], equals('فلونكسين ميجلومين 50 ملغ/مل'));
      expect(lookupA['warehouseQty'], equals(40));

      // 2. Transfer both medicines from Main Warehouse to Pharmacy Inventory keeping barcodes & batches
      final idxA = vetProv.mainWarehouseInventoryList.indexWhere((e) => e['barcode'] == barcodeA);
      final idxB = vetProv.mainWarehouseInventoryList.indexWhere((e) => e['barcode'] == barcodeB);
      expect(idxA, isNonNegative);
      expect(idxB, isNonNegative);

      final transferCostA = vetProv.transferStockToPharmacy(idxA, 25);
      final transferCostB = vetProv.transferStockToPharmacy(idxB, 20);
      expect(transferCostA, equals(25 * 75.0));
      expect(transferCostB, equals(20 * 50.0));

      accProv.recordWarehouseTransferEntry(
        referenceId: 'TRF-EQ-001',
        summary: 'تحويل أدوية الخيل بالباركود للصيدلية',
        totalCost: transferCostA + transferCostB,
        createdBy: 'Pharmacist',
      );

      expect(vetProv.getPharmacyAvailableQty('فلونكسين خيل 50 مل', barcode: barcodeA), equals(25));
      expect(vetProv.getPharmacyAvailableQty('أوكسي تتراسيكلين 20%', barcode: barcodeB), equals(20));

      // 3. Prescribe multi-medicine prescription + multi-medicine therapeutic mixture on same herd invoice
      final invId = vetProv.createDirectInvoice(
        clientName: 'hanafy',
        phone: '01159353515',
        animalName: 'قطيع خيل عربي (عدد 10 رأس)',
        species: 'خيل عربي',
        headCount: 10,
        animalScope: 'herd',
        serviceType: 'كشف + وصفة + خلطة علاجية',
        items: const [],
      );

      final orderId = vetProv.addPharmacyOrderFromVisit(
        bookingNo: '1005',
        clientName: 'hanafy',
        phone: '01159353515',
        animalName: 'قطيع خيل عربي (عدد 10 رأس)',
        species: 'خيل عربي',
        breed: 'عربي أصيل',
        diagnosis: 'علاج جماعي لـ 10 رؤوس خيل عربي',
        existingInvoiceId: invId,
        mergeWithPendingOrder: true,
        animalScope: 'herd',
        headCount: 10,
        medicines: [
          {'name': 'فلونكسين خيل 50 مل', 'barcode': barcodeA, 'sku': 'FLX-EQ-50', 'qty': 10, 'unitPrice': 110.0, 'total': 1100.0},
          {'name': 'أوكسي تتراسيكلين 20%', 'barcode': barcodeB, 'sku': 'OXY-VET-20', 'qty': 5, 'unitPrice': 80.0, 'total': 400.0},
        ],
      );

      // Add a therapeutic mixture bundle onto the same pending visit pharmacy order
      final mergedOrderId = vetProv.addPharmacyOrderFromVisit(
        bookingNo: '1005',
        clientName: 'hanafy',
        phone: '01159353515',
        animalName: 'قطيع خيل عربي (عدد 10 رأس)',
        species: 'خيل عربي',
        breed: 'عربي أصيل',
        diagnosis: 'خلطة مقوية ومسكنة',
        existingInvoiceId: invId,
        mergeWithPendingOrder: true,
        animalScope: 'herd',
        headCount: 10,
        medicines: [
          {
            'name': 'بانادول',
            'barcode': '6281001000011',
            'qty': 10,
            'unitPrice': 170.0,
            'total': 1700.0,
            'isMixture': true,
            'mixtureName': 'خلطة خفض الحرارة',
          },
          {
            'name': 'ايبروفين',
            'barcode': '6281001000035',
            'qty': 5,
            'unitPrice': 60.0,
            'total': 300.0,
            'isMixture': true,
            'mixtureName': 'خلطة خفض الحرارة',
          },
        ],
      );
      expect(mergedOrderId, equals(orderId));

      final panadolBefore = vetProv.getPharmacyAvailableQty('بانادول', barcode: '6281001000011');
      final ibuprofenBefore = vetProv.getPharmacyAvailableQty('ايبروفين', barcode: '6281001000035');

      // 4. Register dedicated connected scanner with strict scan-on-dispense
      final customScannerId = vetProv.addBarcodeScanner(
        name: 'Datalogic QuickScan QD2500',
        department: 'pharmacy',
        connectionType: 'USB HID (لوحة مفاتيح)',
        portOrAddress: 'USB-HID-02',
        isDefault: true,
        requireScanOnDispense: true,
      );

      // Disconnected scanner blocks scan
      vetProv.toggleScannerConnection(customScannerId);
      final disconnectedScan = vetProv.scanMedicineForPharmacyOrder(orderId, barcodeA, scannerId: customScannerId);
      expect(disconnectedScan['ok'], isFalse);

      // Reconnect & verify strict enforcement blocks dispense before barcode scans
      vetProv.toggleScannerConnection(customScannerId);
      final prematureDispense = vetProv.dispensePharmacyOrder(orderId, requireBarcodeVerification: true, scannerId: customScannerId);
      expect(prematureDispense['ok'], isFalse);

      // Wrong barcode returns mismatch error & logs mismatch
      final wrongScan = vetProv.scanMedicineForPharmacyOrder(orderId, '9999999999999', scannerId: customScannerId);
      expect(wrongScan['ok'], isFalse);

      // Scan all 4 component medicines with their exact barcodes
      expect(vetProv.scanMedicineForPharmacyOrder(orderId, barcodeA, qty: 10, scannerId: customScannerId)['ok'], isTrue);
      expect(vetProv.scanMedicineForPharmacyOrder(orderId, barcodeB, qty: 5, scannerId: customScannerId)['ok'], isTrue);
      expect(vetProv.scanMedicineForPharmacyOrder(orderId, '6281001000011', qty: 10, scannerId: customScannerId)['ok'], isTrue);
      final finalScan = vetProv.scanMedicineForPharmacyOrder(orderId, '6281001000035', qty: 5, scannerId: customScannerId);
      expect(finalScan['ok'], isTrue);
      expect(finalScan['allVerified'], isTrue);

      // 5. Dispense order & verify EVERY drug in both prescription and mixture deducted accurately
      final dispenseRes = vetProv.dispensePharmacyOrder(orderId, requireBarcodeVerification: true, scannerId: customScannerId);
      expect(dispenseRes['ok'], isTrue);
      expect(vetProv.getPharmacyAvailableQty('فلونكسين خيل 50 مل', barcode: barcodeA), equals(15));
      expect(vetProv.getPharmacyAvailableQty('أوكسي تتراسيكلين 20%', barcode: barcodeB), equals(15));
      expect(vetProv.getPharmacyAvailableQty('بانادول', barcode: '6281001000011'), equals(panadolBefore - 10));
      expect(vetProv.getPharmacyAvailableQty('ايبروفين', barcode: '6281001000035'), equals(ibuprofenBefore - 5));

      accProv.recordPharmacySaleEntry(
        orderId: orderId,
        clientName: 'hanafy',
        totalInclusiveOrNet: (dispenseRes['totalSales'] as num).toDouble(),
        includesVat: false,
        cogsAmount: (dispenseRes['totalCogs'] as num).toDouble(),
        paymentMethod: 'كاش',
        isPaid: true,
        createdBy: 'Pharmacist',
      );
      expect(accProv.dynamicBalanceSheet['isBalanced'], isTrue);
      final double postedDebits = accProv.journalEntries
          .where((e) => e.status == EntryStatus.posted)
          .fold<double>(0.0, (s, e) => s + e.totalDebit);
      final double postedCredits = accProv.journalEntries
          .where((e) => e.status == EntryStatus.posted)
          .fold<double>(0.0, (s, e) => s + e.totalCredit);
      expect(postedDebits.toStringAsFixed(2), equals(postedCredits.toStringAsFixed(2)));

      // 6. Cancel restores all component stocks
      final cancelRes = vetProv.cancelPharmacyOrder(orderId);
      expect(cancelRes['ok'], isTrue);
      expect(cancelRes['restoredUnits'], equals(30));
      expect(vetProv.getPharmacyAvailableQty('فلونكسين خيل 50 مل', barcode: barcodeA), equals(25));
      expect(vetProv.getPharmacyAvailableQty('بانادول', barcode: '6281001000011'), equals(panadolBefore));
    });
  });
}
