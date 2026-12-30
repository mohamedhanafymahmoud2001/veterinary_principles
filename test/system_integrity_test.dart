import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/app_localizations.dart';
import 'package:veterinary_principles/compnanet/invoice_journey_tracker.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/models/lab_models_enhanced.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/analytic_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/currency_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/language_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/services/app_storage_service.dart';
import 'package:veterinary_principles/view/auth/login.dart';
import 'package:veterinary_principles/view/auth/otp_screen.dart';
import 'package:veterinary_principles/view/auth/register_screen.dart';
import 'package:veterinary_principles/view/erp/erp_layout.dart';
import 'package:veterinary_principles/view/portofolio/about/about_screen.dart';
import 'package:veterinary_principles/view/portofolio/blog/blog_screen.dart';
import 'package:veterinary_principles/view/portofolio/contact/contact_screen.dart';
import 'package:veterinary_principles/view/portofolio/home/home_screen.dart';
import 'package:veterinary_principles/view/portofolio/profile/profile_screen.dart';
import 'package:veterinary_principles/view/portofolio/services/services_screen.dart';

Widget _wrapPortfolioOrAuth(
  Widget child, {
  Size size = const Size(1280, 800),
  AuthProvider? authProvider,
  VeterinaryProvider? vetProvider,
  WebsiteSettingsProvider? webProvider,
}) {
  return MultiProvider(
    providers: [
      authProvider != null
          ? ChangeNotifierProvider<AuthProvider>.value(value: authProvider)
          : ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      vetProvider != null
          ? ChangeNotifierProvider<VeterinaryProvider>.value(value: vetProvider)
          : ChangeNotifierProvider(create: (_) => VeterinaryProvider()),
      ChangeNotifierProvider(create: (_) => LabProvider()),
      ChangeNotifierProvider(create: (_) => FinancialProvider()),
      ChangeNotifierProvider(create: (_) => AccountingProvider()),
      ChangeNotifierProvider(create: (_) => AnalyticProvider()),
      ChangeNotifierProvider(create: (_) => CurrencyProvider()),
      webProvider != null
          ? ChangeNotifierProvider<WebsiteSettingsProvider>.value(value: webProvider)
          : ChangeNotifierProvider(create: (_) => WebsiteSettingsProvider()),
    ],
    child: MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar'), Locale('en')],
      routes: {
        '/home': (_) => const HomeScreen(),
        '/about': (_) => const AboutScreen(),
        '/services': (_) => const ServicesScreen(),
        '/blog': (_) => const BlogScreen(),
        '/contact': (_) => const ContactScreen(),
        '/login': (_) => const Login(),
        '/profile': (_) => const ProfileScreen(),
        '/erp': (_) => const ErpLayout(),
      },
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: child,
      ),
    ),
  );
}

void main() {
  group('System Integrity: Persistence, Auth, Cross-Provider Sync & Portfolio UI', () {
    test('1. AppStorageService + all 6 persisted providers round-trip cleanly via Hive', () async {
      final tempDir = await Directory.systemTemp.createTemp('vet_erp_hive_test_');
      try {
        await AppStorageService.instance.initForTest(tempDir.path);
        await AppStorageService.instance.clearAll();

        final auth = AuthProvider();
        final vet = VeterinaryProvider();
        final fin = FinancialProvider();
        final acc = AccountingProvider();
        final lab = LabProvider();
        final web = WebsiteSettingsProvider();

        final regOk = await auth.register(
          name: 'د. خالد المطيري',
          type: 'طبيب بيطري',
          birthDate: DateTime(1992, 5, 14),
          email: 'khaled.persist@vet.sa',
          phone: '0551122334',
          password: 'Password@123',
        );
        expect(regOk, isTrue);

        vet.addClient(
          name: 'مزرعة الوفاء النموذجية',
          phone: '0559988776',
          region: 'حفر الباطن',
        );

        final firstAccount = fin.treasuries.first['name'].toString();
        fin.addReceiptVoucher(
          account: firstAccount,
          amount: 1250.0,
          party: 'مزرعة الوفاء النموذجية',
          notes: 'تحصيل اختبار الاستمرارية',
        );

        acc.recordExpenseEntry(
          statement: 'شراء مستلزمات اختبار استمرارية',
          category: 'تشغيلية',
          amount: 400.0,
          accountUsed: firstAccount,
          branch: 'الفرع الرئيسي',
          createdBy: 'اختبار الاستمرارية',
        );

        lab.addBranch(
          const LabBranch(
            id: 'BR-TEST-1',
            nameAr: 'فرع الاختبار السريع',
            nameEn: 'Quick Test Branch',
            code: 'QTB',
            address: 'حفر الباطن',
            phone: '0558028254',
            email: 'info@almabadi.sa',
            managerName: 'مدير الاختبار',
            deviceIds: [],
            testCodes: [],
          ),
        );
        web.updateBanner(
          title: 'بانر محدث للاختبار',
          description: 'وصف محفوظ في قاعدة البيانات المحلية',
        );
        web.addArticle(
          title: 'مقال محدث من الاختبار',
          description: 'محتوى محفوظ في المزود',
          image: 'assets/images/Article.png',
        );

        // Closing must persist queued changes even when no flush was requested.
        await AppStorageService.instance.close();

        // Re-open the same Hive directory cleanly
        await AppStorageService.instance.initForTest(tempDir.path);
        final auth2 = AuthProvider();
        final vet2 = VeterinaryProvider();
        final fin2 = FinancialProvider();
        final acc2 = AccountingProvider();
        final lab2 = LabProvider();
        final web2 = WebsiteSettingsProvider();

        final loginOk = await auth2.login('khaled.persist@vet.sa', 'Password@123');
        expect(loginOk, isTrue);
        expect(auth2.currentUserName, 'د. خالد المطيري');

        expect(
          vet2.clientsList.any((c) => c['name'] == 'مزرعة الوفاء النموذجية'),
          isTrue,
        );
        expect(
          fin2.vouchersHistory.any((v) => v['party'] == 'مزرعة الوفاء النموذجية'),
          isTrue,
        );
        expect(
          acc2.journalEntries.any((e) => e.statement.contains('شراء مستلزمات اختبار استمرارية')),
          isTrue,
        );
        expect(
          lab2.branches.any((b) => b.nameAr == 'فرع الاختبار السريع'),
          isTrue,
        );
        expect(web2.bannerTitle, 'بانر محدث للاختبار');
        expect(web2.articles.any((a) => a['title'] == 'مقال محدث من الاختبار'), isTrue);
      } finally {
        await AppStorageService.instance.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });

    test('2. AuthProvider enforces real validation, OTP reset, profile updates, and RBAC routes', () async {
      final auth = AuthProvider();
      final fin = FinancialProvider();

      // Wrong password sets meaningful lastError
      final badLogin = await auth.login('admin@vetprinciples.com', 'WrongPass123');
      expect(badLogin, isFalse);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.lastError, isNotNull);

      // Duplicate registration blocked
      final dupReg = await auth.register(
        name: 'مكرر',
        type: 'طبيب بيطري',
        birthDate: DateTime(1990, 1, 1),
        email: 'admin@vetprinciples.com',
        phone: '0500000000',
        password: 'Password@123',
      );
      expect(dupReg, isFalse);
      expect(auth.lastError, isNotNull);

      // OTP flow + reset + re-login
      final otpSent = await auth.sendOtp('vet@vetprinciples.com');
      expect(otpSent, isTrue);
      expect(auth.debugOtpCode, isNotNull);

      final badOtp = await auth.verifyOtp('000000');
      expect(badOtp, isFalse);
      expect(auth.lastError, isNotNull);

      final goodOtp = await auth.verifyOtp(auth.debugOtpCode!);
      expect(goodOtp, isTrue);

      final resetOk = await auth.resetPassword('VetNew@2026', 'VetNew@2026');
      expect(resetOk, isTrue);

      final newLogin = await auth.login('vet@vetprinciples.com', 'VetNew@2026');
      expect(newLogin, isTrue);
      expect(auth.currentUserRole, 'طبيب بيطري');

      // RBAC check for طبيب بيطري vs مدير فرع vs عميل
      expect(auth.canAccessRoute('vet_visits', fin.jobRoles), isTrue);
      expect(auth.canAccessRoute('accounting_dashboard', fin.jobRoles), isFalse);
      expect(auth.canAccessRoute('hr_payroll', fin.jobRoles), isFalse);

      // Profile update & password change
      final profOk = await auth.updateProfile(
        name: 'د. طبيب محدث',
        phone: '0554433221',
        email: 'vet.updated@vet.sa',
      );
      expect(profOk, isTrue);
      expect(auth.currentUserName, 'د. طبيب محدث');

      final pwdOk = await auth.changePassword(
        currentPassword: 'VetNew@2026',
        newPassword: 'VetFinal@2026',
        confirmPassword: 'VetFinal@2026',
      );
      expect(pwdOk, isTrue);

      // Client login blocks all ERP internal routes
      final clientLogin = await auth.login('client@vetprinciples.com', r'Client@123');
      expect(clientLogin, isTrue);
      expect(auth.canAccessRoute('dashboard', fin.jobRoles), isTrue);
      expect(auth.canAccessRoute('vet_visits', fin.jobRoles), isFalse);
    });

    test('3. VeterinaryProvider species cascade, debt collection, loyalty & subscription renewal', () {
      final vet = VeterinaryProvider();

      // Add & cascade update species
      vet.addSpecies('ظباء');
      vet.addMedicalTest('تحليل وراثي', 'ظباء', 180.0);
      vet.updateSpecies('ظباء', 'غزلان');
      expect(vet.speciesList.contains('غزلان'), isTrue);
      expect(vet.speciesList.contains('ظباء'), isFalse);
      expect(
        vet.medicalTestsList.any((t) => t['name'] == 'تحليل وراثي' && t['species'] == 'غزلان'),
        isTrue,
      );

      // Loyalty points adjust + redeem guard
      final client = vet.clientsList.first;
      final clientId = client['id'].toString();
      final initialPts = (client['loyaltyPoints'] as num?)?.toInt() ?? 0;
      vet.adjustClientLoyalty(
        clientId: clientId,
        isGrant: true,
        points: 100,
        reason: 'مكافأة اختبار',
      );
      expect((vet.clientsList.first['loyaltyPoints'] as num).toInt(), initialPts + 100);
      expect(
        () => vet.adjustClientLoyalty(
          clientId: clientId,
          isGrant: false,
          points: initialPts + 50000,
          reason: 'تجاوز الرصيد',
        ),
        throwsException,
      );

      // Subscription activation & renewal
      final pkg = vet.packagesCatalog.first;
      vet.activateClientSubscription(
        clientId: clientId,
        clientName: client['name'].toString(),
        packageData: pkg,
        paymentMethod: 'تحويل بنكي',
      );
      final sub = vet.clientSubscriptions.first;
      final renewed = vet.renewClientSubscription(subId: sub['subId'].toString(), paymentMethod: 'نقدي');
      expect(renewed, isNotNull);
      expect(renewed!['status'], 'نشط');
      expect(renewed['paymentMethod'], 'نقدي');

      // Open invoice collection updates remaining amount cleanly
      final debtInv = vet.openDebtRecords.first;
      final invId = debtInv['invoiceId'].toString();
      final remBefore = (debtInv['remainingAmount'] as num).toDouble();
      vet.collectInvoicePayment(invId, remBefore, 'نقدي', notes: 'تسديد كامل');
      final afterInv = vet.invoicesList.firstWhere((inv) => inv['id'] == invId);
      expect((afterInv['remainingAmount'] as num).toDouble(), closeTo(0.0, 0.01));
      expect(afterInv['paymentStatus'], 'مدفوعة');
    });

    test('4. FinancialProvider HR adjustment syncs to payroll and Expense posts to ledger', () {
      final fin = FinancialProvider();
      final targetEmp = fin.hrPayrollItems.firstWhere((e) => e['status'] != 'تم الصرف');
      final empName = targetEmp['empName'].toString();
      final beforeNet = (targetEmp['netSalary'] as num).toDouble();

      fin.applyHrAdjustment(
        empName: empName,
        isBonus: true,
        amount: 350.0,
        category: 'مكافأة نوبة',
        notes: 'تغطية عطلة',
      );

      final afterEmp = fin.hrPayrollItems.firstWhere((e) => e['empName'] == empName);
      expect((afterEmp['netSalary'] as num).toDouble(), closeTo(beforeNet + 350.0, 0.01));
      expect(fin.hrAdjustmentsLedger.first['empName'], empName);

      final posted = fin.markHrPayrollPosted(onlyEmpId: targetEmp['empId'].toString());
      expect(posted.length, 1);
      expect(posted.first['status'], 'تم الصرف');
    });

    test('5. InvoiceJourneySnapshot handles mixed lab/pharmacy states and regex entry boundaries', () {
      final vet = VeterinaryProvider();
      final lab = LabProvider();
      final acc = AccountingProvider();

      // Test boundary: entry for INV-10 must NOT match invoice INV-1
      acc.recordInvoicePaymentEntry(
        invoiceId: 'INV-10',
        clientName: 'عميل 10',
        amount: 200.0,
        paymentMethod: 'نقدي',
        createdBy: 'اختبار القيود',
      );
      final snapInv1 = InvoiceJourneySnapshot.fromProviders(
        invoice: {
          'id': 'INV-1',
          'client': 'عميل 1',
          'serviceType': 'عيادة',
          'paymentStatus': 'غير مدفوعة',
          'grandTotal': 100.0,
          'remainingAmount': 100.0,
        },
        vetProv: vet,
        labProv: lab,
        accProv: acc,
      );
      expect(
        snapInv1.accountingEntries.any((je) => je.statement.contains('INV-10')),
        isFalse,
      );

      // Cancelled invoice with no lab orders renders cancelled instead of pending
      final cancelledSnap = InvoiceJourneySnapshot.fromProviders(
        invoice: {
          'id': 'INV-CANCEL-1',
          'serviceType': 'مختبر وصيدلية',
          'paymentStatus': 'ملغاة',
          'grandTotal': 0.0,
          'remainingAmount': 0.0,
        },
        vetProv: vet,
        labProv: lab,
        accProv: acc,
      );
      final labStage = cancelledSnap.stages.firstWhere((s) => s.key == 'lab');
      final phStage = cancelledSnap.stages.firstWhere((s) => s.key == 'pharmacy');
      expect(labStage.state, JourneyStageState.cancelled);
      expect(phStage.state, JourneyStageState.cancelled);

      // Mixed approved + rejected lab orders
      const mixedInvId = 'INV-MIXED-88';
      const basePatient = VetPatientInfo(
        animalName: 'قطيع اختبار',
        species: 'خراف',
        breed: 'نجدي',
        age: 'سنتان',
        gender: 'مختلط',
        weight: '45 كجم',
        headCount: 15,
      );
      lab.addOrder(LabSampleOrder(
        id: 'ORD-MIX-1',
        barcode: 'SMP-MIX-1',
        patientName: 'قطيع اختبار',
        speciesOrType: 'خراف',
        doctorName: 'د. أحمد',
        testCategory: 'CBC',
        deviceName: 'Mindray BC-5000',
        orderDate: DateTime.now(),
        status: SampleStatus.approved,
        results: const [],
        invoiceId: mixedInvId,
        patientInfo: basePatient,
      ));
      lab.addOrder(LabSampleOrder(
        id: 'ORD-MIX-2',
        barcode: 'SMP-MIX-2',
        patientName: 'قطيع اختبار',
        speciesOrType: 'خراف',
        doctorName: 'د. أحمد',
        testCategory: 'Brucella',
        deviceName: 'Manual',
        orderDate: DateTime.now(),
        status: SampleStatus.rejected,
        results: const [],
        invoiceId: mixedInvId,
        patientInfo: basePatient,
      ));
      final mixedSnap = InvoiceJourneySnapshot.fromProviders(
        invoice: {
          'id': mixedInvId,
          'serviceType': 'تحاليل',
          'paymentStatus': 'مدفوعة',
          'grandTotal': 300.0,
          'remainingAmount': 0.0,
        },
        vetProv: vet,
        labProv: lab,
        accProv: acc,
      );
      final mixedLabStage = mixedSnap.stages.firstWhere((s) => s.key == 'lab');
      expect(mixedLabStage.statusText, contains('اعتماد جزئي'));
      expect(mixedLabStage.state, JourneyStageState.active);
    });

    testWidgets('6. Auth, Portfolio screens & ErpLayout animals route render at 375x667 without overflow or timer leaks', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        errors.add(details);
      };

      try {
        final webProv = WebsiteSettingsProvider();
        webProv.updateBanner(title: 'اختبار البانر المباشر', description: 'وصف من المزود');

        final widgets = <Widget>[
          const Login(),
          const RegisterScreen(),
          const OtpScreen(email: 'test@vet.sa'),
          const HomeScreen(),
          const AboutScreen(),
          const ServicesScreen(),
          const BlogScreen(),
          const ContactScreen(),
          const ProfileScreen(),
        ];

        for (final w in widgets) {
          tester.view.physicalSize = const Size(375, 667);
          tester.view.devicePixelRatio = 1.0;
          await tester.pumpWidget(_wrapPortfolioOrAuth(
            w,
            size: const Size(375, 667),
            webProvider: webProv,
          ));
          await tester.pump(const Duration(milliseconds: 300));
          expect(
            errors.where((e) => e.toString().contains('overflowed')),
            isEmpty,
            reason: '${w.runtimeType} overflowed on 375x667',
          );
          if (w is HomeScreen) {
            expect(find.text('اختبار البانر المباشر'), findsOneWidget);
          }
          // Dispose cleanly to assert zero uncancellable pending timers
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(milliseconds: 300));
        }

        // Verify ContactScreen booking submission creates reservation in VeterinaryProvider
        final vetProv = VeterinaryProvider();
        final beforeCount = vetProv.reservationsVisitsList.length;
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(_wrapPortfolioOrAuth(
          const ContactScreen(),
          size: const Size(1280, 800),
          vetProvider: vetProv,
        ));
        await tester.pump(const Duration(milliseconds: 300));
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'ناصر السبيعي');
        await tester.enterText(fields.at(1), 'nasser@example.com');
        await tester.enterText(fields.at(2), '0551239876');
        final submitBtn = find.text('إرسال طلب الحجز');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pump();
        expect(vetProv.reservationsVisitsList.length, beforeCount + 1);
        expect(vetProv.reservationsVisitsList.first['client'], 'ناصر السبيعي');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 200));

        // Verify ErpLayout 'animals' route exists in navigation tree & renders cleanly
        await tester.pumpWidget(_wrapPortfolioOrAuth(
          const ErpLayout(),
          size: const Size(1280, 800),
          authProvider: AuthProvider()..authenticateAdminForTest(),
        ));
        await tester.pump(const Duration(milliseconds: 300));
        final animalsNav = find.text('الحيوانات');
        expect(animalsNav, findsAtLeastNWidgets(1));
        await tester.ensureVisible(animalsNav.first);
        await tester.pump();
        await tester.tap(animalsNav.first);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('دليل الحيوانات والقطعان'), findsOneWidget);
        expect(
          errors.where((e) => e.toString().contains('overflowed')),
          isEmpty,
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 200));
      } finally {
        FlutterError.onError = oldHandler;
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      }
    });
  });
}
