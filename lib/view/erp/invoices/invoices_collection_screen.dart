import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';
import 'tax_invoice_receipt_dialog.dart';
import 'invoice_payment_dialog.dart';
import 'create_direct_invoice_dialog.dart';

class InvoicesCollectionScreen extends StatefulWidget {
  const InvoicesCollectionScreen({super.key});

  @override
  State<InvoicesCollectionScreen> createState() => _InvoicesCollectionScreenState();
}

class _InvoicesCollectionScreenState extends State<InvoicesCollectionScreen> {
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'غير مدفوعة', 'مدفوعة جزئياً', 'مدفوعة', 'ملغاة'
  String _methodFilter = 'all'; // 'all', 'كاش', 'مدى / شبكة', 'تحويل بنكي', 'آجل'

  void _openPaymentDialog(BuildContext context, Map<String, dynamic> invoice) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => InvoicePaymentDialog(invoice: invoice),
    );
  }

  void _openTaxReceiptDialog(BuildContext context, Map<String, dynamic> invoice) {
    showDialog(
      context: context,
      builder: (ctx) => TaxInvoiceReceiptDialog(invoice: invoice),
    );
  }

  void _openCreateDirectInvoiceDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const CreateDirectInvoiceDialog(),
    );
  }

  void _confirmCancelInvoice(BuildContext context, String invoiceId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('إلغاء الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
        content: Text('هل أنت أصل من إلغاء الفاتورة رقم $invoiceId؟ لا يمكن التراجع عن هذه الخطوة.', style: const TextStyle(fontFamily: 'TajawalR')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('تراجع', style: TextStyle(fontFamily: 'TajawalM', color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<VeterinaryProvider>(context, listen: false).cancelInvoice(invoiceId);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('تم إلغاء الفاتورة $invoiceId'), backgroundColor: Colors.red),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('إلغاء الفاتورة', style: TextStyle(fontFamily: 'TajawalM')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vetProv = Provider.of<VeterinaryProvider>(context);
    final invoices = vetProv.invoicesList;

    // Financial Metrics
    final totalCollectedToday = vetProv.totalCollectedToday;
    final totalUnpaidAmount = vetProv.totalUnpaidAmount;
    final unpaidCount = vetProv.unpaidInvoicesCount;
    final partialCount = vetProv.partialInvoicesCount;
    final totalVatToday = vetProv.totalVatCollectedToday;

    // Filter Logic
    final filteredInvoices = invoices.where((inv) {
      final q = _searchQuery.trim().toLowerCase();
      final id = (inv['id'] ?? '').toString().toLowerCase();
      final client = (inv['clientName'] ?? '').toString().toLowerCase();
      final phone = (inv['phone'] ?? '').toString().toLowerCase();
      final animal = (inv['animalName'] ?? '').toString().toLowerCase();

      final matchesQuery = q.isEmpty || id.contains(q) || client.contains(q) || phone.contains(q) || animal.contains(q);

      final matchesStatus = _statusFilter == 'all' || inv['paymentStatus'] == _statusFilter;
      final matchesMethod = _methodFilter == 'all' || inv['paymentMethod'] == _methodFilter;

      return matchesQuery && matchesStatus && matchesMethod;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'تحصيل الفواتير والخزينة المالية',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'متابعة وسداد فواتير الاستقبال والعيادات والمختبر وإصدار الفواتير الضريبية',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _openCreateDirectInvoiceDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('إصدار فاتورة تحصيل جديد', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Financial KPI Cards Row
            LayoutBuilder(
              builder: (context, constraints) {
                final bool isNarrow = constraints.maxWidth < 850;
                return GridView.count(
                  crossAxisCount: isNarrow ? 2 : 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: isNarrow ? 1.8 : 2.1,
                  children: [
                    _buildKpiCard(
                      title: 'إجمالي تحصيل اليوم',
                      value: '${totalCollectedToday.toStringAsFixed(2)} ر.س',
                      subtitle: 'المبالغ المحصلة الفتعلية',
                      icon: Icons.payments_rounded,
                      color: const Color(0xFF2E7D32),
                    ),
                    _buildKpiCard(
                      title: 'الفواتير غير المدفوعة',
                      value: '$unpaidCount فاتورة',
                      subtitle: 'إجمالي المتبقي: ${totalUnpaidAmount.toStringAsFixed(2)} ر.س',
                      icon: Icons.receipt_long_rounded,
                      color: const Color(0xFFD32F2F),
                    ),
                    _buildKpiCard(
                      title: 'الفواتير المدفوعة جزئياً',
                      value: '$partialCount فاتورة',
                      subtitle: 'بانتظار استكمال باقي السداد',
                      icon: Icons.pending_actions_rounded,
                      color: const Color(0xFFED6C02),
                    ),
                    _buildKpiCard(
                      title: 'ضريبة القيمة المضافة 15%',
                      value: '${totalVatToday.toStringAsFixed(2)} ر.س',
                      subtitle: 'ضريبة المحصلة لليوم',
                      icon: Icons.percent_rounded,
                      color: const Color(0xFF0288D1),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Search and Filters Bar Container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Search Field
                      Expanded(
                        child: TextField(
                          onChanged: (val) => setState(() => _searchQuery = val),
                          decoration: InputDecoration(
                            hintText: 'بحث برقم الفاتورة، اسم العميل، رقم الجوال، اسم الحيوان...',
                            hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                            prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textGray),
                            filled: true,
                            fillColor: const Color(0xFFF9FAFB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Method Filter Dropdown
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _methodFilter,
                            icon: const Icon(Icons.filter_alt_outlined, size: 18, color: AppColors.textGray),
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                            onChanged: (val) {
                              if (val != null) setState(() => _methodFilter = val);
                            },
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('جميع طرق الدفع')),
                              DropdownMenuItem(value: 'كاش', child: Text('كاش (نقدي)')),
                              DropdownMenuItem(value: 'مدى / شبكة', child: Text('مدى / شبكة')),
                              DropdownMenuItem(value: 'تحويل بنكي', child: Text('تحويل بنكي')),
                              DropdownMenuItem(value: 'آجل', child: Text('عميل آجل')),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Status Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        const Text('حالة الفاتورة: ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray)),
                        const SizedBox(width: 6),
                        _buildFilterChip('الكل (${invoices.length})', 'all'),
                        _buildFilterChip('غير مدفوعة ($unpaidCount)', 'غير مدفوعة'),
                        _buildFilterChip('مدفوعة جزئياً ($partialCount)', 'مدفوعة جزئياً'),
                        _buildFilterChip('مدفوعة بالكامل', 'مدفوعة'),
                        _buildFilterChip('ملغاة', 'ملغاة'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Invoices Data List / Cards
            if (filteredInvoices.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(Icons.receipt_long_outlined, size: 54, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    const Text(
                      'لا توجد فواتير تطابق معايير البحث والفلترة',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredInvoices.length,
                itemBuilder: (context, index) {
                  final inv = filteredInvoices[index];
                  return _buildInvoiceRowCard(context, inv);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: color),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _statusFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _statusFilter = value),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: isSelected ? 'TajawalM' : 'TajawalR',
            fontSize: 11.5,
            color: isSelected ? Colors.white : AppColors.textDark,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceRowCard(BuildContext context, Map<String, dynamic> inv) {
    final String invoiceId = inv['id'] ?? '';
    final String date = inv['date'] ?? '';
    final String clientName = inv['clientName'] ?? '';
    final String phone = inv['phone'] ?? '';
    final String animalName = inv['animalName'] ?? '';
    final String species = inv['species'] ?? '';
    final String serviceType = inv['serviceType'] ?? 'خدمة بيطرية';
    final double grandTotal = (inv['grandTotal'] as num?)?.toDouble() ?? 0.0;
    final double paidAmount = (inv['paidAmount'] as num?)?.toDouble() ?? 0.0;
    final double remainingAmount = (inv['remainingAmount'] as num?)?.toDouble() ?? 0.0;
    final String status = inv['paymentStatus'] ?? 'غير مدفوعة';
    final String method = inv['paymentMethod'] ?? 'غير محدد';

    Color statusBgColor;
    Color statusFgColor;
    switch (status) {
      case 'مدفوعة':
        statusBgColor = Colors.green.shade50;
        statusFgColor = Colors.green.shade700;
        break;
      case 'مدفوعة جزئياً':
        statusBgColor = Colors.orange.shade50;
        statusFgColor = Colors.orange.shade800;
        break;
      case 'ملغاة':
        statusBgColor = Colors.red.shade50;
        statusFgColor = Colors.red.shade700;
        break;
      default:
        statusBgColor = Colors.red.shade50;
        statusFgColor = Colors.red.shade700;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 700;
          if (isMobile) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('#$invoiceId', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: statusBgColor, borderRadius: BorderRadius.circular(12)),
                      child: Text(status, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: statusFgColor, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('العميل: $clientName ($phone)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                Text('الحيوان: $animalName ($species) | الخدمة: $serviceType', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('الإجمالي: ${grandTotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                    Text('المدفوع: ${paidAmount.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.green)),
                    Text('المتبقي: ${remainingAmount.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (status != 'مدفوعة' && status != 'ملغاة')
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openPaymentDialog(context, inv),
                          icon: const Icon(Icons.point_of_sale, size: 16),
                          label: const Text('تحصيل', style: TextStyle(fontFamily: 'TajawalM')),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openTaxReceiptDialog(context, inv),
                        icon: const Icon(Icons.receipt, size: 16),
                        label: const Text('الفاتورة', style: TextStyle(fontFamily: 'TajawalM')),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }

          return Row(
            children: [
              // Invoice Icon & ID
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 14),

              // Invoice & Client Info
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('#$invoiceId', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        const SizedBox(width: 8),
                        Text('•  $date', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$clientName  ($phone)',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                    ),
                    Text(
                      'الحيوان: $animalName ($species) | الخدمة: $serviceType',
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                    ),
                  ],
                ),
              ),

              // Payment Status & Method Badge
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: statusBgColor, borderRadius: BorderRadius.circular(12)),
                      child: Text(status, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: statusFgColor, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 4),
                    Text('طريقة الدفع: $method', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                  ],
                ),
              ),

              // Amounts Column
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('الإجمالي: ${grandTotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                    Text('المدفوع: ${paidAmount.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green)),
                    if (remainingAmount > 0)
                      Text('المتبقي: ${remainingAmount.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.red.shade700)),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Actions
              Row(
                children: [
                  if (status != 'مدفوعة' && status != 'ملغاة') ...[
                    ElevatedButton.icon(
                      onPressed: () => _openPaymentDialog(context, inv),
                      icon: const Icon(Icons.point_of_sale, size: 16),
                      label: const Text('تحصيل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  IconButton(
                    tooltip: 'عرض الفاتورة الضريبية',
                    onPressed: () => _openTaxReceiptDialog(context, inv),
                    icon: const Icon(Icons.receipt_long_outlined, color: AppColors.primary, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  if (status != 'ملغاة') ...[
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'إلغاء الفاتورة',
                      onPressed: () => _confirmCancelInvoice(context, invoiceId),
                      icon: const Icon(Icons.cancel_outlined, color: Colors.red, size: 20),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
