import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/al_mabadi_document_frame.dart';
import 'package:veterinary_principles/compnanet/app_localizations.dart';
import 'package:veterinary_principles/compnanet/invoice_journey_tracker.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/view/erp/invoices/tax_invoice_receipt_dialog.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/currency_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/language_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/view/erp/branches/branches_screen.dart';
import 'package:veterinary_principles/view/erp/daily_reservations/daily_reservations_screen.dart';
import 'package:veterinary_principles/view/erp/daily_reservations/visit_detail_screen.dart';
import 'package:veterinary_principles/view/erp/erp_layout.dart';
import 'package:veterinary_principles/view/erp/invoices/invoices_collection_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_audit_log_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_branches_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_doctor_verification_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_hl7_astm_viewer_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_kpi_dashboard_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_reagents_consumables_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_reception_data_entry_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_reports_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_supply/create_supply_order_screen.dart';
import 'package:veterinary_principles/view/erp/surgeries/surgeries_screen.dart';

Widget _wrapScreen(
  Widget child, {
  Size size = const Size(1280, 800),
  LabProvider? labProvider,
  VeterinaryProvider? vetProvider,
}) {
  return MultiProvider(
    key: ValueKey('wrap-${labProvider.hashCode}-${vetProvider.hashCode}'),
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()..authenticateAdminForTest()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      if (vetProvider != null)
        ChangeNotifierProvider<VeterinaryProvider>.value(
          key: ValueKey(vetProvider),
          value: vetProvider,
        )
      else
        ChangeNotifierProvider(create: (_) => VeterinaryProvider()),
      if (labProvider != null)
        ChangeNotifierProvider<LabProvider>.value(
          key: ValueKey(labProvider),
          value: labProvider,
        )
      else
        ChangeNotifierProvider(create: (_) => LabProvider()),
      ChangeNotifierProvider(create: (_) => FinancialProvider()),
      ChangeNotifierProvider(create: (_) => AccountingProvider()),
      ChangeNotifierProvider(create: (_) => CurrencyProvider()),
      ChangeNotifierProvider(create: (_) => WebsiteSettingsProvider()),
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
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Web lab booking checks in against one central invoice', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final lab = LabProvider();
    final vet = VeterinaryProvider();
    final definition = lab.testDefinitions.firstWhere((t) => t.isActive && t.basePrice > 0);
    vet.addReservationVisit({
      'id': 'WEB-LIS-42', 'source': 'web', 'customerName': 'عميل حجز مختبر',
      'phone': '0500000001', 'animalName': 'ناقة', 'species': 'الإبل',
      'animalCount': 1, 'service': definition.nameAr,
      'services': ['خدمة المختبر', definition.nameAr], 'status': 'معلق',
    });
    final count = vet.invoicesList.length;
    await tester.pumpWidget(_wrapScreen(const LabReceptionDataEntryScreen(),
        labProvider: lab, vetProvider: vet));
    await tester.pumpAndSettle();
    for (final label in ['عميل حجز مختبر', 'حفظ واستقبال العميل التالي']) {
      final target = find.text(label).first;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    final booking = vet.reservationsVisitsList.firstWhere((r) => r['id'] == 'WEB-LIS-42');
    expect(booking['status'], 'تم الحضور');
    expect(vet.invoicesList.length, count + 1);
    final invoice = vet.findInvoiceById(booking['linkedInvoiceId'] as String)!;
    final order = lab.orders.singleWhere((o) => o.invoiceId == invoice['id']);
    expect(order.status, SampleStatus.pendingDevice);
    expect(order.intakeDetails['testCodes'], [definition.code]);
    expect(invoice['subtotal'], definition.getPriceForSpecies('الإبل'));
    expect((invoice['items'] as List).single['labOrderId'], order.id);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reception confirms a referral on its original barcode and invoice', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final lab = LabProvider();
    final vet = VeterinaryProvider();
    final id = vet.createDirectInvoice(clientName: 'عميل الإحالة', phone: '0500000000',
        animalName: 'فرس', species: 'خيل', serviceType: 'المختبر',
        items: [{'name': 'تحليل', 'total': 50}]);
    final sample = LabSampleOrder(id: 'TEST-ORDER', barcode: 'LAB-R-42', invoiceId: id,
        patientName: 'فرس', speciesOrType: 'خيل', doctorName: 'الطبيب',
        testCategory: 'صورة الدم', deviceName: 'يدوي', orderDate: DateTime.now(),
        results: [], intakeDetails: {'awaitingCollection': true,
          'specimen': lab.testDefinitions.first.specimenType.nameAr});
    lab.addOrder(sample, customerName: 'عميل الإحالة');
    await tester.pumpWidget(_wrapScreen(const LabReceptionDataEntryScreen(),
        size: const Size(390, 844), labProvider: lab, vetProvider: vet));
    await tester.pumpAndSettle();
    final button = find.text('استلام العينة');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('تأكيد استلام العينة'), findsOneWidget);
    await tester.tap(find.text('تأكيد الاستلام'));
    await tester.pumpAndSettle();
    expect(sample.awaitingCollection, isFalse);
    expect(sample.intakeDetails['receivedAt'], isNotNull);
    expect(lab.orders.where((o) => o.invoiceId == id).single.barcode, 'LAB-R-42');
    expect(vet.findInvoiceById(id)!['grandTotal'], 57.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LabAuditLogScreen renders cleanly across desktop and tabs',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapScreen(const LabAuditLogScreen()));
    await tester.pumpAndSettle();
    expect(find.text('سجل التدقيق'), findsWidgets);
    expect(find.text('ملخص'), findsOneWidget);

    await tester.tap(find.text('ملخص'));
    await tester.pumpAndSettle();
    expect(find.text('إجمالي السجلات'), findsOneWidget);
  });

  testWidgets('LabReportsScreen renders cleanly across desktop and tabs',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapScreen(const LabReportsScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('تقارير المختبر'), findsOneWidget);

    await tester.tap(find.textContaining('التقارير المنشأة'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('القوالب البيطرية'));
    await tester.pumpAndSettle();
  });

  testWidgets('LabBranchesScreen renders cleanly across desktop and analytics',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapScreen(const LabBranchesScreen()));
    await tester.pumpAndSettle();
    expect(find.text('إدارة فروع المختبر'), findsOneWidget);
    expect(find.text('المختبر الرئيسي - الرياض'), findsOneWidget);

    await tester.tap(find.text('تحليلات'));
    await tester.pumpAndSettle();
    expect(find.text('توزيع الأجهزة على الفروع'), findsOneWidget);
  });

  testWidgets('BranchesScreen shares branches with LabProvider',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrapScreen(
        Scaffold(
          body: BranchesScreen(
            onAddBranch: () {},
            onOpenLabBranches: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('المختبر الرئيسي - الرياض'), findsOneWidget);
    expect(find.text('فروع المختبر'), findsOneWidget);
  });

  testWidgets('LabKpiDashboardScreen, HL7Viewer, and Reagents switch tabs cleanly on mobile',
      (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapScreen(const LabKpiDashboardScreen(), size: const Size(375, 667)));
    await tester.pumpAndSettle();
    for (final tab in ['الأجهزة', 'الفئات والأنواع', 'الجودة والاتجاهات']) {
      final finder = find.descendant(of: find.byType(TabBar), matching: find.text(tab));
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(_wrapScreen(const LabHL7ASTMViewerScreen(), size: const Size(375, 667)));
    await tester.pumpAndSettle();
    for (final tab in ['رسائل HL7', 'رسائل ASTM']) {
      final finder = find.descendant(of: find.byType(TabBar), matching: find.text(tab));
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(_wrapScreen(const LabReagentsConsumablesScreen(), size: const Size(375, 667)));
    await tester.pumpAndSettle();
    final consumablesTab = find.descendant(of: find.byType(TabBar), matching: find.text('المستهلكات'));
    await tester.ensureVisible(consumablesTab);
    await tester.tap(consumablesTab);
    await tester.pumpAndSettle();
  });

  testWidgets('LabDoctorVerificationScreen opens review dialog cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapScreen(const Scaffold(body: LabDoctorVerificationScreen())));
    await tester.pumpAndSettle();
    expect(find.text('مراجعة واعتماد'), findsWidgets);

    await tester.tap(find.text('مراجعة واعتماد').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('اعتماد ومراجعة نتائج التحليل'), findsOneWidget);
  });

  for (final mobile in [false, true]) {
    testWidgets('Training readings on a pooled sample stay separate from actual results (mobile=$mobile)', (tester) async {
      final viewport = mobile ? const Size(375, 667) : const Size(1280, 680);
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final lab = LabProvider();
      addTearDown(lab.dispose);
      final order = LabSampleOrder(
        id: 'review-training', barcode: 'SMP-2026-0013', invoiceId: 'INV-2026-1021',
        patientName: 'قطيع خيل عربي', speciesOrType: 'خيل عربي',
        doctorName: 'طبيب', testCategory: 'كريات الدم البيضاء (WBC)',
        deviceName: 'Mindray BC-5000 Vet', orderDate: DateTime.now(),
        results: [], patientInfo: const VetPatientInfo(
          animalName: 'قطيع خيل عربي', species: 'خيل', breed: 'عربي',
          age: 'متنوع', gender: 'متنوع', weight: 'متنوع', animalScope: 'herd', headCount: 10,
        ),
      );
      lab.addOrder(order);
      expect(lab.simulateDeviceBatchForInvoice(order.invoiceId), 1);
      await tester.pumpWidget(_wrapScreen(
        const Scaffold(body: LabDoctorVerificationScreen()),
        size: viewport, labProvider: lab,
      ));
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }
      final review = find.text('مراجعة واعتماد');
      if (review.evaluate().isEmpty) {
        await tester.dragUntilVisible(review, find.byType(ListView).first, const Offset(0, -250));
        await tester.pumpAndSettle();
      }
      await tap(review.first);
      expect(find.text('14.8 10^9/L'), findsOneWidget);
      expect(find.textContaining('لا توجد قراءات رقمية'), findsNothing);
      expect(find.text('حفظ للمراجعة'), findsNothing);
      final approve = find.ancestor(of: find.textContaining('تأكيد واعتماد التحليل'), matching: find.bySubtype<ElevatedButton>());
      expect(tester.widget<ElevatedButton>(approve).onPressed, isNull);
      expect(order.hasReportableResults, isFalse);
      if (mobile) {
        lab.saveRecordedResults(order.id, [
          TestResultParameter(code: 'WBC', nameAr: 'قياس فعلي', nameEn: 'WBC',
              value: 8.75, unit: '10^9/L', minRef: 0, maxRef: 0),
        ]);
        await tester.pumpAndSettle();
      } else {
        await tap(find.byTooltip('إدخال قياس فعلي • WBC'));
        final fields = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextFormField));
        expect(tester.widget<TextFormField>(fields.at(1)).controller!.text, isEmpty);
        await tester.enterText(fields.at(1), '8.75');
        await tap(find.text('حفظ النتيجة'));
        expect(order.hasReportableResults, isFalse);
        await tap(find.text('حفظ للمراجعة'));
        await tap(find.text('مراجعة واعتماد').first);
      }
      expect(tester.takeException(), isNull);
      expect(order.hasReportableResults, isTrue);
      expect(order.results.single.value, 8.75);
      expect(order.results.single.code, 'WBC');
      expect(find.text('14.8 10^9/L'), findsNothing);
      expect(find.text('8.75'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(approve).onPressed, isNotNull);
      expect(order.status, SampleStatus.pendingApproval);
    });
  }

  testWidgets(
      'LabDoctorVerificationScreen verification dialog fits 10-head herd, alerts, and materials without overflow at 1280x680 and 375x667',
      (tester) async {
    LabSampleOrder buildHerdOrder() => LabSampleOrder(
          id: 'LAB-HERD-OVERFLOW-TEST',
          barcode: 'SMP-2026-HERD10',
          invoiceId: 'INV-2026-1001',
          patientName: 'قطيع خيل عربي (عدد 10 رأس)',
          speciesOrType: 'خيل عربي',
          doctorName: 'د. ياسر الغامدي',
          testCategory: 'صورة دم كاملة (CBC)',
          deviceName: 'Mindray BC-5000 Vet',
          orderDate: DateTime.now(),
          status: SampleStatus.pendingApproval,
          reportTemplateType: 'general',
          testPrice: 450.0,
          results: [
            TestResultParameter(
              code: 'WBC',
              nameAr: 'كريات الدم البيضاء',
              nameEn: 'WBC',
              value: 14.6,
              unit: '10^9/L',
              minRef: 5.5,
              maxRef: 12.5,
              groupName: 'Hematology - صورة الدم',
            ),
            TestResultParameter(
              code: 'RBC',
              nameAr: 'كريات الدم الحمراء',
              nameEn: 'RBC',
              value: 8.2,
              unit: '10^12/L',
              minRef: 6.5,
              maxRef: 11.5,
              groupName: 'Hematology - صورة الدم',
            ),
            TestResultParameter(
              code: 'HGB',
              nameAr: 'الهيموجلوبين',
              nameEn: 'HGB',
              value: 13.8,
              unit: 'g/dL',
              minRef: 11.0,
              maxRef: 17.0,
              groupName: 'Hematology - صورة الدم',
            ),
            TestResultParameter(
              code: 'PLT',
              nameAr: 'الصفائح الدموية',
              nameEn: 'PLT',
              value: 245.0,
              unit: '10^9/L',
              minRef: 100.0,
              maxRef: 350.0,
              groupName: 'Hematology - صورة الدم',
            ),
          ],
          patientInfo: const VetPatientInfo(
            animalName: 'قطيع خيل عربي (عدد 10 رأس)',
            species: 'خيل',
            breed: 'عربي أصيل',
            age: 'متنوع',
            gender: 'متنوع',
            weight: 'متنوع',
            animalScope: 'herd',
            headCount: 10,
          ),
        );

    for (final viewport in const [Size(1280, 680), Size(375, 667)]) {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1.0;

      final labProvider = LabProvider();
      labProvider.addOrder(
        buildHerdOrder(),
        customerName: 'عبدالرحمن الشمري',
        customerPhone: '0551234567',
      );

      await tester.pumpWidget(_wrapScreen(
        const Scaffold(body: LabDoctorVerificationScreen()),
        size: viewport,
        labProvider: labProvider,
      ));
      await tester.pumpAndSettle();

      final reviewFinder = find.text('مراجعة واعتماد');
      if (reviewFinder.evaluate().isEmpty) {
        await tester.dragUntilVisible(
          reviewFinder,
          find.byType(ListView).first,
          const Offset(0, -250),
        );
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(reviewFinder.first);
      await tester.pumpAndSettle();
      await tester.tap(reviewFinder.first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.textContaining('اعتماد ومراجعة نتائج التحليل'), findsOneWidget);
      expect(find.textContaining('تأكيد المواد الكاشفة والمستهلكات'), findsOneWidget);

      final submitBtn = find.textContaining('تأكيد واعتماد التحليل');
      expect(submitBtn, findsOneWidget);
      final submitRect = tester.getRect(submitBtn);
      expect(submitRect.bottom, lessThanOrEqualTo(viewport.height));

      // Expand per-head distribution table and ensure zero overflow
      final herdToggle = find.textContaining('مراجعة / تعديل (10 رأس)');
      expect(herdToggle, findsOneWidget);
      await tester.ensureVisible(herdToggle);
      await tester.pumpAndSettle();
      await tester.tap(herdToggle);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('SMP-2026-HERD10-01'), findsOneWidget);

      // Submit button stays pinned inside footer at bottom of viewport
      expect(tester.getRect(submitBtn).bottom, lessThanOrEqualTo(viewport.height));

      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
    }
    tester.view.resetPhysicalSize();
  });

  testWidgets(
      'Lab supply UI covers reagents/consumables only, 3-tab screen, and doctor receipt confirmation cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 1. LabReagentsConsumablesScreen 3 tabs on mobile (375x667) without overflow
    tester.view.physicalSize = const Size(375, 667);
    await tester.pumpWidget(_wrapScreen(
      const LabReagentsConsumablesScreen(),
      size: const Size(375, 667),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('العبوات:'), findsWidgets);

    final supplyTab = find.descendant(of: find.byType(TabBar), matching: find.text('طلبات الإمداد'));
    expect(supplyTab, findsOneWidget);
    await tester.tap(supplyTab);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('إنشاء طلب إمداد للمختبر'), findsOneWidget);

    // 2. CreateSupplyOrderScreen(department: 'lab') restricts items to lab reagents/consumables only & prefills low stock
    tester.view.physicalSize = const Size(1280, 800);
    final sharedVet = VeterinaryProvider();
    final sharedLab = LabProvider();
    final lyseBefore = sharedLab.reagents.firstWhere((r) => r.code == 'CBC-LYSE');
    sharedLab.approveSampleOrder(
      sharedLab.pendingApprovalOrders.first.id,
      'د. طارق الحكيم',
      'نفاذ كاشف CBC Lyse',
      confirmedMaterials: [
        {'kind': 'reagent', 'id': lyseBefore.id, 'uses': lyseBefore.availableQuantity},
      ],
    );
    expect(sharedLab.reagents.firstWhere((r) => r.code == 'CBC-LYSE').isOutOfStock, isTrue);

    bool submitted = false;
    await tester.pumpWidget(_wrapScreen(
      CreateSupplyOrderScreen(
        department: 'lab',
        onBack: () {},
        onSubmitted: () => submitted = true,
      ),
      size: const Size(1280, 800),
      labProvider: sharedLab,
      vetProvider: sharedVet,
    ));
    await tester.pumpAndSettle();

    // Open "إضافة صنف" dropdown and verify pharmacy medicines (بانادول) do NOT appear for Lab
    await tester.tap(find.text('إضافة صنف'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.textContaining('بانادول'), findsNothing);
    expect(find.textContaining('CBC Lyse'), findsWidgets);
    // Close dropdown & add dialog
    await tester.tap(find.textContaining('CBC Lyse').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    // Prefill low stock & submit Lab supply order
    await tester.tap(find.text('إدراج النواقص'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();
    expect(submitted, isTrue);
    expect(sharedVet.pendingLabSupplyOrders.length, equals(1));

    // 3. Warehouse dispatches order -> LabDoctorVerificationScreen shows confirm receipt banner & doctor confirms!
    final orderId = sharedVet.pendingLabSupplyOrders.first['id'].toString();
    expect(sharedVet.dispatchSupplyOrder(orderId), isNull);
    expect(sharedVet.dispatchedLabSupplyOrders.length, equals(1));

    await tester.pumpWidget(_wrapScreen(
      const Scaffold(body: LabDoctorVerificationScreen()),
      size: const Size(1280, 800),
      labProvider: sharedLab,
      vetProvider: sharedVet,
    ));
    await tester.pumpAndSettle();
    expect(find.text('تأكيد استلام الإمداد'), findsOneWidget);

    await tester.tap(find.text('تأكيد استلام الإمداد'));
    await tester.pumpAndSettle();
    expect(find.textContaining('تأكيد استلام دكتور المختبر -'), findsOneWidget);

    await tester.tap(find.text('تأكيد الاستلام وإضافة للعبوات'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(sharedVet.dispatchedLabSupplyOrders, isEmpty);
    expect(sharedLab.availableReagentUses('CBC-LYSE'), greaterThan(0));
  });

  testWidgets('ErpLayout navigates across Lab Hub and sub-modules',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapScreen(const ErpLayout()));
    await tester.pumpAndSettle();

    final hubNav = find.text('مركز عمليات المختبر (LIS)');
    await tester.ensureVisible(hubNav);
    await tester.tap(hubNav);
    await tester.pumpAndSettle();
    expect(find.text('سجل التدقيق والامتثال'), findsWidgets);

    final auditCard = find.text('سجل التدقيق والامتثال').last;
    await tester.ensureVisible(auditCard);
    await tester.tap(auditCard);
    await tester.pumpAndSettle();
    expect(find.byType(LabAuditLogScreen), findsOneWidget);
    expect(find.text('سجل التدقيق'), findsWidgets);
  });

  testWidgets('LabReceptionDataEntryScreen organizes walk-in, doctor request, external provider, and full herd modes cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_wrapScreen(const Scaffold(body: LabReceptionDataEntryScreen())));
    await tester.pumpAndSettle();

    // Tab 1: Lab Reception walk-in + queue organizer
    expect(find.text('استقبال المختبر المباشر — عميل عميل'), findsOneWidget);
    expect(find.text('حفظ واستقبال العميل التالي'), findsOneWidget);

    // Switch to Herd Scope and verify full-herd options appear
    final herdChip = find.text('قطيع من عدد حيوانات');
    await tester.ensureVisible(herdChip);
    await tester.tap(herdChip);
    await tester.pumpAndSettle();
    expect(find.text('دفعة قطيع مجمّعة (طلب واحد)'), findsOneWidget);
    expect(find.textContaining('تفصيل عينة لكل رأس'), findsOneWidget);

    // Switch to Tab 2: Doctor Request
    final doctorTab = find.text('طلب أطباء');
    await tester.ensureVisible(doctorTab);
    await tester.tap(doctorTab);
    await tester.pumpAndSettle();
    expect(find.text('إحالات أطباء العيادة البيطرية — عميل عميل'), findsOneWidget);
    expect(find.text('اسم الطبيب الطالب *'), findsOneWidget);

    // Switch to Tab 3: External Provider
    final externalTab = find.text('مزودي خدمة خارجيين');
    await tester.ensureVisible(externalTab);
    await tester.tap(externalTab);
    await tester.pumpAndSettle();
    expect(find.text('إرساليات مزودي الخدمة الخارجيين (B2B)'), findsOneWidget);
    expect(find.text('اسم المزود / العيادة الخارجية *'), findsOneWidget);
    expect(find.text('آجل على حساب المزود'), findsOneWidget);

    // Move to Step 2: Test Selection & Smart Device Mapping
    final step2Btn = find.text('التحاليل والأجهزة');
    await tester.ensureVisible(step2Btn);
    await tester.tap(step2Btn);
    await tester.pumpAndSettle();
    expect(find.text('تحديد الكل'), findsOneWidget);
    expect(find.text('سعر التحاليل للرأس الواحد (ر.س)'), findsOneWidget);

    // Select all tests and verify per-test device mapping card renders
    await tester.tap(find.text('تحديد الكل'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ربط كل تحليل بجهازه المختص'), findsOneWidget);
  });

  testWidgets('LabReportsScreen preview renders official AlMabadiDocumentFrame & VisitDetailScreen supports Obstetrics and Herd Doctor pricing',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 1. LabReportsScreen preview renders official AlMabadiDocumentFrame
    await tester.pumpWidget(_wrapScreen(const Scaffold(body: LabReportsScreen())));
    await tester.pumpAndSettle();

    final previewBtn = find.byTooltip('معاينة التقرير').first;
    await tester.ensureVisible(previewBtn);
    await tester.tap(previewBtn);
    await tester.pumpAndSettle();
    expect(find.byType(AlMabadiDocumentFrame), findsOneWidget);

    // Close preview modal
    await tester.tap(find.text('إغلاق').last);
    await tester.pumpAndSettle();

    // 2. VisitDetailScreen renders Operations & Obstetrics section + herd doctor pricing dialog
    await tester.pumpWidget(_wrapScreen(VisitDetailScreen(
      visitData: const {
        'id': 88,
        'customerName': 'سالم المطيري',
        'phone': '0554433221',
        'animal': 'قطيع أغنام نعيمي (10 رؤوس)',
        'species': 'الأغنام والماعز',
        'animalCount': 10,
        'selectionMode': 'herd',
      },
    )));
    await tester.pumpAndSettle();
    expect(find.textContaining('العمليات الجراحية والولادة'), findsOneWidget);

    // Open Obstetrics & Operations dialog and verify herd doctor pricing
    await tester.tap(find.text('العمليات والولادة'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة عملية جراحية / ولادة :'), findsOneWidget);
    expect(find.text('تسعير العملية للرأس (تعديل الطبيب) :'), findsOneWidget);
  });

  testWidgets('LabReportsScreen preview renders per-animal HerdAnimalsReportTable for 10-head herd',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final labProv = LabProvider();
    labProv.addOrder(
      LabSampleOrder(
        id: 'HERD-10-TEST',
        barcode: 'SMP-HERD-10-TEST',
        invoiceId: 'INV-HERD-10-TEST',
        patientName: 'قطيع أغنام / مواشي (عدد 10 رأس)',
        speciesOrType: 'الأغنام والماعز',
        doctorName: 'د. طارق الحكيم',
        testCategory: 'اختبار البروسيلا',
        deviceName: 'ELISA Reader',
        orderDate: DateTime(2026, 9, 15),
        status: SampleStatus.approved,
        approvedBy: 'د. طارق الحكيم',
        results: [
          TestResultParameter(
            code: 'BRU',
            nameAr: 'البروسيلا',
            nameEn: 'Brucella',
            value: 0,
            unit: 'S/P',
            minRef: 0,
            maxRef: 1,
            textResult: '(- VE) سلبية',
            statusLabel: 'سليمة',
          ),
        ],
        patientInfo: const VetPatientInfo(
          animalName: 'قطيع أغنام / مواشي',
          species: 'الأغنام والماعز',
          breed: 'نعيمي',
          age: '10 رأس',
          gender: 'مختلط / قطيع',
          weight: '-',
          animalScope: 'herd',
          headCount: 10,
        ),
      ),
      customerName: 'عميل القطيع',
      customerPhone: '0550001122',
    );

    await tester.pumpWidget(_wrapScreen(const Scaffold(body: LabReportsScreen()), labProvider: labProv));
    await tester.pumpAndSettle();

    // Filter to the added herd barcode so its preview button is first and visible
    final searchField = find.byType(TextField).first;
    await tester.enterText(searchField, 'SMP-HERD-10-TEST');
    await tester.pumpAndSettle();

    final previewBtn = find.byTooltip('معاينة التقرير').first;
    await tester.ensureVisible(previewBtn);
    await tester.tap(previewBtn);
    await tester.pumpAndSettle();

    expect(find.byType(AlMabadiDocumentFrame), findsOneWidget);
    expect(find.byType(HerdAnimalsReportTable), findsOneWidget);
    expect(find.text('تفاصيل ونتائج كل حيوان في القطيع (10 رأس)'), findsOneWidget);
    expect(find.text('#01'), findsOneWidget);
    expect(find.text('#10'), findsOneWidget);
  });

  testWidgets('TaxInvoiceReceiptDialog renders ServicePendingAlertsBanner and 80-head HerdAnimalsReportTable cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final labProv = LabProvider();
    final vetProv = VeterinaryProvider();
    final invId = vetProv.createDirectInvoice(
      clientName: 'خالد الشمري',
      phone: '0559988776',
      animalName: 'قطيع خيل عربي (عدد 80 رأس)',
      species: 'خيل',
      serviceType: 'خدمة العيادة + خدمة المختبر + خدمة الصيدلية',
      items: [
        {'name': 'تحليل: صورة دم كاملة (80 رأس)', 'qty': 80, 'unitPrice': 150.0, 'total': 12000.0, 'isLabItem': true},
      ],
      animalScope: 'herd',
      headCount: 80,
    );
    labProv.addOrder(
      LabSampleOrder(
        id: 'LAB-UI-80',
        barcode: 'SMP-UI-80',
        invoiceId: invId,
        patientName: 'قطيع خيل عربي (عدد 80 رأس)',
        speciesOrType: 'خيل',
        doctorName: 'د. طارق الحكيم',
        testCategory: 'صورة دم كاملة CBC',
        deviceName: 'Mindray BC-5000 Vet',
        orderDate: DateTime(2026, 9, 20),
        status: SampleStatus.approved,
        testPrice: 12000.0,
        results: [
          TestResultParameter(code: 'WBC', nameAr: 'كريات الدم البيضاء', nameEn: 'WBC', value: 14.8, unit: '10^9/L', minRef: 4, maxRef: 10),
        ],
        patientInfo: const VetPatientInfo(
          animalName: 'قطيع خيل عربي',
          species: 'خيل',
          breed: 'عربي',
          age: '80 رأس',
          gender: 'قطيع',
          weight: '-',
          animalScope: 'herd',
          headCount: 80,
        ),
      ),
      customerName: 'خالد الشمري',
      customerPhone: '0559988776',
    );

    final invMap = vetProv.findInvoiceById(invId)!;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()..authenticateAdminForTest()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider<VeterinaryProvider>.value(value: vetProv),
          ChangeNotifierProvider<LabProvider>.value(value: labProv),
          ChangeNotifierProvider(create: (_) => FinancialProvider()),
          ChangeNotifierProvider(create: (_) => AccountingProvider()),
          ChangeNotifierProvider(create: (_) => CurrencyProvider()),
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
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: TaxInvoiceReceiptDialog(invoice: invMap)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ServicePendingAlertsBanner), findsOneWidget);
    expect(find.textContaining('العيادة البيطرية'), findsWidgets);
    expect(find.textContaining('الصيدلية والمخزون'), findsWidgets);
    expect(find.byType(HerdAnimalsReportTable), findsOneWidget);
    expect(find.text('تفاصيل ونتائج كل حيوان في القطيع (80 رأس)'), findsOneWidget);
  });

  testWidgets('SurgeriesScreen displays operations tab, catalog tab, and same-invoice deferred dialog', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapScreen(const SurgeriesScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('العمليات والولادة المنفذة'), findsOneWidget);
    expect(find.text('دليل أسعار العمليات المرجعي'), findsOneWidget);
    expect(find.text('تسجيل عملية / ولادة على فاتورة'), findsOneWidget);

    await tester.tap(find.text('تسجيل عملية / ولادة على فاتورة'));
    await tester.pumpAndSettle();

    expect(find.textContaining('السداد في أيام أخرى'), findsWidgets);
    expect(find.textContaining('تطبيق لقطيع كامل'), findsOneWidget);
    expect(find.text('اعتماد العملية وإدراجها بالفاتورة'), findsOneWidget);
  });

  testWidgets('InvoicesCollectionScreen filters out 0-SAR open bookings by default until switched', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final vetProv = VeterinaryProvider();
    final openId = vetProv.createDirectInvoice(
      clientName: 'عميل حجز مفتوح للاختبار',
      phone: '0500009999',
      animalName: 'جمل اختبار',
      species: 'جمال',
      serviceType: 'خدمة العيادة',
      items: const [],
    );
    expect(openId, isNotEmpty);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()..authenticateAdminForTest()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider<VeterinaryProvider>.value(value: vetProv),
          ChangeNotifierProvider(create: (_) => LabProvider()),
          ChangeNotifierProvider(create: (_) => FinancialProvider()),
          ChangeNotifierProvider(create: (_) => AccountingProvider()),
          ChangeNotifierProvider(create: (_) => CurrencyProvider()),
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
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: InvoicesCollectionScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('الفواتير المنتهية / الجاهزة'), findsOneWidget);
    expect(find.textContaining('طلبات قيد الخدمة'), findsOneWidget);
    // Open 0-SAR booking invoice card is hidden in 'ready' default filter
    expect(find.text('عميل حجز مفتوح للاختبار  (0500009999)'), findsNothing);

    await tester.tap(find.textContaining('طلبات قيد الخدمة'));
    await tester.pumpAndSettle();
    expect(find.text('عميل حجز مفتوح للاختبار  (0500009999)'), findsOneWidget);
  });

  testWidgets('DailyReservationsScreen pending reservation requires check-in without unconditional clinic button or 150 price', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final vetProv = VeterinaryProvider();
    final pendingIndex = vetProv.reservationsVisitsList.indexWhere((r) => r['status'] == 'معلق');
    expect(pendingIndex, isNonNegative);
    final pendingClient = vetProv.reservationsVisitsList[pendingIndex]['customerName'].toString();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()..authenticateAdminForTest()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider<VeterinaryProvider>.value(value: vetProv),
          ChangeNotifierProvider(create: (_) => LabProvider()),
          ChangeNotifierProvider(create: (_) => FinancialProvider()),
          ChangeNotifierProvider(create: (_) => AccountingProvider()),
          ChangeNotifierProvider(create: (_) => CurrencyProvider()),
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
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: DailyReservationsScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(pendingClient).first);
    await tester.pumpAndSettle();

    expect(find.text('فتح بالعيادة'), findsNothing);
    expect(find.text('إثبات الحضور وتوجيه العميل'), findsOneWidget);
    expect(find.text('150 ر.س'), findsNothing);
  });

  testWidgets('VisitDetailScreen Arabian horse herd (10 heads) avoids dog labels and creates multi-drug mixture deducted from stock', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final vetProv = VeterinaryProvider();
    final panadolBefore = vetProv.getPharmacyAvailableQty('بانادول');
    final amoxBefore = vetProv.getPharmacyAvailableQty('اموكسيسيلين');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()..authenticateAdminForTest()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider<VeterinaryProvider>.value(value: vetProv),
          ChangeNotifierProvider(create: (_) => LabProvider()),
          ChangeNotifierProvider(create: (_) => FinancialProvider()),
          ChangeNotifierProvider(create: (_) => AccountingProvider()),
          ChangeNotifierProvider(create: (_) => CurrencyProvider()),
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
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: VisitDetailScreen(
              visitData: const {
                'id': 1005,
                'customerName': 'hanafy',
                'phone': '01159353515',
                'animal': 'قطيع خيل عربي (عدد 10 رأس)',
                'animalCount': 10,
                'selectionMode': 'herd',
                'linkedInvoiceId': '',
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify bug #1 fix: no wrong 'كلب', 'كلب بولدوغ', 'ذكر', '23 كيلوجرام' shown for Arabian horse herd
    expect(find.textContaining('خيل عربي'), findsWidgets);
    expect(find.text('كلب'), findsNothing);
    expect(find.text('كلب بولدوغ'), findsNothing);
    expect(find.text('ذكر'), findsNothing);
    expect(find.text('23 كيلوجرام'), findsNothing);

    // Open therapeutic mixture dialog (section 'خلطة علاجية')
    final mixtureTitleFinder = find.textContaining('خلطة علاجية').first;
    await tester.ensureVisible(mixtureTitleFinder);
    await tester.pumpAndSettle();
    final mixtureHeaderRow = find.ancestor(of: mixtureTitleFinder, matching: find.byType(Row)).first;
    final mixtureAddBtn = find.descendant(of: mixtureHeaderRow, matching: find.byIcon(Icons.add));
    expect(mixtureAddBtn, findsOneWidget);
    await tester.tap(mixtureAddBtn);
    await tester.pumpAndSettle();

    expect(find.textContaining('إضافة خلطة علاجية'), findsOneWidget);

    // Select & stage 2 medicines via barcode scan bar inside the mixture dialog
    final scanFields = find.byWidgetPredicate(
      (w) => w is TextField && (w.decoration?.hintText ?? '').contains('امسح باركود الدواء'),
    );
    expect(scanFields, findsOneWidget);

    await tester.enterText(scanFields, '6281001000011');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.enterText(scanFields, '6281001000028');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    // Submit both medicines together (1 per head * 10 heads = 10 each)
    final submitBtnFinder = find.textContaining('حفظ وإرسال إلى الصيدلية');
    await tester.ensureVisible(submitBtnFinder);
    await tester.tap(submitBtnFinder);
    await tester.pumpAndSettle();

    // Verify consolidated order created in Pharmacy with both drugs (10 units each)
    final createdOrder = vetProv.pharmacyOrdersList.firstWhere((o) => o['bookingNo'] == '1005');
    final meds = createdOrder['prescribedMedicines'] as List;
    expect(meds.length, equals(2));
    expect(meds[0]['name'], equals('بانادول'));
    expect(meds[0]['qty'], equals(10));
    expect(meds[1]['name'], equals('اموكسيسيلين'));
    expect(meds[1]['qty'], equals(10));

    // Dispense at Pharmacy & verify BOTH mixture components deducted from stock
    final dispenseRes = vetProv.dispensePharmacyOrder(createdOrder['id'].toString());
    expect(dispenseRes['ok'], isTrue);
    expect(vetProv.getPharmacyAvailableQty('بانادول'), equals(panadolBefore - 10));
    expect(vetProv.getPharmacyAvailableQty('اموكسيسيلين'), equals(amoxBefore - 10));
  });
}
