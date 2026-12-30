import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';

import '../erp_shared_widgets.dart';

class DiseasesScreen extends StatefulWidget {
  const DiseasesScreen({super.key});

  @override
  State<DiseasesScreen> createState() => _DiseasesScreenState();
}

class _DiseasesScreenState extends State<DiseasesScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  static const int _itemsPerPage = 6;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditDialog(BuildContext context, [Map<String, String>? oldDisease, int? index]) {
    final TextEditingController nameController = TextEditingController(text: oldDisease?['name']);
    final provider = context.read<VeterinaryProvider>();
    final speciesList = provider.speciesList;
    
    // Choose initial species: either the old one, or the first in the list, or null
    String? selectedSpecies = oldDisease?['species'];
    if (selectedSpecies == null || !speciesList.contains(selectedSpecies)) {
      selectedSpecies = speciesList.isNotEmpty ? speciesList.first : null;
    }

    final isEdit = oldDisease != null;
    String? errorMsg;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) {
        return ErpManagedControllers(controllers: [nameController], child: StatefulBuilder(
          builder: (context, setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Dialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEdit ? 'تعديل مرض' : 'إضافة مرض',
                            style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 16,
                              color: AppColors.textDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: const Icon(
                              Icons.close,
                              size: 20,
                              color: AppColors.textGray,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Disease Name Input
                      const Text(
                        'اسم المرض',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 12,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6F8),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: errorMsg != null ? Colors.red.shade400 : const Color(0xFFE0E0E0),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: nameController,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                          onChanged: (_) {
                            if (errorMsg != null) setDialogState(() => errorMsg = null);
                          },
                          decoration: const InputDecoration(
                            hintText: 'أدخل اسم المرض...',
                            hintStyle: TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 12,
                              color: AppColors.textGray,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (errorMsg != null) ...[
                        const SizedBox(height: 6),
                        Text(errorMsg!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.red)),
                      ],
                      const SizedBox(height: 16),

                      // Species Selection Input
                      const Text(
                        'فصيلة الحيوان',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 12,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      speciesList.isEmpty
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.amber[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.amber[300]!),
                              ),
                              child: const Text(
                                'لا توجد فصائل حيوانات مسجلة. يرجى إضافة فصيلة أولاً من شاشة الفصائل.',
                                style: TextStyle(
                                  fontFamily: 'TajawalR',
                                  fontSize: 11.5,
                                  color: Colors.brown,
                                ),
                              ),
                            )
                          : Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6F8),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE0E0E0)),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedSpecies,
                                  isExpanded: true,
                                  icon: const Icon(Icons.arrow_drop_down, color: AppColors.textGray),
                                  style: const TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 13,
                                    color: AppColors.textDark,
                                  ),
                                  dropdownColor: Colors.white,
                                  items: speciesList.map((String s) {
                                    return DropdownMenuItem<String>(
                                      value: s,
                                      child: Text(s),
                                    );
                                  }).toList(),
                                  onChanged: (newValue) {
                                    if (newValue != null) {
                                      setDialogState(() {
                                        selectedSpecies = newValue;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                      const SizedBox(height: 24),

                      // Submit Button
                      Center(
                        child: SizedBox(
                          width: 140,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: speciesList.isEmpty
                                ? null
                                : () {
                                    final name = nameController.text.trim();
                                    if (name.isEmpty) {
                                      setDialogState(() => errorMsg = 'الرجاء إدخال اسم المرض');
                                      return;
                                    }
                                    if (selectedSpecies != null) {
                                      if (isEdit && index != null) {
                                        provider.updateDisease(index, name, selectedSpecies!);
                                      } else {
                                        provider.addDisease(name, selectedSpecies!);
                                      }
                                      Navigator.of(context).pop();
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text(
                              'موافق',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ));
      },
    );
  }

  void _confirmDelete(BuildContext context, int index, String diseaseName) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text(
              'تأكيد الحذف',
              style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
            ),
            content: Text(
              'هل أنت متأكد من رغبتك في حذف مرض "$diseaseName"؟',
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
              ),
              ElevatedButton(
                onPressed: () {
                  context.read<VeterinaryProvider>().deleteDisease(index);
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red[800]),
                child: const Text('حذف', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: Colors.white,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isMobile = constraints.maxWidth < 600;

                final Widget breadcrumb = _Breadcrumb(
                  items: const ['العيادة البيطرية', 'قائمة الأمراض'],
                );

                final Widget searchField = Container(
                  width: isMobile ? double.infinity : 200,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    textDirection: TextDirection.rtl,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val.trim();
                        _currentPage = 1; // Reset to page 1 on new search
                      });
                    },
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'بحث...',
                      hintStyle: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12,
                        color: AppColors.textGray,
                      ),
                      prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _currentPage = 1;
                                });
                              },
                              child: const Icon(Icons.clear, size: 16, color: AppColors.textGray),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                );

                final Widget addButton = ElevatedButton.icon(
                  onPressed: () => _showAddEditDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6224), // green from designs
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text(
                    'إضافة مرض',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                );

                if (isMobile) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      breadcrumb,
                      const SizedBox(height: 12),
                      searchField,
                      const SizedBox(height: 8),
                      SizedBox(width: double.infinity, child: addButton),
                    ],
                  );
                }

                return Row(
                  children: [
                    breadcrumb,
                    const Spacer(),
                    searchField,
                    const SizedBox(width: 10),
                    addButton,
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          // Grid View
          Expanded(
            child: Consumer<VeterinaryProvider>(
              builder: (context, provider, child) {
                final allDiseases = provider.diseasesList;
                final filteredList = allDiseases.where((d) {
                  final q = _searchQuery.toLowerCase();
                  if (q.isEmpty) return true;
                  return (d['name'] ?? '').toLowerCase().contains(q) ||
                      (d['species'] ?? '').toLowerCase().contains(q);
                }).toList();

                if (filteredList.isEmpty) {
                  return Center(
                    child: Text(
                      _searchQuery.isEmpty ? 'لا توجد أمراض مسجلة' : 'لا توجد نتائج مطابقة للبحث',
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 14,
                        color: AppColors.textGray,
                      ),
                    ),
                  );
                }

                // Paginate the list
                final int totalItems = filteredList.length;
                final int totalPages = (totalItems / _itemsPerPage).ceil();
                if (_currentPage > totalPages) {
                  _currentPage = totalPages > 0 ? totalPages : 1;
                }

                final int startIndex = (_currentPage - 1) * _itemsPerPage;
                int endIndex = startIndex + _itemsPerPage;
                if (endIndex > totalItems) endIndex = totalItems;

                final paginatedList = filteredList.sublist(startIndex, endIndex);

                return Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: GridView.builder(
                          itemCount: paginatedList.length,
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 290,
                            mainAxisExtent: 122,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemBuilder: (context, index) {
                            final disease = paginatedList[index];
                            // Find actual global index in provider to edit/delete
                            final globalIndex = allDiseases.indexOf(disease);

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE5E7EB)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Disease name
                                        RichText(
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          text: TextSpan(
                                            style: const TextStyle(
                                              fontFamily: 'TajawalR',
                                              fontSize: 12.5,
                                              color: AppColors.textDark,
                                            ),
                                            children: [
                                              const TextSpan(
                                                text: 'اسم المرض : ',
                                                style: TextStyle(
                                                  color: Color(0xFF0F6224), // green
                                                  fontFamily: 'TajawalM',
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              TextSpan(
                                                text: disease['name'],
                                                style: const TextStyle(
                                                  color: AppColors.textDark,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Spacer(),
                                        // Animal species badge
                                        Row(
                                          children: [
                                            const Flexible(
                                              flex: 0,
                                              child: Text(
                                                'الفصيلة: ',
                                                style: TextStyle(
                                                  fontFamily: 'TajawalR',
                                                  fontSize: 10.5,
                                                  color: AppColors.textGray,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Align(
                                                alignment: AlignmentDirectional.centerStart,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFE2F0D9), // light green
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    disease['species'] ?? 'غير محدد',
                                                    style: const TextStyle(
                                                      fontFamily: 'TajawalM',
                                                      fontSize: 10.5,
                                                      color: Color(0xFF385723), // dark green text
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  // Action Buttons
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Edit button (Red circle)
                                      GestureDetector(
                                        onTap: () => _showAddEditDialog(context, disease, globalIndex),
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.edit,
                                            color: Colors.white,
                                            size: 11,
                                          ),
                                        ),
                                      ),
                                      // Delete button (Red outline circle)
                                      GestureDetector(
                                        onTap: () => _confirmDelete(context, globalIndex, disease['name']!),
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: Colors.red[800],
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.white,
                                            size: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    
                    // Pagination Bar
                    if (totalPages > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        color: Colors.white,
                        width: double.infinity,
                        child: Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                            // Next (التالي)
                            TextButton(
                              onPressed: _currentPage < totalPages
                                  ? () => setState(() => _currentPage++)
                                  : null,
                              child: Text(
                                'التالي',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 12.5,
                                  color: _currentPage < totalPages ? AppColors.primary : AppColors.textGray,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Numbers Row
                            ...List.generate(totalPages, (index) {
                              final pageNum = index + 1;
                              final isActive = pageNum == _currentPage;
                              return GestureDetector(
                                onTap: () => setState(() => _currentPage = pageNum),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isActive ? AppColors.primary : Colors.transparent,
                                      width: 1.5,
                                    ),
                                    color: isActive ? AppColors.primary.withValues(alpha: 0.05) : Colors.transparent,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$pageNum',
                                      style: TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 12,
                                        color: isActive ? AppColors.primary : AppColors.textDark,
                                        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            
                            const SizedBox(width: 8),
                            // Previous (السابق)
                            TextButton(
                              onPressed: _currentPage > 1
                                  ? () => setState(() => _currentPage--)
                                  : null,
                              child: Text(
                                'السابق',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 12.5,
                                  color: _currentPage > 1 ? AppColors.primary : AppColors.textGray,
                                ),
                              ),
                            ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── BREADCRUMB ───────────────────────────
class _Breadcrumb extends StatelessWidget {
  final List<String> items;
  const _Breadcrumb({required this.items});

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];
    for (int i = 0; i < items.length; i++) {
      children.add(
        Text(
          items[i],
          style: TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 12.5,
            color: i == items.length - 1 ? AppColors.textDark : AppColors.textGray,
            fontWeight: i == items.length - 1 ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
      if (i < items.length - 1) {
        children.add(const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
        ));
      }
    }
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 2, runSpacing: 2, children: children);
  }
}
