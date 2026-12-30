import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/barcode_scanner_widgets.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class PharmacyInventoryScreen extends StatefulWidget {
  final VoidCallback onCreateSupplyOrder;

  const PharmacyInventoryScreen({
    super.key,
    required this.onCreateSupplyOrder,
  });

  @override
  State<PharmacyInventoryScreen> createState() => _PharmacyInventoryScreenState();
}

class _PharmacyInventoryScreenState extends State<PharmacyInventoryScreen> {
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  int _currentPage = 1;
  static const int _perPage = 8;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAdjustStockQtyDialog(int index, String itemName, int currentQty) {
    final ctrl = TextEditingController(text: currentQty.toString());
    final reasonCtrl = TextEditingController(text: 'جرد فعلي لمخزون الصيدلية');
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [ctrl, reasonCtrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text('تسوية جرد الصيدلية: $itemName', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: ctrl,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'الكمية الفعلية الجديدة', border: OutlineInputBorder()),
                  validator: (v) {
                    final val = int.tryParse(normalizeAsciiDigits(v ?? ''));
                    if (val == null || val < 0) return 'أدخل كمية صحيحة (>= 0)';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(labelText: 'سبب التسوية الجردية', border: OutlineInputBorder()),
                  validator: (v) => (v ?? '').trim().isEmpty ? 'أدخل سبب التسوية' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final newQty = int.parse(normalizeAsciiDigits(ctrl.text));
                final vetProv = context.read<VeterinaryProvider>();
                final accProv = context.read<AccountingProvider>();
                if (accProv.isPeriodClosed(DateTime.now()) && newQty != currentQty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الفترة المحاسبية الحالية مغلقة — تعذر تسوية الجرد وترحيل القيد'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                final adj = vetProv.adjustPharmacyStockQty(index, newQty);
                if (adj != null && SafeCast.toDouble(adj['costAmount']) > 0) {
                  try {
                    accProv.addInventoryAdjustment(
                      itemName: adj['itemName'] as String,
                      amount: SafeCast.toDouble(adj['costAmount']),
                      isShortage: adj['isShortage'] as bool,
                      reason: reasonCtrl.text.trim(),
                      userId: 'صيدلي الفرع',
                    );
                  } catch (e) {
                    if (ctx.mounted) Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم تعديل الكمية لكن تعذر ترحيل القيد: $e'), backgroundColor: Colors.orange.shade800),
                    );
                    return;
                  }
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تسوية جرد الصنف وترحيل القيد بنجاح'),
                    backgroundColor: Color(0xFF0F6224),
                  ),
                );
              },
              child: const Text('حفظ وترحيل القيد'),
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _showEditReorderLevelDialog(int index, int currentLevel) {
    final ctrl = TextEditingController(text: currentLevel.toString());
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [ctrl],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 340,
            padding: const EdgeInsets.all(20),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تعديل حد إعادة الطلب',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: ctrl,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'الحد الجديد لإعادة الطلب',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final val = int.tryParse(normalizeAsciiDigits(v ?? ''));
                      if (val == null || val < 0) return 'أدخل حداً صحيحاً (>= 0)';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('إلغاء'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF800020),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) return;
                          final val = int.parse(normalizeAsciiDigits(ctrl.text));
                          context.read<VeterinaryProvider>().updatePharmacyItemReorderLevel(index, val);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم تحديث حد إعادة الطلب بنجاح'),
                              backgroundColor: Color(0xFF0F6224),
                            ),
                          );
                        },
                        child: const Text('حفظ'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final inventory = provider.pharmacyInventoryList;

    // Filter
    final filtered = inventory.where((item) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      final name = item['name'].toString().toLowerCase();
      final active = item['activeIngredients'].toString().toLowerCase();
      final sku = item['sku'].toString().toLowerCase();
      final barcode = (item['barcode'] ?? '').toString().toLowerCase();
      final batchNo = (item['batchNo'] ?? '').toString().toLowerCase();
      return name.contains(q) || active.contains(q) || sku.contains(q) || barcode.contains(q) || batchNo.contains(q);
    }).toList();

    // Stats based on each medicine's reorderPoint
    final lowItems = provider.lowStockPharmacyItems;
    int lowCount = lowItems.length;
    int medCount = inventory.where((i) {
      final qty = (i['availableQty'] as num?)?.toInt() ?? 0;
      final reorder = (i['reorderPoint'] as num?)?.toInt() ?? 20;
      return qty > reorder && qty <= reorder * 2;
    }).length;
    int highCount = inventory.where((i) {
      final qty = (i['availableQty'] as num?)?.toInt() ?? 0;
      final reorder = (i['reorderPoint'] as num?)?.toInt() ?? 20;
      return qty > reorder * 2;
    }).length;

    // Pagination
    final totalPages = filtered.isEmpty ? 1 : (filtered.length / _perPage).ceil();
    final safePage = _currentPage.clamp(1, totalPages);
    final startIdx = (safePage - 1) * _perPage;
    final endIdx = (startIdx + _perPage).clamp(0, filtered.length);
    final pagedItems = startIdx < filtered.length ? filtered.sublist(startIdx, endIdx) : <Map<String, dynamic>>[];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Header Bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  const ErpBreadcrumb(items: ['الصيدلية', 'مخزون الصيدلية']),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Search
                      Container(
                        width: 240,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6F8),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() {
                            _searchQuery = v;
                            _currentPage = 1;
                          }),
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'بحث بالاسم أو SKU...',
                            hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close, size: 15),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() {
                                        _searchQuery = '';
                                        _currentPage = 1;
                                      });
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: widget.onCreateSupplyOrder,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text(
                          'إنشاء طلب إمداد',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F6224),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Stock Summary Cards
                    Row(
                      children: [
                        _buildStatCard('مخزون منخفض', '$lowCount'),
                        const SizedBox(width: 16),
                        _buildStatCard('مخزون متوسط', '$medCount'),
                        const SizedBox(width: 16),
                        _buildStatCard('مخزون مرتفع', '$highCount'),
                      ],
                    ),
                    if (lowItems.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade300),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) => Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: constraints.maxWidth > 280 ? constraints.maxWidth - 230 : constraints.maxWidth),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.notifications_active_rounded, color: Colors.red.shade700, size: 20),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'إشعار قرب نفاذ الأدوية بالصيدلية: ${lowItems.map((e) => e['name']).join('، ')} — يرجى طلب الإمداد من المخزن الرئيسي.',
                                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: Colors.red.shade900),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: widget.onCreateSupplyOrder,
                                icon: const Icon(Icons.local_shipping_outlined, size: 16),
                                label: const Text('إعادة الطلب من المخزن الرئيسي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF800020),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Grid of Product Cards
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount = constraints.maxWidth > 1100 ? 4 : (constraints.maxWidth > 700 ? 2 : 1);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            mainAxisExtent: 262,
                          ),
                          itemCount: pagedItems.length,
                          itemBuilder: (context, idx) {
                            final item = pagedItems[idx];
                            final realIndex = inventory.indexOf(item);
                            return _buildProductCard(item, realIndex);
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Pagination Footer
                    if (totalPages > 1)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: safePage > 1 ? () => setState(() => _currentPage = safePage - 1) : null,
                            child: const Text('السابق', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                          ),
                          const SizedBox(width: 8),
                          ...List.generate(totalPages, (i) {
                            final p = i + 1;
                            final isSel = p == safePage;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              child: InkWell(
                                onTap: () => setState(() => _currentPage = p),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSel ? Colors.white : Colors.transparent,
                                    border: isSel ? Border.all(color: const Color(0xFF800020), width: 1.5) : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$p',
                                      style: TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 13,
                                        color: isSel ? const Color(0xFF800020) : AppColors.textDark,
                                        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: safePage < totalPages ? () => setState(() => _currentPage = safePage + 1) : null,
                            child: const Text('التالي', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                          ),
                        ],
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

  Widget _buildStatCard(String title, String count) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 100),
        decoration: BoxDecoration(
          color: const Color(0xFF800020),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 13.5,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              count,
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> item, int index) {
    final int qty = SafeCast.toInt(item['availableQty']);
    final int reorder = SafeCast.toInt(item['reorderPoint'], 20);
    final batches = (item['batches'] as List?) ?? const [];
    final rawExpiry = (item['expiryDate'] ??
            (batches.isNotEmpty ? (batches.first as Map)['expiryDate'] : null) ??
            '')
        .toString()
        .trim();
    final parsedExp = DateTime.tryParse(rawExpiry);
    final int? daysToExp = parsedExp?.difference(DateTime.now()).inDays;
    final bool isNearExpiry = daysToExp != null && daysToExp <= 90;

    // Color logic anchored to each medicine's reorderPoint
    Color barColor;
    String statusText;
    if (qty <= 0) {
      barColor = Colors.red.shade900;
      statusText = 'منتهي ❌';
    } else if (qty <= reorder) {
      barColor = const Color(0xFF800020);
      statusText = 'قارب على النفاذ ⚠️';
    } else if (qty <= reorder * 2) {
      barColor = Colors.orange;
      statusText = 'متوسط';
    } else {
      barColor = const Color(0xFF0F6224);
      statusText = 'متوفر';
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title & Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item['activeIngredients'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 10.5,
                        color: AppColors.textGray,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.drag_handle, color: Colors.grey, size: 18),
            ],
          ),
          const SizedBox(height: 10),

          // Details Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${item['minStockLevel']}',
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                ': الحد الأدنى للصرف',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${item['unitDosage']}',
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                ': كمية وحدة الصرف',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${item['sku']}',
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: AppColors.textDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                ': SKU كود',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              ),
            ],
          ),
          if ((item['barcode'] ?? '').toString().trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: BarcodeBadgeWidget(barcode: item['barcode'].toString(), compact: true)),
                const SizedBox(width: 6),
                const Text(': الباركود', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
              ],
            ),
          ],
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  rawExpiry.isNotEmpty
                      ? '$rawExpiry${isNearExpiry ? (daysToExp <= 0 ? ' (منتهي)' : ' (قريب)') : ''}'
                      : (batches.isNotEmpty ? '${batches.length} دفعات' : '-'),
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 10.5,
                    color: isNearExpiry ? Colors.red.shade700 : AppColors.textDark,
                    fontWeight: isNearExpiry ? FontWeight.bold : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                ': الصلاحية',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Available Qty & Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    '$qty',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: barColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => _showAdjustStockQtyDialog(index, (item['name'] ?? '').toString(), qty),
                    borderRadius: BorderRadius.circular(6),
                    child: Tooltip(
                      message: 'تسوية جرد الكمية وترحيل القيد',
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.inventory_2_outlined, size: 14, color: AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: barColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (qty / (reorder > 0 ? reorder * 2 : 200)).clamp(0.0, 1.0),
              backgroundColor: const Color(0xFFEEEEEE),
              color: barColor,
              minHeight: 4,
            ),
          ),
          const Spacer(),

          // Reorder Level row with edit button
          Row(
            children: [
              InkWell(
                onTap: () => _showEditReorderLevelDialog(index, reorder),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF800020),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.edit_outlined, color: Colors.white, size: 14),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$reorder',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark),
              ),
              const Spacer(),
              const Text(
                ': حد إعادة الطلب',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
