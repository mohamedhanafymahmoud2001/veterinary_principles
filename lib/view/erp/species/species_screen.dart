import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';

import '../erp_shared_widgets.dart';

class SpeciesScreen extends StatefulWidget {
  const SpeciesScreen({super.key});

  @override
  State<SpeciesScreen> createState() => _SpeciesScreenState();
}

class _SpeciesScreenState extends State<SpeciesScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditDialog(BuildContext context, [String? oldName]) {
    final TextEditingController nameController = TextEditingController(text: oldName);
    final isEdit = oldName != null;
    String? errorMsg;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) {
        return ErpManagedControllers(controllers: [nameController], child: StatefulBuilder(
          builder: (dlgCtx, setDlgState) => Directionality(
            textDirection: TextDirection.rtl,
            child: Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxWidth: 400),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEdit ? 'تعديل فصيلة' : 'إضافة فصيلة',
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
                    // Input Field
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
                        autofocus: true,
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                        onChanged: (_) {
                          if (errorMsg != null) setDlgState(() => errorMsg = null);
                        },
                        decoration: const InputDecoration(
                          hintText: 'اسم الفصيلة',
                          hintStyle: TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 13,
                            color: AppColors.textGray,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    if (errorMsg != null) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          errorMsg!,
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.red),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    // Submit Button
                    SizedBox(
                      width: 140,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () {
                          final val = nameController.text.trim();
                          if (val.isEmpty) {
                            setDlgState(() => errorMsg = 'الرجاء إدخال اسم الفصيلة');
                            return;
                          }
                          final provider = context.read<VeterinaryProvider>();
                          final duplicate = provider.speciesList.any(
                            (s) => s.trim().toLowerCase() == val.toLowerCase() && s != oldName,
                          );
                          if (duplicate) {
                            setDlgState(() => errorMsg = 'هذه الفصيلة مسجلة بالفعل');
                            return;
                          }
                          if (isEdit) {
                            provider.updateSpecies(oldName, val);
                          } else {
                            provider.addSpecies(val);
                          }
                          Navigator.of(context).pop();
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
                  ],
                ),
              ),
            ),
          ),
        ));
      },
    );
  }

  void _confirmDelete(BuildContext context, String speciesName) {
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
              'هل أنت متأكد من رغبتك في حذف فصيلة "$speciesName"؟ سيتم تعيين الفصيلة للأمراض المرتبطة بها كـ "غير محدد".',
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
              ),
              ElevatedButton(
                onPressed: () {
                  context.read<VeterinaryProvider>().deleteSpecies(speciesName);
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
                  items: const ['الإدارة العامة', 'فصائل الحيوانات'],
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
                    'إضافة فصيلة',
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
                    Expanded(child: breadcrumb),
                    const SizedBox(width: 12),
                    searchField,
                    const SizedBox(width: 10),
                    addButton,
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          // Body Content
          Expanded(
            child: Consumer<VeterinaryProvider>(
              builder: (context, provider, child) {
                final filteredList = provider.speciesList
                    .where((s) => s.toLowerCase().contains(_searchQuery.toLowerCase()))
                    .toList();

                if (filteredList.isEmpty) {
                  return Center(
                    child: Text(
                      _searchQuery.isEmpty ? 'لا توجد فصائل مسجلة' : 'لا توجد نتائج مطابقة للبحث',
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 14,
                        color: AppColors.textGray,
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: filteredList.map((speciesName) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              speciesName,
                              style: const TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 13.5,
                                color: AppColors.textDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Edit Button
                            GestureDetector(
                              onTap: () => _showAddEditDialog(context, speciesName),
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
                            const SizedBox(width: 6),
                            // Delete Button
                            GestureDetector(
                              onTap: () => _confirmDelete(context, speciesName),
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
                      );
                    }).toList(),
                  ),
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
