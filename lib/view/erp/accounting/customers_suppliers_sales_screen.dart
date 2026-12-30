import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class CustomersSuppliersSalesScreen extends StatefulWidget {
  final int initialSubTab; // 0: Customers, 1: Suppliers, 2: Sales & Purchasing, 3: Inventory Accounting
  const CustomersSuppliersSalesScreen({super.key, this.initialSubTab = 0});

  @override
  State<CustomersSuppliersSalesScreen> createState() => _CustomersSuppliersSalesScreenState();
}

class _CustomersSuppliersSalesScreenState extends State<CustomersSuppliersSalesScreen> {
  late int _activeTab;

  // Local state for interactive operations
  final List<Map<String, dynamic>> _customersData = [
    {
      'id': 'CL-1001',
      'name': 'الشيخ منصور بن فهد آل سعود',
      'phone': '0551234567',
      'invoiced': 148500.0,
      'paid': 136000.0,
      'balance': 12500.0,
      'creditLimit': 50000.0,
      'aging': '0 - 30 يوم (جاري)',
      'agingDays': 10,
      'history': [
        {'date': '2026-08-01', 'type': 'فاتورة كشوفات وعلاج إبل', 'debit': 25000.0, 'credit': 0.0, 'balance': 25000.0},
        {'date': '2026-08-10', 'type': 'سند قبض نقدي', 'debit': 0.0, 'credit': 20000.0, 'balance': 5000.0},
        {'date': '2026-08-20', 'type': 'فاتورة أدوية وتحصينات', 'debit': 7500.0, 'credit': 0.0, 'balance': 12500.0},
      ],
    },
    {
      'id': 'CL-1002',
      'name': 'م. طارق بن زياد الدوسري',
      'phone': '0509876543',
      'invoiced': 45000.0,
      'paid': 30000.0,
      'balance': 15000.0,
      'creditLimit': 25000.0,
      'aging': '31 - 60 يوم (متأخر)',
      'agingDays': 42,
      'history': [
        {'date': '2026-07-15', 'type': 'فاتورة عمليات جراحية', 'debit': 45000.0, 'credit': 0.0, 'balance': 45000.0},
        {'date': '2026-07-28', 'type': 'سند قبض تحويل بنكي', 'debit': 0.0, 'credit': 30000.0, 'balance': 15000.0},
      ],
    },
    {
      'id': 'CL-1003',
      'name': 'مزرعة الخالدية للخيول والمواشي',
      'phone': '0543322110',
      'invoiced': 82000.0,
      'paid': 64500.0,
      'balance': 17500.0,
      'creditLimit': 40000.0,
      'aging': '0 - 30 يوم (جاري)',
      'agingDays': 18,
      'history': [
        {'date': '2026-08-05', 'type': 'فاتورة تحاليل مختبر LIS', 'debit': 35000.0, 'credit': 0.0, 'balance': 35000.0},
        {'date': '2026-08-12', 'type': 'سند قبض شيك بنكي', 'debit': 0.0, 'credit': 35000.0, 'balance': 0.0},
        {'date': '2026-08-22', 'type': 'عقد رعاية بيطرية دورية', 'debit': 17500.0, 'credit': 0.0, 'balance': 17500.0},
      ],
    },
  ];

  final List<Map<String, dynamic>> _supplierBills = [
    {
      'billNo': 'BILL-2026-081',
      'supplierName': 'محمد خالد أبو السعود',
      'company': 'المتحدة للأدوية البيطرية',
      'billDate': '2026-08-01',
      'dueDate': '2026-09-01',
      'totalAmount': 15000.0,
      'paidAmount': 8000.0,
      'remainingAmount': 7000.0,
      'status': 'مستحق جزئياً',
    },
    {
      'billNo': 'BILL-2026-094',
      'supplierName': 'أحمد علي الحربي',
      'company': 'ألفا للخدمات البيطرية والمخبرية',
      'billDate': '2026-08-05',
      'dueDate': '2026-08-25',
      'totalAmount': 24000.0,
      'paidAmount': 14000.0,
      'remainingAmount': 10000.0,
      'status': 'متأخر ⚠️',
    },
    {
      'billNo': 'BILL-2026-102',
      'supplierName': 'سعيد عبد الله الغامدي',
      'company': 'مؤسسة الغامدي للمستلزمات الطبية',
      'billDate': '2026-08-12',
      'dueDate': '2026-09-12',
      'totalAmount': 18000.0,
      'paidAmount': 18000.0,
      'remainingAmount': 0.0,
      'status': 'مسدد بالكامل ✓',
    },
  ];

  final List<Map<String, dynamic>> _salesPurchasesInvoices = [
    {
      'invNo': 'INV-CLINIC-2026-104',
      'type': 'مبيعات عيادة بيطرية',
      'party': 'الشيخ منصور بن فهد آل سعود',
      'date': '2026-08-24',
      'subtotal': 13043.48,
      'vat': 1956.52,
      'total': 15000.0,
      'posted': true,
      'jeCode': 'JE-2026-004',
      'entryLines': [
        {'code': '11201', 'name': 'البنك الأهلي السعودي (SNB)', 'debit': 15000.0, 'credit': 0.0},
        {'code': '410', 'name': 'إيرادات العيادات البيطرية', 'debit': 0.0, 'credit': 13043.48},
        {'code': '251', 'name': 'ضريبة القيمة المضافة المحصلة (مخرجات)', 'debit': 0.0, 'credit': 1956.52},
      ],
    },
    {
      'invNo': 'INV-PHARM-2026-055',
      'type': 'مبيعات صيدلية بيطرية',
      'party': 'مزرعة الخالدية للخيول',
      'date': '2026-08-26',
      'subtotal': 6521.74,
      'vat': 978.26,
      'total': 7500.0,
      'posted': true,
      'jeCode': 'JE-2026-006',
      'entryLines': [
        {'code': '11101', 'name': 'خزينة الفرع الرئيسي', 'debit': 7500.0, 'credit': 0.0},
        {'code': '420', 'name': 'إيرادات الصيدلية البيطرية', 'debit': 0.0, 'credit': 6521.74},
        {'code': '251', 'name': 'ضريبة القيمة المضافة المحصلة (مخرجات)', 'debit': 0.0, 'credit': 978.26},
        {'code': '510', 'name': 'تكلفة مبيعات الأدوية COGS', 'debit': 4500.0, 'credit': 0.0},
        {'code': '11401', 'name': 'مخزون الأدوية والمستلزمات', 'debit': 0.0, 'credit': 4500.0},
      ],
    },
    {
      'invNo': 'PUR-MED-2026-018',
      'type': 'مشتريات أدوية ولقاحات',
      'party': 'المتحدة للأدوية البيطرية',
      'date': '2026-08-20',
      'subtotal': 20000.0,
      'vat': 3000.0,
      'total': 23000.0,
      'posted': true,
      'jeCode': 'JE-2026-007',
      'entryLines': [
        {'code': '11401', 'name': 'مخزون الأدوية والمستلزمات', 'debit': 20000.0, 'credit': 0.0},
        {'code': '11402', 'name': 'ضريبة المدخلات المدفوعة (مدخلات)', 'debit': 3000.0, 'credit': 0.0},
        {'code': '210', 'name': 'الموردون والدائنون', 'debit': 0.0, 'credit': 23000.0},
      ],
    },
  ];

  final List<Map<String, dynamic>> _inventoryItems = [
    {'code': 'MED-001', 'name': 'مضاد حيوي أوكسي تتراسيكلين 20%', 'category': 'مضادات حيوية', 'qty': 450, 'unit': 'عبوة 100 مل', 'unitCost': 38.50, 'totalValue': 17325.0, 'turnover': 'مرتفع'},
    {'code': 'VAX-002', 'name': 'لقاح الجدري والباستريلا للأغنام', 'category': 'لقاحات وأمصال', 'qty': 1200, 'unit': 'جرعة', 'unitCost': 14.20, 'totalValue': 17040.0, 'turnover': 'مرتفع جداً'},
    {'code': 'LAB-003', 'name': 'شرائح وأنابيب فحص CBC المخبري', 'category': 'مستلزمات مختبر', 'qty': 800, 'unit': 'طقم كواشف', 'unitCost': 28.00, 'totalValue': 22400.0, 'turnover': 'متوسط'},
    {'code': 'VIT-004', 'name': 'فيتامين AD3E مكثف للإبل والمواشي', 'category': 'فيتامينات ومقويات', 'qty': 320, 'unit': 'لتر', 'unitCost': 65.00, 'totalValue': 20800.0, 'turnover': 'مرتفع'},
    {'code': 'SUR-005', 'name': 'خيوط جراحية بيطرية قابلة للامتصاص', 'category': 'مستلزمات جراحة', 'qty': 150, 'unit': 'علبة 12 خيط', 'unitCost': 110.00, 'totalValue': 16500.0, 'turnover': 'متوسط'},
    {'code': 'OTH-006', 'name': 'مطهرات ومعقمات عنابر العيادة', 'category': 'مطهرات ومستلزمات', 'qty': 600, 'unit': 'جالون 5 لتر', 'unitCost': 51.55, 'totalValue': 30935.0, 'turnover': 'مستمر'},
  ];

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialSubTab;
  }

  @override
  void didUpdateWidget(covariant CustomersSuppliersSalesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      setState(() => _activeTab = widget.initialSubTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accProv = Provider.of<AccountingProvider>(context);
    final finProv = Provider.of<FinancialProvider>(context);
    final vetProv = Provider.of<VeterinaryProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 900;
            final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
            final bool isMobile = constraints.maxWidth < 600;
            final double horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
            final double headerFontSize = isDesktop ? 18.0 : (isTablet ? 16.0 : 15.0);
            final double cardPadding = isDesktop ? 18.0 : (isTablet ? 16.0 : 14.0);
            final double kpiSpacing = isDesktop ? 12.0 : (isTablet ? 10.0 : 8.0);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─────────────────────────────────────────────────────────────────
                  // HEADER
                  // ─────────────────────────────────────────────────────────────────
                  _buildHeader(isDesktop, isTablet, isMobile, headerFontSize, cardPadding),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // TABS BAR
                  // ─────────────────────────────────────────────────────────────────
                  _buildTabsBar(isDesktop, isTablet, isMobile, cardPadding),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // TAB CONTENT
                  // ─────────────────────────────────────────────────────────────────
                  if (_activeTab == 0) _buildCustomersView(context, accProv, vetProv, isDesktop, isTablet, isMobile, cardPadding, kpiSpacing),
                  if (_activeTab == 1) _buildSuppliersView(context, finProv, accProv, vetProv, isDesktop, isTablet, isMobile, cardPadding, kpiSpacing),
                  if (_activeTab == 2) _buildSalesAndPurchasesView(context, accProv, vetProv, isDesktop, isTablet, isMobile, cardPadding, kpiSpacing),
                  if (_activeTab == 3) _buildInventoryAccountingView(context, accProv, vetProv, isDesktop, isTablet, isMobile, cardPadding, kpiSpacing),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDesktop, bool isTablet, bool isMobile, double headerFontSize, double cardPadding) {
    if (isDesktop) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.people_alt_outlined, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 14),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('محاسبة العملاء والموردين وسلسلة الإمداد (Sub-Ledgers)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textDark)),
                Text('دفاتر الأستاذ المساعدة: الذمم المدينة AR، استحقاقات الموردين AP، ترحيل فواتير المبيعات/المشتريات، وتقييم المخزون الدفتري', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
              ],
            ),
          ],
        ),
      );
    } else if (isTablet) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.people_alt_outlined, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('محاسبة العملاء والموردين (Sub-Ledgers)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark)),
                  Text('الذمم المدينة AR، استحقاقات الموردين AP، وتقييم المخزون', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.people_alt_outlined, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('العملاء والموردين والمخزون', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textDark)),
                    Text('AR، AP، المبيعات والمشتريات، تقييم المخزون', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }
  }

  Widget _buildTabsBar(bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    final tabs = [
      {'index': 0, 'label': 'العملاء (AR)', 'icon': Icons.people_outline},
      {'index': 1, 'label': 'الموردين (AP)', 'icon': Icons.local_shipping_outlined},
      {'index': 2, 'label': 'المبيعات والمشتريات', 'icon': Icons.receipt_long_outlined},
      {'index': 3, 'label': 'المخزون والتسويات', 'icon': Icons.inventory_2_outlined},
    ];

    if (isDesktop || isTablet) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Wrap(
          spacing: 8,
          children: tabs.map((tab) => _buildTabBtn(tab['index'] as int, tab['label'] as String, tab['icon'] as IconData, isMobile)).toList(),
        ),
      );
    } else {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) => _buildTabBtn(tab['index'] as int, tab['label'] as String, tab['icon'] as IconData, isMobile)).toList(),
        ),
      );
    }
  }

  Widget _buildTabBtn(int index, String label, IconData icon, bool isMobile) {
    final selected = _activeTab == index;
    final double fontSize = isMobile ? 10 : 12;
    final double iconSize = isMobile ? 14 : 16;
    final double paddingH = isMobile ? 12 : 16;
    final double paddingV = isMobile ? 8 : 10;

    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: paddingH, vertical: paddingV),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconSize, color: selected ? Colors.white : AppColors.textGray),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontFamily: 'TajawalM', fontWeight: selected ? FontWeight.bold : FontWeight.normal, fontSize: fontSize, color: selected ? Colors.white : AppColors.textDark)),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 1. CUSTOMERS ACCOUNTING VIEW (AR & AGING OF DEBT) — LIVE DATA
  // ───────────────────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _buildLiveCustomersAR(VeterinaryProvider vetProv) {
    final now = DateTime.now();
    final activeInvoices = vetProv.invoicesList.where((i) => i['paymentStatus']?.toString() != 'ملغاة').toList();
    final rows = <Map<String, dynamic>>[];

    for (final client in vetProv.clientsList) {
      final clientName = client['name']?.toString() ?? '';
      final clientId = client['id']?.toString() ?? '-';
      final clientPhone = client['phone']?.toString() ?? '-';
      final clientInvs = activeInvoices.where((inv) {
        final invClientId = inv['clientId']?.toString();
        final invClientName = inv['clientName']?.toString() ?? '';
        return (invClientId != null && invClientId == clientId) || invClientName == clientName;
      }).toList();

      double invoiced = 0.0;
      double paid = 0.0;
      double balance = 0.0;
      int maxAgingDays = 0;
      final history = <Map<String, dynamic>>[];
      double running = 0.0;

      for (final inv in clientInvs) {
        final gt = SafeCast.toDouble(inv['grandTotal']);
        final p = SafeCast.toDouble(inv['paidAmount']);
        final rem = SafeCast.toDouble(inv['remainingAmount'], (gt - p).clamp(0.0, double.infinity));
        invoiced += gt;
        paid += p;
        balance += rem;

        final invDateStr = inv['date']?.toString() ?? SafeCast.formatDate(now);
        final parsed = DateTime.tryParse(invDateStr);
        if (rem > 0.01 && parsed != null) {
          final days = now.difference(parsed).inDays.clamp(0, 9999);
          if (days > maxAgingDays) maxAgingDays = days;
        }
        running = SafeCast.roundMoney(running + gt);
        history.add({
          'date': invDateStr,
          'type': 'فاتورة ${inv['id'] ?? ''} (${inv['service'] ?? 'خدمات بيطرية'})',
          'debit': gt,
          'credit': 0.0,
          'balance': running,
        });
        if (p > 0.01) {
          running = SafeCast.roundMoney((running - p).clamp(0.0, double.infinity));
          history.add({
            'date': invDateStr,
            'type': 'تحصيل / دفعة على ${inv['id'] ?? ''}',
            'debit': 0.0,
            'credit': p,
            'balance': running,
          });
        }
      }

      if (clientInvs.isEmpty) {
        final fallbackDebt = SafeCast.toDouble(client['debt']);
        final fallbackSpent = SafeCast.toDouble(client['totalSpent']);
        invoiced = fallbackSpent;
        balance = fallbackDebt;
        paid = (fallbackSpent - fallbackDebt).clamp(0.0, double.infinity);
      }

      final String agingLabel;
      if (balance <= 0.01) {
        agingLabel = 'مسدد بالكامل ✓';
      } else if (maxAgingDays <= 30) {
        agingLabel = '0 - 30 يوم (جاري)';
      } else if (maxAgingDays <= 60) {
        agingLabel = '31 - 60 يوم (متأخر)';
      } else if (maxAgingDays <= 90) {
        agingLabel = '61 - 90 يوم (متأخر جداً)';
      } else {
        agingLabel = '+90 يوم (متعثر)';
      }

      rows.add({
        'id': clientId,
        'name': clientName,
        'phone': clientPhone,
        'invoiced': SafeCast.roundMoney(invoiced),
        'paid': SafeCast.roundMoney(paid),
        'balance': SafeCast.roundMoney(balance),
        'creditLimit': SafeCast.toDouble(client['creditLimit'], 25000.0),
        'aging': agingLabel,
        'agingDays': maxAgingDays,
        'history': history,
      });
    }

    rows.sort((a, b) => SafeCast.toDouble(b['balance']).compareTo(SafeCast.toDouble(a['balance'])));
    return rows.isNotEmpty ? rows : _customersData;
  }

  Widget _buildCustomersView(BuildContext context, AccountingProvider accProv, VeterinaryProvider vetProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding, double kpiSpacing) {
    final customersList = _buildLiveCustomersAR(vetProv);
    double totalReceivables = customersList.fold(0.0, (s, c) => s + SafeCast.toDouble(c['balance']));
    double current0to30 = customersList.where((c) => SafeCast.toInt(c['agingDays']) <= 30).fold(0.0, (s, c) => s + SafeCast.toDouble(c['balance']));
    double pastDue31to60 = customersList.where((c) => SafeCast.toInt(c['agingDays']) > 30 && SafeCast.toInt(c['agingDays']) <= 60).fold(0.0, (s, c) => s + SafeCast.toDouble(c['balance']));
    double pastDue61to90 = customersList.where((c) => SafeCast.toInt(c['agingDays']) > 60 && SafeCast.toInt(c['agingDays']) <= 90).fold(0.0, (s, c) => s + SafeCast.toDouble(c['balance']));
    double pastDue90Plus = customersList.where((c) => SafeCast.toInt(c['agingDays']) > 90).fold(0.0, (s, c) => s + SafeCast.toDouble(c['balance']));
    final totalPastDue = pastDue31to60 + pastDue61to90 + pastDue90Plus;
    double ratio(double v) => totalReceivables > 0 ? (v / totalReceivables).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI Cards
        _buildKpiRow([
          _buildKpiBox('إجمالي الذمم المدينة (AR)', '${totalReceivables.toStringAsFixed(2)} ر.س', Icons.account_balance_wallet, Colors.amber.shade900, isDesktop, isTablet, isMobile),
          _buildKpiBox('ديون جارية (0 - 30 يوم)', '${current0to30.toStringAsFixed(2)} ر.س', Icons.verified_outlined, Colors.green, isDesktop, isTablet, isMobile),
          _buildKpiBox('ديون متأخرة (> 30 يوم)', '${totalPastDue.toStringAsFixed(2)} ر.س', Icons.warning_amber_rounded, Colors.red, isDesktop, isTablet, isMobile),
        ], kpiSpacing, isDesktop, isTablet, isMobile),
        const SizedBox(height: 16),

        // AR Aging Summary Bar
        Container(
          padding: EdgeInsets.all(cardPadding),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.date_range, color: AppColors.primary, size: isDesktop ? 18 : 16),
                  SizedBox(width: isDesktop ? 8 : 6),
                  Text('تحليل أعمار الديون للعملاء (AR Aging Report):', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: isDesktop ? 13 : 12, color: AppColors.textDark)),
                ],
              ),
              const SizedBox(height: 12),
              if (isDesktop || isTablet)
                Row(
                  children: [
                    Expanded(child: _buildAgingPill('جاري (0-30 يوم)', '${current0to30.toStringAsFixed(0)} ر.س', Colors.green, ratio(current0to30), isDesktop, isTablet, isMobile)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildAgingPill('متأخر (31-60 يوم)', '${pastDue31to60.toStringAsFixed(0)} ر.س', Colors.orange, ratio(pastDue31to60), isDesktop, isTablet, isMobile)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildAgingPill('متأخر (61-90 يوم)', '${pastDue61to90.toStringAsFixed(0)} ر.س', Colors.amber.shade800, ratio(pastDue61to90), isDesktop, isTablet, isMobile)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildAgingPill('متعثر (+90 يوم)', '${pastDue90Plus.toStringAsFixed(0)} ر.س', Colors.red, ratio(pastDue90Plus), isDesktop, isTablet, isMobile)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildAgingPill('جاري (0-30 يوم)', '${current0to30.toStringAsFixed(0)} ر.س', Colors.green, ratio(current0to30), isDesktop, isTablet, isMobile),
                    const SizedBox(height: 8),
                    _buildAgingPill('متأخر (31-60 يوم)', '${pastDue31to60.toStringAsFixed(0)} ر.س', Colors.orange, ratio(pastDue31to60), isDesktop, isTablet, isMobile),
                    const SizedBox(height: 8),
                    _buildAgingPill('متأخر (61-90 يوم)', '${pastDue61to90.toStringAsFixed(0)} ر.س', Colors.amber.shade800, ratio(pastDue61to90), isDesktop, isTablet, isMobile),
                    const SizedBox(height: 8),
                    _buildAgingPill('متعثر (+90 يوم)', '${pastDue90Plus.toStringAsFixed(0)} ر.س', Colors.red, ratio(pastDue90Plus), isDesktop, isTablet, isMobile),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Customers Table / Card List
        if (isDesktop)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('رقم العميل', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('اسم العميل / المنشأة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('إجمالي الفواتير', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('إجمالي المدفوع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الرصيد المستحق', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الحد الائتماني', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('فئة العمر الزمني', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الإجراءات المحاسبية', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                ],
                rows: customersList.map((c) {
                  final balance = SafeCast.toDouble(c['balance']);
                  final isOverdue = SafeCast.toInt(c['agingDays']) > 30 && balance > 0.01;

                  return DataRow(cells: [
                    DataCell(Text(c['id'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary))),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(c['name'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12)),
                          Text(c['phone'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                        ],
                      ),
                    ),
                    DataCell(Text('${SafeCast.toDouble(c['invoiced']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text('${SafeCast.toDouble(c['paid']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green))),
                    DataCell(Text('${balance.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12, color: balance > 0 ? Colors.red : Colors.green))),
                    DataCell(Text('${SafeCast.toDouble(c['creditLimit']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isOverdue ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(c['aging'].toString(), style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: isOverdue ? Colors.red : Colors.green)),
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: balance > 0.01 ? () => _showQuickReceiptDialog(context, accProv, c) : null,
                            icon: const Icon(Icons.add_card, size: 14),
                            label: const Text('قبض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                          ),
                          const SizedBox(width: 6),
                          OutlinedButton.icon(
                            onPressed: () => _showCustomerStatementModal(context, c),
                            icon: const Icon(Icons.receipt_outlined, size: 14),
                            label: const Text('كشف الحساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                          ),
                        ],
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          )
        else if (isTablet)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columnSpacing: 14,
                horizontalMargin: 10,
                columns: const [
                  DataColumn(label: Text('العميل', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الفواتير', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('المدفوع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الرصيد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الحد الائتماني', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('العمر', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('إجراء', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                ],
                rows: customersList.map((c) {
                  final balance = SafeCast.toDouble(c['balance']);
                  final isOverdue = SafeCast.toInt(c['agingDays']) > 30 && balance > 0.01;

                  return DataRow(cells: [
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(c['id'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.primary)),
                          Text(c['name'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10)),
                          Text(c['phone'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 9, color: AppColors.textGray)),
                        ],
                      ),
                    ),
                    DataCell(Text(SafeCast.toDouble(c['invoiced']).toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(Text(SafeCast.toDouble(c['paid']).toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green))),
                    DataCell(Text(balance.toStringAsFixed(2), style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11, color: balance > 0 ? Colors.red : Colors.green))),
                    DataCell(Text(SafeCast.toDouble(c['creditLimit']).toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isOverdue ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(c['aging'].toString(), style: TextStyle(fontFamily: 'TajawalM', fontSize: 9.5, color: isOverdue ? Colors.red : Colors.green)),
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: balance > 0.01 ? () => _showQuickReceiptDialog(context, accProv, c) : null,
                            icon: const Icon(Icons.add_card, size: 12),
                            label: const Text('قبض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                          ),
                          const SizedBox(width: 4),
                          OutlinedButton.icon(
                            onPressed: () => _showCustomerStatementModal(context, c),
                            icon: const Icon(Icons.receipt_outlined, size: 12),
                            label: const Text('كشف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4)),
                          ),
                        ],
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          )
        else
          Column(
            children: customersList.map((c) {
              final balance = SafeCast.toDouble(c['balance']);
              final isOverdue = SafeCast.toInt(c['agingDays']) > 30 && balance > 0.01;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c['name'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark)),
                                Text('${c['id']} | ${c['phone']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                          Text('${balance.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: balance > 0 ? Colors.red : Colors.green)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMiniKPI('إجمالي الفواتير', SafeCast.toDouble(c['invoiced']).toStringAsFixed(2), Colors.blue, isMobile),
                          _buildMiniKPI('المدفوع', SafeCast.toDouble(c['paid']).toStringAsFixed(2), Colors.green, isMobile),
                          _buildMiniKPI('الحد الائتماني', SafeCast.toDouble(c['creditLimit']).toStringAsFixed(2), Colors.indigo, isMobile),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isOverdue ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(c['aging'].toString(), style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: isOverdue ? Colors.red : Colors.green)),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: balance > 0.01 ? () => _showQuickReceiptDialog(context, accProv, c) : null,
                              icon: const Icon(Icons.add_card, size: 14),
                              label: const Text('سند قبض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 8)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showCustomerStatementModal(context, c),
                              icon: const Icon(Icons.receipt_outlined, size: 14),
                              label: const Text('كشف الحساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. SUPPLIERS ACCOUNTING VIEW (AP & BILLS) — LIVE DATA
  // ───────────────────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _buildLiveSupplierBills(FinancialProvider finProv, VeterinaryProvider vetProv) {
    final liveRows = <Map<String, dynamic>>[];
    final nowStr = SafeCast.formatDate(DateTime.now());
    for (final sup in finProv.supplierTransactions) {
      final supName = sup['supplierName']?.toString() ?? '';
      final company = sup['company']?.toString() ?? supName;
      final txs = (sup['transactions'] as List?)?.whereType<Map>().toList() ?? const [];
      double billed = 0.0;
      double paid = 0.0;
      String latestId = 'SUP-ACCT';
      String latestDate = nowStr;
      for (final t in txs) {
        final cr = SafeCast.toDouble(t['credit']);
        final dr = SafeCast.toDouble(t['debit']);
        final amt = SafeCast.toDouble(t['amount']);
        final type = t['type']?.toString() ?? '';
        if (cr > 0) {
          billed += cr;
        } else if (type.contains('فاتورة')) {
          billed += amt;
        }
        if (dr > 0) {
          paid += dr;
        } else if (type.contains('سداد') || type.contains('دفع')) {
          paid += amt;
        }
        if (t['id'] != null) latestId = t['id'].toString();
        if (t['date'] != null) latestDate = t['date'].toString();
      }
      final remaining = txs.isNotEmpty
          ? SafeCast.roundMoney(SafeCast.toDouble(txs.last['balance']).clamp(0.0, double.infinity))
          : SafeCast.roundMoney((billed - paid).clamp(0.0, double.infinity));
      final status = remaining <= 0.01
          ? 'مسدد بالكامل ✓'
          : (paid > 0.01 ? 'مستحق جزئياً' : 'مستحق السداد');
      liveRows.add({
        'billNo': latestId,
        'supplierName': supName,
        'company': company,
        'billDate': latestDate,
        'dueDate': latestDate,
        'totalAmount': SafeCast.roundMoney(billed),
        'paidAmount': SafeCast.roundMoney(paid),
        'remainingAmount': remaining,
        'status': status,
      });
    }
    return liveRows.isNotEmpty ? liveRows : _supplierBills;
  }

  Widget _buildSuppliersView(BuildContext context, FinancialProvider finProv, AccountingProvider accProv, VeterinaryProvider vetProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding, double kpiSpacing) {
    final supplierBills = _buildLiveSupplierBills(finProv, vetProv);
    double totalPayables = supplierBills.fold(0.0, (s, b) => s + SafeCast.toDouble(b['remainingAmount']));
    int overdueCount = supplierBills.where((b) => SafeCast.toDouble(b['remainingAmount']) > 0.01).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildKpiRow([
          _buildKpiBox('إجمالي مستحقات الموردين (AP)', '${totalPayables.toStringAsFixed(2)} ر.س', Icons.local_shipping, Colors.deepOrange, isDesktop, isTablet, isMobile),
          _buildKpiBox('موردون بأرصدة مستحقة', '$overdueCount موردين', Icons.warning_amber_rounded, Colors.red, isDesktop, isTablet, isMobile),
          _buildKpiBox('الموردون النشطون', '${vetProv.suppliersList.isNotEmpty ? vetProv.suppliersList.length : supplierBills.length} موردين معتمدين', Icons.business, Colors.purple, isDesktop, isTablet, isMobile),
        ], kpiSpacing, isDesktop, isTablet, isMobile),
        const SizedBox(height: 16),

        if (isDesktop)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('رقم الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('اسم المورد / الشركة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('تاريخ الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('تاريخ الاستحقاق', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('إجمالي الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('المدفوع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('المتبقي المستحق', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('حالة السداد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                ],
                rows: supplierBills.map((b) {
                  final remaining = SafeCast.toDouble(b['remainingAmount']);
                  final isOverdue = (b['status'] as String).contains('متأخر');

                  return DataRow(cells: [
                    DataCell(Text(b['billNo'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary))),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(b['supplierName'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12)),
                          Text(b['company'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                        ],
                      ),
                    ),
                    DataCell(Text(b['billDate'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text(b['dueDate'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text('${SafeCast.toDouble(b['totalAmount']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text('${SafeCast.toDouble(b['paidAmount']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green))),
                    DataCell(Text('${remaining.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12, color: remaining > 0 ? Colors.red : Colors.green))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isOverdue ? Colors.red.withValues(alpha: 0.1) : (remaining == 0 ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(b['status'].toString(), style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: isOverdue ? Colors.red : (remaining == 0 ? Colors.green : Colors.orange))),
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: remaining > 0.01 ? () => _showQuickPaymentDialog(context, accProv, b) : null,
                            icon: const Icon(Icons.payment, size: 14),
                            label: const Text('سداد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                          ),
                          const SizedBox(width: 6),
                          OutlinedButton.icon(
                            onPressed: () => _showSupplierStatementModal(context, b),
                            icon: const Icon(Icons.list_alt, size: 14),
                            label: const Text('كشف حساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                          ),
                        ],
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          )
        else if (isTablet)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columnSpacing: 14,
                horizontalMargin: 10,
                columns: const [
                  DataColumn(label: Text('الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('المورد / الشركة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('تاريخ الاستحقاق', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('إجمالي الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('المتبقي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('إجراء', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                ],
                rows: supplierBills.map((b) {
                  final remaining = SafeCast.toDouble(b['remainingAmount']);
                  final isOverdue = (b['status'] as String).contains('متأخر');

                  return DataRow(cells: [
                    DataCell(Text(b['billNo'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.primary))),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(b['supplierName'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10)),
                          Text(b['company'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 9, color: AppColors.textGray)),
                        ],
                      ),
                    ),
                    DataCell(Text(b['dueDate'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(Text(SafeCast.toDouble(b['totalAmount']).toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(Text(remaining.toStringAsFixed(2), style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11, color: remaining > 0 ? Colors.red : Colors.green))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isOverdue ? Colors.red.withValues(alpha: 0.1) : (remaining == 0 ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(b['status'].toString(), style: TextStyle(fontFamily: 'TajawalM', fontSize: 9.5, color: isOverdue ? Colors.red : (remaining == 0 ? Colors.green : Colors.orange))),
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: remaining > 0.01 ? () => _showQuickPaymentDialog(context, accProv, b) : null,
                            icon: const Icon(Icons.payment, size: 12),
                            label: const Text('سداد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                          ),
                          const SizedBox(width: 4),
                          OutlinedButton.icon(
                            onPressed: () => _showSupplierStatementModal(context, b),
                            icon: const Icon(Icons.list_alt, size: 12),
                            label: const Text('كشف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4)),
                          ),
                        ],
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          )
        else
          Column(
            children: supplierBills.map((b) {
              final remaining = SafeCast.toDouble(b['remainingAmount']);
              final isOverdue = (b['status'] as String).contains('متأخر');

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b['supplierName'].toString(), style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark)),
                                Text('${b['billNo']} | ${b['company']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                          Text('${remaining.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: remaining > 0 ? Colors.red : Colors.green)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMiniKPI('إجمالي الفاتورة', SafeCast.toDouble(b['totalAmount']).toStringAsFixed(2), Colors.blue, isMobile),
                          _buildMiniKPI('المدفوع', SafeCast.toDouble(b['paidAmount']).toStringAsFixed(2), Colors.green, isMobile),
                          _buildMiniKPI('تاريخ الاستحقاق', b['dueDate'].toString(), Colors.indigo, isMobile),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isOverdue ? Colors.red.withValues(alpha: 0.1) : (remaining == 0 ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(b['status'].toString(), style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: isOverdue ? Colors.red : (remaining == 0 ? Colors.green : Colors.orange))),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: remaining > 0.01 ? () => _showQuickPaymentDialog(context, accProv, b) : null,
                              icon: const Icon(Icons.payment, size: 14),
                              label: const Text('سداد الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 8)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showSupplierStatementModal(context, b),
                              icon: const Icon(Icons.list_alt, size: 14),
                              label: const Text('كشف حساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 3. SALES & PURCHASES ACCOUNTING VIEW (AUTO-JOURNAL ENTRIES & VAT) — LIVE DATA
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSalesAndPurchasesView(BuildContext context, AccountingProvider accProv, VeterinaryProvider vetProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding, double kpiSpacing) {
    final liveAuto = accProv.autoPostedOperations;
    final seenIds = liveAuto.map((e) => e['invNo']?.toString() ?? '').toSet();
    final liveVetSales = vetProv.invoicesList
        .where((inv) => inv['paymentStatus']?.toString() != 'ملغاة' && !seenIds.contains(inv['id']?.toString() ?? ''))
        .map((inv) {
          final invId = inv['id']?.toString() ?? '-';
          final total = SafeCast.toDouble(inv['grandTotal']);
          final tax = inv.containsKey('taxAmount')
              ? SafeCast.toDouble(inv['taxAmount'])
              : SafeCast.toDouble(inv['tax'], SafeCast.roundMoney(total - (total / 1.15)));
          final sub = inv.containsKey('subtotal')
              ? SafeCast.toDouble(inv['subtotal'])
              : SafeCast.roundMoney(total - tax);
          final matchedJe = accProv.journalEntries
              .where((e) => e.status == EntryStatus.posted && (e.entryNumber.contains(invId) || e.statement.contains(invId)))
              .firstOrNull;
          return <String, dynamic>{
            'invNo': invId,
            'type': 'مبيعات ${inv['serviceType'] ?? inv['service'] ?? 'العيادة البيطرية'}',
            'party': inv['clientName']?.toString() ?? 'عميل',
            'date': inv['date']?.toString() ?? '-',
            'subtotal': sub,
            'vat': tax,
            'total': total,
            'posted': matchedJe != null,
            'jeCode': matchedJe?.entryNumber ?? inv['journalEntryNumber']?.toString() ?? 'AUTO-GL',
            'entryLines': matchedJe != null
                ? matchedJe.lines
                    .map((l) => {
                          'code': l.accountCode,
                          'name': l.accountName,
                          'debit': l.debit,
                          'credit': l.credit,
                        })
                    .toList()
                : <Map<String, dynamic>>[],
          };
        })
        .toList();
    final combinedInvoices = <Map<String, dynamic>>[
      ...liveAuto,
      ...liveVetSales,
      if (liveAuto.isEmpty && liveVetSales.isEmpty) ..._salesPurchasesInvoices,
    ];
    bool isSalesInv(Map<String, dynamic> i) {
      final t = i['type']?.toString() ?? '';
      return t.contains('مبيعات') || t.contains('صيدل') || t.contains('عياد') || t.contains('تحاليل') || t.contains('تحليل') || t.contains('مختبر') || t.contains('جراح') || t.contains('عملية') || t.contains('ولادة');
    }
    double totalSales = combinedInvoices.where(isSalesInv).fold(0.0, (s, i) => s + SafeCast.toDouble(i['total']));
    double outputVat = combinedInvoices.where(isSalesInv).fold(0.0, (s, i) => s + SafeCast.toDouble(i['vat']));
    double totalPurchases = combinedInvoices.where((i) => (i['type']?.toString() ?? '').contains('مشتريات')).fold(0.0, (s, i) => s + SafeCast.toDouble(i['total']));
    double inputVat = combinedInvoices.where((i) => (i['type']?.toString() ?? '').contains('مشتريات')).fold(0.0, (s, i) => s + SafeCast.toDouble(i['vat']));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildKpiRow([
          _buildKpiBox('إجمالي مبيعات الفواتير', '${totalSales.toStringAsFixed(2)} ر.س', Icons.point_of_sale, Colors.teal, isDesktop, isTablet, isMobile),
          _buildKpiBox('ضريبة المبيعات 15% (مخرجات)', '${outputVat.toStringAsFixed(2)} ر.س', Icons.receipt_long, Colors.green, isDesktop, isTablet, isMobile),
          _buildKpiBox('إجمالي المشتريات المعتمدة', '${totalPurchases.toStringAsFixed(2)} ر.س', Icons.shopping_cart, Colors.indigo, isDesktop, isTablet, isMobile),
          _buildKpiBox('ضريبة المشتريات 15% (مدخلات)', '${inputVat.toStringAsFixed(2)} ر.س', Icons.inventory_2_outlined, Colors.blue, isDesktop, isTablet, isMobile),
        ], kpiSpacing, isDesktop, isTablet, isMobile),
        const SizedBox(height: 16),

        if (isDesktop)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('رقم الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('نوع المعاملة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الطرف المعني (العميل / المورد)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('المبلغ قبل الضريبة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('ضريبة 15%', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الإجمالي الشامل', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('حالة الترحيل المحاسبي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('القيد الآلي المتولد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                ],
                rows: combinedInvoices.map((inv) {
                  return DataRow(cells: [
                    DataCell(Text(inv['invNo'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary))),
                    DataCell(Text(inv['type'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                    DataCell(Text(inv['party'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text(inv['date'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text('${(inv['subtotal'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text('${(inv['vat'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.blueGrey))),
                    DataCell(Text('${(inv['total'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                        child: const Text('مُرحّل آلياً لليومية العامة ✓', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: Colors.green)),
                      ),
                    ),
                    DataCell(
                      ElevatedButton.icon(
                        onPressed: () => _showInvoiceJournalEntryDialog(context, inv),
                        icon: const Icon(Icons.account_tree_outlined, size: 14),
                        label: Text(inv['jeCode'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          )
        else if (isTablet)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columnSpacing: 14,
                horizontalMargin: 10,
                columns: const [
                  DataColumn(label: Text('الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('النوع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الطرف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('قبل الضريبة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('ضريبة 15%', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الإجمالي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الترحيل', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('القيد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                ],
                rows: combinedInvoices.map((inv) {
                  return DataRow(cells: [
                    DataCell(Text(inv['invNo'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.primary))),
                    DataCell(Text(inv['type'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10))),
                    DataCell(Text(inv['party'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(Text(inv['date'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(Text('${(inv['subtotal'] as double).toStringAsFixed(2)}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(Text('${(inv['vat'] as double).toStringAsFixed(2)}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.blueGrey))),
                    DataCell(Text('${(inv['total'] as double).toStringAsFixed(2)}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                        child: const Text('مُرحّل ✓', style: TextStyle(fontFamily: 'TajawalM', fontSize: 9.5, color: Colors.green)),
                      ),
                    ),
                    DataCell(
                      ElevatedButton.icon(
                        onPressed: () => _showInvoiceJournalEntryDialog(context, inv),
                        icon: const Icon(Icons.account_tree_outlined, size: 12),
                        label: Text(inv['jeCode'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          )
        else
          Column(
            children: combinedInvoices.map((inv) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(inv['invNo'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                                Text('${inv['type']} | ${inv['party']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                          Text('${(inv['total'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMiniKPI('قبل الضريبة', '${(inv['subtotal'] as double).toStringAsFixed(2)}', Colors.blue, isMobile),
                          _buildMiniKPI('ضريبة 15%', '${(inv['vat'] as double).toStringAsFixed(2)}', Colors.blueGrey, isMobile),
                          _buildMiniKPI('التاريخ', inv['date'] as String, Colors.indigo, isMobile),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                        child: const Text('مُرحّل آلياً لليومية العامة ✓', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.green)),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showInvoiceJournalEntryDialog(context, inv),
                          icon: const Icon(Icons.account_tree_outlined, size: 14),
                          label: Text('عرض القيد المحاسبي: ${inv['jeCode']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, padding: const EdgeInsets.symmetric(vertical: 8)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 4. INVENTORY ACCOUNTING VIEW (VALUATION & ADJUSTMENTS)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildInventoryAccountingView(BuildContext context, AccountingProvider accProv, VeterinaryProvider vetProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding, double kpiSpacing) {
    final liveInventoryItems = <Map<String, dynamic>>[
      ...vetProv.mainWarehouseInventoryList.asMap().entries.map((entry) {
        final idx = entry.key;
        final mw = entry.value;
        final qty = (mw['mainQty'] as num?)?.toInt() ?? 0;
        final unitCost = (mw['costPrice'] as num?)?.toDouble() ?? 0.0;
        return {
          'code': mw['sku']?.toString() ?? 'MW',
          'name': '${mw['name']} (مخزن رئيسي)',
          'category': mw['category']?.toString() ?? 'أدوية بيطرية',
          'location': 'المخزن الرئيسي',
          'sourceType': 'main',
          'sourceIndex': idx,
          'qty': qty,
          'unit': mw['unit']?.toString() ?? 'علبة',
          'unitCost': unitCost,
          'totalValue': qty * unitCost,
          'turnover': qty > 100 ? 'مرتفع' : 'متوسط',
        };
      }),
      ...vetProv.pharmacyInventoryList.asMap().entries.map((entry) {
        final idx = entry.key;
        final ph = entry.value;
        final qty = (ph['availableQty'] as num?)?.toInt() ?? 0;
        final unitCost = vetProv.getProductCostPrice(ph['name'].toString(), sku: ph['sku']?.toString(), fallback: 50.0);
        return {
          'code': ph['sku']?.toString() ?? 'PHM',
          'name': '${ph['name']} (الصيدلية)',
          'category': 'مخزون الصيدلية الفرعي',
          'location': 'الصيدلية',
          'sourceType': 'pharmacy',
          'sourceIndex': idx,
          'qty': qty,
          'unit': ph['unitDosage']?.toString() ?? 'وحدة',
          'unitCost': unitCost,
          'totalValue': qty * unitCost,
          'turnover': qty > 50 ? 'مرتفع' : 'منخفض',
        };
      }),
    ];
    final itemsToShow = liveInventoryItems.isNotEmpty ? liveInventoryItems : _inventoryItems;
    double totalInventoryBookValue = itemsToShow.fold(0.0, (s, i) => s + (i['totalValue'] as num).toDouble());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Action Header
        if (isDesktop || isTablet)
          Container(
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('التقييم المحاسبي للمخزون والتسويات الجردية 📦', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: isDesktop ? 15 : 14, color: AppColors.textDark)),
                    Text('طريقة التقييم المعتمدة: المتوسط المرجح المتكافئ (Weighted Average Cost - WAC)', style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 11 : 10.5, color: AppColors.textGray)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showInventoryAdjustmentDialog(context, accProv, itemsToShow),
                  icon: const Icon(Icons.tune, size: 16),
                  label: Text('إجراء تسوية جرد مخزني (عجز / فائض)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: isDesktop ? 12 : 11)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12, vertical: 10)),
                ),
              ],
            ),
          )
        else
          Container(
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('التقييم المحاسبي للمخزون والتسويات الجردية 📦', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark)),
                    Text('طريقة التقييم: المتوسط المرجح (WAC)', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showInventoryAdjustmentDialog(context, accProv, itemsToShow),
                    icon: const Icon(Icons.tune, size: 16),
                    label: const Text('إجراء تسوية جرد مخزني (عجز / فائض)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, padding: const EdgeInsets.symmetric(vertical: 10)),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),

        // KPIs
        _buildKpiRow([
          _buildKpiBox('إجمالي قيمة المخزون الدفتري (ح/ 11401)', '${totalInventoryBookValue.toStringAsFixed(2)} ر.س', Icons.inventory_2, AppColors.primary, isDesktop, isTablet, isMobile),
          _buildKpiBox('طريقة التقييم المعتمدة بالدفاتر', 'المتوسط المرجح WAC', Icons.calculate_outlined, Colors.purple, isDesktop, isTablet, isMobile),
          _buildKpiBox('أصناف الأدوية واللقاحات المقيمة', '${itemsToShow.length} صنف (مخزن رئيسي + صيدلية)', Icons.medical_services_outlined, Colors.teal, isDesktop, isTablet, isMobile),
        ], kpiSpacing, isDesktop, isTablet, isMobile),
        const SizedBox(height: 16),

        // Inventory Valuation Table / Card List
        if (isDesktop)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('كود الصنف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('اسم الصنف / المستحضر', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('التصنيف المخزني', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الرصيد الدفتري', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الوحدة الدفترية', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('متوسط تكلفة الوحدة WAC', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('إجمالي القيمة الدفترية', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('معدل الدوران المالي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                ],
                rows: itemsToShow.map((item) {
                  return DataRow(cells: [
                    DataCell(Text(item['code'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primary))),
                    DataCell(Text(item['name'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                    DataCell(Text(item['category'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                    DataCell(Text('${item['qty']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                    DataCell(Text(item['unit'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text('${(item['unitCost'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text('${(item['totalValue'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0D47A1)))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                        child: Text(item['turnover'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: Colors.teal)),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          )
        else if (isTablet)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columnSpacing: 14,
                horizontalMargin: 10,
                columns: const [
                  DataColumn(label: Text('الكود', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الصنف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('التصنيف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الرصيد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الوحدة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('تكلفة WAC', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('القيمة الإجمالية', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                  DataColumn(label: Text('الدوران', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                ],
                rows: itemsToShow.map((item) {
                  return DataRow(cells: [
                    DataCell(Text(item['code'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10, color: AppColors.primary))),
                    DataCell(Text(item['name'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10))),
                    DataCell(Text(item['category'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray))),
                    DataCell(Text('${item['qty']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10))),
                    DataCell(Text(item['unit'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(Text('${(item['unitCost'] as double).toStringAsFixed(2)}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                    DataCell(Text('${(item['totalValue'] as double).toStringAsFixed(2)}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 10, color: Color(0xFF0D47A1)))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                        child: Text(item['turnover'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 9.5, color: Colors.teal)),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          )
        else
          Column(
            children: itemsToShow.map((item) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item['name'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark)),
                                Text('${item['code']} | ${item['category']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                          Text('${(item['totalValue'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMiniKPI('الرصيد', '${item['qty']} ${item['unit']}', Colors.blue, isMobile),
                          _buildMiniKPI('تكلفة الوحدة WAC', '${(item['unitCost'] as double).toStringAsFixed(2)}', Colors.indigo, isMobile),
                          _buildMiniKPI('الدوران', item['turnover'] as String, Colors.teal, isMobile),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // RESPONSIVE HELPER WIDGETS
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildKpiRow(List<Widget> children, double spacing, bool isDesktop, bool isTablet, bool isMobile) {
    if (isDesktop || isTablet) {
      return Row(
        children: children.asMap().entries.map((entry) {
          int index = entry.key;
          Widget child = entry.value;
          if (index > 0) return Expanded(child: Padding(padding: EdgeInsets.only(left: spacing), child: child));
          return Expanded(child: child);
        }).toList(),
      );
    } else {
      return Column(
        children: children.asMap().entries.map((entry) {
          int index = entry.key;
          Widget child = entry.value;
          if (index > 0) return Padding(padding: EdgeInsets.only(top: spacing), child: child);
          return child;
        }).toList(),
      );
    }
  }

  Widget _buildKpiBox(String title, String val, IconData icon, Color color, bool isDesktop, bool isTablet, bool isMobile) {
    final double avatarSize = isDesktop ? 18 : (isTablet ? 16 : 14);
    final double titleSize = isDesktop ? 11 : (isTablet ? 10 : 9);
    final double valSize = isDesktop ? 13 : (isTablet ? 12 : 11);
    final double padding = isDesktop ? 14 : (isTablet ? 12 : 10);

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), radius: avatarSize, child: Icon(icon, color: color, size: avatarSize)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontFamily: 'TajawalR', fontSize: titleSize, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                Text(val, style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: valSize, color: color), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgingPill(String label, String amount, Color color, double percent, bool isDesktop, bool isTablet, bool isMobile) {
    final double labelSize = isDesktop ? 11 : (isTablet ? 10 : 9);
    final double amountSize = isDesktop ? 13 : (isTablet ? 12 : 11);
    final double hPadding = isDesktop ? 12 : (isTablet ? 10 : 8);
    final double vPadding = isDesktop ? 10 : (isTablet ? 8 : 6);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withValues(alpha: 0.2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: labelSize, color: color)),
          const SizedBox(height: 4),
          Text(amount, style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: amountSize, color: color)),
        ],
      ),
    );
  }

  Widget _buildMiniKPI(String label, String value, Color color, bool isMobile) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 11 : 12, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontFamily: 'TajawalR', fontSize: 9, color: AppColors.textGray)),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // INTERACTIVE MODALS (unchanged)
  // ───────────────────────────────────────────────────────────────────────────

  /// Quick Receipt Dialog (سند قبض سريع للعميل — مربوط بالفواتير الحقيقية)
  void _showQuickReceiptDialog(BuildContext context, AccountingProvider accProv, Map<String, dynamic> customer) {
    final currBal = SafeCast.toDouble(customer['balance']);
    final cashBankList = accProv.accounts
        .where((a) => !a.isGroup && a.isActive && (a.code.startsWith('111') || a.code.startsWith('112')))
        .toList();
    if (cashBankList.isEmpty) return;
    Account selectedAcc = cashBankList.firstWhere((a) => a.code == '11101', orElse: () => cashBankList.first);

    final amountCtrl = TextEditingController(text: currBal.toStringAsFixed(2));
    final noteCtrl = TextEditingController(text: 'تحصيل دفعة من حساب العميل ${customer['name']}');

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [amountCtrl, noteCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (ctx, setDlgState) => AlertDialog(
              title: Text('إصدار سند قبض مباشر: ${customer['name']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 15)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ المقبوض (ر.س)', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Account>(
                    initialValue: selectedAcc,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'إيداع إلى (خزينة / بنك)', border: OutlineInputBorder()),
                    items: cashBankList.map((a) => DropdownMenuItem(value: a, child: Text('${a.code} - ${a.nameAr}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12), overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setDlgState(() => selectedAcc = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'البيان', border: OutlineInputBorder())),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  onPressed: () {
                    final amt = SafeCast.roundMoney(SafeCast.toDouble(amountCtrl.text));
                    if (amt <= 0 || amt > currBal + 0.01) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('يجب أن يكون المبلغ بين 0.01 و ${currBal.toStringAsFixed(2)} ر.س'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    if (accProv.isPeriodClosed(DateTime.now())) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('الفترة المحاسبية مغلقة ولا يمكن تسجيل سند قبض'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    try {
                      final finProv = Provider.of<FinancialProvider>(context, listen: false);
                      final vetProv = Provider.of<VeterinaryProvider>(context, listen: false);
                      final labProv = Provider.of<LabProvider>(context, listen: false);
                      final method = selectedAcc.nameAr.contains('بنك') || selectedAcc.nameAr.contains('مصرف') ? 'تحويل بنكي' : 'كاش';
                      if (accProv.isPeriodClosed(DateTime.now())) {
                        throw Exception('الفترة المحاسبية الحالية مغلقة — تعذر إنشاء سند القبض');
                      }

                      accProv.addVoucher(
                        FinancialVoucher(
                          id: UniqueIdGenerator.next('VOU'),
                          voucherNumber: UniqueIdGenerator.next('REC'),
                          type: VoucherType.receipt,
                          partyName: customer['name']?.toString() ?? '',
                          partyType: 'عميل',
                          amount: amt,
                          paymentMethod: method,
                          accountUsed: selectedAcc.nameAr,
                          accountId: selectedAcc.id,
                          date: DateTime.now(),
                          statement: noteCtrl.text.trim(),
                          createdBy: 'مدير الحسابات',
                        ),
                      );
                      finProv.addReceiptVoucher(
                        account: selectedAcc.nameAr,
                        amount: amt,
                        party: customer['name']?.toString() ?? '',
                        notes: noteCtrl.text.trim(),
                      );

                      // تسوية الفواتير المفتوحة للعميل في VeterinaryProvider + LabProvider
                      double leftToApply = amt;
                      final cName = customer['name']?.toString() ?? '';
                      final cId = customer['id']?.toString() ?? '';
                      for (final inv in vetProv.invoicesList) {
                        if (leftToApply <= 0.01) break;
                        if (inv['paymentStatus']?.toString() == 'ملغاة') continue;
                        final matchesClient = (inv['clientId']?.toString() == cId) || (inv['clientName']?.toString() == cName);
                        if (!matchesClient) continue;
                        final rem = SafeCast.toDouble(inv['remainingAmount']);
                        if (rem <= 0.01) continue;
                        final apply = leftToApply >= rem ? rem : leftToApply;
                        final invId = inv['id']?.toString() ?? '';
                        vetProv.collectInvoicePayment(invId, apply, method);
                        labProv.updateInvoicePaymentStatus(invId, (rem - apply) <= 0.01 ? 'مدفوعة' : 'مدفوعة جزئياً');
                        leftToApply = SafeCast.roundMoney(leftToApply - apply);
                      }

                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('✓ تم إنشاء سند القبض وتسوية ذمة العميل وترحيل القيد بنجاح')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('تأكيد وقبض'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Quick Payment Dialog (سند صرف سريع للمورد — مربوط بدفتر الموردين والخزينة)
  void _showQuickPaymentDialog(BuildContext context, AccountingProvider accProv, Map<String, dynamic> bill) {
    final remBal = SafeCast.toDouble(bill['remainingAmount']);
    final cashBankList = accProv.accounts
        .where((a) => !a.isGroup && a.isActive && (a.code.startsWith('111') || a.code.startsWith('112')))
        .toList();
    if (cashBankList.isEmpty) return;
    Account selectedAcc = cashBankList.firstWhere((a) => a.code == '11201', orElse: () => cashBankList.first);
    final amountCtrl = TextEditingController(text: remBal.toStringAsFixed(2));
    final noteCtrl = TextEditingController(text: 'سداد فاتورة توريد رقم ${bill['billNo']} للمورد ${bill['supplierName']}');

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [amountCtrl, noteCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (ctx, setDlgState) => AlertDialog(
              title: Text('إصدار سند صرف للمورد: ${bill['supplierName']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 15)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'مبلغ السداد (ر.س)', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Account>(
                    initialValue: selectedAcc,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'الخصم من (خزينة / بنك)', border: OutlineInputBorder()),
                    items: cashBankList.map((a) => DropdownMenuItem(value: a, child: Text('${a.code} - ${a.nameAr}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12), overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setDlgState(() => selectedAcc = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'البيان', border: OutlineInputBorder())),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  onPressed: () {
                    final amt = SafeCast.roundMoney(SafeCast.toDouble(amountCtrl.text));
                    if (amt <= 0 || amt > remBal + 0.01) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('يجب أن يكون مبلغ السداد بين 0.01 و ${remBal.toStringAsFixed(2)} ر.س'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    if (accProv.isPeriodClosed(DateTime.now())) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('الفترة المحاسبية مغلقة ولا يمكن تسجيل سند صرف'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    try {
                      final finProv = Provider.of<FinancialProvider>(context, listen: false);
                      final supName = bill['supplierName']?.toString() ?? '';
                      final billNo = bill['billNo']?.toString() ?? 'SUP';
                      final hasLedgerSup = finProv.supplierTransactions.any((s) => s['supplierName'] == supName);
                      if (hasLedgerSup) {
                        finProv.recordSupplierPayment(
                          supplierName: supName,
                          billId: billNo,
                          amount: amt,
                          accountUsed: selectedAcc.nameAr,
                        );
                      } else {
                        finProv.addPaymentVoucher(
                          account: selectedAcc.nameAr,
                          amount: amt,
                          party: supName,
                          notes: noteCtrl.text.trim(),
                        );
                      }
                      accProv.addVoucher(
                        FinancialVoucher(
                          id: UniqueIdGenerator.next('VOU'),
                          voucherNumber: UniqueIdGenerator.next('PAY'),
                          type: VoucherType.payment,
                          partyName: supName,
                          partyType: 'مورد',
                          amount: amt,
                          paymentMethod: selectedAcc.nameAr.contains('بنك') || selectedAcc.nameAr.contains('مصرف') ? 'تحويل بنكي' : 'خزينة',
                          accountUsed: selectedAcc.nameAr,
                          accountId: selectedAcc.id,
                          date: DateTime.now(),
                          statement: noteCtrl.text.trim(),
                          createdBy: 'مدير الحسابات',
                        ),
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('✓ تم إنشاء سند الصرف وتخفيض التزام المورد بنجاح')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  child: const Text('تأكيد وسداد'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Customer Statement Modal
  void _showCustomerStatementModal(BuildContext context, Map<String, dynamic> customer) {
    final history = customer['history'] as List<Map<String, dynamic>>? ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('كشف حساب العميل: ${customer['name']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('كود العميل: ${customer['id']} | الرصيد المستحق: ${(customer['balance'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                  ],
                ),
                IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
              ],
            ),
            const Divider(height: 24),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('البيان والعملية', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('مدين (فواتير)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('دائن (سداد)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  DataColumn(label: Text('الرصيد التراكمي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                ],
                rows: history.map((h) {
                  return DataRow(cells: [
                    DataCell(Text(h['date'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(Text(h['type'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                    DataCell(Text('${(h['debit'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.red))),
                    DataCell(Text('${(h['credit'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green))),
                    DataCell(Text('${(h['balance'] as double).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  ]);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Supplier Statement Modal
  void _showSupplierStatementModal(BuildContext context, Map<String, dynamic> bill) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('بيانات فاتورة المورد: ${bill['supplierName']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${bill['company']} | فاتورة رقم: ${bill['billNo']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                  ],
                ),
                IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  _buildStatementRow('إجمالي قيمة فاتورة الشراء:', '${(bill['totalAmount'] as double).toStringAsFixed(2)} ر.س'),
                  _buildStatementRow('المبلغ المسدد حتى الآن:', '${(bill['paidAmount'] as double).toStringAsFixed(2)} ر.س', color: Colors.green),
                  _buildStatementRow('الرصيد المتبقي المستحق:', '${(bill['remainingAmount'] as double).toStringAsFixed(2)} ر.س', color: Colors.red),
                  _buildStatementRow('تاريخ استحقاق الفاتورة:', '${bill['dueDate']}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatementRow(String title, String val, {Color color = AppColors.textDark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
          Text(val, style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12.5, color: color)),
        ],
      ),
    );
  }

  /// Invoice Journal Entry Breakdown Dialog
  void _showInvoiceJournalEntryDialog(BuildContext context, Map<String, dynamic> inv) {
    final rawLines = inv['entryLines'] as List? ?? const [];
    final entryLines = rawLines.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('القيد المحاسبي المزدوج للفاتورة (${inv['invNo']})', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('مرجع القيد باليومية العامة: ${inv['jeCode'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: const Text('متوازن ✓ (Balanced)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.green)),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 600, maxHeight: MediaQuery.of(context).size.height * 0.7),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                  columns: const [
                    DataColumn(label: Text('كود الحساب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                    DataColumn(label: Text('اسم الحساب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                    DataColumn(label: Text('مدين (Debit)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                    DataColumn(label: Text('دائن (Credit)', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 12))),
                  ],
                  rows: entryLines.map((line) {
                    final d = SafeCast.toDouble(line['debit']);
                    final c = SafeCast.toDouble(line['credit']);
                    return DataRow(cells: [
                      DataCell(Text(line['code']?.toString() ?? '-', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 11))),
                      DataCell(Text(line['name']?.toString() ?? '-', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5))),
                      DataCell(Text(d > 0 ? '${d.toStringAsFixed(2)} ر.س' : '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green))),
                      DataCell(Text(c > 0 ? '${c.toStringAsFixed(2)} ر.س' : '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.red))),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
          ],
        ),
      ),
    );
  }

  /// Inventory Adjustment Dialog (تسوية جرد مخزني)
  void _showInventoryAdjustmentDialog(BuildContext context, AccountingProvider accProv, List<Map<String, dynamic>> inventoryItems) {
    final sourceItems = inventoryItems.isNotEmpty ? inventoryItems : _inventoryItems;
    if (sourceItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد أصناف متاحة للتسوية الجردية'), backgroundColor: Colors.orange),
      );
      return;
    }
    final vetProv = Provider.of<VeterinaryProvider>(context, listen: false);
    int selectedIdx = 0;
    bool isShortage = true;
    final amountCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final reasonCtrl = TextEditingController(text: 'تسوية ناتجة عن محضر الجرد الفعلي للمستودع');

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [amountCtrl, qtyCtrl, reasonCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDlgState) {
            final currentItem = sourceItems[selectedIdx];
            final currentName = currentItem['name']?.toString() ?? 'صنف';
            final currentLocation = currentItem['location']?.toString() ?? 'المخزن';
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: const Text('إجراء تسوية جرد مخزني وقيد تسوية آلي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 15)),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: selectedIdx,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'الصنف المراد تسويته', border: OutlineInputBorder()),
                        items: sourceItems.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final i = entry.value;
                          final loc = i['location']?.toString();
                          final label = loc != null && loc.isNotEmpty ? '${i['name']} ($loc)' : '${i['name']}';
                          return DropdownMenuItem<int>(
                            value: idx,
                            child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                          );
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setDlgState(() => selectedIdx = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('عجز وفاقد مخزني (Shortage)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                              icon: Icon(Icons.trending_down, color: Colors.red, size: 16),
                            ),
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('فائض جرد (Surplus)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                              icon: Icon(Icons.trending_up, color: Colors.green, size: 16),
                            ),
                          ],
                          selected: {isShortage},
                          onSelectionChanged: (Set<bool> newSelection) {
                            setDlgState(() => isShortage = newSelection.first);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية المعدلة (وحدة)', border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      TextFormField(controller: amountCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'قيمة التسوية الإجمالية (ر.س)', border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      TextFormField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'سبب التسوية وملاحظات الجرد', border: OutlineInputBorder())),
                    ],
                  ),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                  ElevatedButton(
                    onPressed: () {
                      final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                      final qtyDelta = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                      if (amt <= 0 || !amt.isFinite || qtyDelta <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('يرجى إدخال كمية وقيمة صالحة أكبر من صفر'), backgroundColor: Colors.orange),
                        );
                        return;
                      }
                      try {
                        accProv.addInventoryAdjustment(
                          itemName: '$currentName ($currentLocation)',
                          amount: amt,
                          isShortage: isShortage,
                          reason: reasonCtrl.text.trim(),
                          userId: 'مدير الحسابات',
                        );
                        final srcType = currentItem['sourceType']?.toString() ?? '';
                        final srcIdx = currentItem['sourceIndex'] as int? ?? -1;
                        if (srcIdx >= 0) {
                          final curQty = (currentItem['qty'] as num?)?.toInt() ?? 0;
                          final newQty = (isShortage ? curQty - qtyDelta : curQty + qtyDelta).clamp(0, 999999);
                          if (srcType == 'pharmacy') {
                            vetProv.adjustPharmacyStockQty(srcIdx, newQty);
                          } else if (srcType == 'main') {
                            vetProv.updateMainWarehouseQty(srcIdx, newQty);
                          }
                        }
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.green.shade800,
                            content: Text('✓ تم إنشاء قيد تسوية الجرد (${isShortage ? 'عجز' : 'فائض'}) بقيمة ${amt.toStringAsFixed(2)} ر.س وتحديث الرصيد المخزني'),
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(backgroundColor: Colors.red, content: Text('تعذر تنفيذ التسوية: ${e.toString().replaceAll("Exception: ", "")}')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                    child: const Text('تأكيد وإنشاء قيد التسوية'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}