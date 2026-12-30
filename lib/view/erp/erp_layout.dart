import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../prov/auth_provider.dart';
import '../../prov/financial_provider.dart';
import '../../prov/lab_provider.dart';
import '../../prov/language_provider.dart';
import '../../prov/veterinary_provider.dart';
import '../../compnanet/app_colors.dart';
import 'clients/animals_directory_screen.dart';
import 'branches/branches_screen.dart';
import 'branches/add_branch_screen.dart';
import 'diseases/diseases_screen.dart';
import 'species/species_screen.dart';
import 'examinations/examinations_screen.dart';
import 'surgeries/surgeries_screen.dart';
import 'suppliers/suppliers_screen.dart';
import 'suppliers/supplier_detail_screen.dart';
import 'pharmacy_products/pharmacy_products_screen.dart';
import 'website_settings/website_settings_screen.dart';
import '../../services/erp_workspace.dart';
import '../../services/lan_workspace.dart';
import 'local_workspace_dialog.dart';
import 'job_roles/job_roles_permissions_screen.dart';
import 'daily_reservations/daily_reservations_screen.dart';
import 'daily_reservations/visit_detail_screen.dart';
import 'vet_visits/vet_visits_screen.dart';
import 'pharmacy_supply/pharmacy_inventory_screen.dart';
import 'pharmacy_supply/barcode_scanners_screen.dart';
import 'pharmacy_supply/create_supply_order_screen.dart';
import 'pharmacy_supply/main_warehouse_supply_orders_screen.dart';
import 'pharmacy_supply/dispatch_supply_order_screen.dart';
import 'pharmacy_supply/receive_supply_order_screen.dart';
import 'procurement/create_purchase_requisition_screen.dart';
import 'procurement/manager_purchase_approval_screen.dart';
import 'procurement/accountant_purchase_orders_screen.dart';
import 'procurement/receive_purchase_shipment_screen.dart';
import 'main_warehouse/main_warehouse_screen.dart';
import 'pharmacy_orders/pharmacy_purchase_orders_screen.dart';
import 'pharmacy_orders/pharmacy_invoice_detail_screen.dart';
import 'medical_tests/lab_hub_screen.dart';
import 'medical_tests/lab_doctor_verification_screen.dart';
import 'medical_tests/lab_device_integration_screen.dart';
import 'medical_tests/lab_invoice_results_screen.dart';
import 'medical_tests/medical_tests_screen.dart';
import 'medical_tests/lab_reception_data_entry_screen.dart';
import 'medical_tests/lab_test_definitions_screen.dart';
import 'medical_tests/lab_qc_management_screen.dart';
import 'medical_tests/lab_hl7_astm_viewer_screen.dart';
import 'medical_tests/lab_reagents_consumables_screen.dart';
import 'medical_tests/lab_reports_screen.dart';
import 'medical_tests/lab_kpi_dashboard_screen.dart';
import 'medical_tests/lab_branches_screen.dart';
import 'medical_tests/lab_audit_log_screen.dart';
import 'main_dashboard_screen.dart';
import 'hr/work_team_screen.dart';
import 'hr/attendance_screen.dart';
import 'hr/payroll_screen.dart';
import 'hr/general_leaves_screen.dart';
import 'hr/leave_requests_screen.dart';
import 'clients/clients_screen.dart';
import 'clients/client_detail_screen.dart';
import 'clients/debts_screen.dart';
import 'clients/loyalty_points_screen.dart';
import 'clients/client_subscriptions_screen.dart';
import 'invoices/invoices_collection_screen.dart';
import 'finance/treasury_banks_screen.dart';
// Accounting Module Screens
import '../../models/accounting_models.dart';
import 'accounting/accounting_dashboard_screen.dart';
import 'accounting/chart_of_accounts_screen.dart';
import 'accounting/account_details_screen.dart';
import 'accounting/journal_entries_screen.dart';
import 'accounting/vouchers_screen.dart';
import 'accounting/expenses_accounting_screen.dart';
import 'accounting/customers_suppliers_sales_screen.dart';
import 'accounting/cost_centers_fixed_assets_screen.dart';
import 'accounting/financial_reports_views.dart';
import 'accounting/closing_audit_permissions_screen.dart';
import 'accounting/payroll_journal_entries_screen.dart';

class ErpLayout extends StatefulWidget {
  const ErpLayout({super.key});

  @override
  State<ErpLayout> createState() => _ErpLayoutState();
}

class _ErpLayoutState extends State<ErpLayout> {
  String _currentRoute = 'dashboard';
  String _visitReturnRoute = 'vet_visits';
  bool _sidebarCollapsed = false;
  Map<String, dynamic>? _selectedVisitData;
  Map<String, String>? _selectedSupplierData;
  Map<String, dynamic>? _selectedOrderData;
  Map<String, dynamic>? _selectedClientData;
  Account? _selectedAccountForLedger;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _handleJourneyNavigation(
    String route, {
    Map<String, dynamic>? visitData,
    Map<String, dynamic>? pharmacyOrder,
  }) {
    setState(() {
      if (route == 'visit_detail' &&
          (_currentRoute == 'daily_reservations' ||
              _currentRoute == 'vet_visits')) {
        _visitReturnRoute = _currentRoute;
      }
      if (visitData != null) _selectedVisitData = visitData;
      if (pharmacyOrder != null) _selectedOrderData = pharmacyOrder;
      _currentRoute = route;
    });
  }

  Widget _buildAccessDeniedView(AuthProvider authProv) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          constraints: const BoxConstraints(maxWidth: 440),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 48, color: Colors.red.shade700),
              const SizedBox(height: 12),
              const Text(
                'صلاحية غير متوفرة لهذه الشاشة',
                style: TextStyle(fontFamily: 'TajawalB', fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'الحساب الحالي (${authProv.currentUserRole}) لا يملك صلاحية الوصول إلى ($_currentRoute).',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 12.5,
                    color: AppColors.textGray),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => setState(() => _currentRoute = 'dashboard'),
                icon: const Icon(Icons.dashboard_outlined, size: 18),
                label: const Text('العودة للوحة الرئيسية',
                    style: TextStyle(fontFamily: 'TajawalB')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getBody() {
    final authProv = context.watch<AuthProvider>();
    final finProv = context.watch<FinancialProvider>();
    if (!authProv.isAuthenticated ||
        !authProv.canAccessRoute(_currentRoute, finProv.jobRoles)) {
      return _buildAccessDeniedView(authProv);
    }

    switch (_currentRoute) {
      case 'branches':
        return BranchesScreen(
          onAddBranch: () => setState(() => _currentRoute = 'add_branch'),
          onOpenLabBranches: () => setState(() => _currentRoute = 'lab_branches'),
        );
      case 'add_branch':
        return AddBranchScreen(
          onBack: () => setState(() => _currentRoute = 'branches'),
        );
      case 'diseases':
        return const DiseasesScreen();
      case 'animal_species':
        return const SpeciesScreen();
      case 'examinations_list':
        return const ExaminationsScreen();
      case 'surgeries':
        return SurgeriesScreen(
          initialVisitData: _selectedVisitData,
          onNavigateToModule: _handleJourneyNavigation,
        );
      case 'suppliers':
        return SuppliersScreen(
          onSelectSupplier: (supplier) => setState(() {
            _selectedSupplierData = supplier;
            _currentRoute = 'supplier_detail';
          }),
        );
      case 'supplier_detail':
        return SupplierDetailScreen(
          supplierData: _selectedSupplierData ?? {
            'name': 'محمد سالم أبو السعود',
            'phone': '96654345',
            'email': 'erty123@gmail.com',
            'company': 'شركة فارماتون للكيماويات',
            'address': 'الرياض - حي التخصصي - ش الخضير',
          },
          onBack: () => setState(() => _currentRoute = 'suppliers'),
        );
      case 'pharmacy_products':
        return const PharmacyProductsScreen();
      case 'barcode_scanners':
        return const BarcodeScannersScreen();
      case 'pharmacy_inventory':
        return PharmacyInventoryScreen(
          onCreateSupplyOrder: () => setState(() => _currentRoute = 'create_supply_order'),
        );
      case 'create_supply_order':
        final vetProvSupply = context.read<VeterinaryProvider>();
        final lowPharm = vetProvSupply.lowStockPharmacyItems;
        final mwList = vetProvSupply.mainWarehouseInventoryList;
        final prefilledPharm = <Map<String, dynamic>>[];
        for (final p in lowPharm) {
          final bc = (p['barcode'] ?? '').toString().trim();
          final sku = (p['sku'] ?? '').toString().trim().toLowerCase();
          final name = (p['name'] ?? '').toString().trim().toLowerCase();
          final mw = mwList.firstWhere(
            (m) {
              final mBc = (m['barcode'] ?? '').toString().trim();
              final mSku = (m['sku'] ?? '').toString().trim().toLowerCase();
              final mName = (m['name'] ?? '').toString().trim().toLowerCase();
              return (bc.isNotEmpty && mBc == bc) ||
                  (sku.isNotEmpty && mSku == sku) ||
                  (name.isNotEmpty && mName.contains(name));
            },
            orElse: () => {},
          );
          final mwAvail = (mw['mainQty'] as num?)?.toInt() ?? 0;
          if (mw.isEmpty || mwAvail <= 0) continue;
          final reorder = (p['reorderPoint'] as num?)?.toInt() ?? 25;
          final avail = (p['availableQty'] as num?)?.toInt() ?? 0;
          final desired = ((reorder * 2) - avail).clamp(1, 200);
          prefilledPharm.add({
            'name': (mw['name'] ?? p['name']).toString(),
            'sku': (mw['sku'] ?? p['sku']).toString(),
            if ((mw['barcode'] ?? bc).toString().trim().isNotEmpty) 'barcode': (mw['barcode'] ?? bc).toString().trim(),
            'qty': desired.clamp(1, mwAvail),
            'unit': (mw['unit'] ?? p['unitDosage'] ?? 'عبوة').toString(),
            'batchNo': (mw['batchNo'] ?? p['batchNo'] ?? 'BATCH-01').toString(),
            'expiryDate': (mw['expiryDate'] ?? p['expiryDate'] ?? '').toString(),
          });
        }
        return CreateSupplyOrderScreen(
          department: 'pharmacy',
          initialItems: prefilledPharm.isNotEmpty ? prefilledPharm : null,
          onBack: () => setState(() => _currentRoute = 'pharmacy_inventory'),
          onSubmitted: () => setState(() => _currentRoute = 'pharmacy_inventory'),
        );
      case 'create_lab_supply_order':
        final labProv = context.read<LabProvider>();
        final labItems = labProv.buildLabSupplyRequestItems();
        return CreateSupplyOrderScreen(
          department: 'lab',
          initialItems: labItems.isNotEmpty ? labItems : null,
          onBack: () => setState(() => _currentRoute = 'lab_reagents'),
          onSubmitted: () => setState(() => _currentRoute = 'lab_reagents'),
        );
      case 'receive_lab_supply_order':
        return ReceiveSupplyOrderScreen(
          initialDepartment: 'lab',
          onBack: () => setState(() => _currentRoute = 'lab_reagents'),
        );
      case 'supply_orders':
        return MainWarehouseSupplyOrdersScreen(
          onViewOrder: (orderData) => setState(() {
            _selectedOrderData = orderData;
            _currentRoute = 'dispatch_supply_order';
          }),
        );
      case 'dispatch_supply_order':
        return DispatchSupplyOrderScreen(
          orderData: _selectedOrderData ?? {},
          onBack: () => setState(() => _currentRoute = 'supply_orders'),
        );
      case 'receive_supply_order':
        return ReceiveSupplyOrderScreen(
          onBack: () => setState(() => _currentRoute = 'pharmacy_inventory'),
        );
      case 'create_purchase_requisition':
        final lowMw = context.read<VeterinaryProvider>().lowStockMainWarehouseItems;
        return CreatePurchaseRequisitionScreen(
          initialLowStockItems: lowMw.isNotEmpty ? lowMw : null,
          onBack: () => setState(() => _currentRoute = 'purchase_orders'),
        );
      case 'manager_purchase_approval':
        return ManagerPurchaseApprovalScreen(
          onBack: () => setState(() => _currentRoute = 'purchase_orders'),
        );
      case 'accountant_purchase_orders':
        return AccountantPurchaseOrdersScreen(
          onBack: () => setState(() => _currentRoute = 'purchase_orders'),
        );
      case 'receive_purchase_shipment':
        return ReceivePurchaseShipmentScreen(
          onBack: () => setState(() => _currentRoute = 'purchase_orders'),
        );
      case 'purchase_orders':
        return ManagerPurchaseApprovalScreen(
          onBack: () => setState(() => _currentRoute = 'main_warehouse'),
        );
      case 'lab_hub':
        return LabHubScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'lab_reception':
      case 'lab_visits':
        return LabReceptionDataEntryScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'lab_verification':
        return LabDoctorVerificationScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'lab_devices':
      case 'lab_equipment':
        return LabDeviceIntegrationScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'lab_hl7_viewer':
        return const LabHL7ASTMViewerScreen();
      case 'lab_results':
      case 'lab_invoices':
        return LabInvoiceResultsScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'lab_reports':
        return const LabReportsScreen();
      case 'lab_qc':
        return const LabQCManagementScreen();
      case 'lab_reagents':
        return LabReagentsConsumablesScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'lab_test_definitions':
        return const LabTestDefinitionsScreen();
      case 'medical_tests':
        return const MedicalTestsScreen();
      case 'lab_kpi':
        return const LabKpiDashboardScreen();
      case 'lab_branches':
        return LabBranchesScreen(
          onOpenMainBranches: () => setState(() => _currentRoute = 'branches'),
          onAddMainBranch: () => setState(() => _currentRoute = 'add_branch'),
        );
      case 'lab_audit_log':
        return const LabAuditLogScreen();
      case 'website_settings':
        return const WebsiteSettingsScreen();
      case 'job_roles':
      case 'permissions':
        return const JobRolesPermissionsScreen();
      case 'daily_reservations':
        return DailyReservationsScreen(
          onOpenVisit: (visitData) => setState(() {
            _selectedVisitData = visitData;
            _visitReturnRoute = 'daily_reservations';
            _currentRoute = 'visit_detail';
          }),
          onNavigateToModule: _handleJourneyNavigation,
        );
      case 'invoices':
        return InvoicesCollectionScreen(
          onNavigateToModule: _handleJourneyNavigation,
        );
      case 'vet_visits':
        return VetVisitsScreen(
          onOpenVisit: (visitData) => setState(() {
            _selectedVisitData = visitData;
            _visitReturnRoute = 'vet_visits';
            _currentRoute = 'visit_detail';
          }),
        );
      case 'visit_detail':
        return VisitDetailScreen(
          visitData: _selectedVisitData,
          onBack: () => setState(() => _currentRoute = _visitReturnRoute),
          onGoToLab: () => setState(() => _currentRoute = 'lab_hub'),
          onOpenPharmacy: () => setState(() => _currentRoute = 'pharmacy_purchase_orders'),
          onNavigateToModule: _handleJourneyNavigation,
        );
      case 'main_warehouse':
        return MainWarehouseScreen(
          onNavigateToPurchaseRequisition: () => setState(() => _currentRoute = 'create_purchase_requisition'),
          onNavigateToSupplyOrders: () => setState(() => _currentRoute = 'supply_orders'),
        );
      case 'pharmacy_purchase_orders':
        return PharmacyPurchaseOrdersScreen(
          onSelectOrder: (orderData) => setState(() {
            _selectedOrderData = orderData;
            _currentRoute = 'pharmacy_invoice_detail';
          }),
        );
      case 'pharmacy_invoice_detail':
        return PharmacyInvoiceDetailScreen(
          orderData: _selectedOrderData ?? {},
          onBack: () => setState(() => _currentRoute = 'pharmacy_purchase_orders'),
        );
      case 'general_leaves':
        return GeneralLeavesScreen(
          onNavigateToLeaveRequests: () => setState(() => _currentRoute = 'leave_requests'),
        );
      case 'leave_requests':
        return LeaveRequestsScreen(
          onNavigateToAttendance: () => setState(() => _currentRoute = 'attendance'),
        );
      case 'work_team_hr':
        return WorkTeamScreen(
          onNavigateToJobRoles: () => setState(() => _currentRoute = 'job_roles'),
        );
      case 'attendance':
        return const AttendanceScreen();
      case 'payroll':
        return const PayrollScreen();
      case 'clients':
      case 'vet_clients':
        return ClientsScreen(
          onSelectClient: (clientData) => setState(() {
            _selectedClientData = clientData;
            _currentRoute = 'client_detail';
          }),
          onNavigateToDebts: () => setState(() => _currentRoute = 'debts'),
          onNavigateToLoyalty: () => setState(() => _currentRoute = 'loyalty_points'),
          onNavigateToSubscriptions: () => setState(() => _currentRoute = 'client_subscriptions'),
        );
      case 'animals':
        return AnimalsDirectoryScreen(
          onSelectClient: (clientData) => setState(() {
            _selectedClientData = clientData;
            _currentRoute = 'client_detail';
          }),
        );
      case 'client_detail':
        return ClientDetailScreen(
          clientData: _selectedClientData ?? {
            'id': 'CL-1001',
            'name': 'الشيخ منصور بن فهد آل سعود',
            'phone': '0501234567',
            'email': 'mansour.f@domain.sa',
            'branch': 'فرع الرياض الرئيسي',
            'tier': 'ماسي 💎',
            'loyaltyPoints': 8450,
            'debtBalance': 12500.0,
            'totalSpent': 148500.0,
            'subscription': 'باقة المزرعة وكبار العملاء (VIP)',
          },
          onBack: () => setState(() => _currentRoute = 'clients'),
        );
      case 'debts':
        return const DebtsScreen();
      case 'loyalty_points':
        return const LoyaltyPointsScreen();
      case 'subscriptions':
      case 'client_subscriptions':
        return const ClientSubscriptionsScreen();
      case 'financial_dashboard':
        return AccountingDashboardScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'accounting_dashboard':
        return AccountingDashboardScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'chart_of_accounts':
        return ChartOfAccountsScreen(
          onSelectAccount: (acc) => setState(() {
            _selectedAccountForLedger = acc;
            _currentRoute = 'account_details';
          }),
        );
      case 'account_details':
        return AccountDetailsScreen(
          account: _selectedAccountForLedger,
          onBack: () => setState(() => _currentRoute = 'chart_of_accounts'),
        );
      case 'journal_entries':
        return const JournalEntriesScreen();
      case 'receipt_vouchers':
        return const VouchersScreen(initialType: VoucherType.receipt);
      case 'payment_vouchers':
        return const VouchersScreen(initialType: VoucherType.payment);
      case 'expenses':
      case 'expenses_accounting':
        return const ExpensesAccountingScreen();
      case 'customers_accounting':
        return const CustomersSuppliersSalesScreen(initialSubTab: 0);
      case 'suppliers_accounting':
      case 'supplier_ledger':
        return const CustomersSuppliersSalesScreen(initialSubTab: 1);
      case 'sales_purchases_accounting':
        return const CustomersSuppliersSalesScreen(initialSubTab: 2);
      case 'inventory_accounting':
        return const CustomersSuppliersSalesScreen(initialSubTab: 3);
      case 'cost_centers':
        return const CostCentersFixedAssetsScreen(initialSubTab: 0);
      case 'fixed_assets':
      case 'depreciation':
        return const CostCentersFixedAssetsScreen(initialSubTab: 1);
      case 'payroll_accounting':
        return PayrollJournalEntriesScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      case 'trial_balance':
        return const FinancialReportsViewsScreen(initialReportTab: 0);
      case 'general_ledger':
        return const FinancialReportsViewsScreen(initialReportTab: 1);
      case 'income_statement':
        return const FinancialReportsViewsScreen(initialReportTab: 2);
      case 'balance_sheet':
        return const FinancialReportsViewsScreen(initialReportTab: 3);
      case 'cash_flow':
        return const FinancialReportsViewsScreen(initialReportTab: 4);
      case 'financial_reports':
        return const FinancialReportsViewsScreen(initialReportTab: 0);
      case 'period_closing':
        return const ClosingAuditPermissionsScreen(initialSubTab: 0);
      case 'year_end_closing':
        return const ClosingAuditPermissionsScreen(initialSubTab: 1);
      case 'audit_trail':
        return const ClosingAuditPermissionsScreen(initialSubTab: 2);
      case 'accounting_permissions':
        return const ClosingAuditPermissionsScreen(initialSubTab: 3);
      case 'treasury_banks':
        return const TreasuryBanksScreen();
      case 'dashboard':
      case 'main':
        return MainDashboardScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
      default:
        return MainDashboardScreen(
          onNavigate: (route) => setState(() => _currentRoute = route),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width >= 900;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFFF4F6F8),
        drawer: !isWide
            ? Drawer(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: _ErpSidebar(
                    collapsed: false,
                    currentRoute: _currentRoute,
                    onNavigate: (route) {
                      Navigator.of(context).pop();
                      setState(() => _currentRoute = route);
                    },
                  ),
                ),
              )
            : null,
        body: Column(
          children: [
            _ErpTopBar(
              onNavigate: (route) => setState(() => _currentRoute = route),
              onMenuToggle: () {
                if (isWide) {
                  setState(() => _sidebarCollapsed = !_sidebarCollapsed);
                } else {
                  _scaffoldKey.currentState?.openDrawer();
                }
              },
            ),
            Expanded(
              child: Row(
                children: [
                  if (isWide)
                    _ErpSidebar(
                      collapsed: _sidebarCollapsed,
                      currentRoute: _currentRoute,
                      onNavigate: (route) =>
                          setState(() => _currentRoute = route),
                    ),
                  Expanded(child: _getBody()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── TOP BAR ───────────────────────────
class _ErpTopBar extends StatefulWidget {
  final VoidCallback onMenuToggle;
  final ValueChanged<String>? onNavigate;
  const _ErpTopBar({required this.onMenuToggle, this.onNavigate});

  @override
  State<_ErpTopBar> createState() => _ErpTopBarState();
}

class _ErpTopBarState extends State<_ErpTopBar> {
  final TextEditingController _searchCtrl = TextEditingController();

  static const List<MapEntry<String, String>> _searchableRoutes = [
    MapEntry('لوحة مؤشرات الأداء', 'dashboard'),
    MapEntry('المخزن الرئيسي', 'main_warehouse'),
    MapEntry('دليل المنتجات والأدوية', 'pharmacy_products'),
    MapEntry('أجهزة قارئ الباركود', 'barcode_scanners'),
    MapEntry('الحجوزات اليومية', 'daily_reservations'),
    MapEntry('تحصيل الفواتير', 'invoices'),
    MapEntry('الزيارات البيطرية', 'vet_visits'),
    MapEntry('العملاء', 'clients'),
    MapEntry('دليل الحيوانات والقطعان', 'animals'),
    MapEntry('الديون وتحصيل الذمم', 'debts'),
    MapEntry('نقاط الولاء', 'loyalty_points'),
    MapEntry('اشتراكات العملاء والباقات', 'client_subscriptions'),
    MapEntry('مركز عمليات المختبر LIS', 'lab_hub'),
    MapEntry('استقبال المختبر والعينات', 'lab_reception'),
    MapEntry('اعتماد الطبيب البيطري', 'lab_verification'),
    MapEntry('نتائج المختبر والفواتير', 'lab_results'),
    MapEntry('تقارير المختبر المتقدمة', 'lab_reports'),
    MapEntry('جودة المختبر QC', 'lab_qc'),
    MapEntry('المحاليل والكواشف', 'lab_reagents'),
    MapEntry('لوحة المحاسبة المالية', 'accounting_dashboard'),
    MapEntry('شجرة الحسابات', 'chart_of_accounts'),
    MapEntry('القيود اليومية', 'journal_entries'),
    MapEntry('سندات القبض', 'receipt_vouchers'),
    MapEntry('سندات الصرف', 'payment_vouchers'),
    MapEntry('الخزائن والبنوك', 'treasury_banks'),
    MapEntry('قائمة الدخل', 'income_statement'),
    MapEntry('الميزانية العمومية', 'balance_sheet'),
    MapEntry('طاقم العمل الموارد البشرية', 'work_team_hr'),
    MapEntry('الحضور والانصراف', 'attendance'),
    MapEntry('كشف المرتبات', 'payroll'),
    MapEntry('طلبات الإجازات', 'leave_requests'),
    MapEntry('الوظائف والصلاحيات', 'job_roles'),
    MapEntry('إدارة الأفرع', 'branches'),
    MapEntry('إدارة الموقع الإلكتروني', 'website_settings'),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _executeQuickSearch(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return;
    final authProv = context.read<AuthProvider>();
    final finProv = context.read<FinancialProvider>();
    final matches = _searchableRoutes
        .where((e) =>
            authProv.canAccessRoute(e.value, finProv.jobRoles) &&
            (e.key.toLowerCase().contains(q) ||
                e.value.toLowerCase().contains(q)))
        .toList();
    if (matches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('لا توجد شاشة مطابقة للبحث "$query"'),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }
    if (matches.length == 1) {
      widget.onNavigate?.call(matches.first.value);
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('نتائج البحث عن "$query"',
              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
          content: SizedBox(
            width: 360,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: matches.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final item = matches[i];
                return ListTile(
                  leading: const Icon(Icons.arrow_forward_ios, size: 14),
                  title: Text(item.key,
                      style: const TextStyle(
                          fontFamily: 'TajawalM', fontSize: 13)),
                  subtitle: Text(item.value,
                      style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 11,
                          color: AppColors.textGray)),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onNavigate?.call(item.value);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isTablet = screenWidth >= 600 && screenWidth < 900;
    final langProv = context.watch<LanguageProvider>();
    final authProv = context.watch<AuthProvider>();
    final finProv = context.watch<FinancialProvider>();

    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onMenuToggle,
            child: const Icon(Icons.menu, color: AppColors.textDark, size: 22),
          ),
          const SizedBox(width: 16),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.pets,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 10),
            Text(
              isTablet ? 'مختبر المبادئ البيطري' : 'نظام إدارة مختبر المبادئ البيطري',
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 14,
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          const Spacer(),
          // Search - only on desktop (width >= 900)
          if (screenWidth >= 900) ...[
            Container(
              width: 200,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _searchCtrl,
                textDirection: TextDirection.rtl,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                onSubmitted: _executeQuickSearch,
                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'بحث سريع عن شاشة...',
                  hintStyle: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 12,
                      color: AppColors.textGray),
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.search,
                        size: 18, color: AppColors.textGray),
                    onPressed: () => _executeQuickSearch(_searchCtrl.text),
                    padding: EdgeInsets.zero,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear,
                              size: 15, color: AppColors.textGray),
                          onPressed: () => setState(() => _searchCtrl.clear()),
                          padding: EdgeInsets.zero,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          // Interactive Notifications Menu (Live Inventory & Supply Alerts)
          Builder(builder: (context) {
            final vetProv = context.watch<VeterinaryProvider>();
            final labProv = context.watch<LabProvider>();
            final lowMwCount = vetProv.lowStockMainWarehouseItems.length;
            final lowPharmCount = vetProv.lowStockPharmacyItems.length;
            final lowLabCount = labProv.totalSupplyAlertCount;
            final dispatchedLabCount = vetProv.dispatchedLabSupplyOrders.length;
            final pendingSupCount = vetProv.pendingSupplyOrders.length;
            final totalAlerts = lowMwCount + lowPharmCount + lowLabCount + dispatchedLabCount + pendingSupCount;

            return PopupMenuButton<String>(
              tooltip: 'الإشعارات والتنبيهات',
              offset: const Offset(0, 42),
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              onSelected: (value) {
                if (value == 'mw_low') {
                  widget.onNavigate?.call('create_purchase_requisition');
                } else if (value == 'pharm_low') {
                  widget.onNavigate?.call('pharmacy_inventory');
                } else if (value == 'lab_low') {
                  widget.onNavigate?.call('lab_reagents');
                } else if (value == 'lab_receive') {
                  widget.onNavigate?.call('receive_lab_supply_order');
                } else if (value == 'supply_orders') {
                  widget.onNavigate?.call('supply_orders');
                } else if (value == 'lab_results') {
                  widget.onNavigate?.call('lab_results');
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'مركز الإشعارات والتنبيهات 🔔',
                          style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.primary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('$totalAlerts تنبيه نشط', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.red)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                if (lowMwCount > 0)
                  PopupMenuItem<String>(
                    value: 'mw_low',
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('المخزن الرئيسي: $lowMwCount أصناف بلغت الحد الأدنى', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                              const Text('يجب شراؤها من الموردين ➔ اضغط لطلب شراء', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (dispatchedLabCount > 0)
                  PopupMenuItem<String>(
                    value: 'lab_receive',
                    child: Row(
                      children: [
                        const Icon(Icons.local_shipping_outlined, color: Color(0xFF0F6224), size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('شحنة إمداد للمختبر ($dispatchedLabCount) بانتظار الاستلام', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                              const Text('اضغط لتأكيد استلام دكتور المختبر', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (lowLabCount > 0)
                  PopupMenuItem<String>(
                    value: 'lab_low',
                    child: Row(
                      children: [
                        const Icon(Icons.science_outlined, color: Colors.deepOrange, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('المختبر: $lowLabCount كواشف/مستهلكات قاربت النفاذ', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                              const Text('اضغط لطلب إمداد من المخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (lowPharmCount > 0)
                  PopupMenuItem<String>(
                    value: 'pharm_low',
                    child: Row(
                      children: [
                        const Icon(Icons.medication_outlined, color: Colors.orange, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('الصيدلية: $lowPharmCount أدوية قاربت النفاذ', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                              const Text('اضغط لإعادة الطلب من المخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                PopupMenuItem<String>(
                  value: 'supply_orders',
                  child: Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, color: Colors.blue, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('طلبات الإمداد المعلقة ($pendingSupCount)', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                            const Text('الصيدلية والمختبر ➔ المخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'lab_results',
                  child: Row(
                    children: [
                      Icon(Icons.biotech_outlined, color: Colors.green, size: 18),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('نتائج وفواتير المختبر البيطري', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                            Text('مراجعة واعتماد الفحوصات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              child: Stack(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.notifications_outlined, size: 18, color: AppColors.textDark),
                  ),
                  if (totalAlerts > 0)
                    Positioned(
                      top: 3,
                      right: 3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        child: Text(
                          '$totalAlerts',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontFamily: 'TajawalB'),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
          if (!isMobile) ...[
            const SizedBox(width: 8),
            // Language Toggle Flag
            Tooltip(
              message: langProv.isArabic ? 'التبديل للإنجليزية' : 'Switch to Arabic',
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => langProv.toggleLanguage(),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      langProv.isArabic ? '🇸🇦' : '🇺🇸',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(width: 8),
          Builder(builder:(ctx){
            final mode=ctx.select<ErpWorkspace?,WorkspaceMode?>((s)=>s?.mode);
            if(mode==null || mode==WorkspaceMode.local)return const SizedBox.shrink();
            final problem=mode==WorkspaceMode.interrupted || mode==WorkspaceMode.conflict;
            return IconButton(constraints:const BoxConstraints.tightFor(width:30,height:32),padding:EdgeInsets.zero,
              tooltip:problem?'تحتاج المزامنة إلى مراجعة':'حالة المشاركة المحلية',
              icon:Icon(problem?Icons.sync_problem:Icons.lan_outlined,color:problem?Colors.red:Colors.green,size:18),
              onPressed:()=>showDialog(context:ctx,builder:(_)=>const LocalWorkspaceDialog()));
          }),
          // Avatar Menu
          PopupMenuButton<String>(
            tooltip: 'قائمة المستخدم (${authProv.currentUserName})',
            offset: const Offset(0, 40),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) {
              if (value == 'local_sync') {
                showDialog(context:context,builder:(_)=>const LocalWorkspaceDialog());
              } else if (value == 'profile') {
                Navigator.of(context).pushNamed('/profile');
              } else if (value == 'home') {
                Navigator.of(context).pushReplacementNamed('/home');
              } else if (value == 'restore_admin') {
                authProv.restoreAdminAccount();
              } else if (value.startsWith('role:')) {
                final targetRole = value.substring(5);
                authProv.switchActiveRole(targetRole);
              } else if (value == 'logout') {
                authProv.logout();
                Navigator.of(context).pushReplacementNamed('/home');
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authProv.currentUserName,
                      style: const TextStyle(
                        fontFamily: 'TajawalB',
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      'الدور: ${authProv.currentUserRole}',
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 11,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              if(authProv.isAuthenticated && context.read<ErpWorkspace?>()!=null)
                const PopupMenuItem<String>(value:'local_sync', child:Text('قاعدة البيانات والمشاركة المحلية')),
              if (authProv.isAuthenticated)
                const PopupMenuItem<String>(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.badge_outlined, color: AppColors.primary, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'الملف الشخصي',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          color: AppColors.textDark,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              if (authProv.isPreviewingRole)
                const PopupMenuItem<String>(
                  value: 'restore_admin',
                  child: Row(
                    children: [
                      Icon(Icons.admin_panel_settings, color: Colors.green, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'العودة لحساب المدير',
                        style: TextStyle(
                          fontFamily: 'TajawalB',
                          color: Colors.green,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              if (authProv.isAuthenticated &&
                  (authProv.currentUserRole == 'مدير فرع' ||
                      authProv.currentUserRole == 'مدير النظام'))
                ...finProv.jobRoles
                    .where((r) => r['isActive'] != false)
                    .map(
                      (r) => PopupMenuItem<String>(
                        value: 'role:${r['title']}',
                        child: Row(
                          children: [
                            const Icon(Icons.swap_horiz, size: 16, color: AppColors.textGray),
                            const SizedBox(width: 8),
                            Text(
                              'معاينة بدور: ${r['title']}',
                              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
              const PopupMenuItem<String>(
                value: 'home',
                child: Row(
                  children: [
                    Icon(Icons.home_outlined, color: AppColors.textDark, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'الموقع التعريفي',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        color: AppColors.textDark,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        color: Colors.red,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_outline,
                  size: 18, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── SIDEBAR ───────────────────────────
// ─────────────────────────── SIDEBAR ───────────────────────────
class _ErpSidebar extends StatelessWidget {
  final bool collapsed;
  final String currentRoute;
  final void Function(String) onNavigate;

  const _ErpSidebar({
    required this.collapsed,
    required this.currentRoute,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: collapsed ? 0 : 240,
      child: collapsed
          ? const SizedBox.shrink()
          : Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  left: BorderSide(color: Color(0xFFEEEEEE), width: 1),
                ),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    // 1. الرئيسية
                    const _SidebarSection(label: 'الرئيسية'),
                    _SidebarItem(
                      icon: Icons.access_time_outlined,
                      label: 'لوحة مؤشرات الأداء',
                      route: 'dashboard',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                      hasDropdownArrow: true,
                    ),

                    // 2. المخزن الرئيسي
                    const _SidebarSection(label: 'المخزن الرئيسي'),
                    _SidebarItem(
                      icon: Icons.grid_view_outlined,
                      label: 'المخزن الرئيسي',
                      route: 'main_warehouse',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.medication_outlined,
                      label: 'دليل المنتجات والأدوية',
                      route: 'pharmacy_products',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'أوامر الشراء (المحاسبة)',
                      route: 'accountant_purchase_orders',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.approval_outlined,
                      label: 'موافقات الشراء (المدير)',
                      route: 'manager_purchase_approval',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.local_shipping_outlined,
                      label: 'الموردين',
                      route: 'suppliers',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.unarchive_outlined,
                      label: 'طلبات الإمداد',
                      route: 'supply_orders',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.add_shopping_cart_outlined,
                      label: 'طلب شراء للمخزن',
                      route: 'create_purchase_requisition',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.inventory_outlined,
                      label: 'استلام الشحنات بالمخزن',
                      route: 'receive_purchase_shipment',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.qr_code_scanner_rounded,
                      label: 'أجهزة قارئ الباركود',
                      route: 'barcode_scanners',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),

                    // 3. الاستقبال
                    const _SidebarSection(label: 'الاستقبال'),
                    _SidebarItem(
                      icon: Icons.event_note_outlined,
                      label: 'الحجوزات اليومية',
                      route: 'daily_reservations',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.receipt_outlined,
                      label: 'تحصيل الفواتير',
                      route: 'invoices',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),

                    // 4. الموارد البشرية
                    const _SidebarSection(label: 'الموارد البشرية'),
                    _SidebarItem(
                      icon: Icons.badge_outlined,
                      label: 'طاقم العمل',
                      route: 'work_team_hr',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.access_time_outlined,
                      label: 'الحضور و الإنصراف',
                      route: 'attendance',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.monetization_on_outlined,
                      label: 'كشف المرتبات',
                      route: 'payroll',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarExpandableGroup(
                      icon: Icons.assignment_outlined,
                      label: 'إدارة الأجازات',
                      isInitiallyExpanded: false,
                      items: [
                        _SidebarSubItemData(
                          label: 'أجازات عامة',
                          route: 'general_leaves',
                        ),
                        _SidebarSubItemData(
                          label: 'طلبات أجازة',
                          route: 'leave_requests',
                        ),
                      ],
                      currentRoute: currentRoute,
                      onNavigate: onNavigate,
                    ),

                    // 5. العملاء و الحيوانات
                    const _SidebarSection(label: 'العملاء و الحيوانات'),
                    _SidebarItem(
                      icon: Icons.people_outline,
                      label: 'العملاء',
                      route: 'clients',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'الديونات',
                      route: 'debts',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.auto_awesome_outlined,
                      label: 'نقاط الولاء',
                      route: 'loyalty_points',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.card_membership_outlined,
                      label: 'اشتراكات العملاء والباقات',
                      route: 'subscriptions',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),

                    // 6. العيادة البيطرية
                    const _SidebarSection(label: 'العيادة البيطرية'),
                    _SidebarItem(
                      icon: Icons.calendar_month_outlined,
                      label: 'الزيارات',
                      route: 'vet_visits',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.healing_outlined,
                      label: 'العمليات والولادة البيطرية',
                      route: 'surgeries',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.pets_outlined,
                      label: 'الحيوانات',
                      route: 'animals',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),

                    // 7. المختبر البيطري
                    const _SidebarSection(label: 'المختبر البيطري'),
                    _SidebarItem(
                      icon: Icons.biotech_outlined,
                      label: 'مركز عمليات المختبر (LIS)',
                      route: 'lab_hub',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarExpandableGroup(
                      icon: Icons.science_outlined,
                      label: 'التشغيل والعينات والنتائج',
                      isInitiallyExpanded: true,
                      items: [
                        _SidebarSubItemData(
                          label: 'استقبال المختبر وتسجيل العينات',
                          route: 'lab_reception',
                        ),
                        _SidebarSubItemData(
                          label: 'محطة اعتماد الطبيب البيطري',
                          route: 'lab_verification',
                        ),
                        _SidebarSubItemData(
                          label: 'نتائج الفواتير وصاحب الحيوان',
                          route: 'lab_results',
                        ),
                        _SidebarSubItemData(
                          label: 'التقارير المخبرية المتقدمة',
                          route: 'lab_reports',
                        ),
                      ],
                      currentRoute: currentRoute,
                      onNavigate: onNavigate,
                    ),
                    _SidebarExpandableGroup(
                      icon: Icons.router_outlined,
                      label: 'الأجهزة والجودة والمخزون',
                      isInitiallyExpanded: false,
                      items: [
                        _SidebarSubItemData(
                          label: 'ربط أجهزة CBC والكيمياء الحيوية',
                          route: 'lab_devices',
                        ),
                        _SidebarSubItemData(
                          label: 'عارض رسائل HL7 / ASTM',
                          route: 'lab_hl7_viewer',
                        ),
                        _SidebarSubItemData(
                          label: 'إدارة ضبط الجودة (QC)',
                          route: 'lab_qc',
                        ),
                        _SidebarSubItemData(
                          label: 'الكواشف والمستهلكات المخبرية',
                          route: 'lab_reagents',
                        ),
                        _SidebarSubItemData(
                          label: 'طلب إمداد للمختبر (مخزن رئيسي)',
                          route: 'create_lab_supply_order',
                        ),
                        _SidebarSubItemData(
                          label: 'استلام إمدادات المختبر',
                          route: 'receive_lab_supply_order',
                        ),
                      ],
                      currentRoute: currentRoute,
                      onNavigate: onNavigate,
                    ),
                    _SidebarExpandableGroup(
                      icon: Icons.tune_outlined,
                      label: 'الإعدادات والتحليلات المخبرية',
                      isInitiallyExpanded: false,
                      items: [
                        _SidebarSubItemData(
                          label: 'تعريفات التحاليل والمدى المرجعي',
                          route: 'lab_test_definitions',
                        ),
                        _SidebarSubItemData(
                          label: 'دليل أسعار التحاليل البيطرية',
                          route: 'medical_tests',
                        ),
                        _SidebarSubItemData(
                          label: 'لوحة مؤشرات الأداء (KPIs)',
                          route: 'lab_kpi',
                        ),
                        _SidebarSubItemData(
                          label: 'فروع المختبر',
                          route: 'lab_branches',
                        ),
                        _SidebarSubItemData(
                          label: 'سجل التدقيق والامتثال',
                          route: 'lab_audit_log',
                        ),
                      ],
                      currentRoute: currentRoute,
                      onNavigate: onNavigate,
                    ),

                    // 8. الصيدلية
                    const _SidebarSection(label: 'الصيدلية'),
                    _SidebarItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'طلبات الشراء',
                      route: 'pharmacy_purchase_orders',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.storefront_outlined,
                      label: 'مخزون الصيدلية',
                      route: 'pharmacy_inventory',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.add_circle_outline,
                      label: 'إنشاء طلب توريد',
                      route: 'create_supply_order',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.inventory_2_outlined,
                      label: 'استلام طلبيات الإمداد',
                      route: 'receive_supply_order',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.qr_code_scanner_rounded,
                      label: 'تعريف قارئ الباركود',
                      route: 'barcode_scanners',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),

                    // 9. وحدة الحسابات والإدارة المالية
                    const _SidebarSection(label: 'وحدة الحسابات والإدارة المالية'),
                    _SidebarItem(
                      icon: Icons.dashboard_outlined,
                      label: 'لوحة التحكم المالية',
                      route: 'accounting_dashboard',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.account_balance_outlined,
                      label: 'الخزائن والبنوك (Treasury)',
                      route: 'treasury_banks',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.account_tree_outlined,
                      label: 'دليل الحسابات (Chart of Accounts)',
                      route: 'chart_of_accounts',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.menu_book_outlined,
                      label: 'القيود اليومية (Journal Entries)',
                      route: 'journal_entries',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.file_download_outlined,
                      label: 'سندات القبض (Receipts)',
                      route: 'receipt_vouchers',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.file_upload_outlined,
                      label: 'سندات الصرف (Payments)',
                      route: 'payment_vouchers',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.money_off_csred_outlined,
                      label: 'إدارة المصروفات (Expenses)',
                      route: 'expenses_accounting',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.people_outline,
                      label: 'محاسبة العملاء (Receivables)',
                      route: 'customers_accounting',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.local_shipping_outlined,
                      label: 'محاسبة الموردين (Payables)',
                      route: 'suppliers_accounting',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.shopping_cart_outlined,
                      label: 'المبيعات والمشتريات والمخزون',
                      route: 'sales_purchases_accounting',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.pie_chart_outline,
                      label: 'مراكز التكلفة (Cost Centers)',
                      route: 'cost_centers',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.precision_manufacturing_outlined,
                      label: 'الأصول الثابتة والإهلاك',
                      route: 'fixed_assets',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.monetization_on_outlined,
                      label: 'محاسبة الرواتب والقيود',
                      route: 'payroll_accounting',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarExpandableGroup(
                      icon: Icons.assessment_outlined,
                      label: 'التقارير والقوائم المالية',
                      isInitiallyExpanded: false,
                      items: [
                        _SidebarSubItemData(label: 'ميزان المراجعة (Trial Balance)', route: 'trial_balance'),
                        _SidebarSubItemData(label: 'الأستاذ العام (General Ledger)', route: 'general_ledger'),
                        _SidebarSubItemData(label: 'قائمة الدخل (P&L)', route: 'income_statement'),
                        _SidebarSubItemData(label: 'الميزانية العمومية (Balance Sheet)', route: 'balance_sheet'),
                        _SidebarSubItemData(label: 'التدفقات النقدية (Cash Flow)', route: 'cash_flow'),
                      ],
                      currentRoute: currentRoute,
                      onNavigate: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.lock_clock_outlined,
                      label: 'الإغلاق الشهري والسنوي والتدقيق',
                      route: 'period_closing',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),

                    // 10. الإدارة العامة
                    const _SidebarSection(label: 'الإدارة العامة'),
                    _SidebarItem(
                      icon: Icons.language_outlined,
                      label: 'إدارة الموقع الإلكتروني',
                      route: 'website_settings',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.storefront_outlined,
                      label: 'إدارة الأفرع',
                      route: 'branches',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.work_outline,
                      label: 'الوظائف و الصلاحيات',
                      route: 'job_roles',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.pets_outlined,
                      label: 'فصائل الحيوانات',
                      route: 'animal_species',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.medical_information_outlined,
                      label: 'قائمة الأمراض',
                      route: 'diseases',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.fact_check_outlined,
                      label: 'قائمة الكشوفات',
                      route: 'examinations_list',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }
}

class _SidebarSection extends StatelessWidget {
  final String label;
  const _SidebarSection({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'TajawalR',
          fontSize: 11,
          color: AppColors.textGray,
        ),
      ),
    );
  }
}

class _SidebarSubItemData {
  final String label;
  final String route;
  _SidebarSubItemData({required this.label, required this.route});
}

class _SidebarExpandableGroup extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isInitiallyExpanded;
  final List<_SidebarSubItemData> items;
  final String currentRoute;
  final void Function(String) onNavigate;

  const _SidebarExpandableGroup({
    required this.icon,
    required this.label,
    this.isInitiallyExpanded = false,
    required this.items,
    required this.currentRoute,
    required this.onNavigate,
  });

  @override
  State<_SidebarExpandableGroup> createState() =>
      _SidebarExpandableGroupState();
}

class _SidebarExpandableGroupState extends State<_SidebarExpandableGroup> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.isInitiallyExpanded ||
        widget.items.any((item) => item.route == widget.currentRoute);
  }

  @override
  void didUpdateWidget(covariant _SidebarExpandableGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentRoute != oldWidget.currentRoute &&
        widget.items.any((item) => item.route == widget.currentRoute) &&
        !_expanded) {
      _expanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final finProv = context.watch<FinancialProvider>();
    final visibleItems = widget.items
        .where((sub) => authProv.canAccessRoute(sub.route, finProv.jobRoles))
        .toList();
    if (visibleItems.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.transparent,
            child: Row(
              children: [
                Icon(
                  widget.icon,
                  size: 17,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.label,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12.5,
                      color: AppColors.primary,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_left,
                  size: 16,
                  color: AppColors.textGray,
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Container(
            margin: const EdgeInsets.only(right: 28, top: 2, bottom: 4),
            padding: const EdgeInsets.only(right: 12),
            decoration: const BoxDecoration(
              border: Border(
                right: BorderSide(color: Color(0xFFDDDDDD), width: 1.5),
              ),
            ),
            child: Column(
              children: visibleItems.map((subItem) {
                final bool isActive = subItem.route == widget.currentRoute;
                return GestureDetector(
                  onTap: () => widget.onNavigate(subItem.route),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            subItem.label,
                            style: TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 12,
                              color: isActive
                                  ? AppColors.primary
                                  : const Color(0xFF666666),
                              fontWeight: isActive
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final String route;
  final String currentRoute;
  final void Function(String) onTap;
  final bool hasDropdownArrow;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentRoute,
    required this.onTap,
    this.hasDropdownArrow = false,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final finProv = context.watch<FinancialProvider>();
    if (!authProv.canAccessRoute(widget.route, finProv.jobRoles)) {
      return const SizedBox.shrink();
    }
    final bool isActive = widget.route == widget.currentRoute;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => widget.onTap(widget.route),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : _hovered
                    ? const Color(0xFFF4F6F8)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 17,
                color: isActive ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 12.5,
                    color: isActive ? Colors.white : AppColors.primary,
                    fontWeight:
                        isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              if (widget.hasDropdownArrow)
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: isActive ? Colors.white : AppColors.textGray,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

