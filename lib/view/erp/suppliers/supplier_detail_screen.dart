import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class SupplierDetailScreen extends StatefulWidget {
  final Map<String, dynamic> supplierData;
  final VoidCallback onBack;

  const SupplierDetailScreen({
    super.key,
    required this.supplierData,
    required this.onBack,
  });

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  int _currentPage = 1;
  final int _perPage = 9;

  final List<Map<String, dynamic>> _suppliedProducts = List.generate(18, (i) {
    final names = ['بانادول', 'أموكسيسيلين', 'إيبوبروفين', 'بنسلين', 'فلاجيل'];
    final activeIngredients = [
      'باراسيتامول - الكافيين',
      'مضاد حيوي واسع المجال',
      'مسكن ومضاد للالتهابات',
      'بنسلين جي',
      'مترونيدازول المطهر',
    ];
    final idx = i % names.length;
    return {
      'id': i + 1,
      'name': names[idx],
      'activeIngredient': activeIngredients[idx],
      'batchNo': '${10 + (i % 5)}',
      'batchQty': '${150 + (i * 20)}',
      'sku': 'LIP-ATV-${(20 + i)}MG-30',
      'expiryDate': '${19 + (i % 10)} / 7 / 2026',
    };
  });

  List<Map<String, dynamic>> get _filtered {
    if (_searchQuery.isEmpty) return _suppliedProducts;
    return _suppliedProducts
        .where((p) =>
            p['name'].toString().contains(_searchQuery) ||
            p['activeIngredient'].toString().contains(_searchQuery) ||
            p['sku'].toString().contains(_searchQuery))
        .toList();
  }

  List<Map<String, dynamic>> get _paged {
    final list = _filtered;
    final start = (_currentPage - 1) * _perPage;
    final end = (start + _perPage).clamp(0, list.length);
    if (start >= list.length) return [];
    return list.sublist(start, end);
  }

  int get _totalPages => (_filtered.length / _perPage).ceil();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.supplierData;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: Column(
          children: [
            // Top Bar Breadcrumb
            _buildTopBar(),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 800;
                  if (isMobile) {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildSupplierInfoPanel(s),
                          _buildProductsArea(),
                        ],
                      ),
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildProductsArea()),
                      _buildSupplierInfoPanel(s),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Top Bar Breadcrumb
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            child: const Icon(Icons.arrow_forward_ios,
                size: 14, color: AppColors.textGray),
          ),
          const SizedBox(width: 6),
          const Text('المخزن الرئيسي',
              style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 12,
                  color: AppColors.textGray)),
          const Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          const Text('الموردين',
              style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 12,
                  color: AppColors.textGray)),
          const Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          const Text('تفاصيل المورد',
              style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 12,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold)),
          const Spacer(),
          // Action Buttons
          OutlinedButton.icon(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF7A0C0C),
              side: const BorderSide(color: Color(0xFF7A0C0C), width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            icon: const Icon(Icons.block, size: 14),
            label: const Text('حظر المندوب',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7A0C0C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            icon: const Icon(Icons.edit, size: 14),
            label: const Text('تعديل البيانات',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // Right Panel: Supplier Profile (Matching Image 4)
  Widget _buildSupplierInfoPanel(Map<String, dynamic> s) {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تفاصيل المورد :',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 14,
                color: Color(0xFF5C0606),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Profile Photo Circle
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF4F6F8),
                  border: Border.all(color: const Color(0xFFEEEEEE), width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    s['avatar'] ?? 'assets/images/user1.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.person,
                      size: 45,
                      color: AppColors.textGray,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // البيانات الأساسية للمورد
            const Text(
              'البيانات الأساسية للمورد :',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 12,
                color: Color(0xFF7A0C0C),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _infoField('اسم المورد :', s['name'] ?? 'محمد سالم أبو السعود'),
            const SizedBox(height: 10),
            _infoField('رقم الجوال :', s['phone'] ?? '96654345+'),
            const SizedBox(height: 10),
            _infoField('الإيميل :', s['email'] ?? 'erty123@gmail.com'),
            const SizedBox(height: 10),
            _infoField('الشركة التابع لها :', s['company'] ?? 'شركة فارماتون الكيماويات'),
            const SizedBox(height: 10),
            _infoFieldLocation('العنوان :', 'الرياض - حي التخصصي - ش الخضير'),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _infoField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 11,
            color: Color(0xFF7A0C0C),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: Color(0xFF333333),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoFieldLocation(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 11,
            color: Color(0xFF7A0C0C),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEEEEEE)),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on, size: 14, color: Colors.amber),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 11.5,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Left Area: Supplied Products Grid (Matching Image 4)
  Widget _buildProductsArea() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'المنتجات الموفرة :',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 14,
                  color: Color(0xFF5C0606),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              // Search Bar
              Container(
                width: 180,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  textDirection: TextDirection.rtl,
                  onChanged: (v) => setState(() {
                    _searchQuery = v;
                    _currentPage = 1;
                  }),
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                  decoration: const InputDecoration(
                    hintText: 'بحث...',
                    hintStyle: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12,
                        color: AppColors.textGray),
                    prefixIcon: Icon(Icons.search,
                        size: 16, color: AppColors.textGray),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Products Cards Grid
          _buildProductsGrid(),
          const SizedBox(height: 16),

          // Pagination Bar
          _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildProductsGrid() {
    final products = _paged;
    if (products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Text(
            'لا توجد منتجات موفرة لهذا المورد',
            style: TextStyle(
                fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
          ),
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      int cols = 3;
      if (constraints.maxWidth < 600) {
        cols = 1;
      } else if (constraints.maxWidth < 900) {
        cols = 2;
      }

      final double spacing = 12;
      final cardWidth =
          (constraints.maxWidth - (cols - 1) * spacing) / cols;

      final List<Widget> rows = [];
      for (int i = 0; i < products.length; i += cols) {
        final sub = products.sublist(i, (i + cols).clamp(0, products.length));
        rows.add(Row(
          children: [
            ...sub.map((p) => SizedBox(
                  width: cardWidth,
                  child: _buildProductBatchCard(p),
                )),
            if (sub.length < cols)
              ...List.generate(
                  cols - sub.length, (_) => SizedBox(width: cardWidth)),
          ].expand((w) sync* {
            yield w;
            yield SizedBox(width: spacing);
          }).toList()
            ..removeLast(),
        ));
        if (i + cols < products.length) rows.add(SizedBox(height: spacing));
      }

      return Column(children: rows);
    });
  }

  Widget _buildProductBatchCard(Map<String, dynamic> p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.line_weight_outlined,
                  size: 16, color: AppColors.textGray),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    p['name'],
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  Text(
                    p['activeIngredient'],
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 10,
                      color: AppColors.textGray,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          _batchField('رقم الدفعة :', p['batchNo']),
          const SizedBox(height: 6),
          _batchFieldDouble('كمية الدفعة :', p['batchQty'], 'كود SKU :', p['sku']),
          const SizedBox(height: 6),
          _batchField('تاريخ إنتهاء الصلاحية :', p['expiryDate']),
        ],
      ),
    );
  }

  Widget _batchField(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
                fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray),
          ),
          Text(
            value,
            style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 11,
                color: Color(0xFF333333),
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _batchFieldDouble(
      String label1, String value1, String label2, String value2) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Text(
            label1,
            style: const TextStyle(
                fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
          ),
          const SizedBox(width: 4),
          Text(
            value1,
            style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 10.5,
                color: Color(0xFF333333),
                fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Text(
            label2,
            style: const TextStyle(
                fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
          ),
          const SizedBox(width: 4),
          Text(
            value2,
            style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 10,
                color: Color(0xFF333333),
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    if (_totalPages <= 1) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: _currentPage < _totalPages
              ? () => setState(() => _currentPage++)
              : null,
          child: const Text('التالي',
              style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
        ),
        const SizedBox(width: 8),
        ...List.generate(_totalPages, (i) {
          final p = i + 1;
          final active = p == _currentPage;
          return GestureDetector(
            onTap: () => setState(() => _currentPage = p),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? AppColors.primary : Colors.transparent,
                border: Border.all(
                    color: active ? AppColors.primary : const Color(0xFFDDDDDD)),
              ),
              child: Center(
                child: Text('$p',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 11,
                      color: active ? Colors.white : AppColors.textDark,
                    )),
              ),
            ),
          );
        }),
        const SizedBox(width: 8),
        TextButton(
          onPressed:
              _currentPage > 1 ? () => setState(() => _currentPage--) : null,
          child: const Text('السابق',
              style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
        ),
      ],
    );
  }
}
