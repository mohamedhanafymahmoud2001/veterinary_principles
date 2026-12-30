import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/services/erp_workspace.dart';
import 'package:veterinary_principles/view/erp/local_workspace_dialog.dart';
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
import 'package:veterinary_principles/view/erp/medical_tests/lab_audit_log_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_branches_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_device_integration_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_doctor_verification_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_hl7_astm_viewer_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_hub_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_invoice_results_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_kpi_dashboard_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_qc_management_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_reagents_consumables_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_reception_data_entry_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_reports_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/lab_test_definitions_screen.dart';
import 'package:veterinary_principles/view/erp/medical_tests/medical_tests_screen.dart';

Widget _wrapApp(Widget child, Size size) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => VeterinaryProvider()),
      ChangeNotifierProvider(create: (_) => LabProvider()),
      ChangeNotifierProvider(create: (_) => FinancialProvider()),
      ChangeNotifierProvider(create: (_) => AccountingProvider()),
      ChangeNotifierProvider(create: (_) => AnalyticProvider()),
      ChangeNotifierProvider(create: (_) => CurrencyProvider()),
      ChangeNotifierProvider(create: (_) => WebsiteSettingsProvider()),
      ChangeNotifierProvider(create: ErpWorkspace.create),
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
  final screens = <String, Widget>{
    'LocalWorkspaceDialog': const LocalWorkspaceDialog(),
    'LabHubScreen': const LabHubScreen(),
    'LabReceptionDataEntryScreen': const LabReceptionDataEntryScreen(),
    'LabDoctorVerificationScreen': const LabDoctorVerificationScreen(),
    'LabDeviceIntegrationScreen': const LabDeviceIntegrationScreen(),
    'LabHL7ASTMViewerScreen': const LabHL7ASTMViewerScreen(),
    'LabInvoiceResultsScreen': const LabInvoiceResultsScreen(),
    'LabReportsScreen': const LabReportsScreen(),
    'LabQCManagementScreen': const LabQCManagementScreen(),
    'LabReagentsConsumablesScreen': const LabReagentsConsumablesScreen(),
    'LabTestDefinitionsScreen': const LabTestDefinitionsScreen(),
    'MedicalTestsScreen': const MedicalTestsScreen(),
    'LabKpiDashboardScreen': const LabKpiDashboardScreen(),
    'LabBranchesScreen': const LabBranchesScreen(),
    'LabAuditLogScreen': const LabAuditLogScreen(),
  };

  for (final size in [const Size(375, 667), const Size(1280, 800)]) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} renders at ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_wrapApp(entry.value, size));
        await tester.pumpAndSettle();
      });
    }
  }
}
