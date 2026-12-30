import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/lab_provider.dart';
import '../erp_shared_widgets.dart';

class BranchesScreen extends StatefulWidget {
  final VoidCallback onAddBranch;
  final VoidCallback? onOpenLabBranches;
  const BranchesScreen({
    super.key,
    required this.onAddBranch,
    this.onOpenLabBranches,
  });

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  String _filter = 'active';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showBranchDetailsDialog(BuildContext context, LabBranch branch) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.store_mall_directory_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  branch.nameAr,
                  style: const TextStyle(fontFamily: 'TajawalB', fontSize: 16),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('الكود: ${branch.code}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('العنوان: ${branch.address}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5)),
                  const SizedBox(height: 4),
                  Text('الهاتف: ${branch.phone}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5)),
                  const SizedBox(height: 4),
                  Text('المدير: ${branch.managerName}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5)),
                  const SizedBox(height: 10),
                  Text(
                    'أجهزة المختبر المرتبطة (${branch.deviceIds.length}):',
                    style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: AppColors.primary),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: branch.deviceIds.isEmpty
                        ? [const Text('لا توجد أجهزة مخصصة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11))]
                        : branch.deviceIds.map((d) => Chip(label: Text(d, style: const TextStyle(fontSize: 11)))).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'الفحوصات المتاحة (${branch.testCodes.length}):',
                    style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: AppColors.primary),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: branch.testCodes.isEmpty
                        ? [const Text('لا توجد فحوصات مخصصة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11))]
                        : branch.testCodes.map((t) => Chip(label: Text(t, style: const TextStyle(fontSize: 11)))).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (widget.onOpenLabBranches != null)
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onOpenLabBranches?.call();
                },
                icon: const Icon(Icons.biotech_outlined, size: 18),
                label: const Text('إدارة مختبر الفرع', style: TextStyle(fontFamily: 'TajawalM')),
              ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _showEditBranchDialog(context, branch);
              },
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('تعديل بيانات الفرع', style: TextStyle(fontFamily: 'TajawalM')),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBranchDialog(BuildContext context, LabBranch branch) {
    final nameArCtrl = TextEditingController(text: branch.nameAr);
    final nameEnCtrl = TextEditingController(text: branch.nameEn);
    final codeCtrl = TextEditingController(text: branch.code);
    final addressCtrl = TextEditingController(text: branch.address);
    final phoneCtrl = TextEditingController(text: branch.phone);
    final emailCtrl = TextEditingController(text: branch.email);
    final managerCtrl = TextEditingController(text: branch.managerName);
    bool isActive = branch.isActive;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [
          nameArCtrl,
          nameEnCtrl,
          codeCtrl,
          addressCtrl,
          phoneCtrl,
          emailCtrl,
          managerCtrl,
        ],
        child: StatefulBuilder(
          builder: (ctx, setDlgState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Text('تعديل الفرع: ${branch.nameAr}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 440,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameArCtrl,
                        decoration: const InputDecoration(labelText: 'اسم الفرع (عربي) *', border: OutlineInputBorder()),
                        validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: nameEnCtrl,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(labelText: 'الاسم (إنجليزي)', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 130,
                            child: TextFormField(
                              controller: codeCtrl,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(labelText: 'الكود *', border: OutlineInputBorder()),
                              validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: addressCtrl,
                        decoration: const InputDecoration(labelText: 'العنوان *', border: OutlineInputBorder()),
                        validator: (v) => (v ?? '').trim().isEmpty ? 'مطلوب' : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: phoneCtrl,
                              textDirection: TextDirection.ltr,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(labelText: 'الهاتف', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: emailCtrl,
                              textDirection: TextDirection.ltr,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: managerCtrl,
                        decoration: const InputDecoration(labelText: 'مدير الفرع', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('الفرع نشط ويعمل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                        value: isActive,
                        activeThumbColor: const Color(0xFF0F6224),
                        onChanged: branch.isMainLab ? null : (v) => setDlgState(() => isActive = v),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final updated = LabBranch(
                    id: branch.id,
                    nameAr: nameArCtrl.text.trim(),
                    nameEn: nameEnCtrl.text.trim().isNotEmpty ? nameEnCtrl.text.trim() : nameArCtrl.text.trim(),
                    code: codeCtrl.text.trim(),
                    address: addressCtrl.text.trim(),
                    phone: phoneCtrl.text.trim().isNotEmpty ? phoneCtrl.text.trim() : ClinicIdentity.phone,
                    email: emailCtrl.text.trim().isNotEmpty ? emailCtrl.text.trim() : ClinicIdentity.email,
                    managerName: managerCtrl.text.trim().isNotEmpty ? managerCtrl.text.trim() : branch.managerName,
                    deviceIds: branch.deviceIds,
                    testCodes: branch.testCodes,
                    isMainLab: branch.isMainLab,
                    isActive: isActive,
                    timeZone: branch.timeZone,
                  );
                  context.read<LabProvider>().updateBranch(updated);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم تحديث بيانات الفرع "${updated.nameAr}"'), backgroundColor: const Color(0xFF0F6224)),
                  );
                },
                child: const Text('حفظ التعديلات'),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  void _confirmDeleteBranch(BuildContext context, LabProvider labProv, LabBranch branch) {
    if (branch.isMainLab) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يمكن حذف فرع المختبر الرئيسي المركزي'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: ErpDeleteDialog(
          itemName: branch.nameAr,
          onDelete: () {
            final ok = labProv.deleteBranch(branch.id);
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(ok ? 'تم حذف الفرع "${branch.nameAr}"' : 'تعذر حذف الفرع "${branch.nameAr}"'),
                backgroundColor: ok ? const Color(0xFF0F6224) : Colors.red,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labProv = context.watch<LabProvider>();
    final branches = labProv.branches;
    final filtered = branches.where((b) {
      if (_filter == 'active' && !b.isActive) return false;
      if (_filter == 'inactive' && b.isActive) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return b.nameAr.toLowerCase().contains(q) ||
            b.nameEn.toLowerCase().contains(q) ||
            b.address.toLowerCase().contains(q) ||
            b.phone.toLowerCase().contains(q) ||
            b.code.toLowerCase().contains(q) ||
            b.managerName.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Breadcrumb + top actions
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: Colors.white,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isMobile = constraints.maxWidth < 750;
                
                final Widget breadcrumb = _Breadcrumb(
                  items: const ['الرئيسية', 'إدارة الأفرع والأقسام'],
                );

                final Widget filterDropdown = Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filter,
                      isExpanded: isMobile,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12,
                        color: AppColors.textDark,
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'all', child: Text('جميع الفروع')),
                        DropdownMenuItem(
                            value: 'active', child: Text('الأفرع النشطة')),
                        DropdownMenuItem(
                            value: 'inactive',
                            child: Text('الأفرع المعطلة')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _filter = v);
                      },
                    ),
                  ),
                );

                final Widget searchField = Container(
                  width: isMobile ? null : 180,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v.trim()),
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'بحث...',
                      hintStyle: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 12,
                          color: AppColors.textGray),
                      prefixIcon: const Icon(Icons.search,
                          size: 18, color: AppColors.textGray),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 15),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                );

                final Widget addButton = ElevatedButton.icon(
                  onPressed: widget.onAddBranch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'إضافة فرع جديد',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 13),
                  ),
                );

                final Widget? labBranchesBtn = widget.onOpenLabBranches == null
                    ? null
                    : OutlinedButton.icon(
                        onPressed: widget.onOpenLabBranches,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        icon: const Icon(Icons.biotech_outlined, size: 17),
                        label: const Text(
                          'فروع المختبر',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 12),
                        ),
                      );

                if (isMobile) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      breadcrumb,
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: searchField),
                          const SizedBox(width: 8),
                          Expanded(child: filterDropdown),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: addButton,
                      ),
                      if (labBranchesBtn != null) ...[
                        const SizedBox(height: 8),
                        SizedBox(width: double.infinity, child: labBranchesBtn),
                      ],
                    ],
                  );
                }

                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    breadcrumb,
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (labBranchesBtn != null) labBranchesBtn,
                        filterDropdown,
                        searchField,
                        addButton,
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          // Grid
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد فروع',
                      style: TextStyle(
                          fontFamily: 'TajawalR',
                          color: AppColors.textGray,
                          fontSize: 14),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: GridView.builder(
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 280,
                        mainAxisExtent: 290,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemBuilder: (context, index) {
                        final branch = filtered[index];
                        return _BranchCard(
                          branch: branch,
                          onDelete: () => _confirmDeleteBranch(context, labProv, branch),
                          onEdit: () => _showEditBranchDialog(context, branch),
                          onViewDetails: () => _showBranchDetailsDialog(context, branch),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── BRANCH CARD ───────────────────────────
class _BranchCard extends StatefulWidget {
  final LabBranch branch;
  final VoidCallback onViewDetails;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BranchCard({
    required this.branch,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_BranchCard> createState() => _BranchCardState();
}

class _BranchCardState extends State<_BranchCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withValues(alpha: _hovered ? 0.1 : 0.05),
              blurRadius: _hovered ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // Map placeholder
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(12)),
                      color: Color(0xFFE8EFF6),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12)),
                      child: const _MapWidget(
                        lat: 24.7136,
                        lng: 46.6753,
                      ),
                    ),
                  ),
                  // Lab badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.branch.isActive ? Colors.green.shade700 : Colors.grey.shade600,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${widget.branch.code} • ${widget.branch.deviceIds.length} أجهزة',
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  // Edit & Delete icons
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: widget.onEdit,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE0E0E0)),
                            ),
                            child: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 16),
                          ),
                        ),
                        if (!widget.branch.isMainLab) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: widget.onDelete,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.delete_outline,
                                  color: Colors.white, size: 16),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.branch.nameAr,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 13, color: AppColors.textGray),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.branch.address,
                          style: const TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 11,
                            color: AppColors.textGray,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 13, color: AppColors.textGray),
                      const SizedBox(width: 4),
                      Text(
                        widget.branch.phone,
                        style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 11,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: widget.onViewDetails,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text(
                        'عرض تفاصيل الفرع',
                        style:
                            TextStyle(fontFamily: 'TajawalM', fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── MAP WIDGET ───────────────────────────
class _MapWidget extends StatelessWidget {
  final double lat;
  final double lng;
  const _MapWidget({required this.lat, required this.lng});

  @override
  Widget build(BuildContext context) {
    // Fake map with colored background and a pin icon
    return Container(
      color: const Color(0xFFDDE8D0),
      child: Stack(
        children: [
          // Grid lines
          CustomPaint(
            painter: _MapGridPainter(),
            size: Size.infinite,
          ),
          // Pin
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_pin,
                    color: AppColors.primary, size: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFBDD4B0)
      ..strokeWidth = 1;

    const step = 30.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
            fontSize: 12,
            color:
                i == items.length - 1 ? AppColors.textDark : AppColors.textGray,
            fontWeight:
                i == items.length - 1 ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
      if (i < items.length - 1) {
        children.add(const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_left,
              size: 14, color: AppColors.textGray),
        ));
      }
    }
    return Row(children: children);
  }
}
