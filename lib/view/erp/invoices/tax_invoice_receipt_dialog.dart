import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class TaxInvoiceReceiptDialog extends StatelessWidget {
  final Map<String, dynamic> invoice;

  const TaxInvoiceReceiptDialog({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final String invoiceId = invoice['id'] ?? 'INV-000';
    final String date = invoice['date'] ?? '';
    final String time = invoice['time'] ?? '';
    final String clientName = invoice['clientName'] ?? 'عميل افتراضي';
    final String phone = invoice['phone'] ?? '-';
    final String animalName = invoice['animalName'] ?? '-';
    final String species = invoice['species'] ?? '-';
    final String serviceType = invoice['serviceType'] ?? 'خدمات بيطرية';
    final List items = invoice['items'] ?? [];
    final double subtotal = (invoice['subtotal'] as num?)?.toDouble() ?? 0.0;
    final double discount = (invoice['discount'] as num?)?.toDouble() ?? 0.0;
    final double taxAmount = (invoice['taxAmount'] as num?)?.toDouble() ?? 0.0;
    final double grandTotal = (invoice['grandTotal'] as num?)?.toDouble() ?? 0.0;
    final double paidAmount = (invoice['paidAmount'] as num?)?.toDouble() ?? 0.0;
    final double remainingAmount = (invoice['remainingAmount'] as num?)?.toDouble() ?? 0.0;
    final String paymentStatus = invoice['paymentStatus'] ?? 'غير مدفوعة';
    final List paymentHistory = invoice['paymentHistory'] ?? [];

    Color statusColor;
    switch (paymentStatus) {
      case 'مدفوعة':
        statusColor = const Color(0xFF2E7D32);
        break;
      case 'مدفوعة جزئياً':
        statusColor = const Color(0xFFED6C02);
        break;
      case 'ملغاة':
        statusColor = Colors.red;
        break;
      default:
        statusColor = const Color(0xFFD32F2F);
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 680,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Top Action Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        paymentStatus,
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 12,
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'فاتورة ضريبية مبسطة #$invoiceId',
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 24),
            // Printable Content Area
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Details (Business Info + Logo)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/logo.png',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.local_hospital,
                                  color: AppColors.primary,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'مختبر المبادئ البيطري للخدمات الطبية',
                                  style: TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'الرقم الضريبي: 300123456700003 | السجل التجاري: 1010998877',
                                  style: TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 11,
                                    color: AppColors.textGray,
                                  ),
                                ),
                                Text(
                                  'المملكة العربية السعودية - حفر الباطن - حي الصناعية - ش الرئيسي',
                                  style: TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 11,
                                    color: AppColors.textGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Simplified ZATCA QR Code Placeholder
                          Container(
                            width: 64,
                            height: 64,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.qr_code_2, size: 42, color: Colors.black87),
                                Text(
                                  'ZATCA QR',
                                  style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Client & Invoice Metadata Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDetailRow('اسم العميل:', clientName, isBold: true),
                                const SizedBox(height: 4),
                                _buildDetailRow('رقم الجوال:', phone),
                                const SizedBox(height: 4),
                                _buildDetailRow('الخدمة المقدمة:', serviceType),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 60,
                            color: Colors.grey.shade300,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDetailRow('تاريخ الفاتورة:', '$date $time'),
                                const SizedBox(height: 4),
                                _buildDetailRow('اسم الحيوان / المريض:', '$animalName ($species)'),
                                const SizedBox(height: 4),
                                _buildDetailRow('رقم الفاتورة:', invoiceId, isBold: true),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Items Breakdown Table
                    const Text(
                      'تفاصيل الخدمات والأدوية:',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200)),
                        child: Table(
                          columnWidths: const {
                            0: FlexColumnWidth(3),
                            1: FlexColumnWidth(1),
                            2: FlexColumnWidth(1.2),
                            3: FlexColumnWidth(1.5),
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(color: Colors.grey.shade100),
                              children: const [
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text('الخدمة / الصنف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text('الكمية', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text('سعر الوحدة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text('الإجمالي (ر.س)', textAlign: TextAlign.end, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            ...items.map((item) {
                              final name = item['name'] ?? '-';
                              final qty = item['qty'] ?? 1;
                              final unitPrice = (item['unitPrice'] as num?)?.toDouble() ?? 0.0;
                              final total = (item['total'] as num?)?.toDouble() ?? 0.0;
                              return TableRow(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(name, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5)),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text('$qty', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5)),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(unitPrice.toStringAsFixed(2), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5)),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(total.toStringAsFixed(2), textAlign: TextAlign.end, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Financial Totals Summary Box
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 280,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAF9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Column(
                            children: [
                              _buildSummaryLine('المجموع الفرعي (قبل الضريبة):', '${subtotal.toStringAsFixed(2)} ر.س'),
                              if (discount > 0)
                                _buildSummaryLine('الخصم الممنوح:', '- ${discount.toStringAsFixed(2)} ر.س', color: Colors.red),
                              _buildSummaryLine('ضريبة القيمة المضافة (15%):', '${taxAmount.toStringAsFixed(2)} ر.س'),
                              const Divider(height: 12),
                              _buildSummaryLine(
                                'الإجمالي النهائي (شامل الضريبة):',
                                '${grandTotal.toStringAsFixed(2)} ر.س',
                                isBold: true,
                                color: AppColors.primary,
                                fontSize: 13,
                              ),
                              const SizedBox(height: 4),
                              _buildSummaryLine('المبلغ المدفوع:', '${paidAmount.toStringAsFixed(2)} ر.س', color: Colors.green),
                              _buildSummaryLine(
                                'المبلغ المتبقي:',
                                '${remainingAmount.toStringAsFixed(2)} ر.س',
                                isBold: remainingAmount > 0,
                                color: remainingAmount > 0 ? Colors.red.shade700 : Colors.black87,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Payment History Receipts Table (If any)
                    if (paymentHistory.isNotEmpty) ...[
                      const Text(
                        'سجل دفعات التحصيل والإيصالات:',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Column(
                        children: paymentHistory.map<Widget>((pay) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'إيصال: ${pay['receiptNo']} | ${pay['date']}',
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark),
                                ),
                                Text(
                                  'طريقة الدفع: ${pay['method']}',
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                ),
                                Text(
                                  'المبلغ: ${(pay['amount'] as num).toDouble().toStringAsFixed(2)} ر.س',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Dialog Footer Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('جاري إرسال الفاتورة #$invoiceId إلى طابعة الإيصالات...'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    icon: const Icon(Icons.print_rounded, size: 18),
                    label: const Text('طباعة الفاتورة والإيصال', style: TextStyle(fontFamily: 'TajawalM')),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Row(
      children: [
        Text(
          '$label ',
          style: const TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 11.5,
            color: AppColors.textGray,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: isBold ? 'TajawalM' : 'TajawalR',
              fontSize: 11.5,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: AppColors.textDark,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryLine(String label, String value, {bool isBold = false, Color? color, double fontSize = 11.5}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: isBold ? 'TajawalM' : 'TajawalR',
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: AppColors.textDark,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: isBold ? 'TajawalM' : 'TajawalR',
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
