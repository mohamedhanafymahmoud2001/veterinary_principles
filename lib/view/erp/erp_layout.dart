import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../prov/auth_provider.dart';
import '../../compnanet/app_colors.dart';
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
import 'job_roles/job_roles_permissions_screen.dart';
import 'daily_reservations/daily_reservations_screen.dart';
import 'daily_reservations/visit_detail_screen.dart';
import 'vet_visits/vet_visits_screen.dart';
import 'pharmacy_supply/pharmacy_inventory_screen.dart';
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
import 'hr/work_team_screen.dart';
import 'hr/attendance_screen.dart';
import 'hr/payroll_screen.dart';
import 'invoices/invoices_collection_screen.dart';
import 'finance/financial_dashboard_screen.dart';
import 'finance/income_statement_screen.dart';
import 'finance/balance_sheet_screen.dart';
import 'finance/cash_flow_screen.dart';
import 'finance/treasury_banks_screen.dart';
import 'finance/expenses_screen.dart';
import 'finance/supplier_ledger_screen.dart';
import 'finance/payroll_accounting_screen.dart';

class ErpLayout extends StatefulWidget {
  const ErpLayout({super.key});

  @override
  State<ErpLayout> createState() => _ErpLayoutState();
}

class _ErpLayoutState extends State<ErpLayout> {
  String _currentRoute = 'branches';
  bool _sidebarCollapsed = false;
  Map<String, dynamic>? _selectedVisitData;
  Map<String, String>? _selectedSupplierData;
  Map<String, dynamic>? _selectedOrderData;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Widget _getBody() {
    switch (_currentRoute) {
      case 'branches':
        return BranchesScreen(
          onAddBranch: () => setState(() => _currentRoute = 'add_branch'),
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
        return const SurgeriesScreen();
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
      case 'pharmacy_inventory':
        return PharmacyInventoryScreen(
          onCreateSupplyOrder: () => setState(() => _currentRoute = 'create_supply_order'),
        );
      case 'create_supply_order':
        return CreateSupplyOrderScreen(
          onBack: () => setState(() => _currentRoute = 'pharmacy_inventory'),
          onSubmitted: () => setState(() => _currentRoute = 'pharmacy_inventory'),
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
        return CreatePurchaseRequisitionScreen(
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
          onBack: () => setState(() => _currentRoute = 'branches'),
        );
      case 'lab_hub':
        return const LabHubScreen();
      case 'lab_verification':
        return const LabDoctorVerificationScreen();
      case 'lab_devices':
      case 'lab_equipment':
        return const LabDeviceIntegrationScreen();
      case 'lab_results':
      case 'lab_invoices':
        return const LabInvoiceResultsScreen();
      case 'medical_tests':
        return const MedicalTestsScreen();
      case 'website_settings':
        return const WebsiteSettingsScreen();
      case 'job_roles':
      case 'permissions':
        return const JobRolesPermissionsScreen();
      case 'daily_reservations':
        return DailyReservationsScreen(
          onOpenVisit: () => setState(() => _currentRoute = 'visit_detail'),
        );
      case 'invoices':
        return const InvoicesCollectionScreen();
      case 'vet_visits':
        return VetVisitsScreen(
          onOpenVisit: (visitData) => setState(() {
            _selectedVisitData = visitData;
            _currentRoute = 'visit_detail';
          }),
        );
      case 'lab_visits':
        return const LabDoctorVerificationScreen();
      case 'visit_detail':
        return VisitDetailScreen(
          visitData: _selectedVisitData,
          onBack: () => setState(() => _currentRoute = 'vet_visits'),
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
      case 'work_team_hr':
        return WorkTeamScreen(
          onNavigateToJobRoles: () => setState(() => _currentRoute = 'job_roles'),
        );
      case 'attendance':
        return const AttendanceScreen();
      case 'payroll':
        return const PayrollScreen();
      case 'financial_dashboard':
      case 'financial_reports':
        return const FinancialDashboardScreen();
      case 'income_statement':
        return const IncomeStatementScreen();
      case 'balance_sheet':
        return const BalanceSheetScreen();
      case 'cash_flow':
        return const CashFlowScreen();
      case 'treasury_banks':
        return const TreasuryBanksScreen();
      case 'expenses':
        return const ExpensesScreen();
      case 'supplier_ledger':
        return const SupplierLedgerScreen();
      case 'payroll_accounting':
        return const PayrollAccountingScreen();
      default:
        return BranchesScreen(
          onAddBranch: () => setState(() => _currentRoute = 'add_branch'),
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
class _ErpTopBar extends StatelessWidget {
  final VoidCallback onMenuToggle;
  const _ErpTopBar({required this.onMenuToggle});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isTablet = screenWidth >= 600 && screenWidth < 900;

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
            onTap: onMenuToggle,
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
              child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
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
              child: const TextField(
                textDirection: TextDirection.rtl,
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'بحث...',
                  hintStyle: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 12,
                      color: AppColors.textGray),
                  prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textGray),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          // Notifications
          Stack(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F6F8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.notifications_outlined,
                    size: 18, color: AppColors.textDark),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: Colors.red, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
          if (!isMobile) ...[
            const SizedBox(width: 8),
            // Flag
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text('🇸🇦', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
          const SizedBox(width: 8),
          // Avatar Menu
          PopupMenuButton<String>(
            tooltip: 'قائمة المستخدم',
            offset: const Offset(0, 40),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) {
              if (value == 'home') {
                Navigator.of(context).pushReplacementNamed('/home');
              } else if (value == 'logout') {
                Provider.of<AuthProvider>(context, listen: false).logout();
                Navigator.of(context).pushReplacementNamed('/home');
              }
            },
            itemBuilder: (context) => [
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
                    _SidebarExpandableGroup(
                      icon: Icons.assignment_outlined,
                      label: 'إدارة الأجازات',
                      isInitiallyExpanded: true,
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
                      icon: Icons.person_add_alt_outlined,
                      label: 'إشتراكات العملاء',
                      route: 'client_subscriptions',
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
                      icon: Icons.people_outline,
                      label: 'العملاء',
                      route: 'vet_clients',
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
                      label: 'إدارة الفحوصات والأجهزة',
                      isInitiallyExpanded: true,
                      items: [
                        _SidebarSubItemData(
                          label: 'محطة اعتماد الطبيب البيطري',
                          route: 'lab_verification',
                        ),
                        _SidebarSubItemData(
                          label: 'ربط أجهزة CBC والكيمياء الحيوية',
                          route: 'lab_devices',
                        ),
                        _SidebarSubItemData(
                          label: 'نتائج الفواتير وصاحب الحيوان',
                          route: 'lab_results',
                        ),
                        _SidebarSubItemData(
                          label: 'دليل أسعار التحاليل البيطرية',
                          route: 'medical_tests',
                        ),
                        _SidebarSubItemData(
                          label: 'طلبات التحليل المعلقة',
                          route: 'lab_visits',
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

                    // 9. الإدارة المالية والخزينة
                    const _SidebarSection(label: 'الإدارة المالية والخزينة'),
                    _SidebarItem(
                      icon: Icons.dashboard_outlined,
                      label: '1. لوحة التحكم المالية',
                      route: 'financial_dashboard',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.analytics_outlined,
                      label: '2. قائمة الدخل (P&L)',
                      route: 'income_statement',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.account_balance_outlined,
                      label: '3. الميزانية العمومية',
                      route: 'balance_sheet',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.payments_outlined,
                      label: '4. قائمة التدفقات النقدية',
                      route: 'cash_flow',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.account_balance_wallet_outlined,
                      label: '5. الخزينة والبنوك والتحويلات',
                      route: 'treasury_banks',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.money_off_csred_outlined,
                      label: '6. إدارة المصروفات',
                      route: 'expenses',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.local_shipping_outlined,
                      label: '7. كشوف حسابات الموردين',
                      route: 'supplier_ledger',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.monetization_on_outlined,
                      label: '8. الرواتب والقيود الآلية',
                      route: 'payroll_accounting',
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
                      icon: Icons.person_outline,
                      label: 'الصلاحيات',
                      route: 'permissions',
                      currentRoute: currentRoute,
                      onTap: onNavigate,
                    ),
                    _SidebarItem(
                      icon: Icons.confirmation_number_outlined,
                      label: 'الإشتراكات',
                      route: 'subscriptions',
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
                    _SidebarItem(
                      icon: Icons.favorite_border_outlined,
                      label: 'عمليات جراحية',
                      route: 'surgeries',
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
    _expanded = widget.isInitiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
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
              children: widget.items.map((subItem) {
                final bool isActive = subItem.route == widget.currentRoute;
                return GestureDetector(
                  onTap: () => widget.onNavigate(subItem.route),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Text(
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

