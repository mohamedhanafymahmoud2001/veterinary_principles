import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class ExaminationsScreen extends StatefulWidget {
  const ExaminationsScreen({super.key});

  @override
  State<ExaminationsScreen> createState() => _ExaminationsScreenState();
}

class _ExaminationsScreenState extends State<ExaminationsScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  static const int _itemsPerPage = 6;

  final List<Map<String, dynamic>> _examinations = [
    {'name': 'كشف جلدية', 'species': 'إبل', 'price': 23},
    {'name': 'كشف جلدية', 'species': 'إبل', 'price': 23},
    {'name': 'كشف جلدية', 'species': 'إبل', 'price': 23},
    {'name': 'كشف جلدية', 'species': 'إبل', 'price': 23},
    {'name': 'كشف جلدية', 'species': 'إبل', 'price': 23},
    {'name': 'كشف عيون', 'species': 'ماعز', 'price': 30},
    {'name': 'كشف عيون', 'species': 'ماعز', 'price': 30},
    {'name': 'كشف أسنان', 'species': 'خراف', 'price': 15},
    {'name': 'كشف قلب', 'species': 'قطط', 'price': 40},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditDialog(BuildContext ctx,
      [Map<String, dynamic>? old, int? index]) {
    final nameCtrl = TextEditingController(text: old?['name']);
    final priceCtrl =
        TextEditingController(text: old != null ? '${old['price']}' : '');
    final provider = ctx.read<VeterinaryProvider>();
    final speciesList = provider.speciesList;
    String? selectedSpecies = old?['species'];
    if (selectedSpecies == null || !speciesList.contains(selectedSpecies)) {
      selectedSpecies = speciesList.isNotEmpty ? speciesList.first : null;
    }
    final isEdit = old != null;

    showDialog(
      context: ctx,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => StatefulBuilder(
        builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              width: MediaQuery.of(context).size.width * 0.92,
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEdit ? 'تعديل كشف' : 'إضافة كشف',
                        style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.close,
                            size: 20, color: AppColors.textGray),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ErpDialogField(controller: nameCtrl, hint: 'مثال: كشف جلدي - كشف عيون - فحص بطني'),
                  const SizedBox(height: 12),
                  speciesList.isEmpty
                      ? const ErpNoSpeciesWarning()
                      : ErpSpeciesDropdown(
                          speciesList: speciesList,
                          selectedSpecies: selectedSpecies,
                          onChanged: (v) => setS(() => selectedSpecies = v),
                        ),
                  const SizedBox(height: 12),
                  ErpDialogField(
                    controller: priceCtrl,
                    hint: 'سعر الكشف السريري (بالريال)',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.attach_money,
                  ),
                  const SizedBox(height: 26),
                  Center(
                    child: ErpDialogSubmitButton(
                      onPressed: speciesList.isEmpty
                          ? null
                          : () {
                              final name = nameCtrl.text.trim();
                              final price =
                                  double.tryParse(priceCtrl.text.trim()) ?? 0;
                              if (name.isNotEmpty && selectedSpecies != null) {
                                final item = {
                                  'name': name,
                                  'species': selectedSpecies!,
                                  'price': price,
                                };
                                setState(() {
                                  if (isEdit && index != null) {
                                    _examinations[index] = item;
                                  } else {
                                    _examinations.add(item);
                                  }
                                  _currentPage = 1;
                                });
                                Navigator.of(context).pop();
                              }
                            },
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

  void _confirmDelete(BuildContext ctx, int index, String name) {
    showDialog(
      context: ctx,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: ErpDeleteDialog(
          itemName: name,
          onDelete: () {
            setState(() => _examinations.removeAt(index));
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _examinations
        .where((e) =>
            e['name'].toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    final int totalPages =
        (filtered.length / _itemsPerPage).ceil().clamp(1, 9999);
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
            breadcrumbItems: const ['العيادة البيطرية', 'قائمة الكشوفات السريرية'],
            addButtonLabel: 'إضافة كشف جديد',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (v) =>
                setState(() {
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
                      _searchQuery.isEmpty
                          ? 'لا توجد كشوفات سريرية مسجلة بعد'
                          : 'لا توجد نتائج مطابقة',
                      style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 14,
                          color: AppColors.textGray),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: GridView.builder(
                            itemCount: paginated.length,
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 260,
                              mainAxisExtent: 105,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                            ),
                            itemBuilder: (context, i) {
                              final exam = paginated[i];
                              final globalIndex = _examinations.indexOf(exam);
                              return ErpItemCard(
                                name: exam['name'],
                                species: exam['species'],
                                price: exam['price'],
                                priceLabel: 'سعر الكشف',
                                nameLabel: 'اسم الكشف',
                                onEdit: () =>
                                    _showAddEditDialog(context, exam, globalIndex),
                                onDelete: () => _confirmDelete(
                                    context, globalIndex, exam['name']),
                              );
                            },
                          ),
                        ),
                      ),
                      if (totalPages > 1)
                        ErpPaginationBar(
                          currentPage: _currentPage,
                          totalPages: totalPages,
                          onPageChanged: (p) =>
                              setState(() => _currentPage = p),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
