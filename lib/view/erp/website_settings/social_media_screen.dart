import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/website_settings_provider.dart';

import '../erp_shared_widgets.dart';

class SocialMediaScreen extends StatefulWidget {
  final VoidCallback onBack;
  const SocialMediaScreen({super.key, required this.onBack});

  @override
  State<SocialMediaScreen> createState() => _SocialMediaScreenState();
}

class _SocialMediaScreenState extends State<SocialMediaScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAddDialog(WebsiteSettingsProvider webProv) {
    _showFormDialog(webProv, null, null);
  }

  void _showEditDialog(WebsiteSettingsProvider webProv, Map<String, String> contact, int index) {
    _showFormDialog(webProv, contact, index);
  }

  void _showFormDialog(WebsiteSettingsProvider webProv, Map<String, String>? contact, int? index) {
    final isEdit = contact != null;
    final nameCtrl = TextEditingController(text: contact?['name'] ?? '');
    final roleCtrl = TextEditingController(text: contact?['role'] ?? '');
    final phoneCtrl = TextEditingController(text: contact?['phone'] ?? '');

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(controllers: [nameCtrl, roleCtrl, phoneCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close, size: 18, color: AppColors.textGray),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF4F6F8),
                          minimumSize: const Size(32, 32),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isEdit ? 'تعديل جهة التواصل :' : 'إضافة جهة تواصل :',
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 14,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          if (nameCtrl.text.trim().isEmpty) return;
                          if (isEdit) {
                            webProv.updateContact(
                              index!,
                              name: nameCtrl.text.trim(),
                              role: roleCtrl.text.trim(),
                              phone: phoneCtrl.text.trim(),
                            );
                          } else {
                            webProv.addContact(
                              name: nameCtrl.text.trim(),
                              role: roleCtrl.text.trim(),
                              phone: phoneCtrl.text.trim(),
                            );
                          }
                          Navigator.of(ctx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F6224),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          isEdit ? 'تعديل' : 'إضافة',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE5E7EB)),
                // Body
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('الاسم :'),
                      const SizedBox(height: 8),
                      _buildTextField(nameCtrl, 'مثال: محمد خالد'),
                      const SizedBox(height: 14),
                      _buildLabel('المنصب :'),
                      const SizedBox(height: 8),
                      _buildTextField(roleCtrl, 'مثال: مدير عام فرع جدة'),
                      const SizedBox(height: 14),
                      _buildLabel('رقم الجوال :'),
                      const SizedBox(height: 8),
                      _buildTextField(phoneCtrl, '+20 XXXXXXXXX',
                          keyboardType: TextInputType.phone),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }

  void _showDeleteDialog(WebsiteSettingsProvider webProv, Map<String, String> item, int index) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('تأكيد الحذف',
              style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold)),
          content: Text(
            'هل أنت متأكد من حذف "${item['name']}"؟',
            style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: Colors.red[800]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إلغاء',
                  style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray)),
            ),
            ElevatedButton(
              onPressed: () {
                webProv.deleteContact(index);
                Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[800],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('حذف', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'TajawalM',
        fontSize: 12.5,
        color: Colors.red[800] ?? AppColors.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint, {
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
            fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final webProv = context.watch<WebsiteSettingsProvider>();
    final allContacts = webProv.contacts;
    final filteredIndices = <int>[
      for (int i = 0; i < allContacts.length; i++)
        if ((allContacts[i]['name'] ?? '').contains(_searchQuery) ||
            (allContacts[i]['role'] ?? '').contains(_searchQuery) ||
            (allContacts[i]['phone'] ?? '').contains(_searchQuery))
          i,
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Top Action Bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                // Breadcrumb
                Expanded(child: _buildBreadcrumb()),
                const SizedBox(width: 12),
                // Search Field
                Container(
                  width: 180,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textDark),
                    decoration: const InputDecoration(
                      hintText: 'بحث',
                      hintStyle: TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 12.5,
                          color: AppColors.textGray),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      suffixIcon:
                          Icon(Icons.search, size: 18, color: AppColors.textGray),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Add New Button Row
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: Colors.white,
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showAddDialog(webProv),
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text(
                    'إضافة جديد',
                    style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 13,
                        color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6224),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // Cards Grid
          Expanded(
            child: filteredIndices.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد نتائج',
                      style: TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 14,
                          color: AppColors.textGray),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: filteredIndices.map((realIndex) {
                        final c = allContacts[realIndex];
                        return _ContactCard(
                          name: c['name'] ?? '',
                          role: c['role'] ?? '',
                          phone: c['phone'] ?? '',
                          onEdit: () => _showEditDialog(webProv, c, realIndex),
                          onDelete: () => _showDeleteDialog(webProv, c, realIndex),
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: widget.onBack,
            child: const Icon(Icons.home_outlined, size: 15, color: AppColors.textGray),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          GestureDetector(
            onTap: widget.onBack,
            child: const Text('الإدارة العامة',
                style: TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 12.5,
                    color: AppColors.textGray)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          GestureDetector(
            onTap: widget.onBack,
            child: const Text('الموقع التعريفي',
                style: TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 12.5,
                    color: AppColors.textGray)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          GestureDetector(
            onTap: widget.onBack,
            child: const Text('إعدادات الصفحة الرئيسية',
                style: TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 12.5,
                    color: AppColors.textGray)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          Text(
            'التواصل الإجتماعي',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12.5,
              color: Colors.red[800] ?? AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────── Contact Card ───────────────────
class _ContactCard extends StatelessWidget {
  final String name;
  final String role;
  final String phone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ContactCard({
    required this.name,
    required this.role,
    required this.phone,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _ActionCircle(icon: Icons.delete_outline, onTap: onDelete),
              const SizedBox(width: 6),
              _ActionCircle(icon: Icons.edit_outlined, onTap: onEdit),
            ],
          ),
          const SizedBox(height: 8),
          // Name
          Text(
            name,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 13,
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          // Role
          Text(
            role,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: AppColors.textGray,
            ),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 8),
          // Phone
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                phone,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 12.5,
                  color: Colors.red[800] ?? AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                'رقم الجوال :',
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 12,
                  color: AppColors.textGray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ActionCircle({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.red[800] ?? AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: Colors.white),
      ),
    );
  }
}
