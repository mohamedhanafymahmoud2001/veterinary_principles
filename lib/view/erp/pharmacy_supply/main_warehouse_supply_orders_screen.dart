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

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final id = order['id'].toString().toLowerCase();
        final branch = order['branchName'].toString().toLowerCase();
        return id.contains(q) || branch.contains(q);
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: Colors.white,
              child: Row(
                children: [
                  const ErpBreadcrumb(items: ['المخزن الرئيسي', 'طلبات الإمداد']),
                  const Spacer(),
                  // Search Box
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
                          int crossAxisCount = constraints.maxWidth > 1100 ? 3 : (constraints.maxWidth > 700 ? 2 : 1);
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              mainAxisExtent: 220,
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

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final status = order['status'] ?? 'معلق';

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order['date'] ?? '',
                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Text(
                  status,
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textGray),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Branch Name
          Text(
            order['branchName'] ?? '',
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF800020),
            ),
          ),
          const SizedBox(height: 12),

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
                Text(
                  order['branchLocation'] ?? '',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark),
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
          const Spacer(),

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
