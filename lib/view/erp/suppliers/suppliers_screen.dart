import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class SuppliersScreen extends StatefulWidget {
  final void Function(Map<String, String> supplierData)? onSelectSupplier;

  const SuppliersScreen({super.key, this.onSelectSupplier});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  static const int _itemsPerPage = 6;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditDialog(
    BuildContext ctx, [
    Map<String, String>? old,
    int? index,
  ]) {
    final nameCtrl = TextEditingController(text: old?['name']);
    final companyCtrl = TextEditingController(text: old?['company']);
    final phoneCtrl = TextEditingController(text: old?['phone']);
    final emailCtrl = TextEditingController(text: old?['email']);
    final addressCtrl = TextEditingController(text: old?['address']);
    final formKey = GlobalKey<FormState>();
    final isEdit = old != null;

    showDialog(
      context: ctx,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => ErpManagedControllers(controllers: [nameCtrl, companyCtrl, phoneCtrl, emailCtrl, addressCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            width: MediaQuery.of(context).size.width * 0.92,
            padding: const EdgeInsets.all(22),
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
                        Text(
                          isEdit ? 'تعديل مورد' : 'إضافة مورد',
                          style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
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
                    ErpDialogField(
                      controller: nameCtrl,
                      hint: 'اسم المورد *',
                      validator: (v) {
                        final trimmed = (v ?? '').trim();
                        if (trimmed.isEmpty) return 'الرجاء إدخال اسم المورد';
                        final oldName = isEdit ? (old['name'] ?? '').toString().trim().toLowerCase() : '';
                        final dup = ctx.read<VeterinaryProvider>().suppliersList.any((s) {
                          final n = (s['name'] ?? '').toString().trim().toLowerCase();
                          return n == trimmed.toLowerCase() && n != oldName;
                        });
                        if (dup) return 'يوجد مورد مسجل بهذا الاسم مسبقاً';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    ErpDialogField(
                      controller: companyCtrl,
                      hint: 'اسم الشركة',
                      prefixIcon: Icons.business,
                    ),
                    const SizedBox(height: 12),
                    ErpDialogField(
                      controller: phoneCtrl,
                      hint: 'رقم الهاتف',
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone,
                    ),
                    const SizedBox(height: 12),
                    ErpDialogField(
                      controller: emailCtrl,
                      hint: 'البريد الإلكتروني',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email,
                      validator: (v) {
                        final val = (v ?? '').trim();
                        if (val.isNotEmpty && !val.contains('@')) {
                          return 'صيغة البريد الإلكتروني غير صحيحة';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    ErpDialogField(
                      controller: addressCtrl,
                      hint: 'العنوان',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: ErpDialogSubmitButton(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) return;
                          final name = nameCtrl.text.trim();
                          final company = companyCtrl.text.trim();
                          final phone = phoneCtrl.text.trim();
                          final email = emailCtrl.text.trim();
                          final address = addressCtrl.text.trim();

                          final provider = ctx.read<VeterinaryProvider>();
                          if (isEdit && index != null) {
                            final oldName = (old['name'] ?? '').toString().trim();
                            provider.updateSupplier(
                              index,
                              name,
                              company,
                              phone,
                              email,
                              address: address,
                              status: old['status'],
                            );
                            if (oldName.isNotEmpty && oldName != name) {
                              ctx.read<FinancialProvider>().renameSupplierInLedger(oldName, name);
                            }
                          } else {
                            provider.addSupplier(name, company, phone, email, address: address);
                          }
                          setState(() {
                            _currentPage = 1;
                          });
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      )),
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
            final finProv = ctx.read<FinancialProvider>();
            final vetProv = ctx.read<VeterinaryProvider>();
            final cleanName = name.trim();
            final txs = finProv.supplierTransactions
                .where((t) => (t['supplierName'] ?? '').toString().trim() == cleanName)
                .toList();
            final hasOpenBalance = txs.any((supLedger) {
              final entries = (supLedger['transactions'] as List?) ?? const [];
              if (entries.isNotEmpty && entries.last is Map) {
                final lastBal = ((entries.last['balance'] as num?)?.toDouble() ?? 0.0).abs();
                return lastBal > 0.01;
              }
              return ((supLedger['balance'] as num?)?.toDouble() ?? 0.0).abs() > 0.01;
            });
            final hasActivePo = vetProv.purchaseRequisitionsList.any((po) {
              final st = (po['status'] ?? '').toString();
              final items = (po['items'] as List?) ?? const [];
              final mentions = items.whereType<Map>().any((it) => (it['supplier'] ?? '').toString().trim() == cleanName);
              return mentions && st != 'مرفوض' && st != 'تم استلام الشحنة وتدريجها';
            });
            if (hasOpenBalance || hasActivePo) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: Text(hasOpenBalance
                      ? 'لا يمكن حذف المورد "$cleanName" لوجود رصيد مستحق في دفتر الموردين'
                      : 'لا يمكن حذف المورد "$cleanName" لارتباطه بطلبات شراء نشطة'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            vetProv.deleteSupplier(index);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VeterinaryProvider>(context);
    final suppliers = provider.suppliersList;

    final filtered = suppliers.where((s) {
      if (_searchQuery.isEmpty) return true;
      final name = s['name']?.toLowerCase() ?? '';
      final company = s['company']?.toLowerCase() ?? '';
      final phone = s['phone']?.toLowerCase() ?? '';
      final email = s['email']?.toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      return name.contains(query) ||
          company.contains(query) ||
          phone.contains(query) ||
          email.contains(query);
    }).toList();

    final int totalPages = (filtered.length / _itemsPerPage).ceil().clamp(
      1,
      9999,
    );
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
            breadcrumbItems: const ['قسم إدارة الفرع', 'الموردين'],
            addButtonLabel: 'إضافة مورد',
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
                          ? 'لا يوجد موردين مسجلين'
                          : 'لا توجد نتائج مطابقة للبحث',
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 14,
                        color: AppColors.textGray,
                      ),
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
                                  maxCrossAxisExtent: 320,
                                  mainAxisExtent: 145,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                ),
                            itemBuilder: (context, i) {
                              final supplier = paginated[i];
                              final globalIndex = suppliers.indexOf(supplier);
                              return _SupplierCard(
                                supplier: supplier,
                                onTap: () {
                                  if (widget.onSelectSupplier != null) {
                                    widget.onSelectSupplier!(supplier);
                                  }
                                },
                                onEdit: () => _showAddEditDialog(
                                  context,
                                  supplier,
                                  globalIndex,
                                ),
                                onDelete: () => _confirmDelete(
                                  context,
                                  globalIndex,
                                  supplier['name'] ?? '',
                                ),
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

class _SupplierCard extends StatelessWidget {
  final Map<String, String> supplier;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SupplierCard({
    required this.supplier,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          supplier['name'] ?? '',
                          style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (supplier['status'] == 'محظور') ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.red.shade300),
                          ),
                          child: Text(
                            'محظور',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 9.5, color: Colors.red.shade800),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.red[800],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.business_outlined,
              'الشركة: ',
              supplier['company'] ?? '',
            ),
            const SizedBox(height: 4),
            _buildInfoRow(
              Icons.phone_outlined,
              'الهاتف: ',
              supplier['phone'] ?? '',
            ),
            const SizedBox(height: 4),
            _buildInfoRow(
              Icons.email_outlined,
              'البريد: ',
              supplier['email'] ?? '',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.textGray),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 10.5,
            color: AppColors.textGray,
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? 'غير متوفر' : value,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 11,
              color: AppColors.textDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
