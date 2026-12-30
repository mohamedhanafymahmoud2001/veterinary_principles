import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../prov/accounting_provider.dart';
import '../prov/analytic_provider.dart';
import '../prov/auth_provider.dart';
import '../prov/currency_provider.dart';
import '../prov/financial_provider.dart';
import '../prov/lab_provider.dart';
import '../prov/veterinary_provider.dart';
import '../prov/website_settings_provider.dart';
import 'app_storage_service.dart';
import 'lan_workspace.dart';

class ErpWorkspace extends LanWorkspace {
  final AuthProvider auth;
  ErpWorkspace._(
    this.auth, {
    required super.prepare,
    required super.read,
    required super.apply,
    required super.settle,
    required super.changes,
  }) {
    auth.addListener(_checkSession);
  }
  void _checkSession() {
    if (!auth.isAuthenticated ||
        auth.currentUserRole == 'عميل' ||
        (mode == WorkspaceMode.hosting && !canHost)) {
      stop();
    }
  }

  bool get canHost =>
      ['مدير النظام', 'مدير فرع'].contains(auth.currentUserRole);

  @override
  void dispose() {
    auth.removeListener(_checkSession);
    super.dispose();
  }

  factory ErpWorkspace.create(BuildContext context) {
    final store = AppStorageService.instance;
    final auth = context.read<AuthProvider>();
    final vet = context.read<VeterinaryProvider>();
    final lab = context.read<LabProvider>();
    final financial = context.read<FinancialProvider>();
    final accounting = context.read<AccountingProvider>();
    final analytic = context.read<AnalyticProvider>();
    final currency = context.read<CurrencyProvider>();
    final site = context.read<WebsiteSettingsProvider>();
    final parts = <String, (VoidCallback, VoidCallback)>{
      'lab': (lab.saveWorkspace, lab.reloadWorkspace),
      'clinic': (vet.saveWorkspace, vet.reloadWorkspace),
      'financial': (financial.saveWorkspace, financial.reloadWorkspace),
      'accounting': (accounting.saveWorkspace, accounting.reloadWorkspace),
      'analytic': (analytic.saveWorkspace, analytic.reloadWorkspace),
      'currency': (currency.saveWorkspace, currency.reloadWorkspace),
      'website': (site.saveWorkspace, site.reloadWorkspace),
    };
    return ErpWorkspace._(
      auth,
      prepare: () async {
        if (!store.isInitialized ||
            !auth.isAuthenticated ||
            auth.currentUserRole == 'عميل') {
          throw Exception('يلزم حساب موظف وقاعدة محلية متاحة');
        }
        for (final item in parts.values) {
          item.$1();
        }
        await store.flushNow();
      },
      read: store.snapshot,
      apply: (data, backup) => store.applyWorkspace(data, (keys) {
        for (final part in parts.entries) {
          if (keys.contains(part.key)) part.value.$2();
        }
      }, backupFirst: backup),
      settle: store.settleWorkspace,
      changes: store.workspaceChanges.stream,
    );
  }
}
