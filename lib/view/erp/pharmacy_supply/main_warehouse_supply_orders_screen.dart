import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class MainWarehouseSupplyOrdersScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> orderData) onViewOrder;

  const MainWarehouseSupplyOrdersScreen({
    super.key,
    required this.onViewOrder,
  });

  @override
  State<MainWarehouseSupplyOrdersScreen> createState() => _MainWarehouseSupplyOrdersScreenState();
}

class _MainWarehouseSupplyOrdersScreenState extends State<MainWarehouseSupplyOrdersScreen> {
  String _statusFilter = 'طلبات معلقة';
  String _departmentFilter = 'الكل';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VeterinaryProvider>();
    final orders = provider.supplyOrdersList;

    final filtered = orders.where((order) {
      final status = order['status'] ?? '';
      if (_statusFilter == 'طلبات معلقة' && status != 'معلق') return false;
      if (_statusFilter == 'تم الصرف' && status != 'تم الصرف') return false;
      if (_statusFilter == 'تم الاستلام بالفرع' && status != 'تم الاستلام بالفرع') return false;

      final isLab = order['department'] == 'lab' ||
          (order['branchName'] ?? '').toString().contains('مختبر');
      if (_departmentFilter == 'lab' && !isLab) return false;
      if (_departmentFilter == 'pharmacy' && isLab) return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final id = (order['id'] ?? '').toString().toLowerCase();
        final branch = (order['branchName'] ?? '').toString().toLowerCase();
        final location = (order['branchLocation'] ?? '').toString().toLowerCase();
        final phone = (order['branchPhone'] ?? '').toString().toLowerCase();
        final items = (order['items'] as List?) ?? const [];
        final matchesItem = items.any((it) =>
            (it['name'] ?? '').toString().toLowerCase().contains(q) ||
            (it['sku'] ?? '').toString().toLowerCase().contains(q));
        return id.contains(q) || branch.contains(q) || location.contains(q) || phone.contains(q) || matchesItem;
      }
      return true;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Top Header Bar matching Screenshot 3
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
                  const ErpBreadcrumb(items: ['المخزن الرئيسي', 'طلبات الإمداد']),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Search Box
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
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'بحث برقم الطلب أو الفرع أو الصنف...',
                            hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close, size: 15),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                      // Department filter
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _departmentFilter,
                            icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGray),
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                            onChanged: (v) {
                              if (v != null) setState(() => _departmentFilter = v);
                            },
                            items: const [
                              DropdownMenuItem(value: 'الكل', child: Text('كل الأقسام')),
                              DropdownMenuItem(value: 'pharmacy', child: Text('الصيدلية')),
                              DropdownMenuItem(value: 'lab', child: Text('المختبر')),
                            ],
                          ),
                        ),
                      ),
                      // Dropdown filter matching top left of Screenshot 3
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _statusFilter,
                            icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGray),
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                            onChanged: (v) {
                              if (v != null) setState(() => _statusFilter = v);
                            },
                            items: const [
                              DropdownMenuItem(value: 'طلبات معلقة', child: Text('طلبات معلقة')),
                              DropdownMenuItem(value: 'تم الصرف', child: Text('تم الصرف')),
                              DropdownMenuItem(value: 'تم الاستلام بالفرع', child: Text('تم الاستلام بالفرع')),
                              DropdownMenuItem(value: 'الكل', child: Text('جميع الطلبات')),
                            ],
                          ),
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
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: const [
                              Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.textGray),
                              SizedBox(height: 12),
                              Text('لا توجد طلبات إمداد بهذا الفلتر', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray)),
                            ],
                          ),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount = constraints.maxWidth > 1100
                              ? 3
                              : (constraints.maxWidth > 700 ? 2 : 1);
                          if (crossAxisCount == 1) {
                            return Column(
                              children: [
                                for (int i = 0; i < filtered.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 16),
                                  _buildOrderCard(filtered[i], expandSpacer: false),
                                ],
                              ],
                            );
                          }
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              mainAxisExtent: 280,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, idx) {
                              final order = filtered[idx];
                              return _buildOrderCard(order);
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order, {bool expandSpacer = true}) {
    final status = (order['status'] ?? 'معلق').toString();
    final isLab = order['department'] == 'lab' ||
        (order['branchName'] ?? '').toString().contains('مختبر');
    final itemCount = ((order['items'] as List?) ?? const []).length;

    Color statusBg;
    Color statusFg;
    Color statusBorder;
    if (status == 'تم الاستلام بالفرع') {
      statusBg = const Color(0xFF0F6224).withValues(alpha: 0.1);
      statusFg = const Color(0xFF0F6224);
      statusBorder = const Color(0xFF0F6224);
    } else if (status == 'تم الصرف') {
      statusBg = Colors.blue.shade50;
      statusFg = Colors.blue.shade800;
      statusBorder = Colors.blue.shade300;
    } else {
      statusBg = Colors.amber.shade50;
      statusFg = Colors.amber.shade900;
      statusBorder = Colors.amber.shade400;
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          // Header Status & Date
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                Text(
                  order['date'] ?? '',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isLab ? Colors.purple.shade50 : Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isLab ? 'المختبر' : 'الصيدلية',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 10,
                          color: isLab ? Colors.purple.shade800 : Colors.teal.shade800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusBorder),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: statusFg, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Branch Name & Item count
          Text(
            order['branchName'] ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF800020),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'رقم الطلب: ${order['id']} • $itemCount أصناف',
            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
          ),
          const SizedBox(height: 10),

          // Location info pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, size: 14, color: Colors.green),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    order['branchLocation'] ?? '',
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Phone info pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.phone_outlined, size: 14, color: AppColors.textGray),
                const SizedBox(width: 6),
                Text(
                  order['branchPhone'] ?? '',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark),
                ),
              ],
            ),
          ),
          if (expandSpacer) const Spacer() else const SizedBox(height: 14),

          // Green Action Button matching Screenshot 3
          SizedBox(
            width: 120,
            height: 36,
            child: ElevatedButton(
              onPressed: () => widget.onViewOrder(order),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F6224),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text(
                'عرض الطلبية',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
