import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../erp_shared_widgets.dart';

class LabTestDefinitionsScreen extends StatefulWidget {
  const LabTestDefinitionsScreen({super.key});

  @override
  State<LabTestDefinitionsScreen> createState() => _LabTestDefinitionsScreenState();
}

class _LabTestDefinitionsScreenState extends State<LabTestDefinitionsScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  TestCategory? _selectedCategory;
  bool _showOnlyActive = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditTestDialog(BuildContext context, LabProvider provider, {LabTestDefinition? existingTest}) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (_) => _AddEditTestDefinitionDialog(
        provider: provider,
        vetProvider: context.read<VeterinaryProvider>(),
        existingTest: existingTest,
      ),
    );
  }

  Future<void> _exportCatalogPdf(List<LabTestDefinition> filtered) async {
    try {
      final nowStr = DateTime.now().toIso8601String().split('T').first;
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'lab_test_catalog_$nowStr',
        docTitle: 'دليل التحاليل البيطرية المعتمدة',
        bannerTitle: 'كتالوج التحاليل البيطرية والنطاقات المرجعية - Lab Test Definitions Catalog',
        docNumber: 'CAT-$nowStr',
        rightColumnPairs: [
          MapEntry('عدد الاختبارات', '${filtered.length}'),
          MapEntry('تاريخ الإصدار', nowStr),
        ],
        leftColumnPairs: [
          MapEntry('الفئة', _selectedCategory?.nameAr ?? 'جميع الفئات'),
          MapEntry('نشط فقط', _showOnlyActive ? 'نعم' : 'الكل'),
        ],
        sections: [
          OfficialDocumentSection(
            title: 'قائمة التحاليل المعتمدة',
            headers: const ['الكود', 'الاسم عربي', 'الاسم إنجليزي', 'الفئة', 'السعر', 'TAT', 'النطاقات'],
            rows: filtered
                .map((t) => [
                      t.code,
                      t.nameAr,
                      t.nameEn,
                      t.category.nameAr,
                      '${t.basePrice.toStringAsFixed(2)} ر.س',
                      '${t.turnaroundTimeHours} س',
                      '${t.referenceRanges.length}',
                    ])
                .toList(),
          ),
        ],
        directorLabel: 'إدارة المختبر البيطري',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تصدير كتالوج التحاليل: $path'), backgroundColor: const Color(0xFF0F6224)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير الكتالوج: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final allTests = labProv.testDefinitions;

    // Filter tests
    var filteredTests = allTests.where((test) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!test.code.toLowerCase().contains(query) &&
            !test.nameAr.toLowerCase().contains(query) &&
            !test.nameEn.toLowerCase().contains(query)) {
          return false;
        }
      }
      if (_selectedCategory != null && test.category != _selectedCategory) return false;
      if (_showOnlyActive && !test.isActive) return false;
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
                final titleCol = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.science_outlined, color: AppColors.primary, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'تعريفات التحاليل (Test Definitions)',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text('إدارة كتالوج التحاليل، النطاقات المرجعية، والأسعار', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray)),
                  ],
                );
                final addBtn = Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _exportCatalogPdf(filteredTests),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 17, color: AppColors.primary),
                      label: const Text('تصدير الكتالوج PDF', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary, fontSize: 12.5)),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      onPressed: () => _showAddEditTestDialog(context, labProv),
                      icon: const Icon(Icons.add_circle_outline, color: Colors.white, size: 18),
                      label: const Text('اختبار جديد', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 13)),
                    ),
                  ],
                );
                if (constraints.maxWidth < 620) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleCol,
                      const SizedBox(height: 12),
                      addBtn,
                    ],
                  );
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: titleCol),
                    const SizedBox(width: 16),
                    addBtn,
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            // Stats Cards
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = constraints.maxWidth < 500
                    ? (constraints.maxWidth - 12) / 2
                    : 190.0;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildStatCard('إجمالي الاختبارات', allTests.length.toString(), Icons.list_alt, Colors.blue, width: cardWidth),
                    _buildStatCard('الاختبارات النشطة', allTests.where((t) => t.isActive).length.toString(), Icons.check_circle, Colors.green, width: cardWidth),
                    _buildStatCard('الفئات', TestCategory.values.length.toString(), Icons.category, AppColors.primary, width: cardWidth),
                    _buildStatCard('الفحوصات المجمعة', allTests.where((t) => t.isPanel).length.toString(), Icons.group_work, Colors.orange, width: cardWidth),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            // Filters
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final searchField = TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'البحث بالكود أو الاسم...',
                      hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v.trim()),
                  );
                  final catDrop = SizedBox(
                    width: 170,
                    child: DropdownButton<TestCategory>(
                      value: _selectedCategory,
                      isExpanded: true,
                      hint: const Text('كل الفئات', style: TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis),
                      underline: const SizedBox(),
                      items: [const DropdownMenuItem(value: null, child: Text('كل الفئات', style: TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis)), ...TestCategory.values.map((e) => DropdownMenuItem(value: e, child: Text(e.nameAr, style: const TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis)))],
                      onChanged: (v) => setState(() => _selectedCategory = v),
                    ),
                  );
                  final activeCheck = Row(mainAxisSize: MainAxisSize.min, children: [
                    Checkbox(value: _showOnlyActive, onChanged: (v) => setState(() => _showOnlyActive = v!), activeColor: AppColors.primary),
                    const Text('النشط فقط', style: TextStyle(fontFamily: 'TajawalR')),
                  ]);

                  if (constraints.maxWidth < 680) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        searchField,
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [catDrop, activeCheck],
                        ),
                      ],
                    );
                  }
                  return Row(children: [
                    const Text('الفلترة:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark)),
                    const SizedBox(width: 16),
                    Expanded(child: searchField),
                    const SizedBox(width: 16),
                    catDrop,
                    const SizedBox(width: 16),
                    activeCheck,
                  ]);
                },
              ),
            ),

            const SizedBox(height: 16),

            // Tests Table
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 980,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: const BoxDecoration(color: Color(0xFFF8F9FA), borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)), border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0)))),
                        child: const Row(
                          children: [
                            Expanded(flex: 1, child: Text('الكود', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 2, child: Text('الاسم (AR)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 2, child: Text('الاسم (EN)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('الفئة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('نوع العينة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('TAT (ساعة)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('السعر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('النطاقات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 1, child: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                            Expanded(flex: 2, child: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark))),
                          ],
                        ),
                      ),
                      // Table Rows
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredTests.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF0F0F0)),
                        itemBuilder: (context, index) {
                          final test = filteredTests[index];
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            color: index.isEven ? Colors.transparent : const Color(0xFFF8F9FA),
                            child: Row(
                              children: [
                                Expanded(flex: 1, child: Text(test.code, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                                Expanded(flex: 2, child: Text(test.nameAr, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                Expanded(flex: 2, child: Text(test.nameEn, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                Expanded(flex: 1, child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: _getCategoryColor(test.category).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                                  child: Center(child: Text(test.category.nameAr, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: _getCategoryColor(test.category), fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                                )),
                                Expanded(flex: 1, child: Text(test.specimenType.nameAr, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), overflow: TextOverflow.ellipsis)),
                                Expanded(flex: 1, child: Text('${test.turnaroundTimeHours}h', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark))),
                                Expanded(flex: 1, child: Text('${test.basePrice.toStringAsFixed(0)} SAR', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark))),
                                Expanded(flex: 1, child: Text('${test.referenceRanges.length}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark))),
                                Expanded(flex: 1, child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: test.isActive ? Colors.green.shade50 : Colors.grey.shade100, borderRadius: BorderRadius.circular(12), border: Border.all(color: test.isActive ? Colors.green.shade200 : Colors.grey.shade300)),
                                  child: Center(child: Text(test.isActive ? 'نشط' : 'غير نشط', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: test.isActive ? Colors.green.shade800 : Colors.grey.shade700, fontWeight: FontWeight.bold))),
                                )),
                                Expanded(flex: 2, child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      padding: const EdgeInsets.all(4),
                                      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                                      icon: const Icon(Icons.visibility, size: 17, color: AppColors.primary),
                                      onPressed: () => _showTestDetails(context, test),
                                    ),
                                    IconButton(
                                      padding: const EdgeInsets.all(4),
                                      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                                      icon: const Icon(Icons.edit, size: 17, color: Colors.orange),
                                      onPressed: () => _showAddEditTestDialog(context, labProv, existingTest: test),
                                    ),
                                    IconButton(
                                      padding: const EdgeInsets.all(4),
                                      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                                      icon: const Icon(Icons.delete, size: 17, color: Colors.red),
                                      onPressed: () => _confirmDelete(context, test),
                                    ),
                                  ],
                                )),
                              ],
                            ),
                          );
                        },
                      ),
                      if (filteredTests.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(40),
                          child: Center(
                            child: Column(children: [
                              Icon(Icons.science_outlined, size: 48, color: AppColors.textGray.withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              const Text('لا توجد اختبارات مطابقة للفلترة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textGray)),
                            ]),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(TestCategory cat) {
    switch (cat) {
      case TestCategory.hematology: return Colors.blue;
      case TestCategory.biochemistry: return Colors.green;
      case TestCategory.endocrinology: return Colors.purple;
      case TestCategory.urinalysis: return Colors.amber;
      case TestCategory.immunology: return Colors.pink;
      case TestCategory.microbiology: return Colors.teal;
      case TestCategory.pathology: return Colors.indigo;
      case TestCategory.parasitology: return Colors.orange;
      case TestCategory.serology: return Colors.cyan;
      case TestCategory.molecular: return Colors.deepPurple;
    }
  }

  void _showTestDetails(BuildContext context, LabTestDefinition test) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('تفاصيل: ${test.nameAr}', style: const TextStyle(fontFamily: 'TajawalM')),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          _detailRow('الكود', test.code),
          _detailRow('الاسم EN', test.nameEn),
          _detailRow('الفئة', test.category.nameAr),
          _detailRow('نوع العينة', test.specimenType.nameAr),
          _detailRow('TAT', '${test.turnaroundTimeHours} ساعة'),
          _detailRow('السعر الأساسي', '${test.basePrice} SAR'),
          _detailRow('الإلحاح الافتراضي', test.defaultUrgency.nameAr),
          _detailRow('LOINC', test.loincCode ?? '—'),
          _detailRow('SNOMED', test.snomedCode ?? '—'),
          _detailRow('فحص مجمع', test.isPanel ? 'نعم' : 'لا'),
          _detailRow('نشط', test.isActive ? 'نعم' : 'لا'),
          _detailRow('الأجهزة المدعومة', test.supportedDevices.isEmpty ? '—' : test.supportedDevices.join(', ')),
          _detailRow('النطاقات المرجعية', '${test.referenceRanges.length} نطاق'),
          const SizedBox(height: 12),
          if (test.preparationAr != null) ...[
            const Text('تعليمات التحضير:', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
            Text(test.preparationAr!, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
            const SizedBox(height: 8),
          ],
          if (test.speciesPricing.isNotEmpty) ...[
            const Text('التسعير حسب النوع:', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
            ...test.speciesPricing.entries.map((e) => Padding(
              padding: const EdgeInsets.only(top: 4, left: 16),
              child: Text('• ${e.key}: ${e.value} SAR', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
            )),
            const SizedBox(height: 8),
          ],
          const Text('النطاقات المرجعية:', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
          ...test.referenceRanges.map((r) => Padding(
            padding: const EdgeInsets.only(top: 4, left: 16),
            child: Text('• ${r.species}: ${r.minValue}-${r.maxValue} ${r.unit}${r.criticalLow != null ? ' (Critical: ${r.criticalLow}-${r.criticalHigh})' : ''}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
          )),
          if (test.materialConsumptions.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('المحاليل والمستهلكات المستهلكة لكل تحليل:', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
            ...test.materialConsumptions.map((m) => Padding(
              padding: const EdgeInsets.only(top: 4, left: 16),
              child: Text(
                '• ${m['name'] ?? m['code']} — ${m['usesPerTest'] ?? 1} استخدام/تحليل',
                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
              ),
            )),
          ],
          if (test.isPanel && test.panelTestIds.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('اختبارات البانيل:', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
            ...test.panelTestIds.map((id) => Padding(
              padding: const EdgeInsets.only(top: 4, left: 16),
              child: Text('• $id', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
            )),
          ],
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')))],
    ));
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 100, child: Text(label, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray))),
        Expanded(child: Text(value, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark))),
      ]),
    );
  }

  void _confirmDelete(BuildContext context, LabTestDefinition test) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'TajawalM')),
      content: Text('هل تريد حذف اختبار "${test.nameAr}"؟', style: const TextStyle(fontFamily: 'TajawalR')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
        TextButton(onPressed: () {
          context.read<LabProvider>().deleteTestDefinition(test.id);
          context.read<VeterinaryProvider>().deleteMedicalTestByName(test.nameAr);
          Navigator.pop(context);
        }, child: const Text('حذف', style: TextStyle(fontFamily: 'TajawalM', color: Colors.red))),
      ],
    ));
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, {double width = 180}) {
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

class _RangeControllers {
  final TextEditingController speciesCtrl;
  final TextEditingController breedCtrl;
  final TextEditingController ageCtrl;
  final TextEditingController genderCtrl;
  final TextEditingController minCtrl;
  final TextEditingController maxCtrl;
  final TextEditingController unitCtrl;
  final TextEditingController criticalLowCtrl;
  final TextEditingController criticalHighCtrl;

  _RangeControllers({
    required this.speciesCtrl,
    required this.breedCtrl,
    required this.ageCtrl,
    required this.genderCtrl,
    required this.minCtrl,
    required this.maxCtrl,
    required this.unitCtrl,
    required this.criticalLowCtrl,
    required this.criticalHighCtrl,
  });

  factory _RangeControllers.fromRange(SpeciesReferenceRange r) => _RangeControllers(
        speciesCtrl: TextEditingController(text: r.species),
        breedCtrl: TextEditingController(text: r.breed ?? ''),
        ageCtrl: TextEditingController(text: r.ageGroup ?? ''),
        genderCtrl: TextEditingController(text: r.gender ?? ''),
        minCtrl: TextEditingController(text: '${r.minValue}'),
        maxCtrl: TextEditingController(text: '${r.maxValue}'),
        unitCtrl: TextEditingController(text: r.unit),
        criticalLowCtrl: TextEditingController(text: r.criticalLow?.toString() ?? ''),
        criticalHighCtrl: TextEditingController(text: r.criticalHigh?.toString() ?? ''),
      );

  void dispose() {
    speciesCtrl.dispose();
    breedCtrl.dispose();
    ageCtrl.dispose();
    genderCtrl.dispose();
    minCtrl.dispose();
    maxCtrl.dispose();
    unitCtrl.dispose();
    criticalLowCtrl.dispose();
    criticalHighCtrl.dispose();
  }
}

class _SpeciesPriceEntry {
  final String species;
  final TextEditingController priceCtrl;
  _SpeciesPriceEntry(this.species, double initialPrice)
      : priceCtrl = TextEditingController(text: '$initialPrice');
}

class _AddEditTestDefinitionDialog extends StatefulWidget {
  final LabProvider provider;
  final VeterinaryProvider vetProvider;
  final LabTestDefinition? existingTest;

  const _AddEditTestDefinitionDialog({
    required this.provider,
    required this.vetProvider,
    this.existingTest,
  });

  @override
  State<_AddEditTestDefinitionDialog> createState() => _AddEditTestDefinitionDialogState();
}

class _AddEditTestDefinitionDialogState extends State<_AddEditTestDefinitionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameArCtrl;
  late final TextEditingController _nameEnCtrl;
  late final TextEditingController _loincCtrl;
  late final TextEditingController _snomedCtrl;
  late final TextEditingController _prepArCtrl;
  late final TextEditingController _prepEnCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _tatHoursCtrl;
  final TextEditingController _newSpeciesCtrl = TextEditingController();

  late TestCategory _selectedCategory;
  late SpecimenType _selectedSpecimen;
  late TestUrgency _defaultUrgency;
  late bool _isActive;
  late bool _isPanel;

  late final List<TextEditingController> _deviceCtrls;
  late final List<TextEditingController> _panelTestCtrls;
  late final List<_SpeciesPriceEntry> _speciesPriceEntries;
  late final List<_RangeControllers> _rangeCtrls;
  late final List<Map<String, dynamic>> _materialConsumptions;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTest;
    _codeCtrl = TextEditingController(text: t?.code ?? '');
    _nameArCtrl = TextEditingController(text: t?.nameAr ?? '');
    _nameEnCtrl = TextEditingController(text: t?.nameEn ?? '');
    _loincCtrl = TextEditingController(text: t?.loincCode ?? '');
    _snomedCtrl = TextEditingController(text: t?.snomedCode ?? '');
    _prepArCtrl = TextEditingController(text: t?.preparationAr ?? '');
    _prepEnCtrl = TextEditingController(text: t?.preparationEn ?? '');
    _priceCtrl = TextEditingController(text: t != null ? '${t.basePrice}' : '0');
    _tatHoursCtrl = TextEditingController(text: t != null ? '${t.turnaroundTimeHours}' : '24');

    _selectedCategory = t?.category ?? TestCategory.hematology;
    _selectedSpecimen = t?.specimenType ?? SpecimenType.wholeBlood;
    _defaultUrgency = t?.defaultUrgency ?? TestUrgency.routine;
    _isActive = t?.isActive ?? true;
    _isPanel = t?.isPanel ?? false;

    _deviceCtrls = (t?.supportedDevices ?? const <String>[])
        .map((d) => TextEditingController(text: d))
        .toList();
    _panelTestCtrls = (t?.panelTestIds ?? const <String>[])
        .map((id) => TextEditingController(text: id))
        .toList();
    _speciesPriceEntries = (t?.speciesPricing ?? const <String, double>{})
        .entries
        .map((e) => _SpeciesPriceEntry(e.key, e.value))
        .toList();
    _rangeCtrls = (t?.referenceRanges ?? const <SpeciesReferenceRange>[])
        .map(_RangeControllers.fromRange)
        .toList();
    _materialConsumptions = (t?.materialConsumptions ?? const <Map<String, dynamic>>[])
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameArCtrl.dispose();
    _nameEnCtrl.dispose();
    _loincCtrl.dispose();
    _snomedCtrl.dispose();
    _prepArCtrl.dispose();
    _prepEnCtrl.dispose();
    _priceCtrl.dispose();
    _tatHoursCtrl.dispose();
    _newSpeciesCtrl.dispose();
    for (final c in _deviceCtrls) {
      c.dispose();
    }
    for (final c in _panelTestCtrls) {
      c.dispose();
    }
    for (final sp in _speciesPriceEntries) {
      sp.priceCtrl.dispose();
    }
    for (final r in _rangeCtrls) {
      r.dispose();
    }
    super.dispose();
  }

  void _addSpeciesPrice() {
    final spName = _newSpeciesCtrl.text.trim();
    if (spName.isEmpty) return;
    if (_speciesPriceEntries.any((e) => e.species == spName)) return;
    final defaultPrice = double.tryParse(_priceCtrl.text.trim()) ?? 0.0;
    setState(() {
      _speciesPriceEntries.add(_SpeciesPriceEntry(spName, defaultPrice));
      _newSpeciesCtrl.clear();
    });
  }

  void _saveTest() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final existing = widget.existingTest;
    final isEditing = existing != null;

    final Map<String, double> builtSpeciesPricing = {};
    for (final entry in _speciesPriceEntries) {
      builtSpeciesPricing[entry.species] =
          (double.tryParse(entry.priceCtrl.text.trim()) ?? 0.0).clamp(0.0, double.infinity);
    }

    final List<SpeciesReferenceRange> builtRanges = [];
    for (final r in _rangeCtrls) {
      final minVal = double.tryParse(r.minCtrl.text.trim()) ?? 0.0;
      final maxVal = double.tryParse(r.maxCtrl.text.trim()) ?? 100.0;
      if (maxVal < minVal) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('الحد الأقصى أقل من الحد الأدنى في نطاق "${r.speciesCtrl.text}"'), backgroundColor: Colors.red),
        );
        return;
      }
      builtRanges.add(
        SpeciesReferenceRange(
          species: r.speciesCtrl.text.trim().isNotEmpty ? r.speciesCtrl.text.trim() : 'الكل',
          breed: r.breedCtrl.text.trim().isNotEmpty ? r.breedCtrl.text.trim() : null,
          ageGroup: r.ageCtrl.text.trim().isNotEmpty ? r.ageCtrl.text.trim() : null,
          gender: r.genderCtrl.text.trim().isNotEmpty ? r.genderCtrl.text.trim() : null,
          minValue: minVal,
          maxValue: maxVal,
          unit: r.unitCtrl.text.trim().isNotEmpty ? r.unitCtrl.text.trim() : 'U/L',
          criticalLow: double.tryParse(r.criticalLowCtrl.text.trim()),
          criticalHigh: double.tryParse(r.criticalHighCtrl.text.trim()),
        ),
      );
    }

    final basePrice = double.parse(_priceCtrl.text.trim());
    final newTest = LabTestDefinition(
      id: existing?.id ?? UniqueIdGenerator.next('TEST'),
      code: _codeCtrl.text.trim(),
      nameAr: _nameArCtrl.text.trim(),
      nameEn: _nameEnCtrl.text.trim(),
      category: _selectedCategory,
      specimenType: _selectedSpecimen,
      defaultUrgency: _defaultUrgency,
      supportedDevices: _deviceCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
      basePrice: basePrice,
      speciesPricing: builtSpeciesPricing,
      referenceRanges: builtRanges,
      preparationAr: _prepArCtrl.text.trim().isEmpty ? null : _prepArCtrl.text.trim(),
      preparationEn: _prepEnCtrl.text.trim().isEmpty ? null : _prepEnCtrl.text.trim(),
      turnaroundTimeHours: int.parse(_tatHoursCtrl.text.trim()),
      isActive: _isActive,
      isPanel: _isPanel,
      panelTestIds: _panelTestCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
      loincCode: _loincCtrl.text.trim().isEmpty ? null : _loincCtrl.text.trim(),
      snomedCode: _snomedCtrl.text.trim().isEmpty ? null : _snomedCtrl.text.trim(),
      materialConsumptions: List<Map<String, dynamic>>.from(_materialConsumptions),
    );

    if (isEditing) {
      widget.provider.updateTestDefinition(newTest);
    } else {
      widget.provider.addTestDefinition(newTest);
    }
    widget.vetProvider.syncMedicalTestFromLabDef(
      oldNameAr: existing?.nameAr,
      newNameAr: newTest.nameAr,
      species: builtSpeciesPricing.isNotEmpty ? builtSpeciesPricing.keys.first : 'الكل',
      price: basePrice,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTest != null;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 720),
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          isEditing ? 'تعديل تعريف الاختبار' : 'إضافة اختبار جديد',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, size: 20, color: AppColors.textGray)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  LayoutBuilder(builder: (context, cons) {
                    final codeField = ErpDialogField(
                      controller: _codeCtrl,
                      hint: 'كود الاختبار * (مثل: ALT)',
                      validator: (v) {
                        final clean = (v ?? '').trim();
                        if (clean.isEmpty) return 'الكود مطلوب';
                        final dup = widget.provider.testDefinitions.any(
                          (t) => t.code.toLowerCase() == clean.toLowerCase() && t.id != widget.existingTest?.id,
                        );
                        if (dup) return 'الكود مستخدم مسبقاً';
                        return null;
                      },
                    );
                    final arField = ErpDialogField(
                      controller: _nameArCtrl,
                      hint: 'الاسم بالعربي *',
                      validator: (v) => (v ?? '').trim().isEmpty ? 'الاسم العربي مطلوب' : null,
                    );
                    final enField = ErpDialogField(
                      controller: _nameEnCtrl,
                      hint: 'English Name *',
                      validator: (v) => (v ?? '').trim().isEmpty ? 'English name required' : null,
                    );
                    if (cons.maxWidth < 500) {
                      return Column(children: [codeField, const SizedBox(height: 10), arField, const SizedBox(height: 10), enField]);
                    }
                    return Row(children: [
                      Expanded(child: codeField),
                      const SizedBox(width: 12),
                      Expanded(child: arField),
                      const SizedBox(width: 12),
                      Expanded(child: enField),
                    ]);
                  }),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final catDrop = DropdownButtonFormField<TestCategory>(
                        initialValue: _selectedCategory,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'الفئة', border: OutlineInputBorder()),
                        items: TestCategory.values.map((e) => DropdownMenuItem(value: e, child: Text(e.nameAr, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v!),
                      );
                      final specDrop = DropdownButtonFormField<SpecimenType>(
                        initialValue: _selectedSpecimen,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'نوع العينة', border: OutlineInputBorder()),
                        items: SpecimenType.values.map((e) => DropdownMenuItem(value: e, child: Text(e.nameAr, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) => setState(() => _selectedSpecimen = v!),
                      );
                      final urgDrop = DropdownButtonFormField<TestUrgency>(
                        initialValue: _defaultUrgency,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'الإلحاح الافتراضي', border: OutlineInputBorder()),
                        items: TestUrgency.values.map((e) => DropdownMenuItem(value: e, child: Text(e.nameAr, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) => setState(() => _defaultUrgency = v!),
                      );
                      if (constraints.maxWidth < 520) {
                        return Column(children: [catDrop, const SizedBox(height: 10), specDrop, const SizedBox(height: 10), urgDrop]);
                      }
                      return Row(children: [
                        Expanded(child: catDrop),
                        const SizedBox(width: 12),
                        Expanded(child: specDrop),
                        const SizedBox(width: 12),
                        Expanded(child: urgDrop),
                      ]);
                    },
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(builder: (context, cons) {
                    final loinc = ErpDialogField(controller: _loincCtrl, hint: 'كود LOINC');
                    final snomed = ErpDialogField(controller: _snomedCtrl, hint: 'كود SNOMED-CT');
                    final price = ErpDialogField(
                      controller: _priceCtrl,
                      hint: 'السعر الأساسي *',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        final p = double.tryParse((v ?? '').trim());
                        if (p == null || p < 0) return 'سعر غير صالح';
                        return null;
                      },
                    );
                    final tat = ErpDialogField(
                      controller: _tatHoursCtrl,
                      hint: 'TAT (ساعات) *',
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final t = int.tryParse((v ?? '').trim());
                        if (t == null || t <= 0) return 'أدخل ساعات > 0';
                        return null;
                      },
                    );
                    if (cons.maxWidth < 520) {
                      return Column(children: [
                        Row(children: [Expanded(child: loinc), const SizedBox(width: 10), Expanded(child: snomed)]),
                        const SizedBox(height: 10),
                        Row(children: [Expanded(child: price), const SizedBox(width: 10), Expanded(child: tat)]),
                      ]);
                    }
                    return Row(children: [
                      Expanded(child: loinc),
                      const SizedBox(width: 12),
                      Expanded(child: snomed),
                      const SizedBox(width: 12),
                      Expanded(child: price),
                      const SizedBox(width: 12),
                      Expanded(child: tat),
                    ]);
                  }),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: ErpDialogField(controller: _prepArCtrl, hint: 'تعليمات التحضير (عربي)')),
                    const SizedBox(width: 12),
                    Expanded(child: ErpDialogField(controller: _prepEnCtrl, hint: 'Preparation Instructions (EN)')),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Checkbox(value: _isActive, onChanged: (v) => setState(() => _isActive = v!), activeColor: AppColors.primary),
                        const Text('نشط', style: TextStyle(fontFamily: 'TajawalR')),
                      ]),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Checkbox(value: _isPanel, onChanged: (v) => setState(() => _isPanel = v!), activeColor: AppColors.primary),
                        const Text('فحص مجمع (Panel)', style: TextStyle(fontFamily: 'TajawalR')),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('الأجهزة المدعومة (Device IDs):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...List.generate(_deviceCtrls.length, (idx) => SizedBox(
                        key: ValueKey(_deviceCtrls[idx]),
                        width: 185,
                        child: TextField(
                          controller: _deviceCtrls[idx],
                          decoration: InputDecoration(
                            labelText: 'Device ID',
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.close, size: 16, color: Colors.red),
                              onPressed: () {
                                final removed = _deviceCtrls[idx];
                                setState(() => _deviceCtrls.removeAt(idx));
                                WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
                              },
                            ),
                          ),
                        ),
                      )),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: AppColors.primary),
                        onPressed: () => setState(() => _deviceCtrls.add(TextEditingController())),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('تسعير حسب النوع (Species Pricing):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ...List.generate(_speciesPriceEntries.length, (idx) {
                        final item = _speciesPriceEntries[idx];
                        return SizedBox(
                          key: ValueKey(item.priceCtrl),
                          width: 185,
                          child: TextField(
                            controller: item.priceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: item.species,
                              border: const OutlineInputBorder(),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.close, size: 16, color: Colors.red),
                                onPressed: () {
                                  final removed = _speciesPriceEntries[idx];
                                  setState(() => _speciesPriceEntries.removeAt(idx));
                                  WidgetsBinding.instance.addPostFrameCallback((_) => removed.priceCtrl.dispose());
                                },
                              ),
                            ),
                          ),
                        );
                      }),
                      SizedBox(
                        width: 210,
                        child: TextField(
                          controller: _newSpeciesCtrl,
                          decoration: InputDecoration(
                            labelText: 'إضافة فصيلة جديدة',
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.add, size: 18, color: Color(0xFF0F6224)),
                              onPressed: _addSpeciesPrice,
                            ),
                          ),
                          onSubmitted: (_) => _addSpeciesPrice(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'المحاليل وأدوات الاستخدام المستهلكة لكل تحليل:',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          final availableMaterials = <Map<String, dynamic>>[
                            ...widget.provider.reagents.map((r) => {
                                  'kind': 'reagent',
                                  'id': r.id,
                                  'uniqueKey': 'reagent:${r.id}',
                                  'code': r.code,
                                  'name': r.name,
                                  'usesPerTest': 1,
                                }),
                            ...widget.provider.consumables.map((c) => {
                                  'kind': 'consumable',
                                  'id': c.id,
                                  'uniqueKey': 'consumable:${c.id}',
                                  'code': c.code,
                                  'name': c.name,
                                  'usesPerTest': 1,
                                }),
                          ].where((m) => !_materialConsumptions.any((e) => e['id'] == m['id'] && e['kind'] == m['kind'])).toList();
                          if (availableMaterials.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم ربط جميع الكواشف والمستهلكات المتاحة بالفعل'), backgroundColor: Colors.orange),
                            );
                            return;
                          }
                          Map<String, dynamic> picked = availableMaterials.first;
                          int uses = 1;
                          showDialog(
                            context: context,
                            builder: (mCtx) => StatefulBuilder(
                              builder: (mCtx, setM) => Directionality(
                                textDirection: TextDirection.rtl,
                                child: AlertDialog(
                                  title: const Text('إضافة محلول / أداة للتحليل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 15)),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      DropdownButtonFormField<String>(
                                        initialValue: picked['uniqueKey'].toString(),
                                        isExpanded: true,
                                        items: availableMaterials
                                            .map((m) => DropdownMenuItem(
                                                  value: m['uniqueKey'].toString(),
                                                  child: Text(
                                                    '${m['name']} (${m['kind'] == 'reagent' ? 'محلول' : 'أداة استخدام'})',
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ))
                                            .toList(),
                                        onChanged: (uk) {
                                          if (uk != null) {
                                            setM(() {
                                              picked = availableMaterials.firstWhere((e) => e['uniqueKey'] == uk);
                                            });
                                          }
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('كمية الاستهلاك لكل تحليل:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                                onPressed: uses > 1 ? () => setM(() => uses--) : null,
                                              ),
                                              Text('$uses', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14)),
                                              IconButton(
                                                icon: const Icon(Icons.add_circle_outline, color: Color(0xFF0F6224)),
                                                onPressed: () => setM(() => uses++),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(mCtx), child: const Text('إلغاء')),
                                    ElevatedButton(
                                      onPressed: () {
                                        setState(() {
                                          _materialConsumptions.add({
                                            ...picked,
                                            'usesPerTest': uses,
                                          });
                                        });
                                        Navigator.pop(mCtx);
                                      },
                                      child: const Text('إضافة'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_circle_outline, size: 17, color: AppColors.primary),
                        label: const Text('إضافة مادة/أداة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary)),
                      ),
                    ],
                  ),
                  if (_materialConsumptions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'لا توجد مواد محددة يدوياً — سيقترح النظام الكواشف والمستهلكات تلقائياً حسب كود الفحص.',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _materialConsumptions.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final mat = entry.value;
                        final isReagent = mat['kind'] == 'reagent';
                        final uses = (mat['usesPerTest'] as num?)?.toInt() ?? 1;
                        return InputChip(
                          avatar: Icon(
                            isReagent ? Icons.science_outlined : Icons.inventory_2_outlined,
                            size: 16,
                            color: isReagent ? Colors.blue : Colors.purple,
                          ),
                          label: Text('${mat['name']} ($uses استخدام/تحليل)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                          onDeleted: () => setState(() => _materialConsumptions.removeAt(idx)),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 12),
                  const Text('النطاقات المرجعية (Reference Ranges):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  ...List.generate(_rangeCtrls.length, (idx) {
                    final r = _rangeCtrls[idx];
                    return Card(
                      key: ValueKey(r),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: ErpDialogField(controller: r.speciesCtrl, hint: 'النوع (Species) *')),
                                const SizedBox(width: 8),
                                Expanded(child: ErpDialogField(controller: r.breedCtrl, hint: 'السلالة (اختياري)')),
                                const SizedBox(width: 8),
                                Expanded(child: ErpDialogField(controller: r.ageCtrl, hint: 'الفئة العمرية (اختياري)')),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                  onPressed: () {
                                    final removed = _rangeCtrls[idx];
                                    setState(() => _rangeCtrls.removeAt(idx));
                                    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(children: [
                              Expanded(child: ErpDialogField(controller: r.minCtrl, hint: 'Min', keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                              const SizedBox(width: 8),
                              Expanded(child: ErpDialogField(controller: r.maxCtrl, hint: 'Max', keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                              const SizedBox(width: 8),
                              Expanded(child: ErpDialogField(controller: r.unitCtrl, hint: 'الوحدة')),
                              const SizedBox(width: 8),
                              Expanded(child: ErpDialogField(controller: r.criticalLowCtrl, hint: 'Critical Low', keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                              const SizedBox(width: 8),
                              Expanded(child: ErpDialogField(controller: r.criticalHighCtrl, hint: 'Critical High', keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                            ]),
                            const SizedBox(height: 8),
                            ErpDialogField(controller: r.genderCtrl, hint: 'الجنس (اختياري)'),
                          ],
                        ),
                      ),
                    );
                  }),
                  TextButton.icon(
                    onPressed: () => setState(() => _rangeCtrls.add(
                          _RangeControllers.fromRange(
                            SpeciesReferenceRange(species: 'الإبل', minValue: 0, maxValue: 100, unit: 'U/L'),
                          ),
                        )),
                    icon: const Icon(Icons.add, size: 18, color: AppColors.primary),
                    label: const Text('إضافة نطاق مرجعي', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
                  ),
                  if (_isPanel) ...[
                    const SizedBox(height: 12),
                    const Text('اختبارات البانيل (Panel Test IDs):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...List.generate(_panelTestCtrls.length, (idx) => SizedBox(
                          width: 185,
                          child: TextField(
                            controller: _panelTestCtrls[idx],
                            decoration: InputDecoration(
                              labelText: 'Test ID',
                              border: const OutlineInputBorder(),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.close, size: 16, color: Colors.red),
                                onPressed: () {
                                  setState(() => _panelTestCtrls.removeAt(idx).dispose());
                                },
                              ),
                            ),
                          ),
                        )),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: AppColors.primary),
                          onPressed: () => setState(() => _panelTestCtrls.add(TextEditingController())),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      onPressed: _saveTest,
                      icon: const Icon(Icons.save, color: Colors.white, size: 18),
                      label: Text(isEditing ? 'تحديث' : 'حفظ', style: const TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}