import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../compnanet/app_colors.dart';

// ─── Breadcrumb ────────────────────────────────────────────────────────────
class ErpBreadcrumb extends StatelessWidget {
  final List<String> items;
  const ErpBreadcrumb({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];
    for (int i = 0; i < items.length; i++) {
      children.add(Text(
        items[i],
        style: TextStyle(
          fontFamily: 'TajawalR',
          fontSize: 12.5,
          color: i == items.length - 1 ? AppColors.textDark : AppColors.textGray,
          fontWeight: i == items.length - 1 ? FontWeight.bold : FontWeight.normal,
        ),
      ));
      if (i < items.length - 1) {
        children.add(const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
        ));
      }
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: children,
    );
  }
}

// ─── Screen Header ─────────────────────────────────────────────────────────
class ErpScreenHeader extends StatelessWidget {
  final List<String> breadcrumbItems;
  final String addButtonLabel;
  final TextEditingController searchController;
  final String searchQuery;
  final void Function(String) onSearchChanged;
  final VoidCallback onSearchCleared;
  final VoidCallback onAdd;

  const ErpScreenHeader({
    super.key,
    required this.breadcrumbItems,
    required this.addButtonLabel,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: Colors.white,
      child: LayoutBuilder(builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final breadcrumb = ErpBreadcrumb(items: breadcrumbItems);

        final search = Container(
          width: isMobile ? double.infinity : 200,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6F8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: TextField(
            controller: searchController,
            textDirection: TextDirection.rtl,
            onChanged: onSearchChanged,
            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
            decoration: InputDecoration(
              hintText: 'بحث...',
              hintStyle: const TextStyle(
                  fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
              prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
              suffixIcon: searchQuery.isNotEmpty
                  ? GestureDetector(
                      onTap: onSearchCleared,
                      child: const Icon(Icons.clear, size: 16, color: AppColors.textGray),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        );

        final addBtn = ElevatedButton.icon(
          onPressed: onAdd,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F6224),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          icon: const Icon(Icons.add, size: 16),
          label: Text(
            addButtonLabel,
            style: const TextStyle(
                fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
          ),
        );

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              breadcrumb,
              const SizedBox(height: 12),
              search,
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: addBtn),
            ],
          );
        }

        return Row(children: [
          Expanded(child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: breadcrumb)),
          const SizedBox(width: 10),
          search,
          const SizedBox(width: 10),
          addBtn,
        ]);
      }),
    );
  }
}

// ─── Item Card (used for Examinations and Surgeries) ──────────────────────
class ErpItemCard extends StatefulWidget {
  final String name;
  final String species;
  final dynamic price;
  final String priceLabel;
  final String nameLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ErpItemCard({
    super.key,
    required this.name,
    required this.species,
    required this.price,
    required this.priceLabel,
    this.nameLabel = 'اسم المرض',
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<ErpItemCard> createState() => _ErpItemCardState();
}

class _ErpItemCardState extends State<ErpItemCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _hovered ? 0.07 : 0.03),
              blurRadius: _hovered ? 10 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(children: [
                      TextSpan(
                        text: '${widget.nameLabel} : ',
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 11,
                          color: Color(0xFF0F6224),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: widget.name,
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 11.5,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 5),
                  // Species badge
                  Row(
                    children: [
                      const Text('النوع : ',
                          style: TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 10.5,
                              color: AppColors.textGray)),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2F0D9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.species,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 10,
                              color: Color(0xFF385723),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Price badge
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${widget.priceLabel} : ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 10.5,
                              color: AppColors.textGray),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F4FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.attach_money,
                              size: 10, color: AppColors.primary),
                          Text('${widget.price}',
                              style: const TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 10,
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              )),
                        ]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: widget.onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.edit, color: Colors.white, size: 11),
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: widget.onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration:
                        BoxDecoration(color: Colors.red[800], shape: BoxShape.circle),
                    child:
                        const Icon(Icons.delete_outline, color: Colors.white, size: 11),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Pagination Bar ────────────────────────────────────────────────────────
class ErpPaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final void Function(int) onPageChanged;

  const ErpPaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
          TextButton(
            onPressed:
                currentPage < totalPages ? () => onPageChanged(currentPage + 1) : null,
            child: Text('التالي',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 12.5,
                  color: currentPage < totalPages
                      ? AppColors.primary
                      : AppColors.textGray,
                )),
          ),
          const SizedBox(width: 6),
          ...List.generate(totalPages, (i) {
            final p = i + 1;
            final active = p == currentPage;
            return GestureDetector(
              onTap: () => onPageChanged(p),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: active ? AppColors.primary : Colors.transparent,
                      width: 1.5),
                  color: active
                      ? AppColors.primary.withValues(alpha: 0.06)
                      : Colors.transparent,
                ),
                child: Center(
                  child: Text('$p',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 12,
                        color: active ? AppColors.primary : AppColors.textDark,
                        fontWeight:
                            active ? FontWeight.bold : FontWeight.normal,
                      )),
                ),
              ),
            );
          }),
          const SizedBox(width: 6),
          TextButton(
            onPressed: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
            child: Text('السابق',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 12.5,
                  color:
                      currentPage > 1 ? AppColors.primary : AppColors.textGray,
                )),
          ),
        ],
        ),
      ),
    );
  }
}

// ─── Dialog Input Field ────────────────────────────────────────────────────
class ErpDialogField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final IconData? prefixIcon;
  final TextDirection? textDirection;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const ErpDialogField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.textDirection,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveDir = textDirection ??
        (keyboardType == TextInputType.number ||
                keyboardType == const TextInputType.numberWithOptions(decimal: true) ||
                keyboardType == TextInputType.phone ||
                keyboardType == TextInputType.emailAddress
            ? TextDirection.ltr
            : TextDirection.rtl);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextFormField(
        controller: controller,
        textDirection: effectiveDir,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, size: 16, color: AppColors.textGray)
              : null,
          border: InputBorder.none,
        ),
      ),
    );
  }
}

// ─── Species Dropdown ──────────────────────────────────────────────────────
class ErpSpeciesDropdown extends StatelessWidget {
  final List<String> speciesList;
  final String? selectedSpecies;
  final void Function(String?) onChanged;

  const ErpSpeciesDropdown({
    super.key,
    required this.speciesList,
    required this.selectedSpecies,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final deduped = speciesList.toSet().toList();
    final safeValue = deduped.contains(selectedSpecies) ? selectedSpecies : null;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safeValue,
          isExpanded: true,
          hint: const Text('فصيلة الحيوان',
              style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 12,
                  color: AppColors.textGray)),
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.textGray),
          style: const TextStyle(
              fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
          dropdownColor: Colors.white,
          items: deduped
              .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─── No Species Warning ────────────────────────────────────────────────────
class ErpNoSpeciesWarning extends StatelessWidget {
  const ErpNoSpeciesWarning({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber[300]!),
      ),
      child: const Text(
        'لا توجد فصائل مسجلة. يرجى إضافة فصيلة من شاشة الفصائل أولاً.',
        style:
            TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.brown),
      ),
    );
  }
}

// ─── Dialog Submit Button ──────────────────────────────────────────────────
class ErpDialogSubmitButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ErpDialogSubmitButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 40,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: const Text('موافق',
            style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 14,
                fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ─── Delete Confirmation Dialog ────────────────────────────────────────────
class ErpDeleteDialog extends StatelessWidget {
  final String itemName;
  final VoidCallback onDelete;

  const ErpDeleteDialog({super.key, required this.itemName, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('تأكيد الحذف',
          style: TextStyle(
              fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
      content: Text('هل أنت متأكد من حذف "$itemName"؟',
          style: const TextStyle(
              fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء',
              style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
        ),
        ElevatedButton(
          onPressed: onDelete,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red[800]),
          child: const Text('حذف',
              style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
        ),
      ],
    );
  }
}

// ─── Lifecycle-Safe Dialog Controller Scope ───────────────────────────────
/// Owns dialog [ChangeNotifier] controllers (e.g., [TextEditingController]) and
/// disposes them only when this widget unmounts after the dialog exit transition
/// finishes, avoiding "used after being disposed" errors on [Navigator.pop].
class ErpManagedControllers extends StatefulWidget {
  final List<ChangeNotifier> controllers;
  final Widget child;

  const ErpManagedControllers({
    super.key,
    required this.controllers,
    required this.child,
  });

  @override
  State<ErpManagedControllers> createState() => _ErpManagedControllersState();
}

class _ErpManagedControllersState extends State<ErpManagedControllers> {
  @override
  void dispose() {
    for (final c in widget.controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Normalizes Arabic-Indic digits (`٠-٩` / `۰-۹`) and separators to ASCII so
/// numeric inputs parse consistently across Arabic/English keyboards.
String normalizeAsciiDigits(String raw) {
  const map = <String, String>{
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
    '٫': '.',
    '،': '',
    ',': '',
  };
  final buf = StringBuffer();
  for (final ch in raw.trim().split('')) {
    buf.write(map[ch] ?? ch);
  }
  return buf.toString();
}
