import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

/// Reagents & Consumables Management Screen
/// Manage laboratory reagents, consumables, and inventory tracking
class LabReagentsConsumablesScreen extends StatefulWidget {
  final ValueChanged<String>? onNavigate;
  const LabReagentsConsumablesScreen({super.key, this.onNavigate});

  @override
  State<LabReagentsConsumablesScreen> createState() => _LabReagentsConsumablesScreenState();
}

class _LabReagentsConsumablesScreenState extends State<LabReagentsConsumablesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedCategory = 'ALL';
  bool _showLowStockOnly = false;
  String _sortBy = 'name'; // name, quantity, expiry, category

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labProv = context.watch<LabProvider>();
    final reagents = labProv.reagents;
    final consumables = labProv.consumables;

    final filteredReagents = _filterItems(reagents, _searchQuery, _selectedCategory, _showLowStockOnly);
    final filteredConsumables = _filterItems(consumables, _searchQuery, _selectedCategory, _showLowStockOnly);

    return Scaffold(
      backgroundColor: AppColors.inputBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('إدارة المواد الكاشفة والمستهلكات'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontFamily: 'TajawalM', fontSize: 12),
          tabs: const [
            Tab(text: 'المواد الكاشفة', icon: Icon(Icons.science, size: 18)),
            Tab(text: 'المستهلكات', icon: Icon(Icons.inventory_2, size: 18)),
            Tab(text: 'طلبات الإمداد', icon: Icon(Icons.local_shipping_outlined, size: 18)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_shopping_cart_rounded),
            onPressed: () => _openCreateLabSupplyAction(context),
            tooltip: 'طلب إمداد من المخزن الرئيسي',
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
            tooltip: 'بحث',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'تصفية وفرز',
            onSelected: (value) {
              setState(() {
                switch (value) {
                  case 'low_stock': _showLowStockOnly = !_showLowStockOnly; break;
                  case 'sort_name': _sortBy = 'name'; break;
                  case 'sort_qty': _sortBy = 'quantity'; break;
                  case 'sort_expiry': _sortBy = 'expiry'; break;
                  case 'sort_category': _sortBy = 'category'; break;
                }
              });
            },
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: 'low_stock',
                checked: _showLowStockOnly,
                child: const Text('مخزون منخفض فقط'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'sort_name', child: Text('فرز حسب الاسم')),
              const PopupMenuItem(value: 'sort_qty', child: Text('فرز حسب الكمية')),
              const PopupMenuItem(value: 'sort_expiry', child: Text('فرز حسب تاريخ الانتهاء')),
              const PopupMenuItem(value: 'sort_category', child: Text('فرز حسب الفئة')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddItemDialog(context),
            tooltip: 'إضافة مادة جديدة',
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats summary bar
          _buildStatsBar(labProv, reagents, consumables),
          // Low-stock & supply order alert banner
          _buildSupplyAlertBanner(context, labProv),
          // Category filter chips
          _buildCategoryFilter(),
          // Main content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildReagentsTab(filteredReagents),
                _buildConsumablesTab(filteredConsumables),
                _buildSupplyOrdersTab(context, labProv),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openCreateLabSupplyAction(BuildContext context, {List<String>? targetIds}) {
    if (widget.onNavigate != null && targetIds == null) {
      widget.onNavigate!('create_lab_supply_order');
      return;
    }
    final labProv = context.read<LabProvider>();
    final vetProv = context.read<VeterinaryProvider>();
    final items = labProv.buildLabSupplyRequestItems(targetIds: targetIds);
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد كواشف أو مستهلكات ناقصة حالياً — يمكنك طلب الإمداد من تبويب طلبات الإمداد')),
      );
      return;
    }
    vetProv.addSupplyOrder(
      UniqueIdGenerator.next('LAB-SUP'),
      'المختبر البيطري المركزي',
      ClinicIdentity.mainAddressAr,
      ClinicIdentity.phone,
      items,
      department: 'lab',
    );
    _tabController.animateTo(2);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إرسال طلب إمداد للمختبر (${items.length} صنف) إلى المخزن الرئيسي'),
        backgroundColor: const Color(0xFF0F6224),
      ),
    );
  }

  Future<void> _showDoctorReceiptDialog(BuildContext context, Map<String, dynamic> order) async {
    String defaultDoc = 'دكتور المختبر البيطري';
    try {
      final user = context.read<AuthProvider>().currentUserName;
      if (user.trim().isNotEmpty) defaultDoc = user.trim();
    } catch (_) {}
    final doctorCtrl = TextEditingController(text: defaultDoc);
    final items = ((order['items'] as List?) ?? const []).whereType<Map>().toList();
    String capturedDoctor = defaultDoc;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [doctorCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Text('تأكيد استلام دكتور المختبر - طلب ${order['id']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 15)),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'يرجى مطابقة الكميات والعبوات الواردة من المخزن الرئيسي قبل إضافتها لأرصدة المختبر:',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
                    ),
                    const SizedBox(height: 10),
                    ...items.map((it) => Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F6F8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${it['name'] ?? ''} (${it['sku'] ?? ''})',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${it['qty'] ?? 0} ${it['unit'] ?? 'عبوة'}',
                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF0F6224)),
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 10),
                    TextField(
                      controller: doctorCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم دكتور المختبر المستلم',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                onPressed: () {
                  capturedDoctor = doctorCtrl.text.trim();
                  Navigator.pop(ctx, true);
                },
                icon: const Icon(Icons.verified_rounded, size: 17),
                label: const Text('تأكيد الاستلام وإضافة للعبوات', style: TextStyle(fontFamily: 'TajawalM')),
              ),
            ],
          ),
        ),
      ),
    );
    final doctorName = capturedDoctor;

    if (confirmed != true || !context.mounted) return;
    final vetProv = context.read<VeterinaryProvider>();
    final labProv = context.read<LabProvider>();
    final orderId = order['id'].toString();
    final Map<String, dynamic>? receipt;
    try {
      receipt = vetProv.confirmSupplyOrderReceipt(orderId,
        receivedBy: doctorName.isNotEmpty ? doctorName : 'دكتور المختبر البيطري',
        receiveLabItems: (items) => labProv.receiveLabSupplyOrder(items, orderId: orderId));
    } on Exception catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red,
      ));
      return;
    }
    if (receipt == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تأكيد استلام شحنة ${order['id']} بواسطة ${receipt['receivedBy'] ?? doctorName} وإضافة العبوات لمخزون المختبر'),
        backgroundColor: const Color(0xFF0F6224),
      ),
    );
  }

  Widget _buildSupplyAlertBanner(BuildContext context, LabProvider labProv) {
    final lowReagents = labProv.lowStockReagents;
    final lowConsumables = labProv.lowStockConsumables;
    final totalLow = lowReagents.length + lowConsumables.length;
    final vetProv = context.watch<VeterinaryProvider>();
    final dispatchedForLab = vetProv.dispatchedLabSupplyOrders;
    final pendingLab = vetProv.pendingLabSupplyOrders;

    if (totalLow == 0 && dispatchedForLab.isEmpty && pendingLab.isEmpty) {
      return const SizedBox.shrink();
    }

    final isDispatchReady = dispatchedForLab.isNotEmpty;
    final bannerColor = totalLow > 0
        ? Colors.red.shade50
        : (isDispatchReady ? Colors.green.shade50 : Colors.blue.shade50);
    final borderColor = totalLow > 0
        ? Colors.red.shade300
        : (isDispatchReady ? Colors.green.shade300 : Colors.blue.shade300);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bannerColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          Row(
            children: [
              Icon(
                totalLow > 0
                    ? Icons.notifications_active_rounded
                    : (isDispatchReady ? Icons.local_shipping_outlined : Icons.hourglass_top_rounded),
                color: totalLow > 0
                    ? Colors.red.shade700
                    : (isDispatchReady ? Colors.green.shade700 : Colors.blue.shade700),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  totalLow > 0
                      ? 'تنبيه قرب نفاذ أو انتهاء مخزون المختبر: $totalLow صنف (${lowReagents.length} محلول، ${lowConsumables.length} مستهلك)${isDispatchReady ? ' — كما توجد ${dispatchedForLab.length} شحنة وصلت بانتظار تأكيد استلام دكتور المختبر' : ' — اطلب إمداداً من المخزن الرئيسي.'}'
                      : (isDispatchReady
                          ? 'يوجد ${dispatchedForLab.length} طلب إمداد مشحون من المخزن الرئيسي بانتظار تأكيد استلام دكتور المختبر.'
                          : 'يوجد ${pendingLab.length} طلب إمداد للمختبر قيد التجهيز والصرف من المخزن الرئيسي.'),
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 12,
                    color: totalLow > 0
                        ? Colors.red.shade900
                        : (isDispatchReady ? Colors.green.shade900 : Colors.blue.shade900),
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (dispatchedForLab.isNotEmpty)
                ElevatedButton.icon(
                  onPressed: () {
                    _tabController.animateTo(2);
                    _showDoctorReceiptDialog(context, dispatchedForLab.first);
                  },
                  icon: const Icon(Icons.verified_outlined, size: 16),
                  label: Text(
                    'تأكيد استلام دكتور المختبر (${dispatchedForLab.length})',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6224),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              if (totalLow > 0)
                ElevatedButton.icon(
                  onPressed: () => _openCreateLabSupplyAction(context),
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                  label: const Text('طلب إمداد من المخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              if (pendingLab.isNotEmpty && totalLow == 0 && dispatchedForLab.isEmpty)
                OutlinedButton.icon(
                  onPressed: () => _tabController.animateTo(2),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('متابعة طلبات الإمداد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar(LabProvider labProv, List<LabReagent> reagents, List<LabConsumable> consumables) {
    final lowStockReagents = labProv.lowStockReagents.length;
    final lowStockConsumables = consumables.where((c) => c.isLowStock).length;
    final expiringSoonReagents = reagents.where((r) => r.isExpiringSoon).length;
    final totalAlerts = lowStockReagents + lowStockConsumables + expiringSoonReagents;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          if (isWide) {
            return Row(
              children: [
                Expanded(child: _buildStatCard('إجمالي الكاشفات', reagents.length.toString(), Icons.science, Colors.blue)),
                Expanded(child: _buildStatCard('منخفض المخزون (ك)', lowStockReagents.toString(), Icons.warning, lowStockReagents > 0 ? Colors.red : Colors.green)),
                Expanded(child: _buildStatCard('ينتهي قريباً (ك)', expiringSoonReagents.toString(), Icons.schedule, expiringSoonReagents > 0 ? Colors.orange : Colors.green)),
                Expanded(child: _buildStatCard('إجمالي المستهلكات', consumables.length.toString(), Icons.inventory_2, Colors.purple)),
                Expanded(child: _buildStatCard('منخفض المخزون (م)', lowStockConsumables.toString(), Icons.warning, lowStockConsumables > 0 ? Colors.red : Colors.green)),
                Expanded(child: _buildStatCard('تنبيهات', totalAlerts.toString(), Icons.notifications, totalAlerts > 0 ? Colors.orange : Colors.grey)),
              ],
            );
          }
          final itemWidth = (constraints.maxWidth - 16) / 3;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(width: itemWidth, child: _buildStatCard('إجمالي الكاشفات', reagents.length.toString(), Icons.science, Colors.blue)),
              SizedBox(width: itemWidth, child: _buildStatCard('نقص كواشف', lowStockReagents.toString(), Icons.warning, lowStockReagents > 0 ? Colors.red : Colors.green)),
              SizedBox(width: itemWidth, child: _buildStatCard('ينتهي قريباً', expiringSoonReagents.toString(), Icons.schedule, expiringSoonReagents > 0 ? Colors.orange : Colors.green)),
              SizedBox(width: itemWidth, child: _buildStatCard('المستهلكات', consumables.length.toString(), Icons.inventory_2, Colors.purple)),
              SizedBox(width: itemWidth, child: _buildStatCard('نقص مستهلكات', lowStockConsumables.toString(), Icons.warning, lowStockConsumables > 0 ? Colors.red : Colors.green)),
              SizedBox(width: itemWidth, child: _buildStatCard('تنبيهات', totalAlerts.toString(), Icons.notifications, totalAlerts > 0 ? Colors.orange : Colors.grey)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color, fontFamily: 'TajawalM'),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(fontSize: 10, color: AppColors.textGray, fontFamily: 'TajawalM'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    final categories = [
      'ALL',
      'كيمياء الدم',
      'الهرمونات',
      'CBC/دم',
      'البول',
      'مناعة',
      'أنابيب',
      'أكواب/شرائح',
      'قماش/مسحات',
      'قفازات/وقاية',
      'كيماويات تنظيف',
      'ماصات/معايرة',
      'إمداد المخزن الرئيسي',
      'عام',
      'أخرى',
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          color: Colors.white,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: FilterChip(
                  label: Text(category == 'ALL' ? 'الكل' : category, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                  checkmarkColor: AppColors.primary,
                  labelStyle: TextStyle(color: isSelected ? AppColors.primary : AppColors.textGray),
                ),
              );
            },
          ),
        ),
        if (_searchQuery.isNotEmpty || _showLowStockOnly)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color: Colors.white,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (_searchQuery.isNotEmpty)
                  InputChip(
                    label: Text('بحث: $_searchQuery', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                    onDeleted: () => setState(() => _searchQuery = ''),
                  ),
                if (_showLowStockOnly)
                  InputChip(
                    label: const Text('مخزون منخفض فقط', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                    onDeleted: () => setState(() => _showLowStockOnly = false),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildReagentsTab(List<LabReagent> reagents) {
    final sortedReagents = _sortItems(reagents);

    if (sortedReagents.isEmpty) {
      return _buildEmptyState('لا توجد مواد كاشفة مطابقة', Icons.science);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;
        final isTablet = constraints.maxWidth > 600;

        if (isDesktop) {
          return _buildReagentsDataTable(sortedReagents);
        } else {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedReagents.length,
            itemBuilder: (context, index) => _buildReagentCard(sortedReagents[index], isTablet),
          );
        }
      },
    );
  }

  Widget _buildConsumablesTab(List<LabConsumable> consumables) {
    final sortedConsumables = _sortItems(consumables);

    if (sortedConsumables.isEmpty) {
      return _buildEmptyState('لا توجد مستهلكات مطابقة', Icons.inventory);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;
        final isTablet = constraints.maxWidth > 600;

        if (isDesktop) {
          return _buildConsumablesDataTable(sortedConsumables);
        } else {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedConsumables.length,
            itemBuilder: (context, index) => _buildConsumableCard(sortedConsumables[index], isTablet),
          );
        }
      },
    );
  }

  Widget _buildSupplyOrdersTab(BuildContext context, LabProvider labProv) {
    final vetProv = context.watch<VeterinaryProvider>();
    final labOrders = vetProv.labSupplyOrders;
    final hasLow = labProv.totalSupplyAlertCount > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'طلبات إمداد المختبر الطبي من المخزن الرئيسي (محاليل وأدوات استخدام)',
                      style: TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'الإجمالي: ${labOrders.length} طلب | قيد الانتظار: ${vetProv.pendingLabSupplyOrders.length} | بانتظار تأكيد استلام دكتور المختبر: ${vetProv.dispatchedLabSupplyOrders.length}',
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (hasLow)
                      OutlinedButton.icon(
                        onPressed: () {
                          final items = labProv.buildLabSupplyRequestItems();
                          if (items.isEmpty) return;
                          vetProv.addSupplyOrder(
                            UniqueIdGenerator.next('LAB-SUP'),
                            'المختبر البيطري المركزي',
                            ClinicIdentity.mainAddressAr,
                            ClinicIdentity.phone,
                            items,
                            department: 'lab',
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم إرسال طلب إمداد سريع بالنواقص (${items.length} صنف) إلى المخزن الرئيسي'),
                              backgroundColor: const Color(0xFF0F6224),
                            ),
                          );
                        },
                        icon: const Icon(Icons.auto_fix_high, size: 16),
                        label: const Text('إرسال طلب سريع للنواقص', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      ),
                    ElevatedButton.icon(
                      onPressed: () => _openCreateLabSupplyAction(context),
                      icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                      label: const Text('إنشاء طلب إمداد للمختبر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (labOrders.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Column(
                children: [
                  Icon(Icons.local_shipping_outlined, size: 42, color: AppColors.textGray),
                  SizedBox(height: 8),
                  Text(
                    'لا توجد طلبات إمداد مسجلة للمختبر حالياً — عند نقص أي محلول أو أداة استخدام اضغط "إنشاء طلب إمداد للمختبر".',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                  ),
                ],
              ),
            )
          else
            ...labOrders.map((ord) {
              final status = (ord['status'] ?? 'معلق').toString();
              final isDispatched = status == 'تم الصرف';
              final isReceived = status == 'تم الاستلام بالفرع';
              final items = ((ord['items'] as List?) ?? const []).whereType<Map>().toList();
              final badgeColor = isReceived
                  ? const Color(0xFF0F6224)
                  : (isDispatched ? Colors.orange.shade800 : Colors.blue.shade700);
              final statusText = isReceived
                  ? 'تم الاستلام وإضافة العبوات للمختبر'
                  : (isDispatched ? 'تم الصرف من المخزن — بانتظار تأكيد دكتور المختبر' : 'معلق بالمخزن الرئيسي');

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDispatched ? Colors.green.shade400 : Colors.grey.shade200, width: isDispatched ? 1.5 : 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Text(
                          'طلب إمداد رقم: ${ord['id']}  •  ${ord['date'] ?? ''}',
                          style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13.5, color: AppColors.textDark),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: badgeColor),
                          ),
                          child: Text(statusText, style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: badgeColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: items.map((it) {
                        final usesPer = it['usesPerUnit'];
                        final packHint = usesPer != null ? ' ($usesPer استخدام/${it['unit'] ?? 'عبوة'})' : '';
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F6F8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${it['name'] ?? ''}: ${it['qty'] ?? 0} ${it['unit'] ?? 'عبوة'}$packHint',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                          ),
                        );
                      }).toList(),
                    ),
                    if (isReceived && (ord['receivedBy'] ?? '').toString().trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'تأكيد الاستلام بواسطة: ${ord['receivedBy']}',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF0F6224)),
                      ),
                    ],
                    if (isDispatched) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ElevatedButton.icon(
                          onPressed: () => _showDoctorReceiptDialog(context, ord),
                          icon: const Icon(Icons.verified_rounded, size: 17),
                          label: const Text('تأكيد الاستلام وإضافة للمخزون', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6224),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildReagentCard(LabReagent reagent, bool isTablet) {
    final isLowStock = reagent.isLowStock;
    final isExpiringSoon = reagent.isExpiringSoon;
    final daysToExpiry = reagent.expiryDate.difference(DateTime.now()).inDays;
    final category = _getReagentCategory(reagent);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _getCategoryColor(category).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_getCategoryIcon(category), color: _getCategoryColor(category), size: 28),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                reagent.name,
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            if (isLowStock)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('مخزون منخفض', style: TextStyle(fontSize: 10, color: Colors.red, fontFamily: 'TajawalM')),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${reagent.code} • ${reagent.manufacturer}', style: TextStyle(fontSize: 12, color: AppColors.textGray)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildInfoChip(
                  'العبوات: ${reagent.packsOnHand} ${reagent.unit} (${reagent.availableQuantity} استخدام • المفتوحة ${reagent.currentUnitRemainingUses}/${reagent.safeUsesPerUnit})',
                  Icons.inventory,
                  color: reagent.isOutOfStock ? Colors.red.shade900 : Colors.indigo,
                ),
                _buildInfoChip('حد إعادة الطلب: ${reagent.reorderLevel} استخدام', Icons.warning),
                _buildInfoChip(
                  'ينتهي: ${_formatDate(reagent.expiryDate)} ($daysToExpiry يوم)',
                  Icons.schedule,
                  color: isExpiringSoon ? Colors.orange : null,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: reagent.depletionRatio,
                minHeight: 5,
                backgroundColor: Colors.grey.shade200,
                color: reagent.isOutOfStock ? Colors.red.shade900 : (isLowStock ? Colors.red : Colors.green),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleReagentAction(value, reagent),
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'supply', child: Row(children: [Icon(Icons.add_shopping_cart_rounded, size: 18, color: AppColors.primary), SizedBox(width: 8), Text('طلب إمداد من المخزن')])),
            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('تعديل')])),
            const PopupMenuItem(value: 'restock', child: Row(children: [Icon(Icons.add_box, size: 18), SizedBox(width: 8), Text('إعادة تخزين')])),
            const PopupMenuItem(value: 'usage', child: Row(children: [Icon(Icons.analytics, size: 18), SizedBox(width: 8), Text('سجل الاستخدام')])),
            const PopupMenuDivider(),
            const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('حذف', style: TextStyle(color: Colors.red))])),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _buildDetailItem('الكود', reagent.code),
                _buildDetailItem('الرقم التسلسلي', reagent.lotNumber),
                _buildDetailItem('الشركة', reagent.manufacturer),
                _buildDetailItem('الأجهزة المتوافقة', reagent.compatibleDevices.join(', ')),
                _buildDetailItem('تخزين', reagent.storageCondition),
                _buildDetailItem('التكلفة/اختبار', '${reagent.costPerTest} ر.س'),
                _buildDetailItem('الاختبارات', reagent.testCodes.join(', ')),
                _buildDetailItem('الفئة', category),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsumableCard(LabConsumable consumable, bool isTablet) {
    final isLowStock = consumable.isLowStock;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _getConsumableCategoryColor(consumable.category).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_getConsumableCategoryIcon(consumable.category), color: _getConsumableCategoryColor(consumable.category), size: 28),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                consumable.name,
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            if (isLowStock)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('مخزون منخفض', style: TextStyle(fontSize: 10, color: Colors.red, fontFamily: 'TajawalM')),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${consumable.code} • ${consumable.category}', style: TextStyle(fontSize: 12, color: AppColors.textGray)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildInfoChip('الكمية: ${consumable.quantityOnHand} ${consumable.unit}', Icons.inventory),
                _buildInfoChip('المفتوحة: ${consumable.currentUnitRemainingUses}/${consumable.usesPerUnit} (إجمالي ${consumable.totalAvailableUses} استخدام)', Icons.biotech_outlined, color: Colors.indigo),
                _buildInfoChip('حد إعادة الطلب: ${consumable.reorderLevel} ${consumable.unit}', Icons.warning),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: consumable.depletionRatio,
                minHeight: 5,
                backgroundColor: Colors.grey.shade200,
                color: consumable.isOutOfStock ? Colors.red.shade900 : (isLowStock ? Colors.red : Colors.green),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleConsumableAction(value, consumable),
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'supply', child: Row(children: [Icon(Icons.add_shopping_cart_rounded, size: 18, color: AppColors.primary), SizedBox(width: 8), Text('طلب إمداد من المخزن')])),
            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('تعديل')])),
            const PopupMenuItem(value: 'restock', child: Row(children: [Icon(Icons.add_box, size: 18), SizedBox(width: 8), Text('إعادة تخزين')])),
            const PopupMenuItem(value: 'usage', child: Row(children: [Icon(Icons.analytics, size: 18), SizedBox(width: 8), Text('سجل الاستخدام')])),
            const PopupMenuDivider(),
            const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('حذف', style: TextStyle(color: Colors.red))])),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _buildDetailItem('الكود', consumable.code),
                _buildDetailItem('الفئة', consumable.category),
                _buildDetailItem('المورد', consumable.supplierId ?? 'غير محدد'),
                _buildDetailItem('وحدة القياس', consumable.unit),
                _buildDetailItem('التكلفة/وحدة', '${consumable.unitCost} ر.س'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReagentsDataTable(List<LabReagent> reagents) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 24,
        headingRowColor: WidgetStateProperty.resolveWith((states) => AppColors.primary.withValues(alpha: 0.1)),
        columns: const [
          DataColumn(label: Text('المادة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
          DataColumn(label: Text('الفئة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
          DataColumn(label: Text('المتوفر', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)), numeric: true),
          DataColumn(label: Text('حد الطلب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)), numeric: true),
          DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
          DataColumn(label: Text('تاريخ الانتهاء', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
          DataColumn(label: Text('التكلفة/اختبار', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)), numeric: true),
          DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
        ],
        rows: reagents.map((reagent) {
          final isLowStock = reagent.isLowStock;
          final isExpiringSoon = reagent.isExpiringSoon;
          final category = _getReagentCategory(reagent);

          return DataRow(
            color: WidgetStateProperty.resolveWith((states) {
              if (isLowStock) return Colors.red.withValues(alpha: 0.05);
              if (isExpiringSoon) return Colors.orange.withValues(alpha: 0.05);
              return null;
            }),
            cells: [
              DataCell(Text(reagent.name, style: const TextStyle(fontFamily: 'TajawalM'))),
              DataCell(Chip(
                label: Text(category, style: const TextStyle(fontSize: 11, fontFamily: 'TajawalM')),
                backgroundColor: _getCategoryColor(category).withValues(alpha: 0.1),
              )),
              DataCell(Text(
                '${reagent.packsOnHand} ${reagent.unit} (${reagent.availableQuantity} استخدام • المفتوحة ${reagent.currentUnitRemainingUses}/${reagent.safeUsesPerUnit})',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 12,
                  fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                  color: isLowStock ? Colors.red : null,
                ),
              )),
              DataCell(Text('${reagent.reorderLevel}', style: const TextStyle(fontFamily: 'TajawalM'))),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isLowStock ? Colors.red : (isExpiringSoon ? Colors.orange : Colors.green),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(isLowStock ? 'منخفض' : (isExpiringSoon ? 'ينتهي قريباً' : 'متوفر'), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  ],
                ),
              ),
              DataCell(Text(
                _formatDate(reagent.expiryDate),
                style: TextStyle(fontFamily: 'TajawalM', color: isExpiringSoon ? Colors.orange : AppColors.textGray),
              )),
              DataCell(Text('${reagent.costPerTest} ر.س', style: const TextStyle(fontFamily: 'TajawalM'))),
              DataCell(
                PopupMenuButton<String>(
                  onSelected: (value) => _handleReagentAction(value, reagent),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'supply', child: Text('طلب إمداد من المخزن')),
                    const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                    const PopupMenuItem(value: 'restock', child: Text('إعادة تخزين')),
                    const PopupMenuItem(value: 'usage', child: Text('سجل الاستخدام')),
                    const PopupMenuItem(value: 'delete', child: Text('حذف', style: TextStyle(color: Colors.red))),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildConsumablesDataTable(List<LabConsumable> consumables) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 24,
        headingRowColor: WidgetStateProperty.resolveWith((states) => AppColors.primary.withValues(alpha: 0.1)),
        columns: const [
          DataColumn(label: Text('المستهلك', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
          DataColumn(label: Text('الفئة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
          DataColumn(label: Text('الكمية', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)), numeric: true),
          DataColumn(label: Text('الاستخدامات المتاحة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)), numeric: true),
          DataColumn(label: Text('حد الطلب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)), numeric: true),
          DataColumn(label: Text('مؤشر النفاذ', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
          DataColumn(label: Text('الوحدة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
          DataColumn(label: Text('التكلفة/وحدة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)), numeric: true),
          DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
        ],
        rows: consumables.map((consumable) {
          final isLowStock = consumable.isLowStock;

          return DataRow(
            color: WidgetStateProperty.resolveWith((states) {
              if (isLowStock) return Colors.red.withValues(alpha: 0.05);
              return null;
            }),
            cells: [
              DataCell(Text(consumable.name, style: const TextStyle(fontFamily: 'TajawalM'))),
              DataCell(Chip(
                label: Text(consumable.category, style: const TextStyle(fontSize: 11, fontFamily: 'TajawalM')),
                backgroundColor: _getConsumableCategoryColor(consumable.category).withValues(alpha: 0.1),
              )),
              DataCell(Text('${consumable.quantityOnHand}', style: TextStyle(
                fontFamily: 'TajawalM',
                fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                color: isLowStock ? Colors.red : null,
              ))),
              DataCell(Text('${consumable.totalAvailableUses} (${consumable.usesPerUnit}/وحدة)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.indigo))),
              DataCell(Text('${consumable.reorderLevel}', style: const TextStyle(fontFamily: 'TajawalM'))),
              DataCell(
                SizedBox(
                  width: 110,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: consumable.isOutOfStock ? Colors.red.shade900 : (isLowStock ? Colors.red : Colors.green),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            consumable.isOutOfStock ? 'منتهي' : (isLowStock ? 'قارب على النفاذ' : 'متوفر'),
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: consumable.depletionRatio,
                          minHeight: 4,
                          backgroundColor: Colors.grey.shade200,
                          color: consumable.isOutOfStock ? Colors.red.shade900 : (isLowStock ? Colors.red : Colors.green),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DataCell(Text(consumable.unit, style: const TextStyle(fontFamily: 'TajawalM'))),
              DataCell(Text('${consumable.unitCost} ر.س', style: const TextStyle(fontFamily: 'TajawalM'))),
              DataCell(
                PopupMenuButton<String>(
                  onSelected: (value) => _handleConsumableAction(value, consumable),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'supply', child: Text('طلب إمداد من المخزن')),
                    const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                    const PopupMenuItem(value: 'restock', child: Text('إعادة تخزين')),
                    const PopupMenuItem(value: 'usage', child: Text('سجل الاستخدام')),
                    const PopupMenuItem(value: 'delete', child: Text('حذف', style: TextStyle(color: Colors.red))),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInfoChip(String label, IconData icon, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? AppColors.primary).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color ?? AppColors.primary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: color ?? AppColors.primary, fontFamily: 'TajawalM'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: AppColors.textGray, fontFamily: 'TajawalM')),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13, fontFamily: 'TajawalM')),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.textLightGray),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 16, color: AppColors.textGray, fontFamily: 'TajawalM'),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<T> _filterItems<T>(List<T> items, String query, String category, bool lowStockOnly) {
    return items.where((item) {
      String name = '';
      String cat = '';
      int qty = 0;
      int minQty = 0;

      if (item is LabReagent) {
        name = '${item.name} ${item.code}';
        cat = _getReagentCategory(item);
        qty = item.availableQuantity;
        minQty = item.reorderLevel;
      } else if (item is LabConsumable) {
        name = '${item.name} ${item.code}';
        cat = item.category;
        qty = item.quantityOnHand;
        minQty = item.reorderLevel;
      }

      final matchesQuery = query.isEmpty || name.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = category == 'ALL' || cat == category;
      final matchesLowStock = !lowStockOnly || qty <= minQty;

      return matchesQuery && matchesCategory && matchesLowStock;
    }).toList();
  }

  List<T> _sortItems<T>(List<T> items) {
    final sorted = List<T>.from(items);
    sorted.sort((a, b) {
      String aName = '', bName = '';
      int aQty = 0, bQty = 0;
      DateTime? aExpiry, bExpiry;
      String aCat = '', bCat = '';

      if (a is LabReagent && b is LabReagent) {
        aName = a.name; bName = b.name;
        aQty = a.availableQuantity; bQty = b.availableQuantity;
        aExpiry = a.expiryDate; bExpiry = b.expiryDate;
        aCat = _getReagentCategory(a); bCat = _getReagentCategory(b);
      } else if (a is LabConsumable && b is LabConsumable) {
        aName = a.name; bName = b.name;
        aQty = a.quantityOnHand; bQty = b.quantityOnHand;
        aExpiry = null; bExpiry = null; // LabConsumable doesn't have expiry
        aCat = a.category; bCat = b.category;
      }

      switch (_sortBy) {
        case 'name': return aName.compareTo(bName);
        case 'quantity': return aQty.compareTo(bQty);
        case 'expiry':
          if (aExpiry == null && bExpiry == null) return 0;
          if (aExpiry == null) return 1;
          if (bExpiry == null) return -1;
          return aExpiry.compareTo(bExpiry);
        case 'category': return aCat.compareTo(bCat);
        default: return 0;
      }
    });
    return sorted;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _getReagentCategory(LabReagent reagent) {
    // Infer category from test codes or name
    if (reagent.testCodes.any((t) => ['ALT', 'AST', 'CREA', 'BUN', 'GLU', 'TP', 'ALB'].contains(t))) {
      return 'كيمياء الدم';
    }
    if (reagent.testCodes.any((t) => ['TSH', 'T4', 'CORTISOL', 'PROG'].contains(t))) {
      return 'الهرمونات';
    }
    if (reagent.testCodes.any((t) => ['CBC', 'WBC', 'RBC', 'HGB', 'PLT'].contains(t))) {
      return 'CBC/دم';
    }
    if (reagent.testCodes.any((t) => ['URINE', 'UPCR'].contains(t))) {
      return 'البول';
    }
    if (reagent.testCodes.any((t) => ['FIV', 'FELV', 'PARVO', 'EHRLICHIA'].contains(t))) {
      return 'مناعة';
    }
    // Check name
    final nameLower = reagent.name.toLowerCase();
    if (nameLower.contains('diluent') || nameLower.contains('lyse') || nameLower.contains('cbc')) {
      return 'CBC/دم';
    }
    if (nameLower.contains('urine') || nameLower.contains('بول')) {
      return 'البول';
    }
    if (reagent.manufacturer.contains('إمداد') || reagent.lotNumber.contains('SUP')) {
      return 'إمداد المخزن الرئيسي';
    }
    return 'أخرى';
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'كيمياء الدم': return Colors.blue;
      case 'الهرمونات': return Colors.purple;
      case 'CBC/دم': return Colors.red;
      case 'البول': return Colors.amber;
      case 'مناعة': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'كيمياء الدم': return Icons.science;
      case 'الهرمونات': return Icons.timer;
      case 'CBC/دم': return Icons.bloodtype;
      case 'البول': return Icons.water_drop;
      case 'مناعة': return Icons.shield;
      default: return Icons.category;
    }
  }

  Color _getConsumableCategoryColor(String category) {
    switch (category) {
      case 'أنابيب': return Colors.indigo;
      case 'أكواب/شرائح': return Colors.teal;
      case 'قماش/مسحات': return Colors.orange;
      case 'قفازات/وقاية': return Colors.pink;
      case 'كيماويات تنظيف': return Colors.cyan;
      default: return Colors.grey;
    }
  }

  IconData _getConsumableCategoryIcon(String category) {
    switch (category) {
      case 'أنابيب': return Icons.vertical_distribute;
      case 'أكواب/شرائح': return Icons.crop_square;
      case 'قماش/مسحات': return Icons.cleaning_services;
      case 'قفازات/وقاية': return Icons.security;
      case 'كيماويات تنظيف': return Icons.local_laundry_service;
      default: return Icons.inventory;
    }
  }

  void _showSearchDialog(BuildContext context) {
    final ctrl = TextEditingController(text: _searchQuery);
    showDialog(
      context: context,
      builder: (context) => ErpManagedControllers(
        controllers: [ctrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('بحث في مخزون المختبر', style: TextStyle(fontFamily: 'TajawalM')),
            content: TextField(
              controller: ctrl,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'أدخل اسم الصنف أو الكود...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _searchQuery = value.trim()),
              onSubmitted: (_) => Navigator.pop(context),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق')),
              TextButton(
                onPressed: () {
                  setState(() => _searchQuery = '');
                  Navigator.pop(context);
                },
                child: const Text('مسح'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    final isReagent = _tabController.index == 0;
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '20');
    final reorderCtrl = TextEditingController(text: '10');
    final usesCtrl = TextEditingController(text: isReagent ? '25' : '1');
    final costCtrl = TextEditingController(text: '15');
    final extraCtrl = TextEditingController(text: isReagent ? UniqueIdGenerator.next('LOT') : 'أنابيب');
    final expiryCtrl = TextEditingController(
      text: DateTime.now().add(const Duration(days: 180)).toIso8601String().split('T').first,
    );
    final mfgCtrl = TextEditingController(text: 'معتمد');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [
          nameCtrl,
          codeCtrl,
          qtyCtrl,
          reorderCtrl,
          usesCtrl,
          costCtrl,
          extraCtrl,
          expiryCtrl,
          mfgCtrl,
        ],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
          title: Text(
            isReagent ? 'إضافة مادة كاشفة جديدة' : 'إضافة مستهلك جديد',
            style: const TextStyle(fontFamily: 'TajawalM'),
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'الاسم *', border: OutlineInputBorder()),
                      validator: (v) => (v ?? '').trim().isEmpty ? 'الاسم مطلوب' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: codeCtrl,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: 'الكود *', border: OutlineInputBorder()),
                      validator: (v) => (v ?? '').trim().isEmpty ? 'الكود مطلوب' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: extraCtrl,
                      decoration: InputDecoration(
                        labelText: isReagent ? 'رقم التشغيلة (Lot)' : 'الفئة',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (isReagent) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: mfgCtrl,
                              decoration: const InputDecoration(labelText: 'الشركة المصنعة', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: expiryCtrl,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(labelText: 'الصلاحية (YYYY-MM-DD)', border: OutlineInputBorder()),
                              validator: (v) => DateTime.tryParse((v ?? '').trim()) == null ? 'تاريخ غير صالح' : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            decoration: InputDecoration(labelText: isReagent ? 'عدد العبوات *' : 'الكمية (عبوات/وحدات) *', border: const OutlineInputBorder()),
                            validator: (v) {
                              final q = int.tryParse((v ?? '').trim());
                              if (q == null || q <= 0) return 'أدخل كمية > 0';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: reorderCtrl,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            decoration: const InputDecoration(labelText: 'حد إعادة الطلب *', border: OutlineInputBorder()),
                            validator: (v) {
                              final r = int.tryParse((v ?? '').trim());
                              if (r == null || r < 0) return 'أدخل قيمة >= 0';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: costCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textDirection: TextDirection.ltr,
                            decoration: InputDecoration(
                              labelText: isReagent ? 'التكلفة لكل تحليل (ر.س) *' : 'تكلفة الوحدة (ر.س) *',
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final c = double.tryParse((v ?? '').trim());
                              if (c == null || c < 0) return 'أدخل قيمة >= 0';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: usesCtrl,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            decoration: const InputDecoration(
                              labelText: 'عدد الاستخدامات/وحدة *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final u = int.tryParse((v ?? '').trim());
                              if (u == null || u <= 0) return 'أدخل قيمة >= 1';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final prov = context.read<LabProvider>();
                final accProv = context.read<AccountingProvider>();
                final qty = int.parse(normalizeAsciiDigits(qtyCtrl.text));
                final usesPerUnit = int.parse(normalizeAsciiDigits(usesCtrl.text));
                final unitCost = double.parse(normalizeAsciiDigits(costCtrl.text));
                final reorderLvl = int.parse(normalizeAsciiDigits(reorderCtrl.text));
                final totalCost = SafeCast.roundMoney(
                  isReagent ? qty * usesPerUnit * unitCost : qty * unitCost,
                );
                if (totalCost > 0 && accProv.isPeriodClosed(DateTime.now())) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الفترة المحاسبية مغلقة — تعذر توريد الصنف وترحيل القيد'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                if (isReagent) {
                  prov.addReagent(LabReagent(
                    id: UniqueIdGenerator.next('REAG'),
                    name: nameCtrl.text.trim(),
                    code: codeCtrl.text.trim().toUpperCase(),
                    manufacturer: mfgCtrl.text.trim().isEmpty ? 'معتمد' : mfgCtrl.text.trim(),
                    lotNumber: extraCtrl.text.trim(),
                    expiryDate: DateTime.tryParse(expiryCtrl.text.trim()) ?? DateTime.now().add(const Duration(days: 180)),
                    quantityOnHand: qty * usesPerUnit,
                    reorderLevel: reorderLvl,
                    usesPerUnit: usesPerUnit,
                    costPerTest: unitCost,
                    compatibleDevices: const ['جميع الأجهزة'],
                    testCodes: const ['GENERAL'],
                    storageCondition: '2-8°C',
                  ));
                } else {
                  prov.addConsumable(LabConsumable(
                    id: UniqueIdGenerator.next('CONS'),
                    name: nameCtrl.text.trim(),
                    code: codeCtrl.text.trim().toUpperCase(),
                    category: extraCtrl.text.trim().isEmpty ? 'عام' : extraCtrl.text.trim(),
                    quantityOnHand: qty,
                    reorderLevel: reorderLvl,
                    usesPerUnit: usesPerUnit,
                    unit: 'وحدة',
                    unitCost: unitCost,
                  ));
                }
                if (totalCost > 0) {
                  try {
                    accProv.recordLabSupplyRestockEntry(
                      itemName: nameCtrl.text.trim(),
                      quantity: qty,
                      totalCost: totalCost,
                      createdBy: 'أخصائي المختبر',
                    );
                  } catch (e) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم حفظ الصنف لكن تعذر ترحيل القيد: $e'), backgroundColor: Colors.orange.shade800),
                    );
                    return;
                  }
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isReagent ? 'تمت إضافة المادة الكاشفة بنجاح' : 'تمت إضافة المستهلك بنجاح'),
                    backgroundColor: const Color(0xFF0F6224),
                  ),
                );
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _handleReagentAction(String action, LabReagent reagent) {
    switch (action) {
      case 'supply':
        _openCreateLabSupplyAction(context, targetIds: [reagent.id]);
        break;
      case 'edit':
        _showEditReagentDialog(context, reagent);
        break;
      case 'restock':
        _showRestockDialog(context, reagent.id, reagent.name, true);
        break;
      case 'usage':
        _showUsageLogDialog(context, reagent.id, reagent.code, reagent.name, true);
        break;
      case 'delete':
        _showDeleteConfirmation(
          context,
          reagent.id,
          reagent.name,
          true,
          writeOffValue: SafeCast.roundMoney(reagent.quantityOnHand * reagent.costPerTest),
        );
        break;
    }
  }

  void _handleConsumableAction(String action, LabConsumable consumable) {
    switch (action) {
      case 'supply':
        _openCreateLabSupplyAction(context, targetIds: [consumable.id]);
        break;
      case 'edit':
        _showEditConsumableDialog(context, consumable);
        break;
      case 'restock':
        _showRestockDialog(context, consumable.id, consumable.name, false);
        break;
      case 'usage':
        _showUsageLogDialog(context, consumable.id, consumable.code, consumable.name, false);
        break;
      case 'delete':
        _showDeleteConfirmation(
          context,
          consumable.id,
          consumable.name,
          false,
          writeOffValue: SafeCast.roundMoney(consumable.quantityOnHand * consumable.unitCost),
        );
        break;
    }
  }

  void _showEditReagentDialog(BuildContext context, LabReagent reagent) {
    final nameCtrl = TextEditingController(text: reagent.name);
    final lotCtrl = TextEditingController(text: reagent.lotNumber);
    final expiryCtrl = TextEditingController(text: reagent.expiryDate.toIso8601String().split('T').first);
    final qtyCtrl = TextEditingController(text: reagent.quantityOnHand.toString());
    final reorderCtrl = TextEditingController(text: reagent.reorderLevel.toString());
    final costCtrl = TextEditingController(text: reagent.costPerTest.toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [nameCtrl, lotCtrl, expiryCtrl, qtyCtrl, reorderCtrl, costCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
          title: Text('تعديل: ${reagent.name}', style: const TextStyle(fontFamily: 'TajawalM')),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'الاسم *', border: OutlineInputBorder()),
                    validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: lotCtrl,
                          decoration: const InputDecoration(labelText: 'رقم التشغيلة', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: expiryCtrl,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: 'الصلاحية (YYYY-MM-DD)', border: OutlineInputBorder()),
                          validator: (v) => DateTime.tryParse((v ?? '').trim()) == null ? 'تاريخ غير صالح' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: 'الاستخدامات المتوفرة *', border: OutlineInputBorder()),
                          validator: (v) {
                            final q = int.tryParse((v ?? '').trim());
                            if (q == null || q < 0) return 'أدخل >= 0';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: reorderCtrl,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: 'حد إعادة الطلب *', border: OutlineInputBorder()),
                          validator: (v) {
                            final r = int.tryParse((v ?? '').trim());
                            if (r == null || r < 0) return 'أدخل >= 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: costCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'التكلفة لكل تحليل *', border: OutlineInputBorder()),
                    validator: (v) {
                      final c = double.tryParse((v ?? '').trim());
                      if (c == null || c < 0) return 'أدخل قيمة >= 0';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final newQty = int.parse(normalizeAsciiDigits(qtyCtrl.text));
                final newReorder = int.parse(normalizeAsciiDigits(reorderCtrl.text));
                final newCost = double.parse(normalizeAsciiDigits(costCtrl.text));
                final delta = newQty - reagent.quantityOnHand;
                final accProv = context.read<AccountingProvider>();
                final costAmt = SafeCast.roundMoney(delta.abs() * newCost);
                if (delta != 0 && costAmt > 0 && accProv.isPeriodClosed(DateTime.now())) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الفترة المحاسبية مغلقة — تعذر تعديل الرصيد'), backgroundColor: Colors.red),
                  );
                  return;
                }
                context.read<LabProvider>().updateReagent(LabReagent(
                  id: reagent.id,
                  name: nameCtrl.text.trim(),
                  code: reagent.code,
                  manufacturer: reagent.manufacturer,
                  lotNumber: lotCtrl.text.trim(),
                  expiryDate: DateTime.tryParse(expiryCtrl.text.trim()) ?? reagent.expiryDate,
                  quantityOnHand: newQty,
                  quantityReserved: reagent.quantityReserved,
                  reorderLevel: newReorder,
                  usesPerUnit: reagent.usesPerUnit,
                  costPerTest: newCost,
                  compatibleDevices: reagent.compatibleDevices,
                  testCodes: reagent.testCodes,
                  storageCondition: reagent.storageCondition,
                ));
                if (delta != 0 && costAmt > 0) {
                  try {
                    if (delta < 0) {
                      accProv.recordLabConsumptionEntry(
                        referenceId: reagent.code,
                        itemName: reagent.name,
                        totalCost: costAmt,
                        createdBy: 'أخصائي المختبر',
                      );
                    } else {
                      accProv.addInventoryAdjustment(
                        itemName: reagent.name,
                        amount: costAmt,
                        isShortage: false,
                        reason: 'تعديل رصيد كواشف المختبر',
                        userId: 'أخصائي المختبر',
                        branch: 'المعمل المركزي',
                      );
                    }
                  } catch (e) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم تحديث الكاشف لكن تعذر ترحيل القيد: $e'), backgroundColor: Colors.orange.shade800),
                    );
                    return;
                  }
                }
                Navigator.pop(ctx);
              },
              child: const Text('تحديث'),
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _showEditConsumableDialog(BuildContext context, LabConsumable consumable) {
    final nameCtrl = TextEditingController(text: consumable.name);
    final categoryCtrl = TextEditingController(text: consumable.category);
    final qtyCtrl = TextEditingController(text: consumable.quantityOnHand.toString());
    final reorderCtrl = TextEditingController(text: consumable.reorderLevel.toString());
    final costCtrl = TextEditingController(text: consumable.unitCost.toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [nameCtrl, categoryCtrl, qtyCtrl, reorderCtrl, costCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
          title: Text('تعديل: ${consumable.name}', style: const TextStyle(fontFamily: 'TajawalM')),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'الاسم *', border: OutlineInputBorder()),
                    validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: categoryCtrl,
                    decoration: const InputDecoration(labelText: 'الفئة', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: 'الكمية المتوفرة *', border: OutlineInputBorder()),
                          validator: (v) {
                            final q = int.tryParse((v ?? '').trim());
                            if (q == null || q < 0) return 'أدخل >= 0';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: reorderCtrl,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: 'حد إعادة الطلب *', border: OutlineInputBorder()),
                          validator: (v) {
                            final r = int.tryParse((v ?? '').trim());
                            if (r == null || r < 0) return 'أدخل >= 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: costCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'تكلفة الوحدة *', border: OutlineInputBorder()),
                    validator: (v) {
                      final c = double.tryParse((v ?? '').trim());
                      if (c == null || c < 0) return 'أدخل قيمة >= 0';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final newQty = int.parse(normalizeAsciiDigits(qtyCtrl.text));
                final newReorder = int.parse(normalizeAsciiDigits(reorderCtrl.text));
                final newCost = double.parse(normalizeAsciiDigits(costCtrl.text));
                final delta = newQty - consumable.quantityOnHand;
                final accProv = context.read<AccountingProvider>();
                final costAmt = SafeCast.roundMoney(delta.abs() * newCost);
                if (delta != 0 && costAmt > 0 && accProv.isPeriodClosed(DateTime.now())) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الفترة المحاسبية مغلقة — تعذر تعديل الرصيد'), backgroundColor: Colors.red),
                  );
                  return;
                }
                context.read<LabProvider>().updateConsumable(LabConsumable(
                  id: consumable.id,
                  name: nameCtrl.text.trim(),
                  code: consumable.code,
                  category: categoryCtrl.text.trim().isEmpty ? consumable.category : categoryCtrl.text.trim(),
                  quantityOnHand: newQty,
                  reorderLevel: newReorder,
                  usesPerUnit: consumable.usesPerUnit,
                  remainingUsesInCurrentUnit: newQty == 0
                      ? 0
                      : (consumable.quantityOnHand == 0 ? consumable.usesPerUnit : consumable.remainingUsesInCurrentUnit),
                  unit: consumable.unit,
                  unitCost: newCost,
                  supplierId: consumable.supplierId,
                ));
                if (delta != 0 && costAmt > 0) {
                  try {
                    if (delta < 0) {
                      accProv.recordLabConsumptionEntry(
                        referenceId: consumable.code,
                        itemName: consumable.name,
                        totalCost: costAmt,
                        createdBy: 'أخصائي المختبر',
                      );
                    } else {
                      accProv.addInventoryAdjustment(
                        itemName: consumable.name,
                        amount: costAmt,
                        isShortage: false,
                        reason: 'تعديل رصيد مستهلكات المختبر',
                        userId: 'أخصائي المختبر',
                        branch: 'المعمل المركزي',
                      );
                    }
                  } catch (e) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم تحديث المستهلك لكن تعذر ترحيل القيد: $e'), backgroundColor: Colors.orange.shade800),
                    );
                    return;
                  }
                }
                Navigator.pop(ctx);
              },
              child: const Text('تحديث'),
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _showRestockDialog(BuildContext context, String itemId, String itemName, bool isReagent) {
    final qtyCtrl = TextEditingController(text: '25');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [qtyCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text('إعادة تخزين: $itemName', style: const TextStyle(fontFamily: 'TajawalM')),
            content: Form(
              key: formKey,
              child: TextFormField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: isReagent ? 'عدد العبوات المضافة' : 'الكمية المضافة للمخزون',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final q = int.tryParse(normalizeAsciiDigits(v ?? ''));
                  if (q == null || q <= 0) return 'أدخل كمية صحيحة > 0';
                  return null;
                },
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final addQty = int.parse(normalizeAsciiDigits(qtyCtrl.text));
                  final prov = context.read<LabProvider>();
                  final accProv = context.read<AccountingProvider>();
                  double totalCost = 0.0;
                  if (isReagent) {
                    final found = prov.reagents.where((r) => r.id == itemId).toList();
                    if (found.isNotEmpty) {
                      totalCost = SafeCast.roundMoney(addQty * found.first.usesPerUnit * found.first.costPerTest);
                    }
                  } else {
                    final found = prov.consumables.where((c) => c.id == itemId).toList();
                    if (found.isNotEmpty) {
                      totalCost = SafeCast.roundMoney(addQty * found.first.unitCost);
                    }
                  }
                  if (totalCost > 0 && accProv.isPeriodClosed(DateTime.now())) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('الفترة المحاسبية مغلقة — تعذر إعادة التخزين'), backgroundColor: Colors.red),
                    );
                    return;
                  }
                  if (isReagent) {
                    prov.restockReagent(itemId, addQty, asPacks: true);
                  } else {
                    prov.restockConsumable(itemId, addQty);
                  }
                  if (totalCost > 0) {
                    try {
                      accProv.recordLabSupplyRestockEntry(
                        itemName: itemName,
                        quantity: addQty,
                        totalCost: totalCost,
                        createdBy: 'أخصائي المختبر',
                      );
                    } catch (e) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تم التوريد لكن تعذر ترحيل القيد: $e'), backgroundColor: Colors.orange.shade800),
                      );
                      return;
                    }
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('إضافة للمخزون'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUsageLogDialog(BuildContext context, String itemId, String itemCode, String itemName, bool isReagent) {
    final targetType = isReagent ? 'LabReagent' : 'LabConsumable';
    final relatedLogs = context
        .read<LabProvider>()
        .auditLogs
        .where((l) =>
            l.entityType == targetType &&
            (l.entityId == itemId || l.entityId == itemCode))
        .take(10)
        .toList();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('سجل حركات: $itemName', style: const TextStyle(fontFamily: 'TajawalM')),
          content: relatedLogs.isEmpty
              ? const Text('لا توجد حركات مسجلة لهذا الصنف حتى الآن.', style: TextStyle(fontFamily: 'TajawalR'))
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: relatedLogs
                      .map((l) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text('• ${l.action} (${l.entityId}) - ${l.userName}',
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                          ))
                      .toList(),
                ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق'))],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    String itemId,
    String itemName,
    bool isReagent, {
    double writeOffValue = 0.0,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'TajawalM')),
        content: Text(
          writeOffValue > 0
              ? 'هل أنت متأكد من حذف "$itemName" وتسوية رصيده (${writeOffValue.toStringAsFixed(2)} ر.س)؟'
              : 'هل أنت متأكد من حذف "$itemName"؟',
          style: const TextStyle(fontFamily: 'TajawalM'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              final prov = context.read<LabProvider>();
              final accProv = context.read<AccountingProvider>();
              if (writeOffValue > 0 && accProv.isPeriodClosed(DateTime.now())) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('الفترة المحاسبية مغلقة — تعذر شطب الرصيد المتبقي'), backgroundColor: Colors.red),
                );
                return;
              }
              if (isReagent) {
                prov.deleteReagent(itemId);
              } else {
                prov.deleteConsumable(itemId);
              }
              if (writeOffValue > 0) {
                try {
                  accProv.addInventoryAdjustment(
                    itemName: itemName,
                    amount: writeOffValue,
                    isShortage: true,
                    reason: 'حذف وشطب صنف من مخزون المختبر',
                    userId: 'أخصائي المختبر',
                    branch: 'المعمل المركزي',
                  );
                } catch (_) {}
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('تم حذف $itemName', style: const TextStyle(fontFamily: 'TajawalM'))),
              );
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

}
