import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class SurgeriesScreen extends StatefulWidget {
  const SurgeriesScreen({super.key});

  @override
  State<SurgeriesScreen> createState() => _SurgeriesScreenState();
}

class _SurgeriesScreenState extends State<SurgeriesScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  static const int _itemsPerPage = 6;

  final List<Map<String, dynamic>> _surgeries = [
    {'name': 'عملية ولادة', 'species': 'إبل', 'price': 23},
    {'name': 'عملية ولادة', 'species': 'إبل', 'price': 23},
    {'name': 'عملية ولادة', 'species': 'إبل', 'price': 23},
    {'name': 'عملية ولادة', 'species': 'إبل', 'price': 23},
    {'name': 'عملية ولادة', 'species': 'إبل', 'price': 23},
    {'name': 'عملية استئصال', 'species': 'ماعز', 'price': 150},
    {'name': 'عملية تجبير', 'species': 'خراف', 'price': 80},
    {'name': 'عملية تخدير', 'species': 'قطط', 'price': 50},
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
                        isEdit ? 'تعديل عملية' : 'إضافة عملية',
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
                  ErpDialogField(controller: nameCtrl, hint: 'اسم العملية'),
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
                    hint: 'سعر العملية',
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
                                    _surgeries[index] = item;
                                  } else {
                                    _surgeries.add(item);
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
            setState(() => _surgeries.removeAt(index));
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _surgeries
        .where((s) =>
            s['name'].toLowerCase().contains(_searchQuery.toLowerCase()))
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
            breadcrumbItems: const ['العيادة البيطرية', 'عمليات جراحية'],
            addButtonLabel: 'إضافة عملية',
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
                      _searchQuery.isEmpty
                          ? 'لا توجد عمليات مسجلة'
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
                              final surgery = paginated[i];
                              final globalIndex = _surgeries.indexOf(surgery);
                              return ErpItemCard(
                                name: surgery['name'],
                                species: surgery['species'],
                                price: surgery['price'],
                                priceLabel: 'سعر العملية',
                                nameLabel: 'اسم العملية',
                                onEdit: () => _showAddEditDialog(
                                    context, surgery, globalIndex),
                                onDelete: () => _confirmDelete(
                                    context, globalIndex, surgery['name']),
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
