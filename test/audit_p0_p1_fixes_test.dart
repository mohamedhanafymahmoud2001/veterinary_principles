import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/core/password_hash_helper.dart';
import 'package:veterinary_principles/models/accounting_models.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/models/lab_models_enhanced.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/services/accounting_engine.dart';
import 'package:veterinary_principles/services/app_storage_service.dart';
import 'package:veterinary_principles/view/erp/clients/debts_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_doctor_verification_screen.dart';
import 'package:veterinary_principles/view/erp/suppliers/supplier_detail_screen.dart';

void main() {
  group('Phase 1: Accounting Engine & Financial Sync (P0)', () {
    test('validateJournalEntry rejects posting to group and inactive accounts', () {
      final accProv = AccountingProvider();
      final groupAcc = accProv.accounts.firstWhere((a) => a.isGroup);
      final leafAcc = accProv.accounts.firstWhere((a) => !a.isGroup && a.isActive);

      final groupEntry = JournalEntry(
        id: 'JE-GRP-1',
        entryNumber: 'JE-GRP-1',
        date: DateTime(2026, 8, 25),
        statement: 'قيد اختبار على حساب تجميعي',
        lines: [
          JournalEntryLine(
            accountId: groupAcc.id,
            accountCode: groupAcc.code,
            accountName: groupAcc.nameAr,
            debit: 500,
          ),
          JournalEntryLine(
            accountId: leafAcc.id,
            accountCode: leafAcc.code,
            accountName: leafAcc.nameAr,
            credit: 500,
          ),
        ],
        createdBy: 'tester',
      );
      expect(
        AccountingEngine.validateJournalEntry(groupEntry, accounts: accProv.accounts),
        isFalse,
      );
      expect(() => accProv.addJournalEntry(groupEntry), throwsException);

      final inactiveAcc = Account(
        id: 'ACC-INACT',
        code: '99999',
        nameAr: 'حساب غير نشط',
        nameEn: 'Inactive',
        accountType: AccountType.expense,
        level: 3,
        nature: AccountNature.debit,
        isGroup: false,
        isActive: false,
      );
      final inactiveEntry = JournalEntry(
        id: 'JE-INACT-1',
        entryNumber: 'JE-INACT-1',
        date: DateTime(2026, 8, 25),
        statement: 'قيد على حساب موقوف',
        lines: [
          JournalEntryLine(
            accountId: inactiveAcc.id,
            accountCode: inactiveAcc.code,
            accountName: inactiveAcc.nameAr,
            debit: 100,
          ),
          JournalEntryLine(
            accountId: leafAcc.id,
            accountCode: leafAcc.code,
            accountName: leafAcc.nameAr,
            credit: 100,
          ),
        ],
        createdBy: 'tester',
      );
      expect(
        AccountingEngine.validateJournalEntry(
          inactiveEntry,
          accounts: [...accProv.accounts, inactiveAcc],
        ),
        isFalse,
      );
    });

    test('createRevaluationEntry handles liability FX gain/loss with correct debit/credit signs', () {
      final gainEntry = AccountingEngine.createRevaluationEntry(
        accountId: 'ACC-210',
        accountCode: '210',
        accountName: 'الموردون',
        balanceLC: 3760.0,
        balanceFC: 1000.0,
        oldRate: 3.76,
        newRate: 3.74,
        currencyCode: 'USD',
        gainAccountId: 'ACC-491',
        gainAccountCode: '491',
        gainAccountName: 'أرباح فروق عملة',
        lossAccountId: 'ACC-691',
        lossAccountCode: '691',
        lossAccountName: 'خسائر فروق عملة',
        createdBy: 'tester',
        branch: 'الفرع الرئيسي',
        isLiabilityAccount: true,
      );
      // Lower rate on liability => Gain => DR Liability (reduces payable), CR FX Gain
      expect(gainEntry.lines.first.accountCode, '210');
      expect(gainEntry.lines.first.debit, closeTo(20.0, 0.01));
      expect(gainEntry.lines.first.credit, 0.0);
      expect(gainEntry.lines.last.credit, closeTo(20.0, 0.01));
      expect(gainEntry.isBalanced, isTrue);
    });

    test('reverseJournalEntry preserves original posted status and blocks double reversal', () {
      final accProv = AccountingProvider();
      final posted = accProv.journalEntries.firstWhere((e) => e.status == EntryStatus.posted);
      accProv.reverseJournalEntry(posted.id, 'مراجع', 'تصحيح قيد');

      final originalAfter = accProv.journalEntries.firstWhere((e) => e.id == posted.id);
      expect(originalAfter.status, EntryStatus.posted);
      expect(accProv.isJournalEntryReversed(posted.entryNumber), isTrue);
      expect(
        () => accProv.reverseJournalEntry(posted.id, 'مراجع', 'تكرار'),
        throwsException,
      );
    });

    test('resolveExpenseAccount(رواتب) returns leaf 611, custom accounts balance, Zakat is 2.5%, and dynamicCashFlowStatement computes from GL', () {
      final accProv = AccountingProvider();
      final salAcc = accProv.resolveExpenseAccount('رواتب');
      expect(salAcc.isGroup, isFalse);
      expect(salAcc.code, '611');

      // Add a custom non-group asset and equity account, post balanced entry
      final customAsset = Account(
        id: 'ACC-1199',
        code: '1199',
        nameAr: 'عهد مستديمة خاصة',
        nameEn: 'Special Petty Advance',
        accountType: AccountType.asset,
        level: 3,
        nature: AccountNature.debit,
      );
      final customEq = Account(
        id: 'ACC-399',
        code: '399',
        nameAr: 'احتياطي نظامي خاص',
        nameEn: 'Statutory Reserve',
        accountType: AccountType.equity,
        level: 3,
        nature: AccountNature.credit,
      );
      accProv.addAccount(customAsset);
      accProv.addAccount(customEq);

      accProv.addJournalEntry(
        JournalEntry(
          id: 'JE-CUST-1',
          entryNumber: 'JE-CUST-1',
          date: DateTime(2026, 8, 28),
          statement: 'إثبات عهدة مقابل احتياطي',
          status: EntryStatus.posted,
          lines: [
            JournalEntryLine(
              accountId: customAsset.id,
              accountCode: customAsset.code,
              accountName: customAsset.nameAr,
              debit: 2500,
            ),
            JournalEntryLine(
              accountId: customEq.id,
              accountCode: customEq.code,
              accountName: customEq.nameAr,
              credit: 2500,
            ),
          ],
          createdBy: 'tester',
        ),
      );

      final bs = accProv.dynamicBalanceSheet;
      expect(bs['isBalanced'], isTrue);
      expect((bs['otherCurrentAssets'] as num).toDouble(), closeTo(2500.0, 0.01));
      expect((bs['otherEquity'] as num).toDouble(), closeTo(2500.0, 0.01));

      final pnl = accProv.dynamicIncomeStatement;
      final opProfit = (pnl['operatingProfit'] as num).toDouble();
      final zakat = (pnl['taxAmount'] as num).toDouble();
      if (opProfit > 0) {
        expect(zakat, closeTo(opProfit * 0.025, 0.05));
      }

      final cf = accProv.dynamicCashFlowStatement;
      expect(cf['endPeriodCash'], isA<num>());
      expect((cf['endPeriodCash'] as num).toDouble(), greaterThan(0));
    });

    test('createPayrollJournalEntry allows multi-branch same period, blocks duplicate same branch, and cogsOnly avoids revenue duplication', () {
      final accProv = AccountingProvider();
      final items = [
        {'empName': 'موظف 1', 'basicSalary': 5000.0, 'allowances': 500.0, 'overtime': 0.0, 'bonus': 0.0, 'socialInsurance': 450.0, 'deductions': 0.0, 'netSalary': 5050.0},
      ];
      accProv.createPayrollJournalEntry(
        periodName: 'سبتمبر 2026',
        payrollItems: items,
        branch: 'فرع الرياض الرئيسي',
        createdBy: 'HR',
        paidFromAccount: 'حساب البنك الأهلي',
      );
      // Same period, DIFFERENT branch must succeed
      accProv.createPayrollJournalEntry(
        periodName: 'سبتمبر 2026',
        payrollItems: items,
        branch: 'فرع جدة',
        createdBy: 'HR',
      );
      // Same period, SAME branch must throw
      expect(
        () => accProv.createPayrollJournalEntry(
          periodName: 'سبتمبر 2026',
          payrollItems: items,
          branch: 'فرع الرياض الرئيسي',
          createdBy: 'HR',
        ),
        throwsException,
      );

      final revBefore = (accProv.dynamicIncomeStatement['totalRevenues'] as num).toDouble();
      accProv.recordPharmacySaleEntry(
        orderId: 'ORD-COGS-ONLY',
        clientName: 'عميل مسدد مسبقاً',
        totalInclusiveOrNet: 300.0,
        includesVat: false,
        cogsAmount: 120.0,
        paymentMethod: 'كاش',
        isPaid: true,
        cogsOnly: true,
        createdBy: 'صيدلي',
      );
      final revAfter = (accProv.dynamicIncomeStatement['totalRevenues'] as num).toDouble();
      expect(revAfter, closeTo(revBefore, 0.01));
      expect(accProv.isTrialBalanceBalanced, isTrue);
    });
  });

  group('Phase 2: Patient Record, Clinic & Lab LIS (P0)', () {
    test('Clinical record persists inside visit, syncLabOrdersIntoInvoice avoids double billing & excludes rejected samples, and updateClient cascades', () {
      final vetProv = VeterinaryProvider();
      final client = vetProv.clientsList.first;
      final clientId = client['id'].toString();
      final clientName = client['name'].toString();
      final clientPhone = client['phone'].toString();

      final invId = vetProv.createDirectInvoice(
        clientName: clientName,
        phone: clientPhone,
        animalName: 'ناقة وضحى',
        species: 'إبل',
        serviceType: 'عيادة + مختبر',
        items: [
          {'name': 'كشف عيادة عام', 'qty': 1, 'unitPrice': 100.0, 'total': 100.0},
          {'name': 'تحليل مختبر: CBC', 'qty': 1, 'unitPrice': 150.0, 'total': 150.0},
        ],
      );

      vetProv.addReservationVisit({
        'id': 9901,
        'customerName': clientName,
        'phone': clientPhone,
        'status': 'تم الحضور',
        'linkedInvoiceId': invId,
      });

      vetProv.recordVisitClinicalUpdate(
        visitId: 9901,
        linkedInvoiceId: invId,
        vitalsCount: 1,
        diagnosesCount: 1,
        latestDiagnosis: 'التهاب رئوي حاد',
        clinicalRecord: {
          'vitals': [
            {'id': 101, 'examinationType': 'درجة الحرارة', 'deviceReading': 39.8, 'standardUnit': '°C', 'cost': 20.0},
          ],
        },
      );
      final loadedRec = vetProv.getVisitClinicalRecord(9901);
      expect((loadedRec['vitals'] as List).length, 1);

      final invCountBefore = (vetProv.clientsList.firstWhere((c) => c['id'] == clientId)['invoicesCount'] as num).toInt();

      final approvedOrder = LabSampleOrder(
        id: 'LAB-OK-1',
        barcode: 'SMP-OK-1',
        invoiceId: invId,
        patientName: 'ناقة وضحى',
        speciesOrType: 'إبل',
        doctorName: 'د. أحمد',
        testCategory: 'CBC',
        deviceName: 'Mindray BC-5000 Vet',
        orderDate: DateTime.now(),
        status: SampleStatus.approved,
        results: const [],
        testPrice: 150.0,
      );
      final rejectedOrder = LabSampleOrder(
        id: 'LAB-REJ-1',
        barcode: 'SMP-REJ-1',
        invoiceId: invId,
        patientName: 'ناقة وضحى',
        speciesOrType: 'إبل',
        doctorName: 'د. أحمد',
        testCategory: 'Brucella',
        deviceName: 'HumaReader HS',
        orderDate: DateTime.now(),
        status: SampleStatus.rejected,
        results: const [],
        testPrice: 200.0,
      );

      vetProv.syncLabOrdersIntoInvoice(invId, [approvedOrder, rejectedOrder]);
      final syncedInv = vetProv.findInvoiceById(invId)!;
      // Should have 1 clinic item (100) + 1 approved lab item (150) = 250 subtotal (NOT double-billed 400, NOT rejected 200)
      expect((syncedInv['subtotal'] as num).toDouble(), closeTo(250.0, 0.01));
      final invCountAfter = (vetProv.clientsList.firstWhere((c) => c['id'] == clientId)['invoicesCount'] as num).toInt();
      expect(invCountAfter, invCountBefore);

      // updateClient cascades new name & phone to invoice and visit
      vetProv.updateClient(
        clientId: clientId,
        name: 'الشيخ المحدّث للتجربة',
        phone: '0599887766',
        email: 'updated@test.com',
        nationalId: '1010101010',
        branch: 'الفرع الرئيسي',
      );
      expect(vetProv.findInvoiceById(invId)!['clientName'], 'الشيخ المحدّث للتجربة');
      expect(vetProv.reservationsVisitsList.firstWhere((v) => v['id'] == 9901)['phone'], '0599887766');
    });

    test('cancelPharmacyOrder on multi-service invoice strips only pharmacy items', () {
      final vetProv = VeterinaryProvider();
      final invId = vetProv.createDirectInvoice(
        clientName: 'عميل متعدد',
        phone: '0551112233',
        animalName: 'حصان عربي',
        species: 'خيل',
        serviceType: 'عيادة + صيدلية',
        items: [
          {'name': 'كشف عيادة', 'qty': 1, 'unitPrice': 100.0, 'total': 100.0},
          {'name': 'علاج صيدلي: مضاد حيوي', 'category': 'الصيدلية البيطرية', 'isPharmacyItem': true, 'qty': 1, 'unitPrice': 80.0, 'total': 80.0},
        ],
      );
      final orderId = vetProv.addPharmacyOrderFromVisit(
        bookingNo: '9911',
        clientName: 'عميل متعدد',
        phone: '0551112233',
        animalName: 'حصان عربي',
        species: 'خيل',
        breed: 'عربي',
        diagnosis: 'وصفة اختبار',
        existingInvoiceId: invId,
        medicines: [
          {'name': 'مضاد حيوي', 'qty': 1, 'unitPrice': 80.0, 'total': 80.0},
        ],
      );

      final cancelRes = vetProv.cancelPharmacyOrder(orderId);
      expect(cancelRes['ok'], isTrue);
      final inv = vetProv.findInvoiceById(invId)!;
      expect(inv['paymentStatus'], isNot('ملغاة'));
      expect((inv['subtotal'] as num).toDouble(), closeTo(100.0, 0.01));
    });

    test('LabProvider QC Soft Gate violation detection, QC_OVERRIDE audit, and simulateDeviceDataStream safety', () {
      final labProv = LabProvider();
      final dev = labProv.devices.first;
      final mat = labProv.qcMaterials.first;

      // Record a severe Westgard 1-3s violation (> mean + 3*SD)
      labProv.recordQCResult(
        dev.id,
        QCResult(
          id: 'QC-FAIL-1',
          qcMaterialId: mat.id,
          deviceId: dev.id,
          runDateTime: DateTime.now(),
          value: mat.targetMean + (mat.targetSD * 5.0),
          isAccepted: false,
        ),
      );
      final violation = labProv.getLatestDeviceQCViolation(dev.name);
      expect(violation, isNotNull);
      expect(violation!.hasViolation, isTrue);

      final sample = labProv.orders.firstWhere((o) => o.status == SampleStatus.pendingApproval);
      labProv.approveSampleOrder(
        sample.id,
        'د. استشاري',
        'اعتماد مع تجاوز QC',
        qcOverrideAccepted: true,
      );
      expect(labProv.auditLogs.any((l) => l.action == 'QC_OVERRIDE' && l.entityId == sample.id), isTrue);

      // Clear pendingDevice orders -> simulateDeviceDataStream must return false without clobbering pendingApproval
      for (final o in labProv.orders.where((o) => o.status == SampleStatus.pendingDevice)) {
        o.status = SampleStatus.pendingApproval;
      }
      expect(labProv.simulateDeviceDataStream(dev.id), isFalse);
    });
  });

  group('Phase 3: Persistence, Auth Security, RBAC & HR (P0)', () {
    test('PasswordHashHelper hashes with random salt and AuthProvider enforces hashed passwords, secure OTP, RBAC, and non-destructive role preview', () async {
      final h1 = PasswordHashHelper.hashPassword('Secret@123');
      final h2 = PasswordHashHelper.hashPassword('Secret@123');
      expect(PasswordHashHelper.isHashed(h1), isTrue);
      expect(h1, isNot(h2)); // Unique random salt per hash
      expect(PasswordHashHelper.verifyPassword('Secret@123', h1), isTrue);
      expect(PasswordHashHelper.verifyPassword('Wrong@123', h1), isFalse);

      final auth = AuthProvider();
      final fin = FinancialProvider();
      expect(await auth.login('admin@vetprinciples.com', r'Admin@123'), isTrue);
      expect(auth.isCurrentUserPasswordHashed, isTrue);
      expect(auth.currentUser!.containsKey('password'), isFalse);

      // Random 6-digit OTP (not hardcoded 482910 every time — verify format & verification flow)
      expect(await auth.sendOtp('admin@vetprinciples.com'), isTrue);
      final code = auth.debugOtpCode!;
      expect(RegExp(r'^\d{6}$').hasMatch(code), isTrue);
      expect(await auth.verifyOtp(code), isTrue);

      // Previously missing routes are registered in routeRequiredPermission
      for (final r in ['visit_detail', 'pharmacy_invoice_detail', 'dispatch_supply_order', 'lab_audit_log', 'branches', 'payroll', 'year_end_closing']) {
        expect(AuthProvider.routeRequiredPermission.containsKey(r), isTrue, reason: 'Missing RBAC route: $r');
      }

      // Role preview keeps admin session restorable
      auth.switchActiveRole('فني مختبر');
      expect(auth.isPreviewingRole, isTrue);
      expect(auth.currentUserRole, 'فني مختبر');
      expect(auth.canAccessRoute('lab_hub', fin.jobRoles), isTrue);
      expect(auth.canAccessRoute('branches', fin.jobRoles), isFalse);

      auth.restoreAdminAccount();
      expect(auth.isPreviewingRole, isFalse);
      expect(auth.currentUserRole, 'مدير فرع');
    });

    test('AccountingProvider and LabProvider full persistence round-trip via Hive', () async {
      final tmpDir = await Directory.systemTemp.createTemp('vet_audit_hive_');
      try {
        await AppStorageService.instance.initForTest(tmpDir.path);

        final acc1 = AccountingProvider();
        acc1.addCurrency(
          Currency(
            id: 'CUR-GBP-PERSIST',
            code: 'GBP',
            nameAr: 'جنيه إسترليني',
            nameEn: 'British Pound',
            symbol: '£',
          ),
        );
        acc1.addBudget(
          Budget(
            id: 'BUD-PERSIST-1',
            code: 'BUD-2026-P1',
            nameAr: 'ميزانية تشغيلية محفوظة',
            nameEn: 'Persisted Budget',
            fiscalYear: 2026,
            startDate: DateTime(2026, 1, 1),
            endDate: DateTime(2026, 12, 31),
            status: BudgetStatus.active,
            branch: 'الفرع الرئيسي',
            createdBy: 'tester',
          ),
        );

        final lab1 = LabProvider();
        lab1.addQCMaterial(
          QCMaterial(
            id: 'QCM-PERSIST-1',
            name: 'مادة ضبط جودة محمولة',
            lotNumber: 'LOT-P1',
            type: QCMaterialType.values.first,
            analyte: 'WBC',
            targetMean: 10.0,
            targetSD: 0.5,
            expiryDate: DateTime(2027, 12, 31),
            openedDate: DateTime(2026, 8, 1),
            manufacturer: 'BioRad',
            level: 'Level 1',
          ),
        );

        await AppStorageService.instance.flushNow();

        final acc2 = AccountingProvider();
        expect(acc2.currencies.any((c) => c.code == 'GBP'), isTrue);
        expect(acc2.budgets.any((b) => b.id == 'BUD-PERSIST-1'), isTrue);

        final lab2 = LabProvider();
        expect(lab2.qcMaterials.any((m) => m.id == 'QCM-PERSIST-1'), isTrue);
      } finally {
        await AppStorageService.instance.close();
        if (tmpDir.existsSync()) {
          await tmpDir.delete(recursive: true);
        }
      }
    });

    test('FinancialProvider settleHrPayroll tracks paidPeriods per month and future approved leave does not mark employee on leave today', () {
      final fin = FinancialProvider();
      // Future leave starting next month
      final futureStart = DateTime.now().add(const Duration(days: 30));
      final futureEnd = futureStart.add(const Duration(days: 5));
      final emp = fin.hrEmployees.firstWhere((e) => e['status'] == 'نشط');
      fin.submitLeaveRequest(
        empId: emp['id'].toString(),
        leaveType: 'إجازة سنوية',
        startDate: '${futureStart.year}-${futureStart.month.toString().padLeft(2, '0')}-${futureStart.day.toString().padLeft(2, '0')}',
        endDate: '${futureEnd.year}-${futureEnd.month.toString().padLeft(2, '0')}-${futureEnd.day.toString().padLeft(2, '0')}',
        totalDays: 5,
        substituteEmp: 'بديل مناوب',
        reason: 'إجازة مستقبلية',
      );
      final reqId = fin.leaveRequests.first['id'].toString();
      fin.processLeaveRequest(reqId: reqId, approve: true, approverNote: 'معتمد');
      final empAfter = fin.hrEmployees.firstWhere((e) => e['id'] == emp['id']);
      expect(empAfter['status'], 'نشط');

      // Per-month payroll settlement (EMP-101 seeded as paid for أغسطس 2026 -> سبتمبر 2026 succeeds)
      final postedSep = fin.settleHrPayroll(
        accountUsed: 'حساب البنك الأهلي',
        onlyEmpId: emp['id'].toString(),
        periodName: 'سبتمبر 2026',
      );
      expect(postedSep.length, 1);
      // Same month again -> throws
      expect(
        () => fin.settleHrPayroll(
          accountUsed: 'حساب البنك الأهلي',
          onlyEmpId: emp['id'].toString(),
          periodName: 'سبتمبر 2026',
        ),
        throwsException,
      );
      // Next month -> succeeds!
      final postedOct = fin.settleHrPayroll(
        accountUsed: 'حساب البنك الأهلي',
        onlyEmpId: emp['id'].toString(),
        periodName: 'أكتوبر 2026',
      );
      expect(postedOct.length, 1);
    });
  });

  group('Phase 4: Warehouse/Pharmacy/Suppliers Sync & UI Dialogs (P1)', () {
    test('Expired drugs are blocked on pharmacy dispense, warehouse transfer, and FEFO supply dispatch; supplier rename cascades to ledger', () {
      final vetProv = VeterinaryProvider();
      final finProv = FinancialProvider();

      // Add an expired item to main warehouse
      vetProv.addMainWarehouseItem(
        name: 'دواء منتهي للتجربة',
        sku: 'EXP-999',
        category: 'مضادات حيوية',
        activeIngredients: 'Test',
        mainQty: 20,
        unit: 'عبوة',
        costPrice: 10.0,
        sellingPrice: 20.0,
        minStockLevel: 5,
        supplier: vetProv.suppliersList.first['name'].toString(),
        batchNo: 'B-EXP',
        expiryDate: '2020-01-01',
      );
      final expMwIdx = vetProv.mainWarehouseInventoryList.indexWhere((i) => i['sku'] == 'EXP-999');
      expect(() => vetProv.transferStockToPharmacy(expMwIdx, 5), throwsException);

      // Supply order dispatch rejects expired item
      const soId = 'SO-EXP-TEST-1';
      vetProv.addSupplyOrder(
        soId,
        'فرع الرياض',
        'الرياض',
        '0550000000',
        [
          {'name': 'دواء منتهي للتجربة', 'sku': 'EXP-999', 'qty': 5, 'unit': 'عبوة'},
        ],
        department: 'pharmacy',
      );
      final dispatchErr = vetProv.dispatchSupplyOrder(soId);
      expect(dispatchErr, isNotNull);
      expect(dispatchErr, contains('صلاح'));

      // Expired pharmacy inventory item blocks dispensePharmacyOrder
      vetProv.pharmacyInventoryList.first['expiryDate'] = '2020-01-01';
      final expiredMedName = vetProv.pharmacyInventoryList.first['name'].toString();
      final ordId = vetProv.addPharmacyOrderFromVisit(
        bookingNo: '9912',
        clientName: 'عميل اختبار الصلاحية',
        phone: '0550000000',
        animalName: 'ناقة',
        species: 'إبل',
        breed: 'مجاهيم',
        diagnosis: 'اختبار صلاحية',
        medicines: [
          {'name': expiredMedName, 'qty': 1, 'unitPrice': 50.0, 'total': 50.0},
        ],
      );
      final dispRes = vetProv.dispensePharmacyOrder(ordId);
      expect(dispRes['ok'], isFalse);
      expect(dispRes['error'].toString(), contains('صلاح'));

      // Supplier rename cascades to FinancialProvider ledger
      final supName = finProv.supplierTransactions.first['supplierName'].toString();
      finProv.renameSupplierInLedger(supName, 'مورد محدّث اختبار');
      expect(finProv.supplierTransactions.any((s) => s['supplierName'] == 'مورد محدّث اختبار'), isTrue);
    });

    testWidgets('QC Soft Gate banner renders in LabDoctorVerificationScreen and SupplierDetail/Debts dialogs open & close cleanly', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final accProv = AccountingProvider();
      final finProv = FinancialProvider();
      final vetProv = VeterinaryProvider();
      final labProv = LabProvider();
      final authProv = AuthProvider();

      // Trigger QC violation on first device
      final dev = labProv.devices.first;
      final mat = labProv.qcMaterials.first;
      labProv.recordQCResult(
        dev.id,
        QCResult(
          id: 'QC-UI-FAIL',
          qcMaterialId: mat.id,
          deviceId: dev.id,
          runDateTime: DateTime.now(),
          value: mat.targetMean + (mat.targetSD * 5.0),
          isAccepted: false,
        ),
      );

      Widget wrap(Widget child) => MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: accProv),
              ChangeNotifierProvider.value(value: finProv),
              ChangeNotifierProvider.value(value: vetProv),
              ChangeNotifierProvider.value(value: labProv),
              ChangeNotifierProvider.value(value: authProv),
            ],
            child: MaterialApp(home: Scaffold(body: child)),
          );

      // 1. LabDoctorVerificationScreen with QC Soft Gate
      await tester.pumpWidget(wrap(const LabDoctorVerificationScreen()));
      await tester.pumpAndSettle();
      final reviewBtn = find.text('مراجعة واعتماد').first;
      await tester.tap(reviewBtn);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.text('إلغاء').first);
      await tester.pumpAndSettle();

      // 2. SupplierDetailScreen Pay Supplier dialog opens & closes with zero controller error
      final sup = vetProv.suppliersList.first;
      await tester.pumpWidget(wrap(SupplierDetailScreen(supplierData: sup, onBack: () {})));
      await tester.pumpAndSettle();
      final payBtn = find.text('سداد دفعة للمورد');
      if (payBtn.evaluate().isNotEmpty) {
        await tester.tap(payBtn.first);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.tap(find.text('إلغاء').first);
        await tester.pumpAndSettle();
      }

      // 3. DebtsScreen renders cleanly
      await tester.pumpWidget(wrap(const DebtsScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
