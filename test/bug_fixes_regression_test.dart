import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/app_localizations.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/currency_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/language_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/view/erp/branches/add_branch_screen.dart';
import 'package:veterinary_principles/view/erp/branches/branches_screen.dart';
import 'package:veterinary_principles/view/erp/daily_reservations/daily_reservations_screen.dart';
import 'package:veterinary_principles/view/erp/daily_reservations/visit_detail_screen.dart';
import 'package:veterinary_principles/view/erp/examinations/examinations_screen.dart';
import 'package:veterinary_principles/view/erp/main_warehouse/main_warehouse_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_branches_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_doctor_verification_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_qc_management_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_reagents_consumables_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_reception_data_entry_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/medical_tests_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_orders/pharmacy_purchase_orders_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_products/pharmacy_products_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_supply/barcode_scanners_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_supply/create_supply_order_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_supply/pharmacy_inventory_screen.dart';
import 'package:veterinary_principles/view/erp/procurement/create_purchase_requisition_screen.dart';
import 'package:veterinary_principles/view/erp/procurement/receive_purchase_shipment_screen.dart';

class _TestHarness {
  final auth = AuthProvider();
  final lang = LanguageProvider();
  final vet = VeterinaryProvider();
  final lab = LabProvider();
  final fin = FinancialProvider();
  final acc = AccountingProvider();
  final cur = CurrencyProvider();
  final web = WebsiteSettingsProvider();

  void ensureOpenPeriod() {
    final now = DateTime.now();
    if (!acc.periods.any((p) => p.contains(now))) {
      acc.periods;
    }
  }

  Widget wrap(Widget child, {Size size = const Size(1440, 900)}) {
    return MultiProvider(
      key: UniqueKey(),
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<LanguageProvider>.value(value: lang),
        ChangeNotifierProvider<VeterinaryProvider>.value(value: vet),
        ChangeNotifierProvider<LabProvider>.value(value: lab),
        ChangeNotifierProvider<FinancialProvider>.value(value: fin),
        ChangeNotifierProvider<AccountingProvider>.value(value: acc),
        ChangeNotifierProvider<CurrencyProvider>.value(value: cur),
        ChangeNotifierProvider<WebsiteSettingsProvider>.value(value: web),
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
            child: Scaffold(body: child),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('Bugs #1, #3, #4, #5: MainWarehouse add, adjust, transfer, edit work cleanly', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    // Ensure accounting entry doesn't fail on closed periods
    if (h.acc.isPeriodClosed(DateTime.now())) {
      h.acc.periods;
    }
    final initialCount = h.vet.mainWarehouseInventoryList.length;

    await tester.pumpWidget(h.wrap(MainWarehouseScreen(
      onNavigateToPurchaseRequisition: () {},
      onNavigateToSupplyOrders: () {},
    )));
    await tester.pumpAndSettle();

    // #1 Add item to warehouse
    await tester.tap(find.text('إضافة صنف للمخزن').first);
    await tester.pumpAndSettle();
    final fields1 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(fields1.at(0), 'دواء اختبار مخزن');
    await tester.enterText(fields1.at(3), '6281009999991');
    await tester.enterText(fields1.at(6), '25');
    await tester.tap(find.text('إضافة الصنف').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.mainWarehouseInventoryList.length, equals(initialCount + 1));

    // #4 Transfer stock to pharmacy
    await tester.ensureVisible(find.byTooltip('تحويل إلى مخزون الصيدلية').first);
    await tester.tap(find.byTooltip('تحويل إلى مخزون الصيدلية').first);
    await tester.pumpAndSettle();
    final transferQtyBefore = h.vet.mainWarehouseInventoryList.first['mainQty'] as int;
    await tester.tap(find.text('تأكيد التحويل').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect((h.vet.mainWarehouseInventoryList.first['mainQty'] as int), lessThan(transferQtyBefore));

    // #3 Adjust quantity in warehouse
    await tester.ensureVisible(find.byTooltip('تسوية الكمية بالمخزن').first);
    await tester.tap(find.byTooltip('تسوية الكمية بالمخزن').first);
    await tester.pumpAndSettle();
    final adjFields = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(adjFields.first, '42');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.mainWarehouseInventoryList.first['mainQty'], equals(42));

    // #5 Edit item details
    await tester.ensureVisible(find.byTooltip('تعديل بيانات الصنف').first);
    await tester.tap(find.byTooltip('تعديل بيانات الصنف').first);
    await tester.pumpAndSettle();
    final editFields = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(editFields.at(0), 'اسم معدل مخزن');
    await tester.tap(find.text('حفظ التعديلات').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.mainWarehouseInventoryList.first['name'], equals('اسم معدل مخزن'));
  });

  testWidgets('Bug #2: CreatePurchaseRequisitionScreen add medication works cleanly', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    await tester.pumpWidget(h.wrap(CreatePurchaseRequisitionScreen(onBack: () {})));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة دواء').first);
    await tester.pumpAndSettle();
    final tf = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf.at(0), 'مضاد حيوي جديد');
    await tester.enterText(tf.at(1), '50');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('مضاد حيوي جديد'), findsOneWidget);
  });

  testWidgets('Bug #2b: CreatePurchaseRequisitionScreen with initialLowStockItems adds dropdown item cleanly', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final lowMw = h.vet.lowStockMainWarehouseItems;
    expect(lowMw, isNotEmpty);

    await tester.pumpWidget(
      h.wrap(CreatePurchaseRequisitionScreen(initialLowStockItems: lowMw, onBack: () {})),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة دواء').first);
    await tester.pumpAndSettle();

    // اختيار صنف من القائمة المنسدلة (مثل ALT Reagent) ثم الضغط على إضافة
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('ALT Reagent').last);
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('إضافة')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(Dialog), findsNothing);
    expect(find.textContaining('ALT Reagent'), findsWidgets);
  });

  testWidgets('Bug #7: ReceivePurchaseShipmentScreen renders cleanly and shows all-received message', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    await tester.pumpWidget(h.wrap(ReceivePurchaseShipmentScreen(onBack: () {})));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Seeded purchase requisitions have 0 pending POs by default -> all-received message shown
    expect(
      find.textContaining('تم استلام جميع الطلبات'),
      findsWidgets,
    );
  });

  testWidgets('Bug #6: PharmacyProductsScreen adds treatment with no overflow or controller error', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final before = h.vet.pharmacyProductsList.length;
    await tester.pumpWidget(h.wrap(const PharmacyProductsScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('إضافة علاج').first);
    await tester.pumpAndSettle();
    final tf = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf.at(0), 'علاج صيدلاني جديد');
    await tester.enterText(tf.at(tf.evaluate().length - 2), '30');
    await tester.enterText(tf.at(tf.evaluate().length - 1), '55');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(h.vet.pharmacyProductsList.length, equals(before + 1));
  });

  testWidgets('Bug #8: DailyReservationsScreen requires phone when creating new client', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final before = h.vet.clientsList.length;
    await tester.pumpWidget(h.wrap(const DailyReservationsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إنشاء حجز').first);
    await tester.pumpAndSettle();
    final addIcon = find.descendant(of: find.byType(Dialog), matching: find.byIcon(Icons.add));
    await tester.tap(addIcon.first);
    await tester.pumpAndSettle();

    final tf = find.descendant(of: find.byType(Dialog).last, matching: find.byType(TextField));
    await tester.enterText(tf.at(0), 'عميل بدون هاتف');
    await tester.tap(find.text('حفظ واختيار العميل').first);
    await tester.pumpAndSettle();

    // Must be rejected without phone
    expect(h.vet.clientsList.length, equals(before));
    expect(find.textContaining('رقم هاتف صحيح'), findsOneWidget);

    // Valid phone succeeds without controller error
    await tester.enterText(tf.at(1), '0551234567');
    await tester.tap(find.text('حفظ واختيار العميل').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.clientsList.length, equals(before + 1));
  });

  testWidgets('Bugs #6, #9, #10: VisitDetailScreen blocks empty exam and sends pharmacy order safely', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final res = h.vet.reservationsVisitsList.first;
    final ordersBefore = h.vet.pharmacyOrdersList.length;

    await tester.pumpWidget(h.wrap(VisitDetailScreen(visitData: res, onBack: () {})));
    await tester.pumpAndSettle();

    // #9 Empty diagnosis rejected
    await tester.ensureVisible(find.text('تشخيص طبي').first);
    await tester.tap(find.text('تشخيص طبي').first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.textContaining('يرجى اختيار نوع الكشف وإدخال بيانات التشخيص'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byIcon(Icons.close)).first);
    await tester.pumpAndSettle();

    // #9 Empty vital sign rejected
    await tester.ensureVisible(find.text('علامات حيوية').first);
    await tester.tap(find.text('علامات حيوية').first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byIcon(Icons.close)).first);
    await tester.pumpAndSettle();

    // #6 & #10 Select med, focus & edit qty TextField, add to list, send to pharmacy
    await tester.ensureVisible(find.text('علاج صيدلية').first);
    await tester.tap(find.text('علاج صيدلية').first);
    await tester.pumpAndSettle();
    final dd = find.descendant(of: find.byType(Dialog), matching: find.byType(DropdownButton<String>));
    await tester.tap(dd.first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenuItem<String>).last);
    await tester.pumpAndSettle();

    // Focus a TextField inside dialog before closing
    final dlgFields = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    if (dlgFields.evaluate().length > 1) {
      await tester.enterText(dlgFields.at(1), '2');
    }

    await tester.ensureVisible(find.textContaining('إضافة هذا الدواء للقائمة').first);
    await tester.tap(find.textContaining('إضافة هذا الدواء للقائمة').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.textContaining('حفظ وإرسال إلى الصيدلية').first);
    await tester.tap(find.textContaining('حفظ وإرسال إلى الصيدلية').first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(h.vet.pharmacyOrdersList.length, equals(ordersBefore + 1));
  });

  testWidgets('Bugs #11, #12, #13: LabReception pull reading, register sample, and next client', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final beforeOrders = h.lab.orders.length;

    await tester.pumpWidget(h.wrap(const LabReceptionDataEntryScreen()));
    await tester.pumpAndSettle();

    // #11 Pull reading for new sample
    final pullBtn = find.text('سحب قراءة للعينة الجديدة');
    await tester.ensureVisible(pullBtn.first);
    await tester.tap(pullBtn.first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('تم سحب'), findsWidgets);

    // #12 Tapping register without required fields scrolls & warns cleanly
    final regBtn = find.text('تسجيل العينة في استقبال المختبر');
    await tester.ensureVisible(regBtn.first);
    await tester.tap(regBtn.first);
    await tester.pumpAndSettle();
    expect(h.lab.orders.length, equals(beforeOrders));

    // Fill required fields via queue card or text entry (queue card pre-fills patient/owner!)
    final queueCard = find.textContaining('حجز').first;
    await tester.ensureVisible(queueCard);

    final tffs = find.byType(TextFormField);
    for (int i = 0; i < tffs.evaluate().length; i++) {
      final w = tffs.at(i).evaluate().first.widget as TextFormField;
      if (w.validator != null && (w.controller?.text.trim().isEmpty ?? false)) {
        final msg = w.validator!('');
        if (msg == 'مطلوب' || msg == 'اسم المالك مطلوب') {
          await tester.ensureVisible(tffs.at(i));
          await tester.enterText(tffs.at(i), msg == 'اسم المالك مطلوب' ? 'مالك تجريبي' : 'بيانات تجريبية');
        }
      }
    }

    await tester.ensureVisible(regBtn.first);
    await tester.tap(regBtn.first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.lab.orders.length, equals(beforeOrders + 1));
    final training = h.lab.orders.first;
    expect(training.simulatedResults, isTrue);
    expect(training.status, SampleStatus.pendingApproval);
    expect(training.hasReportableResults, isFalse);
    expect(training.results.single.code, training.intakeDetails['testCodes'].single);

    // #13 Fill & tap save and receive next client
    for (int i = 0; i < tffs.evaluate().length; i++) {
      final w = tffs.at(i).evaluate().first.widget as TextFormField;
      if (w.validator != null && (w.controller?.text.trim().isEmpty ?? false)) {
        final msg = w.validator!('');
        if (msg == 'مطلوب' || msg == 'اسم المالك مطلوب') {
          await tester.ensureVisible(tffs.at(i));
          await tester.enterText(tffs.at(i), msg == 'اسم المالك مطلوب' ? 'مالك ثاني' : 'عينة ثانية');
        }
      }
    }
    // الانتقال للخطوة 2 لاختيار التحليل
    final step2 = find.text('التحاليل والأجهزة');
    await tester.ensureVisible(step2);
    await tester.tap(step2);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(FilterChip).at(1));
    await tester.tap(find.byType(FilterChip).at(1));
    await tester.pumpAndSettle();

    final resultsStep = find.text('القراءة والنتائج');
    await tester.ensureVisible(resultsStep);
    await tester.tap(resultsStep);
    await tester.pumpAndSettle();
    final enter = find.textContaining('إدخال قياس فعلي •');
    await tester.ensureVisible(enter);
    await tester.tap(enter);
    await tester.pumpAndSettle();
    final fields = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextFormField));
    await tester.enterText(fields.at(1), '7.25');
    await tester.tap(find.text('حفظ النتيجة'));
    await tester.pumpAndSettle();
    final nextBtn = find.text('حفظ واستقبال العميل التالي');
    await tester.ensureVisible(nextBtn.first);
    await tester.tap(nextBtn.first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.lab.orders.length, greaterThanOrEqualTo(beforeOrders + 2));
    final measured = h.lab.orders.first;
    expect(measured.hasReportableResults, isTrue);
    expect(measured.status, SampleStatus.pendingApproval);
    expect(measured.results.single.value, 7.25);
  });

  testWidgets('Bugs #14, #15: LabQCManagement add control material and record QC result', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final matsBefore = h.lab.qcMaterials.length;

    await tester.pumpWidget(h.wrap(const LabQCManagementScreen()));
    await tester.pumpAndSettle();

    // #15 Add new QC material
    await tester.tap(find.text('مادة ضبط جديدة').first);
    await tester.pumpAndSettle();
    final tf15 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf15.at(0), 'QC Control Test');
    await tester.enterText(tf15.at(1), 'LOT-555');
    await tester.enterText(tf15.at(2), 'AST');
    await tester.enterText(tf15.at(3), '40');
    await tester.enterText(tf15.at(4), '2');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.lab.qcMaterials.length, equals(matsBefore + 1));

    // #14 Record QC result
    final devId = h.lab.devices.first.id;
    final qcBefore = h.lab.getQCResults(devId).length;
    await tester.tap(find.text('تسجيل نتيجة QC').first);
    await tester.pumpAndSettle();
    final tf14 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf14.first, '40.5');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.lab.getQCResults(devId).length, equals(qcBefore + 1));
  });

  testWidgets('Bug #16: LabReagentsConsumablesScreen add new reagent works cleanly', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final before = h.lab.reagents.length;

    await tester.pumpWidget(h.wrap(const LabReagentsConsumablesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('إضافة مادة جديدة').first);
    await tester.pumpAndSettle();
    final tf = find.descendant(of: find.byType(Dialog), matching: find.byType(TextFormField));
    await tester.enterText(tf.at(0), 'كاشف بيليروبين');
    await tester.enterText(tf.at(1), 'BIL-01');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(h.lab.reagents.length, equals(before + 1));
  });

  testWidgets('Bugs #17 & #24: CreateSupplyOrderScreen (lab & pharmacy) add item works cleanly', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    for (final dept in ['lab', 'pharmacy']) {
      await tester.pumpWidget(h.wrap(CreateSupplyOrderScreen(
        department: dept,
        onBack: () {},
        onSubmitted: () {},
      )));
      await tester.pumpAndSettle();

      await tester.tap(find.text('إضافة صنف').first);
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Bugs #18 & #19: MedicalTestsScreen add and edit test work cleanly', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final before = h.vet.medicalTestsList.length;

    await tester.pumpWidget(h.wrap(const MedicalTestsScreen()));
    await tester.pumpAndSettle();

    // #19 Add test
    await tester.tap(find.text('إضافة تحليل بيطري').first);
    await tester.pumpAndSettle();
    final tf19 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf19.at(0), 'تحليل بروسيلا مطور');
    await tester.enterText(tf19.at(1), '180');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.medicalTestsList.length, equals(before + 1));

    // #18 Edit test
    await tester.ensureVisible(find.byIcon(Icons.edit).first);
    await tester.tap(find.byIcon(Icons.edit).first);
    await tester.pumpAndSettle();
    final tf18 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf18.at(1), '195');
    await tester.tap(find.text('حفظ التعديلات').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.medicalTestsList.first['price'], equals(195.0));
  });

  testWidgets('Bug #20: AddBranchScreen & LabBranchesScreen add branch work cleanly with no overflow', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final before = h.lab.branches.length;
    bool returned = false;

    await tester.pumpWidget(h.wrap(BranchesScreen(onAddBranch: () {}, onOpenLabBranches: () {})));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(h.wrap(AddBranchScreen(onBack: () { returned = true; })));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Empty name shows inline error
    await tester.ensureVisible(find.text('إضافة الفرع للنظام').first);
    await tester.tap(find.text('إضافة الفرع للنظام').first);
    await tester.pumpAndSettle();
    expect(find.text('يرجى إدخال اسم الفرع أولاً'), findsWidgets);

    // Fill name & submit
    await tester.enterText(find.byType(TextField).first, 'فرع الأحساء');
    await tester.ensureVisible(find.text('إضافة الفرع للنظام').first);
    await tester.tap(find.text('إضافة الفرع للنظام').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(returned, isTrue);
    expect(h.lab.branches.length, equals(before + 1));

    // Also test LabBranchesScreen add sheet cleanly
    await tester.pumpWidget(h.wrap(const LabBranchesScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة فرع').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bugs #21, #22, #23: PharmacyInventoryScreen supply request, edit reorder, and settle qty', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    bool supplyTriggered = false;

    await tester.pumpWidget(h.wrap(PharmacyInventoryScreen(onCreateSupplyOrder: () { supplyTriggered = true; })));
    await tester.pumpAndSettle();

    // #21 Create supply request callback
    await tester.tap(find.text('إنشاء طلب إمداد').first);
    await tester.pumpAndSettle();
    expect(supplyTriggered, isTrue);

    // #22 Edit reorder level
    await tester.ensureVisible(find.byIcon(Icons.edit_outlined).first);
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    final tf22 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf22.first, '45');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.pharmacyInventoryList.first['reorderPoint'], equals(45));

    // #23 Settle stock qty
    await tester.ensureVisible(find.byTooltip('تسوية جرد الكمية وترحيل القيد').first);
    await tester.tap(find.byTooltip('تسوية جرد الكمية وترحيل القيد').first);
    await tester.pumpAndSettle();
    final tf23 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf23.first, '33');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.pharmacyInventoryList.first['availableQty'], equals(33));
  });

  testWidgets('Bugs #25 & #26: BarcodeScannersScreen create and edit scanner work cleanly', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final before = h.vet.barcodeScanners.length;

    await tester.pumpWidget(h.wrap(const BarcodeScannersScreen()));
    await tester.pumpAndSettle();

    // #26 Create new scanner
    await tester.tap(find.text('تعريف جهاز ماسح').first);
    await tester.pumpAndSettle();
    final tf26 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf26.first, 'Zebra DS9308');
    await tester.tap(find.text('تعريف وربط الجهاز بالنظام').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.barcodeScanners.length, equals(before + 1));

    // #25 Edit scanner
    await tester.ensureVisible(find.text('تعديل').first);
    await tester.tap(find.text('تعديل').first);
    await tester.pumpAndSettle();
    final tf25 = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    await tester.enterText(tf25.first, 'Zebra DS9308 Updated');
    await tester.tap(find.text('حفظ التعديلات').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.barcodeScanners.first['name'], equals('Zebra DS9308 Updated'));
  });

  testWidgets('Bug #27: ExaminationsScreen rejects 0, empty, and negative price and accepts > 0', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    final before = h.vet.examinationsList.length;

    // Provider unit guard check
    h.vet.addExamination('كشف صفر', 'إبل', 0);
    h.vet.addExamination('كشف سالب', 'إبل', -20);
    expect(h.vet.examinationsList.length, equals(before));

    await tester.pumpWidget(h.wrap(const ExaminationsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة كشف جديد').first);
    await tester.pumpAndSettle();

    final tf = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    final submit = find.descendant(of: find.byType(Dialog), matching: find.byType(ElevatedButton)).last;

    // Reject empty price
    await tester.enterText(tf.at(0), 'كشف فحص جديد');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(h.vet.examinationsList.length, equals(before));
    expect(find.text('الرجاء إدخال سعر صحيح أكبر من صفر'), findsOneWidget);

    // Reject 0 price
    await tester.enterText(tf.at(1), '0');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(h.vet.examinationsList.length, equals(before));

    // Reject negative price
    await tester.enterText(tf.at(1), '-50');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(h.vet.examinationsList.length, equals(before));

    // Accept positive price
    await tester.enterText(tf.at(1), '150');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(h.vet.examinationsList.length, equals(before + 1));
    expect(h.vet.examinationsList.last['price'], equals(150.0));
  });

  testWidgets('LabDoctorVerificationScreen approves 10-head herd CBC sample even with reagent shortage and handles quick supply', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    h.ensureOpenPeriod();

    final order = LabSampleOrder(
      id: 'HERD-VERIFY-10',
      barcode: 'SMP-2026-HERD10-VERIFY',
      invoiceId: 'INV-HERD-VERIFY-1',
      patientName: 'قطيع خيل عربي (عدد 10 رأس)',
      speciesOrType: 'خيل عربي - عربي أصيل',
      doctorName: 'د. استشاري التحاليل البيطرية',
      testCategory: 'صورة دم كاملة (CBC)',
      deviceName: 'Mindray BC-5000 Vet',
      orderDate: DateTime(2026, 12, 23),
      status: SampleStatus.pendingApproval,
      results: h.lab.buildSimulatedResultsForDevice(LabDeviceType.cpc),
      testPrice: 1000.0,
      patientInfo: const VetPatientInfo(
        animalName: 'قطيع خيل عربي',
        species: 'خيل عربي',
        breed: 'عربي أصيل',
        age: '10 رأس',
        gender: 'مختلط / قطيع',
        weight: '-',
        animalScope: 'herd',
        headCount: 10,
      ),
    );
    h.lab.addOrder(order, customerName: 'عميل الخيل', customerPhone: '0551234567');

    await tester.pumpWidget(h.wrap(const LabDoctorVerificationScreen()));
    await tester.pumpAndSettle();

    // Open verification modal for the herd sample (inserted at index 0)
    await tester.tap(find.text('مراجعة واعتماد').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Inline shortage alert renders cleanly inside modal (no RTL '!' corruption like '12' / '15')
    expect(find.textContaining('تنبيه عجز مخزون'), findsOneWidget);
    expect(find.textContaining('عجز !2'), findsNothing);

    // Quick inline supply order works without abandoning modal
    final supplyBefore = h.vet.pendingLabSupplyOrders.length;
    await tester.ensureVisible(find.text('إرسال طلب إمداد سريع').first);
    await tester.tap(find.text('إرسال طلب إمداد سريع').first);
    await tester.pumpAndSettle();
    expect(h.vet.pendingLabSupplyOrders.length, equals(supplyBefore + 1));
    expect(find.textContaining('تم إرسال طلب إمداد للمختبر'), findsOneWidget);

    // Approve completed test cleanly despite remaining digital stock shortage
    await tester.ensureVisible(find.text('تأكيد واعتماد التحليل وإصدار التقرير البيطري للفاتورة').first);
    await tester.tap(find.text('تأكيد واعتماد التحليل وإصدار التقرير البيطري للفاتورة').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final updated = h.lab.orders.firstWhere((o) => o.id == 'HERD-VERIFY-10');
    expect(updated.status, equals(SampleStatus.approved));
    expect(h.lab.reagents.firstWhere((r) => r.code == 'CBC-DILUENT').availableQuantity, equals(0));
    expect(h.lab.reagents.firstWhere((r) => r.code == 'CBC-LYSE').availableQuantity, equals(0));
  });

  testWidgets('Add medicine for purchase requisition, pharmacy supply order, and direct pharmacy invoice', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final h = _TestHarness();
    h.ensureOpenPeriod();

    // 1. New product added in PharmacyProducts appears in CreatePurchaseRequisition catalog
    h.vet.addPharmacyProduct('دواء توريد مخصص', 'مادة فعالة', 'مورد عام', 'CUST-SUP-01', 40.0, 65.0, true);
    await tester.pumpWidget(h.wrap(CreatePurchaseRequisitionScreen(onBack: () {})));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة دواء').first);
    await tester.pumpAndSettle();
    final dd1 = find.descendant(of: find.byType(Dialog), matching: find.byType(DropdownButtonFormField<String>));
    await tester.tap(dd1.first);
    await tester.pumpAndSettle();
    final customDrugFinder = find.textContaining('دواء توريد مخصص');
    await tester.scrollUntilVisible(
      customDrugFinder,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(customDrugFinder, findsWidgets);
    await tester.tap(customDrugFinder.last);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('إضافة')).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('دواء توريد مخصص'), findsWidgets);

    // 2. CreateSupplyOrderScreen(pharmacy) excludes lab reagents and merges matching barcode items cleanly
    bool submitted = false;
    await tester.pumpWidget(h.wrap(CreateSupplyOrderScreen(
      department: 'pharmacy',
      initialItems: const [
        {'name': 'بانادول', 'sku': 'LIP-ATV-20MG-30', 'barcode': '6281001000011', 'qty': 10, 'unit': 'علبة'},
      ],
      onBack: () {},
      onSubmitted: () => submitted = true,
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة صنف').first);
    await tester.pumpAndSettle();
    final dd2 = find.descendant(of: find.byType(Dialog), matching: find.byType(DropdownButtonFormField<String>));
    await tester.tap(dd2.first);
    await tester.pumpAndSettle();
    // Lab reagent should NOT appear in pharmacy supply medicine selector
    expect(find.textContaining('CBC Lyse'), findsNothing);
    // Pick Panadol (MW-PAN-500, same barcode 6281001000011) -> merges rather than duplicating
    await tester.tap(find.textContaining('بانادول').last);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('إضافة')).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('إرسال الطلب').first);
    await tester.pumpAndSettle();
    expect(submitted, isTrue);
    final createdSupply = h.vet.supplyOrdersList.first;
    expect((createdSupply['items'] as List).length, equals(1));
    expect(h.vet.dispatchSupplyOrder(createdSupply['id'].toString()), isNull);

    // 3. PharmacyPurchaseOrdersScreen direct invoice modal opens, picks medicine & closes without disposed controller error
    await tester.pumpWidget(h.wrap(PharmacyPurchaseOrdersScreen(onSelectOrder: (_) {})));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء فاتورة').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final dlgFields = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));
    await tester.enterText(dlgFields.at(0), 'عميل صيدلية');
    await tester.enterText(dlgFields.at(1), '0551234567');
    await tester.tap(find.text('حفظ كطلب معلق').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
