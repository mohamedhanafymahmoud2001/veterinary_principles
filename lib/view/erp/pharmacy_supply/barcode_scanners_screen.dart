import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/barcode_scanner_widgets.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

/// شاشة تعريف وإدارة أجهزة قارئ الباركود (الصيدلية البيطرية والمخزن الرئيسي) وسجل القراءات
class BarcodeScannersScreen extends StatefulWidget {
  const BarcodeScannersScreen({super.key});

  @override
  State<BarcodeScannersScreen> createState() => _BarcodeScannersScreenState();
}

class _BarcodeScannersScreenState extends State<BarcodeScannersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _testScanCtrl = TextEditingController();
  String _searchQuery = '';
  String _deptFilter = 'all';
  Map<String, dynamic>? _testScanResult;
  String? _testScanError;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _testScanCtrl.dispose();
    super.dispose();
  }

  String _deptLabel(String dept) {
    if (dept == 'pharmacy') return 'الصيدلية البيطرية (صرف ومبيعات)';
    if (dept == 'warehouse') return 'المخزن الرئيسي (استلام الموردين)';
    return 'المختبر البيطري';
  }

  void _runTestScan(String raw, VeterinaryProvider vetProv) {
    final code = vetProv.cleanScannedCode(raw, department: _deptFilter == 'all' ? 'pharmacy' : _deptFilter);
    if (code.isEmpty) return;
    final found = vetProv.findMedicineByBarcode(code);
    vetProv.logBarcodeEvent(
      barcode: code,
      itemName: found != null ? found['name'].toString() : 'باركود غير مسجل',
      action: 'اختبار جهاز',
      qty: 1,
      referenceId: 'TEST-PAD',
      status: found != null ? 'تعرف بنجاح' : 'غير مسجل بالدليل',
    );
    setState(() {
      if (found != null) {
        _testScanResult = found;
        _testScanError = null;
      } else {
        _testScanResult = null;
        _testScanError = 'لم يتم العثور على صنف مسجل بالباركود ($code). يمكنك إدراجه عند الاستلام من المورد أو في دليل الأدوية.';
      }
    });
    _testScanCtrl.clear();
  }

  void _showScannerFormDialog(BuildContext context, {Map<String, dynamic>? existing}) {
    final vetProv = context.read<VeterinaryProvider>();
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: (existing?['name'] ?? '').toString());
    final portCtrl = TextEditingController(text: (existing?['portOrAddress'] ?? 'USB-HID-01').toString());
    final prefixCtrl = TextEditingController(text: (existing?['prefix'] ?? '').toString());
    final suffixCtrl = TextEditingController(text: (existing?['suffix'] ?? 'Enter').toString());
    String selectedDept = (existing?['department'] ?? 'pharmacy').toString();
    if (!const ['pharmacy', 'warehouse', 'lab'].contains(selectedDept)) {
      selectedDept = 'pharmacy';
    }
    String selectedConn = (existing?['connectionType'] ?? 'USB HID (لوحة مفاتيح)').toString();
    bool isDefault = existing?['isDefault'] == true;
    bool requireScanOnDispense = existing?['requireScanOnDispense'] == true;
    bool autoAddOnScan = existing?['autoAddOnScan'] ?? true;
    final formKey = GlobalKey<FormState>();

    final connOptions = [
      'USB HID (لوحة مفاتيح)',
      'Bluetooth / USB HID',
      'COM Serial Port',
      'TCP / Network Scanner',
    ];
    if (!connOptions.contains(selectedConn)) connOptions.add(selectedConn);

    showDialog(
      context: context,
      builder: (dlgCtx) => ErpManagedControllers(
        controllers: [nameCtrl, portCtrl, prefixCtrl, suffixCtrl],
        child: StatefulBuilder(
          builder: (ctx, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 480,
                maxHeight: MediaQuery.of(ctx).size.height * 0.88,
              ),
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              isEdit ? 'تعديل إعدادات جهاز الباركود' : 'تعريف جهاز قارئ باركود جديد',
                              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: AppColors.textDark),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(dlgCtx),
                            icon: const Icon(Icons.close, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ErpDialogField(
                        controller: nameCtrl,
                        hint: 'اسم الجهاز (مثل: Zebra DS2208 / Honeywell 1950)',
                        validator: (v) => (v ?? '').trim().isEmpty ? 'الرجاء إدخال اسم الجهاز' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedDept,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'القسم المرتبط بالجهاز',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'pharmacy', child: Text('الصيدلية البيطرية (صرف ومبيعات)')),
                          DropdownMenuItem(value: 'warehouse', child: Text('المخزن الرئيسي (استلام الموردين)')),
                          DropdownMenuItem(value: 'lab', child: Text('المختبر البيطري')),
                        ],
                        onChanged: (v) => setS(() => selectedDept = v ?? 'pharmacy'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedConn,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'بروتوكول التوصيل',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        items: connOptions
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setS(() => selectedConn = v ?? connOptions.first),
                      ),
                      const SizedBox(height: 12),
                      ErpDialogField(
                        controller: portCtrl,
                        hint: 'المنفذ / العنوان (USB-HID-01 أو COM3 أو IP)',
                        textDirection: TextDirection.ltr,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ErpDialogField(
                              controller: prefixCtrl,
                              hint: 'بادئة (Prefix) اختياري',
                              textDirection: TextDirection.ltr,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ErpDialogField(
                              controller: suffixCtrl,
                              hint: 'لاحقة (Enter)',
                              textDirection: TextDirection.ltr,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('تعيين كجهاز افتراضي لهذا القسم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                        value: isDefault,
                        activeColor: AppColors.primary,
                        onChanged: (v) => setS(() => isDefault = v),
                      ),
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('إضافة تلقائية للكمية فور المسح', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                        value: autoAddOnScan,
                        activeColor: AppColors.primary,
                        onChanged: (v) => setS(() => autoAddOnScan = v),
                      ),
                      if (selectedDept == 'pharmacy')
                        SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('إلزام التحقق بالباركود قبل صرف طلبات الصيدلية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                          value: requireScanOnDispense,
                          activeColor: AppColors.primary,
                          onChanged: (v) => setS(() => requireScanOnDispense = v),
                        ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: ElevatedButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            if (isEdit) {
                              vetProv.updateBarcodeScanner(
                                existing['id'].toString(),
                                name: nameCtrl.text,
                                department: selectedDept,
                                connectionType: selectedConn,
                                portOrAddress: portCtrl.text,
                                prefix: prefixCtrl.text,
                                suffix: suffixCtrl.text,
                                requireScanOnDispense: requireScanOnDispense,
                                autoAddOnScan: autoAddOnScan,
                              );
                              if (isDefault) {
                                vetProv.setDefaultScanner(existing['id'].toString());
                              }
                            } else {
                              vetProv.addBarcodeScanner(
                                name: nameCtrl.text,
                                department: selectedDept,
                                connectionType: selectedConn,
                                portOrAddress: portCtrl.text,
                                prefix: prefixCtrl.text,
                                suffix: suffixCtrl.text,
                                isDefault: isDefault,
                                requireScanOnDispense: requireScanOnDispense,
                                autoAddOnScan: autoAddOnScan,
                              );
                            }
                            Navigator.pop(dlgCtx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit
                                      ? 'تم حفظ تعديلات جهاز الباركود بنجاح'
                                      : 'تم تعريف وربط جهاز الباركود بالنظام بنجاح',
                                ),
                                backgroundColor: const Color(0xFF0F6224),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(isEdit ? 'حفظ التعديلات' : 'تعريف وربط الجهاز بالنظام', style: const TextStyle(fontFamily: 'TajawalB')),
                        ),
                      ),
                    ],
                  ),
                ),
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
    final vetProv = context.watch<VeterinaryProvider>();
    final scanners = vetProv.barcodeScanners.where((s) {
      final matchesDept = _deptFilter == 'all' || s['department'] == _deptFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          (s['name'] ?? '').toString().toLowerCase().contains(q) ||
          (s['portOrAddress'] ?? '').toString().toLowerCase().contains(q) ||
          (s['id'] ?? '').toString().toLowerCase().contains(q);
      return matchesDept && matchesQuery;
    }).toList();

    final logs = vetProv.barcodeScanLogs;
    final connectedCount = vetProv.barcodeScanners.where((s) => s['status'] == 'متصل وجاهز').length;
    final totalScans = vetProv.barcodeScanners.fold<int>(0, (sum, s) => sum + ((s['totalScans'] as num?)?.toInt() ?? 0));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['الصيدلية والمخزن', 'أجهزة قارئ الباركود'],
            addButtonLabel: 'تعريف جهاز ماسح',
            searchController: _searchCtrl,
            searchQuery: _searchQuery,
            onSearchChanged: (v) => setState(() => _searchQuery = v),
            onSearchCleared: () {
              _searchCtrl.clear();
              setState(() => _searchQuery = '');
            },
            onAdd: () => _showScannerFormDialog(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Cards
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _kpiBox('الأجهزة المعرفة', '${vetProv.barcodeScanners.length}', Icons.qr_code_scanner_rounded, AppColors.primary),
                      _kpiBox('الأجهزة المتصلة', '$connectedCount', Icons.usb_rounded, const Color(0xFF15803D)),
                      _kpiBox('إجمالي المسحات', '$totalScans', Icons.bar_chart_rounded, const Color(0xFF1D4ED8)),
                      _kpiBox('سجل العمليات', '${logs.length}', Icons.history_rounded, const Color(0xFFB45309)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Department Filter Chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _deptChip('all', 'كل الأقسام'),
                      _deptChip('pharmacy', 'الصيدلية البيطرية'),
                      _deptChip('warehouse', 'المخزن الرئيسي'),
                      _deptChip('lab', 'المختبر البيطري'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Scanners List
                  const Text('أجهزة الماسح الضوئي المرتبطة بالنظام :', style: TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AppColors.textDark)),
                  const SizedBox(height: 10),
                  if (scanners.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('لا توجد أجهزة مطابقة للبحث', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 900 ? 2 : 1;
                        if (cols == 1) {
                          return Column(
                            children: scanners
                                .map((s) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: _buildScannerCard(s, vetProv),
                                    ))
                                .toList(),
                          );
                        }
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: scanners
                              .map((s) => SizedBox(
                                    width: (constraints.maxWidth - 12) / 2,
                                    child: _buildScannerCard(s, vetProv),
                                  ))
                              .toList(),
                        );
                      },
                    ),

                  const SizedBox(height: 20),

                  // Live Hardware Scanner Test Pad
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'اختبار القراءة المباشرة للماسح المتصل (HID Keyboard Wedge Test) :',
                          style: TextStyle(fontFamily: 'TajawalB', fontSize: 13.5, color: AppColors.primary),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'ضع المؤشر في الحقل أدناه ثم امسح أي علبة دواء بالماسح الفعلي للتحقق من فك تشفير الباركود وتطابقه مع الدليل والمخزون.',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                        ),
                        const SizedBox(height: 10),
                        BarcodeScanBar(
                          department: _deptFilter == 'all' ? 'pharmacy' : _deptFilter,
                          hintText: 'امسح الباركود الآن بجهاز الماسح...',
                          onScanned: (code) => _runTestScan(code, vetProv),
                        ),
                        if (_testScanResult != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF86EFAC)),
                            ),
                            child: Wrap(
                              spacing: 14,
                              runSpacing: 6,
                              children: [
                                Text('الدواء: ${_testScanResult!['name']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                Text('الباركود: ${_testScanResult!['barcode']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                Text('المادة الفعالة: ${_testScanResult!['activeIngredients']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                Text('رصيد الصيدلية: ${_testScanResult!['pharmacyQty']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF15803D))),
                                Text('رصيد المخزن الرئيسي: ${_testScanResult!['warehouseQty']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF1D4ED8))),
                                Text('سعر البيع: ${_testScanResult!['sellingPrice']} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                        if (_testScanError != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFFCA5A5)),
                            ),
                            child: Text(_testScanError!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFFB91C1C))),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Recent Scan Logs
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('سجل حركات مسح الباركود (استلام موردين / تحويل / صرف صيدلية) :', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13.5, color: AppColors.textDark)),
                        const SizedBox(height: 10),
                        if (logs.isEmpty)
                          const Text('لا توجد حركات مسح مسجلة بعد', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray))
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: logs.take(25).length,
                            separatorBuilder: (_, __) => const Divider(height: 10),
                            itemBuilder: (_, idx) {
                              final lg = logs[idx];
                              return Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 10,
                                runSpacing: 4,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      BarcodeBadgeWidget(barcode: (lg['barcode'] ?? '').toString(), compact: true),
                                      const SizedBox(width: 8),
                                      Text((lg['itemName'] ?? '-').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                    ],
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                                        child: Text('${lg['action']} (×${lg['qty']})', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5)),
                                      ),
                                      Text((lg['scannerName'] ?? '-').toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: (lg['status'] ?? '').toString().contains('غير') ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          (lg['status'] ?? '-').toString(),
                                          style: TextStyle(
                                            fontFamily: 'TajawalB',
                                            fontSize: 10,
                                            color: (lg['status'] ?? '').toString().contains('غير') ? const Color(0xFFB91C1C) : const Color(0xFF166534),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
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
    );
  }

  Widget _kpiBox(String label, String value, IconData icon, Color color) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: color)),
                Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _deptChip(String value, String label) {
    final selected = _deptFilter == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: selected ? Colors.white : AppColors.textDark)),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      onSelected: (_) => setState(() => _deptFilter = value),
    );
  }

  Widget _buildScannerCard(Map<String, dynamic> s, VeterinaryProvider vetProv) {
    final isConnected = s['status'] == 'متصل وجاهز';
    final isDefault = s['isDefault'] == true;
    final id = s['id'].toString();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isConnected ? const Color(0xFF86EFAC) : Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: (isConnected ? const Color(0xFF15803D) : Colors.grey).withValues(alpha: 0.12),
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 18,
                  color: isConnected ? const Color(0xFF15803D) : Colors.grey,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((s['name'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                    Text(_deptLabel((s['department'] ?? 'pharmacy').toString()), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                  ],
                ),
              ),
              Switch(
                value: isConnected,
                activeColor: const Color(0xFF15803D),
                onChanged: (_) => vetProv.toggleScannerConnection(id),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _tagPill(isConnected ? 'متصل وجاهز' : 'غير متصل', isConnected ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2), isConnected ? const Color(0xFF166534) : const Color(0xFFB91C1C)),
              if (isDefault) _tagPill('الافتراضي للقسم', const Color(0xFFFEF3C7), const Color(0xFF92400E)),
              _tagPill('${s['connectionType']} (${s['portOrAddress']})', const Color(0xFFF1F5F9), AppColors.textDark),
              _tagPill('المسحات: ${s['totalScans'] ?? 0}', const Color(0xFFE0F2FE), const Color(0xFF0369A1)),
            ],
          ),
          if ((s['lastScannedCode'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('آخر قراءة:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                const SizedBox(width: 6),
                BarcodeBadgeWidget(barcode: s['lastScannedCode'].toString(), compact: true),
              ],
            ),
          ],
          const Divider(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (!isDefault)
                OutlinedButton.icon(
                  onPressed: () => vetProv.setDefaultScanner(id),
                  icon: const Icon(Icons.star_outline, size: 15),
                  label: const Text('تعيين افتراضي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                ),
              OutlinedButton.icon(
                onPressed: () => _showScannerFormDialog(context, existing: s),
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: const Text('تعديل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
              ),
              OutlinedButton.icon(
                onPressed: () => vetProv.deleteBarcodeScanner(id),
                icon: const Icon(Icons.delete_outline, size: 15, color: Colors.red),
                label: const Text('حذف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tagPill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: fg)),
    );
  }
}
