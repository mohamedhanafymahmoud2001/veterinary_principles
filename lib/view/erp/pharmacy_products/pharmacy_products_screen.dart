import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/barcode_scanner_widgets.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class PharmacyProductsScreen extends StatefulWidget {
  const PharmacyProductsScreen({super.key});

  @override
  State<PharmacyProductsScreen> createState() => _PharmacyProductsScreenState();
}

class _PharmacyProductsScreenState extends State<PharmacyProductsScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  static const int _itemsPerPage = 4; // Since cards are larger, let's display 4 per page on desktop

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditDialog(BuildContext ctx, [Map<String, dynamic>? old, int? index]) {
    final nameCtrl = TextEditingController(text: old?['name']);
    final activeIngredientsCtrl = TextEditingController(text: old?['activeIngredients']);
    final skuCtrl = TextEditingController(text: old?['sku']);
    final barcodeCtrl = TextEditingController(
      text: (old?['barcode'] ?? '').toString().isNotEmpty
          ? old!['barcode'].toString()
          : VeterinaryProvider.generateEan13Barcode('PRD-${DateTime.now().millisecondsSinceEpoch}'),
    );
    final categoryCtrl = TextEditingController(text: old?['category']?.toString() ?? 'أدوية بيطرية');
    final unitDosageCtrl = TextEditingController(text: old?['unitDosage']?.toString() ?? 'عبوة');
    final purchasePriceCtrl = TextEditingController(text: old != null ? '${old['purchasePrice']}' : '');
    final sellingPriceCtrl = TextEditingController(text: old != null ? '${old['sellingPrice']}' : '');
    
    final provider = ctx.read<VeterinaryProvider>();
    final suppliers = provider.suppliersList;

    String? selectedSupplier = old?['supplier'];
    if (selectedSupplier == null || !suppliers.any((s) => s['name'] == selectedSupplier)) {
      selectedSupplier = suppliers.isNotEmpty ? suppliers.first['name'] : null;
    }

    bool isActive = old?['isActive'] ?? true;
    final isEdit = old != null;
    String? validationError;

    showDialog(
      context: ctx,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => ErpManagedControllers(
        controllers: [
          nameCtrl,
          activeIngredientsCtrl,
          skuCtrl,
          barcodeCtrl,
          categoryCtrl,
          unitDosageCtrl,
          purchasePriceCtrl,
          sellingPriceCtrl,
        ],
        child: StatefulBuilder(
          builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              width: MediaQuery.of(context).size.width * 0.92,
              padding: const EdgeInsets.all(22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEdit ? 'تعديل دواء' : 'إضافة دواء',
                          style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Icon(Icons.close, size: 20, color: AppColors.textGray),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // صنف العلاج Text Field
                    const Text(
                      'صنف العلاج',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 6),
                    ErpDialogField(controller: nameCtrl, hint: 'أدخل صنف العلاج (مثال: بانادول)'),
                    const SizedBox(height: 12),
                    
                    // المواد الفعالة Input
                    const Text(
                      'المواد الفعالة',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 6),
                    ErpDialogField(controller: activeIngredientsCtrl, hint: 'مثال: باراسيتامول - الكافيين'),
                    const SizedBox(height: 12),
                    
                    // المورد Dropdown
                    const Text(
                      'المورد',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 6),
                    suppliers.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.amber[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber[300]!),
                            ),
                            child: const Text(
                              'لا يوجد موردين مسجلين. يرجى إضافة مورد من شاشة الموردين أولاً.',
                              style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.brown),
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F6F8),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE0E0E0)),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedSupplier,
                                isExpanded: true,
                                icon: const Icon(Icons.arrow_drop_down, color: AppColors.textGray),
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
                                dropdownColor: Colors.white,
                                items: suppliers.map((s) {
                                  final name = s['name'] ?? '';
                                  return DropdownMenuItem<String>(
                                    value: name,
                                    child: Text(name),
                                  );
                                }).toList(),
                                onChanged: (val) => setS(() => selectedSupplier = val),
                              ),
                            ),
                          ),
                    const SizedBox(height: 12),
                    
                    // SKU و الباركود
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'كود SKU',
                                style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                              ),
                              const SizedBox(height: 6),
                              ErpDialogField(
                                controller: skuCtrl,
                                hint: 'كود SKU',
                                textDirection: TextDirection.ltr,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'الباركود (EAN-13)',
                                style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                              ),
                              const SizedBox(height: 6),
                              ErpDialogField(
                                controller: barcodeCtrl,
                                hint: '6281001000...',
                                textDirection: TextDirection.ltr,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ErpDialogField(controller: categoryCtrl, hint: 'التصنيف (أدوية بيطرية)'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ErpDialogField(controller: unitDosageCtrl, hint: 'التركيز / الوحدة (500 ملغ)'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Prices Row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'سعر الشراء',
                                style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                              ),
                              const SizedBox(height: 6),
                              ErpDialogField(
                                controller: purchasePriceCtrl,
                                hint: '0.00',
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                prefixIcon: Icons.payments_outlined,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'سعر البيع',
                                style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                              ),
                              const SizedBox(height: 6),
                              ErpDialogField(
                                controller: sellingPriceCtrl,
                                hint: '0.00',
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                prefixIcon: Icons.payments_outlined,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('الصنف مفعل بالصيدلية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                      value: isActive,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setS(() => isActive = v),
                    ),
                    const SizedBox(height: 16),
                    if (validationError != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          validationError!,
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red),
                        ),
                      ),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ErpDialogSubmitButton(
                          onPressed: () {
                            final name = nameCtrl.text.trim();
                            final activeIngredients = activeIngredientsCtrl.text.trim();
                            final supplier = selectedSupplier ?? 'غير محدد';
                            final sku = skuCtrl.text.trim();
                            final barcode = barcodeCtrl.text.trim();
                            final category = categoryCtrl.text.trim();
                            final unitDosage = unitDosageCtrl.text.trim();
                            final parsedPurchase = double.tryParse(normalizeAsciiDigits(purchasePriceCtrl.text));
                            final parsedSelling = double.tryParse(normalizeAsciiDigits(sellingPriceCtrl.text));

                            if (name.isEmpty) {
                              setS(() => validationError = 'يرجى إدخال اسم صنف العلاج');
                              return;
                            }
                            if (parsedPurchase == null || parsedPurchase < 0 || parsedSelling == null || parsedSelling <= 0) {
                              setS(() => validationError = 'يرجى إدخال أسعار شراء وبيع صالحة وموجبة');
                              return;
                            }
                            if (parsedSelling < parsedPurchase) {
                              setS(() => validationError = 'سعر البيع يجب أن يكون أكبر من أو يساوي سعر الشراء');
                              return;
                            }
                            final provider = ctx.read<VeterinaryProvider>();
                            if (sku.isNotEmpty) {
                              final duplicateIdx = provider.pharmacyProductsList.indexWhere(
                                (p) => (p['sku'] ?? '').toString().trim().toLowerCase() == sku.toLowerCase(),
                              );
                              if (duplicateIdx != -1 && (!isEdit || duplicateIdx != index)) {
                                setS(() => validationError = 'كود SKU ($sku) مستخدم لصنف آخر بالفعل');
                                return;
                              }
                            }

                            if (isEdit && index != null) {
                              provider.updatePharmacyProduct(
                                index,
                                name,
                                activeIngredients,
                                supplier,
                                sku,
                                parsedPurchase,
                                parsedSelling,
                                isActive,
                                barcode: barcode,
                                category: category,
                                unitDosage: unitDosage,
                              );
                            } else {
                              provider.addPharmacyProduct(
                                name,
                                activeIngredients,
                                supplier,
                                sku,
                                parsedPurchase,
                                parsedSelling,
                                isActive,
                                barcode: barcode,
                                category: category,
                                unitDosage: unitDosage,
                              );
                            }
                            setState(() {
                              _currentPage = 1;
                            });
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(isEdit ? 'تم تحديث بيانات العلاج بنجاح' : 'تمت إضافة العلاج بنجاح'),
                                backgroundColor: const Color(0xFF0F6224),
                              ),
                            );
                          },
                        ),
                        if (isEdit && index != null) ...[
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 100,
                            height: 40,
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                _confirmDelete(ctx, index, old['name'] ?? '');
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                foregroundColor: Colors.red,
                              ),
                              child: const Text(
                                'حذف',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext ctx, int index, String name) {
    showDialog(
      context: ctx,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: ErpDeleteDialog(
          itemName: name,
          onDelete: () {
            ctx.read<VeterinaryProvider>().deletePharmacyProduct(index);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VeterinaryProvider>(context);
    final products = provider.pharmacyProductsList;

    final filtered = products.where((p) {
      final name = p['name']?.toLowerCase() ?? '';
      final ingredients = p['activeIngredients']?.toLowerCase() ?? '';
      final supplier = p['supplier']?.toLowerCase() ?? '';
      final sku = p['sku']?.toLowerCase() ?? '';
      final barcode = (p['barcode'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) ||
          ingredients.contains(query) ||
          supplier.contains(query) ||
          sku.contains(query) ||
          barcode.contains(query);
    }).toList();

    final int totalPages = (filtered.length / _itemsPerPage).ceil().clamp(1, 9999);
    if (_currentPage > totalPages) _currentPage = totalPages;
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = (start + _itemsPerPage).clamp(0, filtered.length);
    final paginated = filtered.sublist(start, end);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['الصيدلية', 'منتجات الصيدلية'],
            addButtonLabel: 'إضافة علاج',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (v) => setState(() {
              _searchQuery = v.trim();
              _currentPage = 1;
            }),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
              _currentPage = 1;
            }),
            onAdd: () => _showAddEditDialog(context),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      _searchQuery.isEmpty ? 'لا توجد منتجات صيدلية مسجلة' : 'لا توجد نتائج مطابقة للبحث',
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textGray),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: GridView.builder(
                            itemCount: paginated.length,
                            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 280,
                              mainAxisExtent: 260,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                            ),
                            itemBuilder: (context, i) {
                              final product = paginated[i];
                              final globalIndex = products.indexOf(product);
                              return _PharmacyProductCard(
                                product: product,
                                onEdit: () => _showAddEditDialog(context, product, globalIndex),
                                onToggleStatus: () => provider.toggleProductStatus(globalIndex),
                              );
                            },
                          ),
                        ),
                      ),
                      if (totalPages > 1)
                        ErpPaginationBar(
                          currentPage: _currentPage,
                          totalPages: totalPages,
                          onPageChanged: (p) => setState(() => _currentPage = p),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PharmacyProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  const _PharmacyProductCard({
    required this.product,
    required this.onEdit,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = product['isActive'] ?? false;
    final String activeIngredients = product['activeIngredients'] ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEFF1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Edit icon (Left) and Name/Active Ingredients (Right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, color: Colors.white, size: 13),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      product['name'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 16,
                        color: AppColors.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (activeIngredients.isNotEmpty)
                      Text(
                        activeIngredients,
                        style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 11.5,
                          color: AppColors.textGray,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Inner White Container containing details
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.01),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  _buildInfoRow('المورد :', Text(
                    product['supplier'] ?? '',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )),
                  const SizedBox(height: 4),
                  _buildInfoRow('SKU :', Text(
                    product['sku'] ?? '',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )),
                  if ((product['barcode'] ?? '').toString().trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _buildInfoRow('الباركود :', BarcodeBadgeWidget(barcode: product['barcode'].toString(), compact: true)),
                  ],
                  const SizedBox(height: 4),
                  _buildInfoRow('سعر الشراء :', _buildPriceBadge(product['purchasePrice'], isPurchase: true)),
                  const SizedBox(height: 4),
                  _buildInfoRow('سعر البيع :', _buildPriceBadge(product['sellingPrice'], isPurchase: false)),
                ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          // Bottom Row (Switch & Label)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Switch + Status Text
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: 0.75,
                      child: Switch(
                        value: isActive,
                        onChanged: (_) => onToggleStatus(),
                        activeThumbColor: AppColors.primary,
                        activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: Colors.grey[300],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isActive ? 'فعال' : 'غير فعال',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 12.5,
                          color: isActive ? AppColors.primary : AppColors.textGray,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Label
              const Text(
                'حالة العلاج :',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, Widget valueWidget) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: valueWidget),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 11.5,
              color: AppColors.textGray,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceBadge(dynamic price, {required bool isPurchase}) {
    final double val = double.tryParse('$price') ?? 0.0;
    final String formattedVal = val == val.roundToDouble() ? val.toStringAsFixed(0) : val.toStringAsFixed(2);
    
    final Color bgColor = isPurchase ? const Color(0xFFFDE8E8) : const Color(0xFFDEF7EC);
    final Color textColor = isPurchase ? const Color(0xFF9B1C1C) : const Color(0xFF03543F);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '﷼',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 11,
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              formattedVal,
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 11,
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
