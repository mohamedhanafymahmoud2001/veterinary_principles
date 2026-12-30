import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/al_mabadi_document_frame.dart';
import 'package:veterinary_principles/compnanet/app_localizations.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/analytic_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/currency_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/language_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/view/erp/accounting/accounting_dashboard_screen.dart';
import 'package:veterinary_principles/view/erp/accounting/closing_audit_permissions_screen.dart';
import 'package:veterinary_principles/view/erp/accounting/cost_centers_fixed_assets_screen.dart';
import 'package:veterinary_principles/view/erp/clients/client_subscriptions_screen.dart';
import 'package:veterinary_principles/view/erp/clients/clients_screen.dart';
import 'package:veterinary_principles/view/erp/daily_reservations/daily_reservations_screen.dart';
import 'package:veterinary_principles/view/erp/daily_reservations/visit_detail_screen.dart';
import 'package:veterinary_principles/view/erp/diseases/diseases_screen.dart';
import 'package:veterinary_principles/view/erp/examinations/examinations_screen.dart';
import 'package:veterinary_principles/view/erp/finance/treasury_banks_screen.dart';
import 'package:veterinary_principles/view/erp/hr/payroll_screen.dart';
import 'package:veterinary_principles/view/erp/hr/work_team_screen.dart';
import 'package:veterinary_principles/view/erp/invoices/invoices_collection_screen.dart';
import 'package:veterinary_principles/view/erp/job_roles/job_roles_permissions_screen.dart';
import 'package:veterinary_principles/view/erp/main_warehouse/main_warehouse_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_orders/pharmacy_invoice_detail_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_orders/pharmacy_purchase_orders_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_supply/barcode_scanners_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_supply/main_warehouse_supply_orders_screen.dart';
import 'package:veterinary_principles/view/erp/pharmacy_supply/pharmacy_inventory_screen.dart';
import 'package:veterinary_principles/view/erp/surgeries/surgeries_screen.dart';
import 'package:veterinary_principles/view/erp/vet_visits/vet_visits_screen.dart';

Widget _wrapApp(
  Widget child,
  Size size, {
  VeterinaryProvider? vetProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      if (vetProvider != null)
        ChangeNotifierProvider<VeterinaryProvider>.value(value: vetProvider)
      else
        ChangeNotifierProvider(create: (_) => VeterinaryProvider()),
      ChangeNotifierProvider(create: (_) => LabProvider()),
      ChangeNotifierProvider(create: (_) => FinancialProvider()),
      ChangeNotifierProvider(create: (_) => AccountingProvider()),
      ChangeNotifierProvider(create: (_) => AnalyticProvider()),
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
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
      'VetVisitsScreen renders long multi-service badge and linked invoice without overflow across viewports',
      (tester) async {
    final vetProv = VeterinaryProvider();
    vetProv.addReservationVisit({
      'id': 892,
      'customerName': 'حنفي',
      'phone': '01159353515',
      'status': 'تم الحضور',
      'services': ['خدمة العيادة', 'خدمة المختبر', 'خدمة الصيدلية'],
      'animal': 'قطيع خيل عربي (عدد 70 رأس)',
      'animalName': 'قطيع خيل عربي (عدد 70 رأس)',
      'species': 'خيل',
      'animalCount': 70,
      'linkedInvoiceId': 'INV-2026-1008',
      'date': '2026-12-16',
    });

    for (final size in [const Size(375, 667), const Size(1280, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrapApp(const VetVisitsScreen(), size, vetProvider: vetProv),
      );
      await tester.pumpAndSettle();

      expect(find.text('حنفي'), findsWidgets);
      expect(find.text('INV-2026-1008'), findsOneWidget);
    }
  });

  final erpScreens = <String, Widget Function()>{
    'DailyReservationsScreen': () => const DailyReservationsScreen(),
    'VisitDetailScreen': () => const VisitDetailScreen(),
    'InvoicesCollectionScreen': () => const InvoicesCollectionScreen(),
    'SurgeriesScreen': () => const SurgeriesScreen(),
    'ExaminationsScreen': () => const ExaminationsScreen(),
    'DiseasesScreen': () => const DiseasesScreen(),
    'ClientsScreen': () => const ClientsScreen(),
    'ClientSubscriptionsScreen': () => const ClientSubscriptionsScreen(),
    'ClosingAuditPermissionsScreen': () => const ClosingAuditPermissionsScreen(),
    'CostCentersFixedAssetsScreen': () => const CostCentersFixedAssetsScreen(),
    'AccountingDashboardScreen': () => const AccountingDashboardScreen(),
    'TreasuryBanksScreen': () => const TreasuryBanksScreen(),
    'WorkTeamScreen': () => const WorkTeamScreen(),
    'PayrollScreen': () => const PayrollScreen(),
    'JobRolesPermissionsScreen': () => const JobRolesPermissionsScreen(),
    'PharmacyPurchaseOrdersScreen': () =>
        PharmacyPurchaseOrdersScreen(onSelectOrder: (_) {}),
    'PharmacyInvoiceDetailScreen': () => PharmacyInvoiceDetailScreen(
          orderData: const {
            'id': '1231-0981-1209-6709',
            'prescriptionBarcode': 'RX-1231-0981-1209-6709',
            'clientName': 'hanafy',
            'phone': '01159353515',
            'bookingNo': '1005',
            'animalName': 'قطيع خيل عربي (عدد 10 رأس)',
            'species': 'خيل عربي',
            'headCount': 10,
            'animalScope': 'herd',
            'scopeLabel': 'قطيع (10 رأس)',
            'status': 'قيد الانتظار',
            'prescribedMedicines': [
              {'id': 1, 'name': 'بانادول', 'barcode': '6281001000011', 'qty': 10, 'scannedQty': 4, 'unitPrice': 170.0, 'total': 1700.0},
              {'id': 2, 'name': 'اموكسيسيلين', 'barcode': '6281001000028', 'qty': 10, 'scannedQty': 10, 'unitPrice': 100.0, 'total': 1000.0, 'isMixture': true, 'mixtureName': 'خلطة خيل'},
            ],
            'grandTotal': 2700.0,
          },
          onBack: () {},
        ),
    'BarcodeScannersScreen': () => const BarcodeScannersScreen(),
    'PharmacyInventoryScreen': () =>
        PharmacyInventoryScreen(onCreateSupplyOrder: () {}),
    'MainWarehouseSupplyOrdersScreen': () =>
        MainWarehouseSupplyOrdersScreen(onViewOrder: (_) {}),
    'MainWarehouseScreen': () => MainWarehouseScreen(
          onNavigateToPurchaseRequisition: () {},
          onNavigateToSupplyOrders: () {},
        ),
    'AlMabadiOfficialHeader': () => const SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: AlMabadiOfficialHeader(),
          ),
        ),
  };

  for (final size in [const Size(375, 667), const Size(1280, 800)]) {
    for (final entry in erpScreens.entries) {
      testWidgets(
          '${entry.key} renders without overflow at ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_wrapApp(entry.value(), size));
        await tester.pumpAndSettle();
      });
    }
  }
}
