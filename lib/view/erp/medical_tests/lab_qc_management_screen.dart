import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/lab_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class LabQCManagementScreen extends StatefulWidget {
  const LabQCManagementScreen({super.key});

  @override
  State<LabQCManagementScreen> createState() => _LabQCManagementScreenState();
}

class _LabQCManagementScreenState extends State<LabQCManagementScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all'; // all, violations, warnings
  String? _selectedDeviceId;
  bool _showMaterialsTab = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showQCMaterialDialog(BuildContext context, LabProvider provider, {QCMaterial? existing}) {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final lotCtrl = TextEditingController(text: existing?.lotNumber ?? '');
    final analyteCtrl = TextEditingController(text: existing?.analyte ?? '');
    final meanCtrl = TextEditingController(text: existing != null ? '${existing.targetMean}' : '10.0');
    final sdCtrl = TextEditingController(text: existing != null ? '${existing.targetSD}' : '1.0');
    final manufacturerCtrl = TextEditingController(text: existing?.manufacturer ?? '');
    final expiryCtrl = TextEditingController(
      text: (existing?.expiryDate ?? DateTime.now().add(const Duration(days: 180))).toIso8601String().split('T').first,
    );
    final openedCtrl = TextEditingController(
      text: (existing?.openedDate ?? DateTime.now()).toIso8601String().split('T').first,
    );
    final formKey = GlobalKey<FormState>();

    QCMaterialType selectedType = existing?.type ?? QCMaterialType.control;
    String selectedLevel = ['Level 1', 'Level 2', 'Level 3'].contains(existing?.level) ? existing!.level : 'Level 1';

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [
          nameCtrl,
          lotCtrl,
          analyteCtrl,
          meanCtrl,
          sdCtrl,
          manufacturerCtrl,
          expiryCtrl,
          openedCtrl,
        ],
        child: StatefulBuilder(
          builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 560,
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              padding: const EdgeInsets.all(24),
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
                        Text(
                          isEdit ? 'تعديل مادة ضبط الجودة' : 'إضافة مادة ضبط جودة جديدة',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, size: 20, color: AppColors.textGray)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ErpDialogField(
                      controller: nameCtrl,
                      hint: 'اسم المادة * (مثال: Bio-Rad Liquichek Level 1)',
                      validator: (v) => (v ?? '').trim().isEmpty ? 'الاسم مطلوب' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: ErpDialogField(
                          controller: lotCtrl,
                          hint: 'رقم اللوت *',
                          validator: (v) => (v ?? '').trim().isEmpty ? 'رقم اللوت مطلوب' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ErpDialogField(
                          controller: analyteCtrl,
                          hint: 'كود الاختبار * (مثل: ALT, WBC)',
                          validator: (v) => (v ?? '').trim().isEmpty ? 'كود الاختبار مطلوب' : null,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: DropdownButtonFormField<QCMaterialType>(
                          initialValue: selectedType,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'النوع', border: OutlineInputBorder()),
                          items: QCMaterialType.values.map((e) => DropdownMenuItem(value: e, child: Text(e.nameAr, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (v) => setS(() => selectedType = v!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedLevel,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'المستوى', border: OutlineInputBorder()),
                          items: ['Level 1', 'Level 2', 'Level 3'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (v) => setS(() => selectedLevel = v!),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: ErpDialogField(
                          controller: meanCtrl,
                          hint: 'المتوسط المستهدف (Target Mean) *',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) {
                            final val = double.tryParse((v ?? '').trim());
                            if (val == null || !val.isFinite) return 'أدخل رقماً صحيحاً';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ErpDialogField(
                          controller: sdCtrl,
                          hint: 'الانحراف المعياري (Target SD > 0) *',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) {
                            final val = double.tryParse((v ?? '').trim());
                            if (val == null || !val.isFinite || val <= 0) return 'يجب أن يكون > 0';
                            return null;
                          },
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    ErpDialogField(controller: manufacturerCtrl, hint: 'الشركة المصنعة'),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: ErpDialogField(
                          controller: expiryCtrl,
                          hint: 'تاريخ الانتهاء (YYYY-MM-DD) *',
                          validator: (v) => DateTime.tryParse((v ?? '').trim()) == null ? 'تاريخ غير صالح' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ErpDialogField(
                          controller: openedCtrl,
                          hint: 'تاريخ الفتح (YYYY-MM-DD) *',
                          validator: (v) => DateTime.tryParse((v ?? '').trim()) == null ? 'تاريخ غير صالح' : null,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 24),
                    Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) return;
                          final material = QCMaterial(
                            id: existing?.id ?? UniqueIdGenerator.next('QC-MAT'),
                            name: nameCtrl.text.trim(),
                            lotNumber: lotCtrl.text.trim(),
                            type: selectedType,
                            analyte: analyteCtrl.text.trim().toUpperCase(),
                            targetMean: double.parse(normalizeAsciiDigits(meanCtrl.text)),
                            targetSD: double.parse(normalizeAsciiDigits(sdCtrl.text)),
                            expiryDate: DateTime.tryParse(expiryCtrl.text.trim()) ?? DateTime.now().add(const Duration(days: 180)),
                            openedDate: DateTime.tryParse(openedCtrl.text.trim()) ?? DateTime.now(),
                            manufacturer: manufacturerCtrl.text.trim().isEmpty
                                ? 'غير محدد'
                                : manufacturerCtrl.text.trim(),
                            level: selectedLevel,
                          );
                          if (isEdit) {
                            provider.updateQCMaterial(material);
                          } else {
                            provider.addQCMaterial(material);
                          }
                          Navigator.pop(context);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(isEdit ? 'تم تحديث مادة ضبط الجودة بنجاح' : 'تمت إضافة مادة ضبط الجودة بنجاح'),
                              backgroundColor: const Color(0xFF0F6224),
                            ),
                          );
                        },
                        icon: const Icon(Icons.save, color: Colors.white, size: 18),
                        label: Text(isEdit ? 'حفظ التعديلات' : 'حفظ', style: const TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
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

  void _showRecordQCResultDialog(BuildContext context, LabProvider provider, String? initialDeviceId) {
    final devices = provider.devices;
    final materials = provider.qcMaterials;
    if (devices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد أجهزة مسجلة لتسجيل QC لها'), backgroundColor: Colors.red),
      );
      return;
    }
    if (materials.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف مادة ضبط جودة أولاً قبل تسجيل النتائج'), backgroundColor: Colors.red),
      );
      return;
    }

    String selectedDeviceId = initialDeviceId != null && devices.any((d) => d.id == initialDeviceId)
        ? initialDeviceId
        : devices.first.id;
    String selectedMaterialId = materials.any((m) => m.id.contains(selectedDeviceId))
        ? materials.firstWhere((m) => m.id.contains(selectedDeviceId)).id
        : materials.first.id;
    final valueCtrl = TextEditingController();
    final commentCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [valueCtrl, commentCtrl],
        child: StatefulBuilder(
          builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              padding: const EdgeInsets.all(22),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('تسجيل نتيجة ضبط جودة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedDeviceId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'الجهاز',
                        border: OutlineInputBorder(),
                      ),
                      items: devices
                          .map((d) => DropdownMenuItem(value: d.id, child: Text(d.name, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setS(() => selectedDeviceId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedMaterialId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'مادة الضبط (QC Material)',
                        border: OutlineInputBorder(),
                      ),
                      items: materials
                          .map((m) => DropdownMenuItem(
                                value: m.id,
                                child: Text(
                                  '${m.name} (${m.analyte}: ${m.targetMean}±${m.targetSD})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setS(() => selectedMaterialId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    ErpDialogField(
                      controller: valueCtrl,
                      hint: 'القيمة المقاسة *',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        final val = double.tryParse(normalizeAsciiDigits(v ?? ''));
                        if (val == null || !val.isFinite) return 'أدخل قيمة رقمية صحيحة';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    ErpDialogField(controller: commentCtrl, hint: 'ملاحظات (اختياري)'),
                    const SizedBox(height: 24),
                    Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) return;
                          final result = QCResult(
                            id: UniqueIdGenerator.next('QC'),
                            qcMaterialId: selectedMaterialId,
                            deviceId: selectedDeviceId,
                            runDateTime: DateTime.now(),
                            value: double.parse(normalizeAsciiDigits(valueCtrl.text)),
                            techId: 'فني المختبر',
                            comment: commentCtrl.text.trim().isNotEmpty ? commentCtrl.text.trim() : null,
                          );
                          try {
                            provider.recordQCResult(selectedDeviceId, result);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text('تم تسجيل نتيجة QC بنجاح'),
                                backgroundColor: Color(0xFF0F6224),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(content: Text('$e'), backgroundColor: Colors.red),
                            );
                          }
                        },
                        icon: const Icon(Icons.save, color: Colors.white, size: 18),
                        label: const Text('تسجيل', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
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
    );
  }

  Future<void> _exportQCReport(List<QCResult> filteredQC, List<LabDevice> devices, List<QCMaterial> materials) async {
    try {
      final nowStr = DateTime.now().toIso8601String().split('T').first;
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'qc_westgard_report_$nowStr',
        docTitle: 'تقرير ضبط الجودة Westgard',
        bannerTitle: 'تقرير مراقبة الجودة الداخلية (Internal QC - Westgard Rules)',
        docNumber: 'QC-$nowStr',
        rightColumnPairs: [
          MapEntry('عدد النتائج', '${filteredQC.length}'),
          MapEntry('مواد الضبط', '${materials.length}'),
        ],
        leftColumnPairs: [
          MapEntry('تاريخ التقرير', nowStr),
          MapEntry('عدد الانحرافات', '${filteredQC.where((q) => q.hasViolation).length}'),
        ],
        sections: [
          OfficialDocumentSection(
            title: 'سجل قراءات QC وقواعد Westgard',
            headers: const ['النتيجة', 'الجهاز', 'مادة الضبط', 'القيمة', 'الحالة', 'القواعد'],
            rows: filteredQC.map((q) {
              final dev = devices.cast<LabDevice?>().firstWhere((d) => d?.id == q.deviceId, orElse: () => null);
              final mat = materials.cast<QCMaterial?>().firstWhere((m) => m?.id == q.qcMaterialId, orElse: () => null);
              return [
                q.id,
                dev?.name ?? q.deviceId,
                mat != null ? '${mat.name} (${mat.lotNumber})' : q.qcMaterialId,
                q.value.toStringAsFixed(2),
                q.isAccepted ? 'مقبول' : 'مرفوض',
                q.violatedRules.isEmpty ? '-' : q.violatedRules.map((r) => r.code).join(', '),
              ];
            }).toList(),
          ),
        ],
        directorLabel: 'مدير جودة المختبر',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تصدير تقرير QC بنجاح: $path'), backgroundColor: const Color(0xFF0F6224)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير التقرير: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final devices = labProv.devices;
    final materials = labProv.qcMaterials;
    final kpis = labProv.kpis;

    // Collect all QC results across devices
    final allQCResults = <QCResult>[];
    for (var dev in devices) {
      allQCResults.addAll(labProv.getQCResults(dev.id));
    }

    // Filter QC results
    var filteredQC = allQCResults.where((qc) {
      final mat = materials.cast<QCMaterial?>().firstWhere((m) => m?.id == qc.qcMaterialId, orElse: () => null);
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final rulesStr = qc.violatedRules.map((r) => r.code.toLowerCase()).join(' ');
        final matStr = '${mat?.name ?? ''} ${mat?.lotNumber ?? ''} ${mat?.analyte ?? ''}'.toLowerCase();
        if (!qc.id.toLowerCase().contains(query) &&
            !qc.deviceId.toLowerCase().contains(query) &&
            !(qc.techId?.toLowerCase().contains(query) ?? false) &&
            !matStr.contains(query) &&
            !rulesStr.contains(query) &&
            !(qc.comment?.toLowerCase().contains(query) ?? false)) {
          return false;
        }
      }
      if (_selectedDeviceId != null && qc.deviceId != _selectedDeviceId) return false;
      if (_selectedFilter == 'violations' && !qc.hasViolation) return false;
      if (_selectedFilter == 'warnings' && !qc.hasWarning) return false;
      return true;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            LayoutBuilder(
              builder: (context, constraints) {
                final titleBlock = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.verified_rounded, color: AppColors.primary, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'إدارة ضبط الجودة (QC Management)',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text('قواعد Westgard، مواد الضبط، تسجيل النتائج، ومتابعة الانحرافات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray)),
                  ],
                );
                final addBtn = Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _exportQCReport(filteredQC, devices, materials),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 17, color: AppColors.primary),
                      label: const Text('تصدير تقرير QC', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary, fontSize: 12.5)),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade700, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      onPressed: () => _showRecordQCResultDialog(context, labProv, _selectedDeviceId),
                      icon: const Icon(Icons.add_chart, color: Colors.white, size: 18),
                      label: const Text('تسجيل نتيجة QC', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 13)),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      onPressed: () => _showQCMaterialDialog(context, labProv),
                      icon: const Icon(Icons.add_circle_outline, color: Colors.white, size: 18),
                      label: const Text('مادة ضبط جديدة', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 13)),
                    ),
                  ],
                );
                if (constraints.maxWidth < 760) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleBlock,
                      const SizedBox(height: 12),
                      addBtn,
                    ],
                  );
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: titleBlock),
                    const SizedBox(width: 16),
                    addBtn,
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            // KPI Cards Row
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = constraints.maxWidth < 500
                    ? (constraints.maxWidth - 12) / 2
                    : 190.0;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildKPICard('إجمالي نتائج QC', allQCResults.length.toString(), Icons.science_outlined, Colors.blue, width: cardWidth),
                    _buildKPICard('انحرافات Westgard', kpis.qcViolations.toString(), Icons.warning_amber_rounded, kpis.qcViolations > 0 ? Colors.red : Colors.green, width: cardWidth),
                    _buildKPICard('مواد الضبط المسجلة', materials.length.toString(), Icons.inventory_2_outlined, AppColors.primary, width: cardWidth),
                    _buildKPICard('الأجهزة المتصلة', '${devices.where((d) => d.status == DeviceStatus.connected).length}/${devices.length}', Icons.wifi, Colors.green, width: cardWidth),
                  ],
                );
              },
            ),

            const SizedBox(height: 16),

            // View toggle: Results vs QC Materials
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: Text('نتائج الفحص والانحرافات (${filteredQC.length})', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  selected: !_showMaterialsTab,
                  onSelected: (_) => setState(() => _showMaterialsTab = false),
                ),
                ChoiceChip(
                  label: Text('مواد ضبط الجودة (${materials.length})', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  selected: _showMaterialsTab,
                  onSelected: (_) => setState(() => _showMaterialsTab = true),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_showMaterialsTab)
              _buildMaterialsTable(context, labProv, materials)
            else ...[
            // Device Tabs / Filter
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v.trim()),
                    decoration: InputDecoration(
                      hintText: 'بحث برقم النتيجة، مادة الضبط، اللوت، الفني، أو قاعدة Westgard...',
                      hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5),
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('فلترة حسب الجهاز:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('الكل', style: TextStyle(fontFamily: 'TajawalR')),
                        selected: _selectedDeviceId == null,
                        onSelected: (_) => setState(() => _selectedDeviceId = null),
                      ),
                      ...devices.map((dev) => FilterChip(
                        label: Text(dev.name, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                        selected: _selectedDeviceId == dev.id,
                        onSelected: (sel) => setState(() => _selectedDeviceId = (_selectedDeviceId == dev.id && !sel) ? null : (_selectedDeviceId == dev.id ? null : dev.id)),
                        avatar: CircleAvatar(radius: 10, backgroundColor: dev.status == DeviceStatus.connected ? Colors.green : Colors.grey, child: const Icon(Icons.circle, size: 10, color: Colors.white)),
                      )),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(label: const Text('الكل', style: TextStyle(fontFamily: 'TajawalR')), selected: _selectedFilter == 'all', onSelected: (_) => setState(() => _selectedFilter = 'all')),
                      FilterChip(label: const Text('انحرافات الرفض فقط', style: TextStyle(fontFamily: 'TajawalR')), selected: _selectedFilter == 'violations', onSelected: (_) => setState(() => _selectedFilter = 'violations')),
                      FilterChip(label: const Text('تحذيرات 1:2s', style: TextStyle(fontFamily: 'TajawalR')), selected: _selectedFilter == 'warnings', onSelected: (_) => setState(() => _selectedFilter = 'warnings')),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Westgard Rules Reference Card
            Container(
              decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('قواعد Westgard المطبقة:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: QCRule.values.map((rule) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE0E0E0))),
                      child: Text('${rule.code}: ${rule.description}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    )).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // QC Results Table
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 920,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: const BoxDecoration(color: Color(0xFFF8F9FA), borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)), border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0)))),
                        child: const Row(
                          children: [
                            Expanded(flex: 2, child: Text('رقم النتيجة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 2, child: Text('الجهاز', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 2, child: Text('المادة / اللوت', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('القيمة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 2, child: Text('قواعد مخترقة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 2, child: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                          ],
                        ),
                      ),
                      // Table Rows
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredQC.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF0F0F0)),
                        itemBuilder: (context, index) {
                          final qc = filteredQC[index];
                          final device = devices.firstWhere((d) => d.id == qc.deviceId, orElse: () => LabDevice(id: '', name: 'غير معروف', type: LabDeviceType.cpc, protocol: ConnectionProtocol.hl7, address: '', supportedParameters: []));
                          final mat = materials.cast<QCMaterial?>().firstWhere((m) => m?.id == qc.qcMaterialId, orElse: () => null);
                          final matLabel = mat != null ? '${mat.name} (${mat.lotNumber})' : qc.qcMaterialId;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            color: qc.hasViolation ? Colors.red.shade50 : (qc.hasWarning ? Colors.amber.shade50 : (index.isEven ? Colors.transparent : const Color(0xFFF8F9FA))),
                            child: Row(
                              children: [
                                Expanded(flex: 2, child: Text(qc.id, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark))),
                                Expanded(flex: 2, child: Text(device.name, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                Expanded(flex: 2, child: Text(matLabel, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                Expanded(flex: 1, child: Text('${qc.runDateTime.day}/${qc.runDateTime.month} ${qc.runDateTime.hour}:${qc.runDateTime.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                                Expanded(flex: 1, child: Text(qc.value.toStringAsFixed(2), style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: qc.hasViolation ? Colors.red : AppColors.textDark, fontWeight: FontWeight.bold))),
                                Expanded(flex: 1, child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: qc.isAccepted ? Colors.green.shade50 : Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: qc.isAccepted ? Colors.green.shade200 : Colors.red.shade200)),
                                  child: Center(child: Text(qc.isAccepted ? 'مقبول' : 'مرفوض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: qc.isAccepted ? Colors.green.shade800 : Colors.red.shade800, fontWeight: FontWeight.bold))),
                                )),
                                Expanded(flex: 2, child: qc.violatedRules.isEmpty ? const Text('—', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green)) : Wrap(
                                  spacing: 4,
                                  children: qc.violatedRules.map((r) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: r == QCRule.rule1_2s ? Colors.amber.shade50 : Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: r == QCRule.rule1_2s ? Colors.amber.shade300 : Colors.red.shade200),
                                    ),
                                    child: Text(
                                      r.code,
                                      style: TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 9,
                                        color: r == QCRule.rule1_2s ? Colors.amber.shade900 : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )).toList(),
                                )),
                                Expanded(
                                  flex: 2,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'عرض / إجراء تصحيحي',
                                        icon: const Icon(Icons.visibility, size: 17, color: AppColors.primary),
                                        onPressed: () => _showQCDetailsDialog(context, labProv, qc, matLabel),
                                      ),
                                      IconButton(
                                        tooltip: 'حذف النتيجة',
                                        icon: Icon(Icons.delete_outline, size: 17, color: Colors.red.shade400),
                                        onPressed: () => labProv.deleteQCResult(qc.deviceId, qc.id),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      if (filteredQC.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(40),
                          child: Center(
                            child: Column(children: [
                              Icon(Icons.verified_outlined, size: 48, color: AppColors.textGray.withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              Text(_searchQuery.isNotEmpty || _selectedDeviceId != null ? 'لا توجد نتائج مطابقة للفلترة' : 'لا توجد نتائج ضبط جودة مسجلة', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textGray)),
                            ]),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            ],
          ],
        ),
      ),
    );
  }

  void _showQCDetailsDialog(BuildContext context, LabProvider labProv, QCResult qc, String matLabel) {
    final commentCtrl = TextEditingController(text: qc.comment ?? '');
    bool isAccepted = qc.isAccepted;
    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [commentCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDlgState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text('تفاصيل نتيجة QC (${qc.id})', style: const TextStyle(fontFamily: 'TajawalM')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مادة الضبط: $matLabel', style: const TextStyle(fontFamily: 'TajawalM')),
                  Text('القيمة: ${qc.value}', style: const TextStyle(fontFamily: 'TajawalR')),
                  Text('التاريخ: ${qc.runDateTime}', style: const TextStyle(fontFamily: 'TajawalR')),
                  Text('الفني: ${qc.techId}', style: const TextStyle(fontFamily: 'TajawalR')),
                  if (qc.violatedRules.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text('قواعد Westgard المخترقة:', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                    ...qc.violatedRules.map((r) => Text('• ${r.code}: ${r.description}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.red))),
                  ],
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('اعتماد القراءة بعد الإجراء التصحيحي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                    value: isAccepted,
                    onChanged: (v) => setDlgState(() => isAccepted = v),
                  ),
                  TextField(
                    controller: commentCtrl,
                    decoration: const InputDecoration(labelText: 'ملاحظات الإجراء التصحيحي', border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM'))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                onPressed: () {
                  labProv.overrideQCResult(qc.deviceId, qc.id, isAccepted: isAccepted, comment: commentCtrl.text);
                  Navigator.pop(ctx);
                },
                child: const Text('حفظ الإجراء'),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildMaterialsTable(BuildContext context, LabProvider labProv, List<QCMaterial> materials) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 780),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF8F9FA)),
            columns: const [
              DataColumn(label: Text('المادة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('اللوت', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الاختبار', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('المستوى', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Mean ± SD', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الصلاحية', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
              DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold))),
            ],
            rows: materials.map((m) {
              return DataRow(
                cells: [
                  DataCell(Text(m.name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataCell(Text(m.lotNumber, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                  DataCell(Text(m.analyte, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataCell(Text(m.level, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                  DataCell(Text('${m.targetMean} ± ${m.targetSD}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataCell(Text(m.expiryDate.toIso8601String().split('T').first, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 17, color: Colors.orange),
                          onPressed: () => _showQCMaterialDialog(context, labProv, existing: m),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 17, color: Colors.red),
                          onPressed: () {
                            final ok = labProv.deleteQCMaterial(m.id);
                            if (!ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('لا يمكن حذف المادة لوجود قراءات QC مرتبطة بها'), backgroundColor: Colors.red),
                              );
                            }
                          },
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
    );
  }

  Widget _buildKPICard(String title, String value, IconData icon, Color color, {double width = 180}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, color: color, size: 20),
        ]),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 22, fontWeight: FontWeight.bold, color: color)),
      ]),
    );
  }
}