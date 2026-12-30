import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class MedicalTestsScreen extends StatefulWidget {
  const MedicalTestsScreen({super.key});

  @override
  State<MedicalTestsScreen> createState() => _MedicalTestsScreenState();
}

class _MedicalTestsScreenState extends State<MedicalTestsScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  static const int _itemsPerPage = 6;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditDialog(BuildContext ctx, [Map<String, dynamic>? old, int? index]) {
    final nameCtrl = TextEditingController(text: old?['name']?.toString());
    final priceCtrl = TextEditingController(text: old != null ? '${old['price']}' : '');
    final formKey = GlobalKey<FormState>();

    final provider = ctx.read<VeterinaryProvider>();
    final speciesList = provider.speciesList;

    String? selectedSpecies = old?['species']?.toString();
    if (selectedSpecies == null || !speciesList.contains(selectedSpecies)) {
      selectedSpecies = speciesList.isNotEmpty ? speciesList.first : null;
    }
    final isEdit = old != null;

    showDialog(
      context: ctx,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => ErpManagedControllers(
        controllers: [nameCtrl, priceCtrl],
        child: StatefulBuilder(
          builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 480,
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              width: MediaQuery.of(context).size.width * 0.92,
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.science_rounded, color: AppColors.primary, size: 20),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  isEdit ? 'تعديل بيانات التحليل البيطري' : 'إضافة تحليل بيطري جديد',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Icon(Icons.close, size: 20, color: AppColors.textGray),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'أدخل اسم التحليل ونوع الحيوان وتكلفته لإدراجه في دليل مختبر المبادئ البيطري',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                    ),
                    const SizedBox(height: 20),
                    // اسم التحليل الطبي
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'اسم التحليل البيطري *',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 6),
                        ErpDialogField(
                          controller: nameCtrl,
                          hint: 'مثال: صورة دم كاملة (CBC) - كيمياء الدم البيطري - فحص البول',
                          validator: (v) => (v ?? '').trim().isEmpty ? 'الرجاء إدخال اسم التحليل' : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // نوع الحيوان / الفصيلة
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'فصيلة الحيوان / نوع المريض',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 6),
                        speciesList.isEmpty
                            ? const ErpNoSpeciesWarning()
                            : ErpSpeciesDropdown(
                                speciesList: speciesList,
                                selectedSpecies: selectedSpecies,
                                onChanged: (v) => setS(() => selectedSpecies = v),
                              ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // تكلفة التحليل
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تكلفة التحليل البيطري (بالريال) *',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 6),
                        ErpDialogField(
                          controller: priceCtrl,
                          hint: 'أدخل سعر إجراء التحليل البيطري',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: Icons.monetization_on_outlined,
                          validator: (v) {
                            final p = double.tryParse(normalizeAsciiDigits(v ?? ''));
                            if (p == null || p <= 0 || !p.isFinite) return 'أدخل سعراً صالحاً أكبر من صفر';
                            return null;
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: speciesList.isEmpty ? Colors.grey : AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: speciesList.isEmpty
                                ? null
                                : () {
                                    if (!(formKey.currentState?.validate() ?? false) || selectedSpecies == null) return;
                                    final name = nameCtrl.text.trim();
                                    final price = double.parse(normalizeAsciiDigits(priceCtrl.text));
                                    final prov = ctx.read<VeterinaryProvider>();
                                    final labProv = ctx.read<LabProvider>();
                                    if (isEdit && index != null) {
                                      final oldName = old['name']?.toString() ?? name;
                                      prov.updateMedicalTest(index, name, selectedSpecies!, price);
                                      labProv.syncQuickMedicalTest(
                                        oldName: oldName,
                                        newName: name,
                                        species: selectedSpecies!,
                                        price: price,
                                      );
                                    } else {
                                      prov.addMedicalTest(name, selectedSpecies!, price);
                                      labProv.addTestDefinition(
                                        LabTestDefinition(
                                          id: UniqueIdGenerator.next('TEST'),
                                          code: UniqueIdGenerator.next('VET'),
                                          nameAr: name,
                                          nameEn: name,
                                          category: TestCategory.biochemistry,
                                          specimenType: SpecimenType.wholeBlood,
                                          supportedDevices: const ['DEV-CPC-01', 'DEV-CHEM-02'],
                                          basePrice: price,
                                          speciesPricing: {selectedSpecies!: price},
                                          referenceRanges: const [],
                                        ),
                                      );
                                    }
                                    setState(() => _currentPage = 1);
                                    Navigator.of(context).pop();
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                        content: Text(isEdit ? 'تم حفظ تعديلات التحليل بنجاح' : 'تم إضافة التحليل البيطري بنجاح'),
                                        backgroundColor: const Color(0xFF0F6224),
                                      ),
                                    );
                                  },
                            icon: Icon(
                              isEdit ? Icons.save_rounded : Icons.add_circle_outline_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            label: Text(
                              isEdit ? 'حفظ التعديلات' : 'إضافة التحليل لدليل المختبر البيطري',
                              style: const TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 14),
                            ),
                          ),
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
            ctx.read<VeterinaryProvider>().deleteMedicalTest(index);
            ctx.read<LabProvider>().deleteTestDefinitionByName(name);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VeterinaryProvider>(context);
    final tests = provider.medicalTestsList;

    final filtered = tests.where((t) {
      final name = t['name']?.toLowerCase() ?? '';
      final species = t['species']?.toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || species.contains(query);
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
            breadcrumbItems: const ['المختبر البيطري', 'دليل التحاليل البيطرية'],
            addButtonLabel: 'إضافة تحليل بيطري',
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
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.science_outlined, size: 52, color: AppColors.textGray.withValues(alpha: 0.5)),
                        const SizedBox(height: 14),
                        Text(
                          _searchQuery.isEmpty
                              ? 'لم يتم إضافة أي تحليلات بيطرية في الدليل بعد'
                              : 'لا توجد نتائج تحاليل مطابقة للبحث',
                          style: const TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 14,
                            color: AppColors.textGray,
                          ),
                        ),
                        if (_searchQuery.isEmpty) ...[
                          const SizedBox(height: 10),
                          const Text(
                            'ابدأ بإضافة تحليل بيطري كـ (صورة دم كاملة CBC، كيمياء الدم، تحليل بول...)',
                            style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textMediumGray),
                          ),
                        ],
                      ],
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
                              maxCrossAxisExtent: 340,
                              mainAxisExtent: 140,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                            ),
                            itemBuilder: (context, i) {
                              final test = paginated[i];
                              final globalIndex = tests.indexOf(test);
                              return ErpItemCard(
                                name: test['name'],
                                species: test['species'],
                                price: test['price'],
                                priceLabel: 'تكلفة التحليل',
                                nameLabel: 'تحليل بيطري',
                                onEdit: () => _showAddEditDialog(context, test, globalIndex),
                                onDelete: () => _confirmDelete(context, globalIndex, test['name']),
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
