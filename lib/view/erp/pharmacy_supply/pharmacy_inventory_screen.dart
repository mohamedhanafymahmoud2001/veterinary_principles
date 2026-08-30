import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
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

  void _showEditReorderLevelDialog(int index, int currentLevel) {
    final ctrl = TextEditingController(text: currentLevel.toString());
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(20),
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
                TextField(
                  controller: ctrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'الحد الجديد لإعادة الطلب',
                    border: OutlineInputBorder(),
                  ),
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
                        final val = int.tryParse(ctrl.text.trim());
                        if (val != null) {
                          context.read<VeterinaryProvider>().updatePharmacyItemReorderLevel(index, val);
                        }
                        Navigator.pop(ctx);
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
      return name.contains(q) || active.contains(q) || sku.contains(q);
    }).toList();

    // Stats
    int lowCount = inventory.where((i) => (i['availableQty'] as int) < 50).length;
    int medCount = inventory.where((i) => (i['availableQty'] as int) >= 50 && (i['availableQty'] as int) <= 100).length;
    int highCount = inventory.where((i) => (i['availableQty'] as int) > 100).length;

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
            // Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Row(
                children: [
                  const ErpBreadcrumb(items: ['الصيدلية', 'مخزون الصيدلية']),
                  const Spacer(),
                  // Search
                  Container(
                    width: 220,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F6F8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                      decoration: const InputDecoration(
                        hintText: 'بحث...',
                        hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                        prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textGray),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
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
                            mainAxisExtent: 220,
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
                            onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                            child: const Text('السابق', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                          ),
                          const SizedBox(width: 8),
                          ...List.generate(totalPages, (i) {
                            final p = i + 1;
                            final isSel = p == _currentPage;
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
                            onPressed: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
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
        height: 100,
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              count,
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 26,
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
    final int qty = item['availableQty'] as int;
    final int reorder = item['reorderPoint'] as int;

    // Color logic matching Screenshot 4
    Color barColor;
    if (qty < 50) {
      barColor = const Color(0xFF800020); // Dark red
    } else if (qty <= 100) {
      barColor = Colors.orange;
    } else {
      barColor = const Color(0xFF0F6224); // Green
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
              Column(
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
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item['activeIngredients'] ?? '',
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 10.5,
                      color: AppColors.textGray,
                    ),
                  ),
                ],
              ),
              const Icon(Icons.drag_handle, color: Colors.grey, size: 18),
            ],
          ),
          const SizedBox(height: 10),

          // Details Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${item['minStockLevel']}',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark),
              ),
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
              Text(
                '${item['unitDosage']}',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark),
              ),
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
              Text(
                '${item['sku']}',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: AppColors.textDark),
              ),
              const Text(
                ': SKU كود',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Available Qty & Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              const Text(
                ': الكمية المتاحة',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (qty / 200).clamp(0.0, 1.0),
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
