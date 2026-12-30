import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class CreatePurchaseRequisitionScreen extends StatefulWidget {
  final VoidCallback onBack;
  final List<Map<String, dynamic>>? initialLowStockItems;

  const CreatePurchaseRequisitionScreen({
    super.key,
    required this.onBack,
    this.initialLowStockItems,
  });

  @override
  State<CreatePurchaseRequisitionScreen> createState() => _CreatePurchaseRequisitionScreenState();
}

class _CreatePurchaseRequisitionScreenState extends State<CreatePurchaseRequisitionScreen> {
  final TextEditingController _notesCtrl = TextEditingController();
  late final List<Map<String, dynamic>> _items;

  @override
  void initState() {
    super.initState();
    if (widget.initialLowStockItems != null && widget.initialLowStockItems!.isNotEmpty) {
      _notesCtrl.text = 'طلب شراء تلقائي للأصناف التي وصلت للحد الأدنى في المخزن الرئيسي';
      _items = widget.initialLowStockItems!.map<Map<String, dynamic>>((item) {
        final minLevel = SafeCast.toInt(item['minStockLevel'], 50).clamp(1, 100000);
        final curQty = SafeCast.toInt(item['mainQty']);
        final maxCap = minLevel * 2 > 500 ? minLevel * 2 : 500;
        final recommendedQty = ((minLevel * 2) - curQty).clamp(minLevel, maxCap);
        return <String, dynamic>{
          'name': item['name'].toString(),
          if (item['sku'] != null) 'sku': item['sku'].toString(),
          if ((item['barcode'] ?? '').toString().trim().isNotEmpty) 'barcode': item['barcode'].toString().trim(),
          'unit': (item['unit'] ?? 'وحدة').toString(),
          'requestedQty': recommendedQty,
        };
      }).toList();
    } else {
      _items = <Map<String, dynamic>>[];
    }
  }

  void _fillLowStockFromWarehouse() {
    final provider = context.read<VeterinaryProvider>();
    final lowItems = provider.lowStockMainWarehouseItems;
    if (lowItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد نواقص دون الحد الأدنى في المخزن الرئيسي حالياً')),
      );
      return;
    }
    setState(() {
      if (_notesCtrl.text.trim().isEmpty) {
        _notesCtrl.text = 'طلب شراء تلقائي للأصناف التي وصلت للحد الأدنى في المخزن الرئيسي';
      }
      for (final item in lowItems) {
        final sku = item['sku']?.toString();
        final name = item['name'].toString();
        final minLevel = SafeCast.toInt(item['minStockLevel'], 50).clamp(1, 100000);
        final curQty = SafeCast.toInt(item['mainQty']);
        final maxCap = minLevel * 2 > 500 ? minLevel * 2 : 500;
        final recommendedQty = ((minLevel * 2) - curQty).clamp(minLevel, maxCap);
        final existingIdx = _items.indexWhere(
          (it) => (sku != null && it['sku'] == sku) || it['name'] == name,
        );
        if (existingIdx == -1) {
          _items.add({
            'name': name,
            if (sku != null) 'sku': sku,
            if ((item['barcode'] ?? '').toString().trim().isNotEmpty) 'barcode': item['barcode'].toString().trim(),
            'unit': (item['unit'] ?? 'وحدة').toString(),
            'requestedQty': recommendedQty,
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _addItem() {
    final provider = context.read<VeterinaryProvider>();
    final catalog = <Map<String, dynamic>>[];
    final seenKeys = <String>{};
    void addCatalogEntry(Map<String, dynamic> item, {required String qtyLabel}) {
      final sku = (item['sku'] ?? '').toString().trim();
      final name = (item['name'] ?? '').toString().trim();
      if (name.isEmpty) return;
      final key = sku.isNotEmpty ? sku.toLowerCase() : name.toLowerCase();
      if (seenKeys.contains(key)) return;
      seenKeys.add(key);
      catalog.add({
        'valueKey': sku.isNotEmpty ? sku : 'NAME:$name',
        'sku': sku,
        'name': name,
        'unit': (item['unit'] ?? item['unitDosage'] ?? 'عبوة').toString(),
        'qtyLabel': qtyLabel,
      });
    }

    for (final item in provider.mainWarehouseInventoryList) {
      addCatalogEntry(item, qtyLabel: 'المخزن الرئيسي: ${SafeCast.toInt(item['mainQty'])}');
    }
    for (final item in provider.pharmacyInventoryList) {
      addCatalogEntry(item, qtyLabel: 'الصيدلية: ${SafeCast.toInt(item['availableQty'])}');
    }
    for (final item in provider.pharmacyProductsList) {
      addCatalogEntry(item, qtyLabel: 'دليل الأدوية');
    }

    String? selectedCatalogKey;
    String? selectedCatalogSku;
    String? selectedCatalogName;
    String selectedUnit = 'عبوة';
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '100');
    String? inlineError;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [nameCtrl, qtyCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDlgState) => Directionality(
            textDirection: TextDirection.rtl,
            child: Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 460,
                  maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إضافة دواء لطلب الشراء',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 16),
                      if (catalog.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          value: selectedCatalogKey,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'اختيار من أصناف المخزن أو الأدوية (اختياري)',
                            border: OutlineInputBorder(),
                          ),
                          items: catalog.map((item) {
                            return DropdownMenuItem<String>(
                              value: item['valueKey'].toString(),
                              child: Text(
                                '${item['name']} (${item['qtyLabel']})',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                              ),
                            );
                          }).toList(),
                          onChanged: (key) {
                            setDlgState(() {
                              inlineError = null;
                              selectedCatalogKey = key;
                              final match = catalog.cast<Map<String, dynamic>?>().firstWhere(
                                    (e) => e?['valueKey']?.toString() == key,
                                    orElse: () => null,
                                  );
                              if (match != null) {
                                final mName = (match['name'] ?? '').toString();
                                final mSku = (match['sku'] ?? '').toString().trim();
                                nameCtrl.text = mName;
                                selectedCatalogName = mName;
                                selectedCatalogSku = mSku.isNotEmpty ? mSku : null;
                                selectedUnit = (match['unit'] ?? 'عبوة').toString();
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: nameCtrl,
                        onChanged: (v) {
                          setDlgState(() {
                            inlineError = null;
                            if (selectedCatalogName != null && v.trim() != selectedCatalogName) {
                              selectedCatalogKey = null;
                              selectedCatalogSku = null;
                              selectedCatalogName = null;
                            }
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: 'اسم الدواء / العلاج المطلوب *',
                          hintText: 'اختر من القائمة أعلاه أو اكتب اسم دواء جديد',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        onChanged: (_) {
                          if (inlineError != null) setDlgState(() => inlineError = null);
                        },
                        decoration: const InputDecoration(
                          labelText: 'الكمية المطلوبة للمخزن الرئيسي *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (inlineError != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          inlineError!,
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800020), foregroundColor: Colors.white),
                            onPressed: () {
                              final itemName = nameCtrl.text.trim();
                              final parsedQty = int.tryParse(normalizeAsciiDigits(qtyCtrl.text));
                              if (itemName.isEmpty) {
                                setDlgState(() => inlineError = 'يرجى إدخال اسم الصنف المطلوب');
                                return;
                              }
                              if (parsedQty == null || parsedQty <= 0) {
                                setDlgState(() => inlineError = 'يرجى إدخال كمية صحيحة أكبر من صفر');
                                return;
                              }
                              setState(() {
                                final existingIdx = _items.indexWhere(
                                  (it) =>
                                      (selectedCatalogSku != null &&
                                          selectedCatalogSku!.isNotEmpty &&
                                          (it['sku'] ?? '').toString().trim().toLowerCase() == selectedCatalogSku!.toLowerCase()) ||
                                      (it['name'] ?? '').toString().trim().toLowerCase() == itemName.toLowerCase(),
                                );
                                if (existingIdx != -1) {
                                  _items[existingIdx]['requestedQty'] =
                                      SafeCast.toInt(_items[existingIdx]['requestedQty']) + parsedQty;
                                } else {
                                  _items.add(<String, dynamic>{
                                    'name': itemName,
                                    if (selectedCatalogSku != null && selectedCatalogSku!.isNotEmpty) 'sku': selectedCatalogSku!,
                                    'unit': selectedUnit,
                                    'requestedQty': parsedQty,
                                  });
                                }
                              });
                              Navigator.pop(ctx);
                            },
                            child: const Text('إضافة'),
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
      ),
    );
  }

  void _submitRequisition() {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إضافة دواء واحد على الأقل')),
      );
      return;
    }

    final provider = context.read<VeterinaryProvider>();
    provider.addPurchaseRequisition(_notesCtrl.text.trim(), _items);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم رفع طلب الشراء بنجاح للمدير العام والمحاسب'),
        backgroundColor: Color(0xFF0F6224),
      ),
    );
    widget.onBack();
  }

  // Responsive Builders
  Widget _buildItemsTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1),
          1: FlexColumnWidth(4),
          2: FlexColumnWidth(3),
          3: FlexColumnWidth(1),
        },
        border: TableBorder.symmetric(inside: const BorderSide(color: Color(0xFFF0F0F0))),
        children: [
          TableRow(
            decoration: const BoxDecoration(color: Color(0xFFFAFAFA)),
            children: const [
              Padding(padding: EdgeInsets.all(12), child: Text('#', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
              Padding(padding: EdgeInsets.all(12), child: Text('اسم الدواء', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
              Padding(padding: EdgeInsets.all(12), child: Text('الكمية المطلوبة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
              Padding(padding: EdgeInsets.all(12), child: Text('حذف', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
            ],
          ),
          ...List.generate(_items.length, (idx) {
            final item = _items[idx];
            final qty = SafeCast.toInt(item['requestedQty']);
            final unit = (item['unit'] ?? 'وحدة').toString();
            return TableRow(
              children: [
                Padding(padding: const EdgeInsets.all(14), child: Text('${idx + 1}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR'))),
                Padding(padding: const EdgeInsets.all(14), child: Text(item['name'] ?? '', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.red),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: qty > 1 ? () => setState(() => item['requestedQty'] = qty - 1) : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text('$qty $unit', style: const TextStyle(fontFamily: 'TajawalM', color: Color(0xFF800020), fontWeight: FontWeight.bold)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 18, color: Colors.green),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => setState(() => item['requestedQty'] = qty + 1),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                    onPressed: () => setState(() => _items.removeAt(idx)),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildItemsCardList() {
    return Column(
      children: List.generate(_items.length, (idx) {
        final item = _items[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFF800020).withValues(alpha: 0.1),
                  child: Text('${idx + 1}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF800020), fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['name'] ?? '', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.red),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: SafeCast.toInt(item['requestedQty']) > 1
                                ? () => setState(() => item['requestedQty'] = SafeCast.toInt(item['requestedQty']) - 1)
                                : null,
                          ),
                          const SizedBox(width: 6),
                          Text('الكمية: ${item['requestedQty']} ${item['unit'] ?? 'وحدة'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Color(0xFF800020), fontWeight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, size: 18, color: Colors.green),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => setState(() => item['requestedQty'] = SafeCast.toInt(item['requestedQty']) + 1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  onPressed: () => setState(() => _items.removeAt(idx)),
                  tooltip: 'حذف',
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildKpiCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 900;
            final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
            final horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
            final headerFontSize = isDesktop ? 18.0 : (isTablet ? 16.0 : 15.0);
            final cardPadding = isDesktop ? 28.0 : (isTablet ? 24.0 : 20.0);
            final itemsCount = _items.length;
            final totalQty = _items.fold<int>(0, (sum, item) => sum + SafeCast.toInt(item['requestedQty']));

            return Column(
              children: [
                // Top Bar Header
                Container(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 14),
                  color: Colors.white,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.arrow_forward), onPressed: widget.onBack),
                          const SizedBox(width: 8),
                          const ErpBreadcrumb(items: ['المخزن الرئيسي', 'طلبات الشراء', 'طلب شراء جديد للمخزن الرئيسي']),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: _submitRequisition,
                        icon: const Icon(Icons.send, size: 16),
                        label: Text('إرسال للمدير والمحاسب', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 13 : 12, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F6224),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 14, vertical: isDesktop ? 10 : 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // KPI Cards Row
                        if (isDesktop) ...[
                          Row(
                            children: [
                              Expanded(child: _buildKpiCard('عدد الأصناف', '$itemsCount', Icons.inventory_2_outlined, Colors.teal)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildKpiCard('إجمالي الكمية', '$totalQty وحدة', Icons.format_list_numbered, Colors.indigo)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildKpiCard('حالة الطلب', 'جديد', Icons.description_outlined, Colors.blue)),
                            ],
                          ),
                        ] else ...[
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildKpiCard('عدد الأصناف', '$itemsCount', Icons.inventory_2_outlined, Colors.teal),
                              _buildKpiCard('إجمالي الكمية', '$totalQty وحدة', Icons.format_list_numbered, Colors.indigo),
                              _buildKpiCard('حالة الطلب', 'جديد', Icons.description_outlined, Colors.blue),
                            ],
                          ),
                        ],
                        const SizedBox(height: 20),

                        // Main Card
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFEEEEEE)),
                          ),
                          padding: EdgeInsets.all(cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'طلب طلبية شراء جديدة للمخزن الرئيسي عند انتهاء/نقص العلاج',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: headerFontSize,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF800020),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'سيتم توجيه هذا الطلب للإدارة العامة لتحديد الموردين والأسعار والتحويل للمحاسبة للشراء.',
                                style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                              ),
                              const SizedBox(height: 24),

                              TextField(
                                controller: _notesCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'ملاحظات وتفاصيل الاحتياج بالمخزن الرئيسي',
                                  hintText: 'أدخل أي ملاحظات تود توجيهها للمدير العام والمحاسب...',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 28),

                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  Text('قائمة الأدوية المطلوبة:', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 15 : 14, fontWeight: FontWeight.bold)),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: _fillLowStockFromWarehouse,
                                        icon: const Icon(Icons.auto_fix_high, size: 16),
                                        label: const Text('إدراج نواقص الحد الأدنى', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: _addItem,
                                        icon: const Icon(Icons.add, size: 16),
                                        label: const Text('إضافة دواء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800020), foregroundColor: Colors.white),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Responsive Items Display
                              if (isDesktop) _buildItemsTable() else _buildItemsCardList(),

                              if (_items.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(32),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey.shade400),
                                        const SizedBox(height: 12),
                                        Text('لا توجد أدوية مضافة بعد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray)),
                                        const SizedBox(height: 4),
                                        Text('اضغط على "إضافة دواء" لبدء إنشاء الطلب', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                                      ],
                                    ),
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
            );
          },
        ),
      ),
    );
  }
}