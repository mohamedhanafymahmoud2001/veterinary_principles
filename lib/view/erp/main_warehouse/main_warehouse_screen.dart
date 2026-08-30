import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class MainWarehouseScreen extends StatefulWidget {
  final VoidCallback onNavigateToPurchaseRequisition;
  final VoidCallback onNavigateToSupplyOrders;

  const MainWarehouseScreen({
    super.key,
    required this.onNavigateToPurchaseRequisition,
    required this.onNavigateToSupplyOrders,
  });

  @override
  State<MainWarehouseScreen> createState() => _MainWarehouseScreenState();
}

class _MainWarehouseScreenState extends State<MainWarehouseScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'الكل';
  String _selectedStatusFilter = 'الكل';
  final TextEditingController _searchCtrl = TextEditingController();
  int _currentPage = 1;
  static const int _perPage = 8;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAddItemModal(BuildContext context) {
    final nameCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'أدوية بيطرية');
    final activeCtrl = TextEditingController();
    final skuCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '100');
    final minCtrl = TextEditingController(text: '50');
    final unitCtrl = TextEditingController(text: 'علبة');
    final costCtrl = TextEditingController(text: '50.0');
    final priceCtrl = TextEditingController(text: '75.0');
    final supplierCtrl = TextEditingController(text: 'محمد خالد أبو السعود');
    final batchCtrl = TextEditingController(text: 'BATCH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}');
    final expiryCtrl = TextEditingController(text: '2028-12-31');

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add_box_outlined, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              const Text(
                'إضافة صنف جديد بالمخزن الرئيسي',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 520,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'اسم الصنف / الدواء *', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: categoryCtrl,
                          decoration: const InputDecoration(labelText: 'التصنيف', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: activeCtrl,
                    decoration: const InputDecoration(labelText: 'المادة الفعالة', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: skuCtrl,
                          decoration: const InputDecoration(labelText: 'كود الصنف (SKU)', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: unitCtrl,
                          decoration: const InputDecoration(labelText: 'الوحدة (علبة/زجاجة)', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'الكمية بالمخزن الرئيسي *', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: minCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'حد إعادة الطلب', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: costCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'سعر التكلفة (ر.س)', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'سعر البيع (ر.س)', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: supplierCtrl,
                          decoration: const InputDecoration(labelText: 'المورد الرئيسي', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: batchCtrl,
                          decoration: const InputDecoration(labelText: 'رقم التشغيلة / الباتش', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: expiryCtrl,
                          decoration: const InputDecoration(labelText: 'تاريخ انتهاء الصلاحية', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                context.read<VeterinaryProvider>().addMainWarehouseItem(
                      name: nameCtrl.text,
                      category: categoryCtrl.text,
                      activeIngredients: activeCtrl.text,
                      sku: skuCtrl.text,
                      mainQty: int.tryParse(qtyCtrl.text) ?? 0,
                      minStockLevel: int.tryParse(minCtrl.text) ?? 50,
                      unit: unitCtrl.text,
                      costPrice: double.tryParse(costCtrl.text) ?? 0.0,
                      sellingPrice: double.tryParse(priceCtrl.text) ?? 0.0,
                      supplier: supplierCtrl.text,
                      batchNo: batchCtrl.text,
                      expiryDate: expiryCtrl.text,
                    );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تمت إضافة الصنف بنجاح في المخزن الرئيسي')),
                );
              },
              child: const Text('إضافة الصنف'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTransferStockModal(BuildContext context, int itemIndex, Map<String, dynamic> item) {
    final qtyCtrl = TextEditingController(text: '10');
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.swap_horiz, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'تحويل كمية إلى مخزون الصيدلية',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الصنف: ${item['name']}', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('المتوفر بالمركزي: ${item['mainQty']} ${item['unit']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 16),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'الكمية المراد تحويلها لصيدلية الفرع',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                if (qty > 0 && qty <= (item['mainQty'] as int)) {
                  context.read<VeterinaryProvider>().transferStockToPharmacy(itemIndex, qty);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم تحويل $qty وحدة إلى مخزن الصيدلية بنجاح')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الكمية غير متاحة في المخزن الرئيسي')),
                  );
                }
              },
              child: const Text('تأكيد التحويل'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditQtyModal(BuildContext context, int itemIndex, Map<String, dynamic> item) {
    final qtyCtrl = TextEditingController(text: item['mainQty'].toString());
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('تحديث الكمية بالمخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('الصنف: ${item['name']}'),
              const SizedBox(height: 12),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الكمية الجديدة بالمخزن الرئيسي', border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () {
                final newQty = int.tryParse(qtyCtrl.text.trim());
                if (newQty != null) {
                  context.read<VeterinaryProvider>().updateMainWarehouseQty(itemIndex, newQty);
                }
                Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final inventory = provider.mainWarehouseInventoryList;

    // Categories filter list
    final Set<String> categories = {'الكل', ...inventory.map((e) => e['category'].toString())};

    // Filtered inventory
    final filtered = inventory.where((item) {
      final q = _searchQuery.toLowerCase();
      final nameMatches = item['name'].toString().toLowerCase().contains(q) ||
          item['sku'].toString().toLowerCase().contains(q) ||
          item['activeIngredients'].toString().toLowerCase().contains(q);
      final catMatches = _selectedCategory == 'الكل' || item['category'] == _selectedCategory;
      final statusMatches = _selectedStatusFilter == 'الكل' || item['status'] == _selectedStatusFilter;

      return nameMatches && catMatches && statusMatches;
    }).toList();

    // Stats calculations
    int totalItems = inventory.length;
    int totalUnits = inventory.fold(0, (sum, item) => sum + (item['mainQty'] as int));
    double totalValuation = inventory.fold(0.0, (sum, item) => sum + ((item['mainQty'] as int) * (item['costPrice'] as double)));
    int lowStockCount = inventory.where((i) => i['status'] == 'منخفض' || i['status'] == 'غير متوفر').length;
    int expiringCount = inventory.where((i) => i['status'] == 'منتهي الصلاحية قريباً').length;

    // Pagination
    final totalPages = (filtered.length / _perPage).ceil().clamp(1, 99);
    final startIdx = (_currentPage - 1) * _perPage;
    final endIdx = (startIdx + _perPage).clamp(0, filtered.length);
    final pagedItems = startIdx < filtered.length ? filtered.sublist(startIdx, endIdx) : <Map<String, dynamic>>[];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Row(
                children: [
                  const ErpBreadcrumb(items: ['المخزن الرئيسي', 'إدارة المخزن الرئيسي']),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () => _showAddItemModal(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('إضافة صنف للمخزن', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: widget.onNavigateToPurchaseRequisition,
                    icon: const Icon(Icons.add_shopping_cart, size: 18, color: AppColors.primary),
                    label: const Text('طلب شراء من مورد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.primary)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // KPI Cards Grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isDesktop = constraints.maxWidth > 900;
                        final cardWidth = isDesktop ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2;

                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _buildKpiCard(
                              width: cardWidth,
                              title: 'إجمالي الأصناف بالمخزن',
                              value: '$totalItems صنف',
                              icon: Icons.inventory_2_outlined,
                              color: const Color(0xFF1E88E5),
                              subtitle: '$totalUnits وحدة متوفرة إجمالاً',
                            ),
                            _buildKpiCard(
                              width: cardWidth,
                              title: 'قيمة المخزون الإجمالية',
                              value: '${totalValuation.toStringAsFixed(0)} ر.س',
                              icon: Icons.account_balance_wallet_outlined,
                              color: const Color(0xFF43A047),
                              subtitle: 'حسب سعر التكلفة',
                            ),
                            _buildKpiCard(
                              width: cardWidth,
                              title: 'أصناف تحتاج إعادة طلب',
                              value: '$lowStockCount أصناف',
                              icon: Icons.warning_amber_outlined,
                              color: const Color(0xFFFB8C00),
                              subtitle: 'تجاوزت حد المخزون الأدنى',
                            ),
                            _buildKpiCard(
                              width: cardWidth,
                              title: 'قرب انتهاء الصلاحية',
                              value: '$expiringCount أصناف',
                              icon: Icons.event_busy_outlined,
                              color: const Color(0xFFE53935),
                              subtitle: 'خلال الأشهر الثلاثة القادمة',
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Controls Header (Search, Filters, Transfer Action)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              // Search input
                              Expanded(
                                flex: 3,
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F6F8),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFE0E0E0)),
                                  ),
                                  child: TextField(
                                    controller: _searchCtrl,
                                    onChanged: (v) => setState(() => _searchQuery = v),
                                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                                    decoration: const InputDecoration(
                                      hintText: 'بحث باسم الدواء، الكود SKU، أو المادة الفعالة...',
                                      hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                      prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textGray),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Category Filter
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFE0E0E0)),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedCategory,
                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark),
                                    items: categories
                                        .map((c) => DropdownMenuItem(value: c, child: Text('التصنيف: $c')))
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) setState(() => _selectedCategory = val);
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Status Filter
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFE0E0E0)),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedStatusFilter,
                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark),
                                    items: const [
                                      DropdownMenuItem(value: 'الكل', child: Text('الحالة: الكل')),
                                      DropdownMenuItem(value: 'متوفر', child: Text('الحالة: متوفر')),
                                      DropdownMenuItem(value: 'منخفض', child: Text('الحالة: منخفض')),
                                      DropdownMenuItem(value: 'غير متوفر', child: Text('الحالة: غير متوفر')),
                                      DropdownMenuItem(value: 'منتهي الصلاحية قريباً', child: Text('الحالة: موشك على الانتهاء')),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) setState(() => _selectedStatusFilter = val);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Inventory Data Table
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 300),
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                                headingRowHeight: 48,
                                dataRowMinHeight: 56,
                                dataRowMaxHeight: 64,
                                columns: const [
                                  DataColumn(label: Text('كود الصنف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('اسم الدواء / المنتج', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('التصنيف', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('كمية المخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('حد الطلب', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('سعر التكلفة / البيع', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('المورد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('التشغيلة والانتهاء', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                                ],
                                rows: pagedItems.map((item) {
                                  final actualIdx = inventory.indexOf(item);
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEFF6FF),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            item['sku'],
                                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Color(0xFF1D4ED8)),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item['name'],
                                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              item['activeIngredients'],
                                              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                            ),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text(item['category'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                      DataCell(
                                        Row(
                                          children: [
                                            Text(
                                              '${item['mainQty']} ',
                                              style: TextStyle(
                                                fontFamily: 'TajawalM',
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: (item['mainQty'] as int) < (item['minStockLevel'] as int) ? Colors.red : AppColors.textDark,
                                              ),
                                            ),
                                            Text(item['unit'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text('${item['minStockLevel']} ${item['unit']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('${item['costPrice']} ر.س تكلفة', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.blueGrey)),
                                            Text('${item['sellingPrice']} ر.س بيع', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.green)),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text(item['supplier'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item['batchNo'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.black87)),
                                            Text(item['expiryDate'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.redAccent)),
                                          ],
                                        ),
                                      ),
                                      DataCell(_buildStatusBadge(item['status'])),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Tooltip(
                                              message: 'تحويل إلى مخزون الصيدلية',
                                              child: IconButton(
                                                icon: const Icon(Icons.swap_horiz, color: AppColors.primary, size: 20),
                                                onPressed: () => _showTransferStockModal(context, actualIdx, item),
                                              ),
                                            ),
                                            Tooltip(
                                              message: 'تعديل الكمية بالمخزن',
                                              child: IconButton(
                                                icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                                                onPressed: () => _showEditQtyModal(context, actualIdx, item),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),

                          // Pagination Footer
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'عرض ${startIdx + 1} إلى $endIdx من إجمالي ${filtered.length} صنف',
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                ),
                                Row(
                                  children: List.generate(totalPages, (index) {
                                    final pageNum = index + 1;
                                    final isSelected = pageNum == _currentPage;
                                    return GestureDetector(
                                      onTap: () => setState(() => _currentPage = pageNum),
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 4),
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isSelected ? AppColors.primary : Colors.transparent,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade300),
                                        ),
                                        child: Text(
                                          '$pageNum',
                                          style: TextStyle(
                                            fontFamily: 'TajawalM',
                                            fontSize: 12,
                                            color: isSelected ? Colors.white : AppColors.textDark,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required double width,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;

    switch (status) {
      case 'متوفر':
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        break;
      case 'منخفض':
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFE65100);
        break;
      case 'غير متوفر':
        bg = const Color(0xFFFFEBEE);
        fg = const Color(0xFFC62828);
        break;
      case 'منتهي الصلاحية قريباً':
        bg = const Color(0xFFFFF8E1);
        fg = const Color(0xFFF57F17);
        break;
      default:
        bg = Colors.grey.shade100;
        fg = Colors.grey.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(
        status,
        style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: fg, fontWeight: FontWeight.bold),
      ),
    );
  }
}
