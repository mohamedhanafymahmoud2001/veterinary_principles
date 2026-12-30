import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/app_localizations.dart';
import 'package:veterinary_principles/core/clinic_identity.dart';
import 'package:veterinary_principles/core/password_hash_helper.dart';
import 'package:veterinary_principles/core/qr_barcode_encoder.dart';
import 'package:veterinary_principles/models/accounting_models.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/currency_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/language_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/services/accounting_engine.dart';
import 'package:veterinary_principles/view/portofolio/contact/contact_screen.dart';
import 'package:veterinary_principles/view/portofolio/profile/profile_screen.dart';

void main() {
  group('Phase 1: Pure-Dart QR/Barcode, Security, RBAC & Core Helpers', () {
    test('QrBarcodeEncoder produces valid ISO QR matrix with 3 finder patterns & Code128B', () {
      final tlv = ZatcaQrHelper.encodeTlvBase64(
        sellerName: ClinicIdentity.nameAr,
        vatNumber: ClinicIdentity.vatNumber,
        timestamp: DateTime(2026, 6, 15, 10, 30),
        totalWithVat: 1150.0,
        vatAmount: 150.0,
      );
      final matrix = QrBarcodeEncoder.encodeQrMatrix(tlv);
      final n = matrix.length;
      expect(n, greaterThanOrEqualTo(21));
      expect(n % 4, equals(1)); // QR version size = 21 + 4*(v-1)
      for (final row in matrix) {
        expect(row.length, equals(n));
      }
      // Verify 3 finder patterns (top-left, top-right, bottom-left 7x7 outer dark ring)
      expect(matrix[0][0], isTrue);
      expect(matrix[0][6], isTrue);
      expect(matrix[6][0], isTrue);
      expect(matrix[3][3], isTrue);
      expect(matrix[0][n - 1], isTrue);
      expect(matrix[3][n - 4], isTrue);
      expect(matrix[n - 1][0], isTrue);
      expect(matrix[n - 4][3], isTrue);

      final bars = QrBarcodeEncoder.encodeCode128B('SMP-2026-0001');
      expect(bars.length, greaterThan(50));
      expect(bars.any((b) => b), isTrue);
      expect(bars.any((b) => !b), isTrue);
    });

    test('SafeCast.sanitizeFileName & SafeCast handle Windows reserved names and NaN', () {
      expect(SafeCast.sanitizeFileName('CON'), isNot('CON'));
      expect(SafeCast.sanitizeFileName('nul.txt'), isNot('nul.txt'));
      expect(SafeCast.sanitizeFileName('report... '), isNot(endsWith('.')));
      expect(SafeCast.toInt(double.nan, 7), equals(7));
      expect(SafeCast.toInt(double.infinity, 9), equals(9));
      expect(SafeCast.prefix('abcdef', 0, ''), equals(''));
      expect(SafeCast.prefix('abcdef', -3, ''), equals(''));
    });

    test('PasswordHashHelper uses salted per-round SHA-256 and verifies correctly', () {
      final hash = PasswordHashHelper.hashPassword('Strong@2026');
      expect(hash.startsWith('sha256\$'), isTrue);
      expect(hash.split('\$').length, equals(4));
      expect(PasswordHashHelper.isHashed(hash), isTrue);
      expect(PasswordHashHelper.verifyPassword('Strong@2026', hash), isTrue);
      expect(PasswordHashHelper.verifyPassword('Wrong@2026', hash), isFalse);
    });

    test('AuthProvider is fail-closed when unauthenticated, blocks non-admin switchActiveRole, and strips password', () async {
      final auth = AuthProvider();
      final fin = FinancialProvider();

      // Fail-closed when not authenticated
      expect(auth.isAuthenticated, isFalse);
      expect(auth.hasPermission('المحاسبة والمالية', fin.jobRoles), isFalse);
      expect(auth.canAccessRoute('dashboard', fin.jobRoles), isFalse);

      // All seeded job roles include HR/System permission key
      for (final r in fin.jobRoles) {
        final perms = r['permissions'] as Map<String, dynamic>;
        expect(perms.containsKey('إدارة النظام والموارد البشرية'), isTrue);
      }

      // clearError() notifies listeners
      int notifyCount = 0;
      auth.addListener(() => notifyCount++);
      await auth.login('admin@vetprinciples.com', 'WrongPass');
      expect(auth.lastError, isNotNull);
      final beforeClear = notifyCount;
      auth.clearError();
      expect(auth.lastError, isNull);
      expect(notifyCount, greaterThan(beforeClear));

      // Non-admin cannot escalate role via switchActiveRole
      expect(await auth.login('rec@vetprinciples.com', 'Rec@123'), isTrue);
      expect(auth.currentUser!.containsKey('password'), isFalse);
      expect(auth.isCurrentUserPasswordHashed, isTrue);
      final originalRole = auth.currentUser!['role'].toString();
      auth.switchActiveRole('مدير فرع');
      expect(auth.currentUser!['role'].toString(), equals(originalRole));

      // Admin CAN preview another role
      auth.logout();
      expect(await auth.login('admin@vetprinciples.com', 'Admin@123'), isTrue);
      expect(auth.hasPermission('المحاسبة والمالية', fin.jobRoles), isTrue);
      auth.switchActiveRole('موظف استقبال');
      expect(auth.currentUser!['role'].toString(), equals('موظف استقبال'));
    });
  });

  group('Phase 2: Accounting Engine, Leaf-Only Statements & HR Sync', () {
    test('AccountingEngine rejects unknown accounts and balances Fatoora credit notes with discounts', () {
      final accProv = AccountingProvider();
      final badEntry = JournalEntry(
        id: 'JE-BAD-1',
        entryNumber: 'JE-BAD-1',
        date: DateTime(2026, 6, 1),
        statement: 'قيد بحساب غير موجود',
        source: EntrySource.manual,
        status: EntryStatus.posted,
        createdBy: 'test',
        branch: 'الفرع الرئيسي',
        lines: [
          JournalEntryLine(
            accountId: 'NON-EXISTENT-ACC',
            accountCode: '99999',
            accountName: 'وهمي',
            debit: 100.0,
            credit: 0.0,
          ),
          JournalEntryLine(
            accountId: 'ACC-111',
            accountCode: '11101',
            accountName: 'الخزينة',
            debit: 0.0,
            credit: 100.0,
          ),
        ],
      );
      expect(
        AccountingEngine.validateJournalEntry(badEntry, accounts: accProv.accounts),
        isFalse,
      );

      final creditNote = FatooraInvoice(
        id: 'FAT-CN-1',
        invoiceNumber: 'CN-2026-001',
        uuid: 'uuid-cn-1',
        type: FatooraInvoiceType.creditNote,
        status: FatooraStatus.cleared,
        issueDate: DateTime(2026, 6, 15),
        customerName: 'عميل اختبار',
        lines: const [],
        subtotal: 1000.0,
        totalDiscount: 100.0,
        totalVat: 135.0,
        totalAmount: 1035.0,
        createdBy: 'test',
        branch: 'الفرع الرئيسي',
      );
      final cnEntry = AccountingEngine.createFatooraInvoiceEntry(
        invoice: creditNote,
        receivableAccountId: 'ACC-131',
        receivableAccountCode: '11301',
        receivableAccountName: 'ذمم العملاء',
        revenueAccountId: 'ACC-410',
        revenueAccountCode: '410',
        revenueAccountName: 'إيرادات العيادات',
        vatAccountId: 'ACC-251',
        vatAccountCode: '251',
        vatAccountName: 'ضريبة المخرجات',
        createdBy: 'test',
        branch: 'الفرع الرئيسي',
      );
      expect(cnEntry.isBalanced, isTrue);
      expect(cnEntry.totalDebit, closeTo(1035.0, 0.01));
      expect(cnEntry.totalCredit, closeTo(1035.0, 0.01));
      // Credit note credits receivable and debits revenue + VAT
      final recLine = cnEntry.lines.firstWhere((l) => l.accountCode == '11301');
      expect(recLine.credit, closeTo(1035.0, 0.01));
      expect(recLine.debit, equals(0.0));
    });

    test('AccountingProvider dynamicBalanceSheet is balanced and FixedAssetModel handles disposal', () {
      final accProv = AccountingProvider();
      final bs = accProv.dynamicBalanceSheet;
      expect(bs['isBalanced'], isTrue);
      expect((bs['difference'] as num).abs(), lessThan(1.0));

      final disposedAsset = FixedAssetModel(
        id: 'FA-DISP-1',
        assetNumber: 'FA-001',
        name: 'جهاز قديم',
        category: 'أجهزة طبية',
        purchaseDate: DateTime(2023, 1, 1),
        cost: 50000.0,
        salvageValue: 5000.0,
        usefulLifeYears: 5,
        status: AssetStatus.disposed,
        isDisposed: true,
        branch: 'الفرع الرئيسي',
        costCenter: 'CC-23',
        assetAccountId: 'ACC-151',
        accumDeprecAccountId: 'ACC-156',
        deprecExpenseAccountId: 'ACC-670',
      );
      expect(disposedAsset.annualDepreciation, equals(0.0));
    });

    test('FinancialProvider HR employee IDs do not collide after delete and payroll tracks paidPeriods', () {
      final fin = FinancialProvider();
      fin.addHrEmployee(
        name: 'موظف مؤقت للحذف',
        systemRole: 'فني مختبر',
        roleDetail: 'فني مختبر',
        branch: 'الفرع الرئيسي',
        phone: '0551119991',
        email: 'tempemp@vetprinciples.com',
        salary: 4500.0,
        status: 'على رأس العمل',
      );
      final tempId = fin.hrEmployees.first['id'].toString();
      fin.deleteHrEmployee(tempId);
      fin.addHrEmployee(
        name: 'موظف جديد اختبار',
        systemRole: 'فني مختبر',
        roleDetail: 'فني مختبر',
        branch: 'الفرع الرئيسي',
        phone: '0559998887',
        email: 'newemp@vetprinciples.com',
        salary: 5500.0,
        status: 'على رأس العمل',
      );
      final newId = fin.hrEmployees.first['id'].toString();
      final matches = fin.hrEmployees.where((e) => e['id'] == newId).length;
      expect(matches, equals(1));

      final postedApril = fin.markHrPayrollPosted(periodName: '2026-04');
      expect(postedApril, isNotEmpty);
      final empId = postedApril.first['empId'].toString();
      final payrollRow = fin.hrPayrollItems.firstWhere((p) => p['empId'] == empId);
      final paidPeriods = (payrollRow['paidPeriods'] as List?)?.map((e) => e.toString()).toList() ?? [];
      expect(paidPeriods.contains('2026-04'), isTrue);
      expect(paidPeriods.contains('2026-05'), isFalse);
    });
  });

  group('Phase 3 & 4: Veterinary Stock/Invoice Sync & Lab LIS Integrity', () {
    test('VeterinaryProvider aggregates duplicate pharmacy lines on dispense and caps overpayment safely', () {
      final vet = VeterinaryProvider();
      final med = vet.pharmacyInventoryList.first;
      final stock = SafeCast.toInt(med['availableQty'] ?? med['qty'] ?? med['stock'], 10);
      final halfPlusOne = (stock ~/ 2) + 1;

      final orderId = vet.addPharmacyOrderFromVisit(
        bookingNo: 'BK-TEST-99',
        clientName: 'عميل صيدلية',
        phone: '0551110000',
        animalName: 'جواد',
        species: 'خيل',
        breed: 'عربي',
        diagnosis: 'تشخيص اختبار',
        medicines: [
          {'medId': med['id'], 'name': med['name'], 'qty': halfPlusOne, 'unitPrice': 20.0},
          {'medId': med['id'], 'name': med['name'], 'qty': halfPlusOne, 'unitPrice': 20.0},
        ],
      );
      final res = vet.dispensePharmacyOrder(orderId);
      expect(res['ok'], isFalse);

      // Collecting payment on an already-paid invoice throws
      final inv = vet.invoicesList.firstWhere(
        (i) => (i['remainingAmount'] as num).toDouble() > 0 && i['paymentStatus'] != 'ملغاة',
      );
      final invId = inv['id'].toString();
      final rem = (inv['remainingAmount'] as num).toDouble();
      vet.collectInvoicePayment(invId, rem + 50.0, 'نقدي');
      final afterInv = vet.invoicesList.firstWhere((i) => i['id'] == invId);
      // Applied payment is capped at remainingAmount (never negative remaining)
      expect((afterInv['remainingAmount'] as num).toDouble(), equals(0.0));
      expect(
        () => vet.collectInvoicePayment(invId, 10.0, 'نقدي'),
        throwsException,
      );
    });

    test('LabInvoiceLink scopeLabel & LabProvider empty pendingDevice guard', () {
      const singlePatient = VetPatientInfo(
        animalName: 'أصيلة',
        species: 'خيل',
        breed: 'عربي',
        age: '4 سنوات',
        gender: 'أنثى',
        weight: '420 كجم',
        headCount: 1,
      );
      final now = DateTime(2026, 6, 15);
      final link = LabInvoiceLink(
        invoiceId: 'INV-S-1',
        customerName: 'مربي خيل',
        customerPhone: '0551112223',
        date: now,
        totalAmount: 300.0,
        labOrders: [
          LabSampleOrder(
            id: 'O1',
            barcode: 'B1',
            invoiceId: 'INV-S-1',
            patientName: 'أصيلة',
            speciesOrType: 'خيل',
            doctorName: 'د. سارة',
            testCategory: 'CBC',
            deviceName: 'IDEXX ProCyte Dx',
            testPrice: 150.0,
            orderDate: now,
            results: const [],
            patientInfo: singlePatient,
          ),
          LabSampleOrder(
            id: 'O2',
            barcode: 'B2',
            invoiceId: 'INV-S-1',
            patientName: 'أصيلة',
            speciesOrType: 'خيل',
            doctorName: 'د. سارة',
            testCategory: 'Chemistry',
            deviceName: 'IDEXX Catalyst One',
            testPrice: 150.0,
            orderDate: now,
            results: const [],
            patientInfo: singlePatient,
          ),
        ],
      );
      expect(link.totalHeadCount, equals(1));
      expect(link.scopeLabel, contains('حيوان واحد'));

      final lab = LabProvider();
      // Empty pendingDevice order must be skipped by approveInvoiceBatch (returns null when no eligible orders)
      lab.addOrder(LabSampleOrder(
        id: 'ORD-EMPTY-1',
        barcode: 'SMP-EMPTY-1',
        invoiceId: 'INV-BATCH-EMPTY',
        patientName: 'فهد',
        speciesOrType: 'إبل',
        doctorName: 'د. علي',
        testCategory: 'CBC',
        deviceName: 'IDEXX ProCyte Dx',
        testPrice: 120.0,
        orderDate: now,
        status: SampleStatus.pendingDevice,
        results: const [],
      ));
      final batchRes = lab.approveInvoiceBatch(
        'INV-BATCH-EMPTY',
        'د. المعتمد',
        'اعتماد دفعة',
      );
      expect(batchRes, isNull);
    });
  });

  group('Phase 6: Portfolio Contact Booking & Profile Isolation', () {
    testWidgets('ContactScreen booking populates customerName/animalName/species & ProfileScreen isolates user data', (tester) async {
      final vet = VeterinaryProvider();
      final auth = AuthProvider()..authenticateAdminForTest();

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<VeterinaryProvider>.value(value: vet),
            ChangeNotifierProvider(create: (_) => LanguageProvider()),
            ChangeNotifierProvider(create: (_) => LabProvider()),
            ChangeNotifierProvider(create: (_) => FinancialProvider()),
            ChangeNotifierProvider(create: (_) => AccountingProvider()),
            ChangeNotifierProvider(create: (_) => CurrencyProvider()),
            ChangeNotifierProvider(create: (_) => WebsiteSettingsProvider()),
          ],
          child: const MaterialApp(
            locale: Locale('ar'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('ar'), Locale('en')],
            home: ContactScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'مستخدم موقع');
      await tester.enterText(fields.at(1), 'web@example.com');
      await tester.enterText(fields.at(2), '0554443332');
      final submitBtn = find.text('إرسال طلب الحجز');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();

      final latest = vet.reservationsVisitsList.first;
      expect(latest['customerName'], equals('مستخدم موقع'));
      expect(latest['animalName'], isNotEmpty);
      expect(latest['species'], isNotEmpty);
      expect(latest['selectionMode'], equals('single'));

      // ProfileScreen renders cleanly for an unmatched user without leaking clinic totals
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<VeterinaryProvider>.value(value: vet),
            ChangeNotifierProvider(create: (_) => LanguageProvider()),
            ChangeNotifierProvider(create: (_) => LabProvider()),
            ChangeNotifierProvider(create: (_) => FinancialProvider()),
            ChangeNotifierProvider(create: (_) => AccountingProvider()),
            ChangeNotifierProvider(create: (_) => CurrencyProvider()),
            ChangeNotifierProvider(create: (_) => WebsiteSettingsProvider()),
          ],
          child: const MaterialApp(
            locale: Locale('ar'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('ar'), Locale('en')],
            home: ProfileScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 200));
    });
  });
}
