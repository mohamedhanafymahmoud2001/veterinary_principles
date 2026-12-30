import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/al_mabadi_document_frame.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/invoice_journey_tracker.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';

class TaxInvoiceReceiptDialog extends StatelessWidget {
  final Map<String, dynamic> invoice;
  final void Function(
    String route, {
    Map<String, dynamic>? visitData,
    Map<String, dynamic>? pharmacyOrder,
  })? onNavigateToModule;

  const TaxInvoiceReceiptDialog({
    super.key,
    required this.invoice,
    this.onNavigateToModule,
  });

  @override
  Widget build(BuildContext context) {
    final String rawId = (invoice['id'] ?? 'INV-000').toString();
    Map<String, dynamic> liveInvoice = invoice;
    List<LabSampleOrder> linkedLabOrders = const [];
    try {
      final vetProv = Provider.of<VeterinaryProvider>(context);
      liveInvoice = vetProv.findInvoiceById(rawId) ?? invoice;
    } catch (_) {}
    try {
      final labProv = Provider.of<LabProvider>(context);
      linkedLabOrders = labProv.orders.where((o) => o.invoiceId == rawId).toList();
    } catch (_) {}
    final labMatrix = LabExportService.buildHerdAnimalMatrix(linkedLabOrders);

    final String invoiceId = (liveInvoice['id'] ?? rawId).toString();
    final String date = (liveInvoice['date'] ?? '').toString();
    final String time = (liveInvoice['time'] ?? '').toString();
    final String clientName = (liveInvoice['clientName'] ?? 'عميل افتراضي').toString();
    final String phone = (liveInvoice['phone'] ?? '-').toString();
    final String animalName = (liveInvoice['animalName'] ?? '-').toString();
    final String species = (liveInvoice['species'] ?? '-').toString();
    final String region = (liveInvoice['region'] ?? 'حفر الباطن').toString();
    final String barcode = (liveInvoice['barcode'] ?? invoiceId).toString();
    final String serviceType = (liveInvoice['serviceType'] ?? 'خدمات بيطرية ومخبرية').toString();
    final int headCount = ((liveInvoice['headCount'] as num?) ?? 1).toInt().clamp(1, 100000);
    final String animalScope = (liveInvoice['animalScope'] ?? (headCount > 1 ? 'herd' : 'single')).toString();
    final String scopeLabel = (liveInvoice['scopeLabel'] ??
            (animalScope == 'all'
                ? 'جميع حيوانات العميل ($headCount رأس)'
                : (animalScope == 'herd' || headCount > 1 ? 'قطيع ($headCount رأس)' : 'حيوان واحد')))
        .toString();
    final List items = (liveInvoice['items'] as List?) ?? [];
    final double subtotal = (liveInvoice['subtotal'] as num?)?.toDouble() ?? 0.0;
    final double discount = (liveInvoice['discount'] as num?)?.toDouble() ?? 0.0;
    final double taxAmount = (liveInvoice['taxAmount'] as num?)?.toDouble() ?? 0.0;
    final double grandTotal = (liveInvoice['grandTotal'] as num?)?.toDouble() ?? 0.0;
    final double paidAmount = (liveInvoice['paidAmount'] as num?)?.toDouble() ?? 0.0;
    final double remainingAmount = (liveInvoice['remainingAmount'] as num?)?.toDouble() ?? 0.0;
    final String paymentStatus = (liveInvoice['paymentStatus'] ?? 'غير مدفوعة').toString();
    final List paymentHistory = (liveInvoice['paymentHistory'] as List?) ?? [];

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
        constraints: BoxConstraints(
          maxWidth: 740,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        width: MediaQuery.of(context).size.width * 0.94,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Top Action Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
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
                      Flexible(
                        child: Text(
                          'فاتورة ضريبية مبسطة #$invoiceId',
                          style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        showInvoiceJourneyDialog(
                          context,
                          invoice: liveInvoice,
                          onNavigate: onNavigateToModule,
                        );
                      },
                      icon: const Icon(Icons.route_outlined, size: 17, color: Color(0xFF1E3A8A)),
                      label: const Text(
                        'تتبع المسار',
                        style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF1E3A8A)),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: InvoicePipelineChips(
                invoice: liveInvoice,
                onTap: () {
                  Navigator.of(context).pop();
                  showInvoiceJourneyDialog(
                    context,
                    invoice: liveInvoice,
                    onNavigate: onNavigateToModule,
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            if ((liveInvoice['completedActions'] as List? ?? const []).isNotEmpty) ...[
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: (liveInvoice['completedActions'] as List)
                      .map((act) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green.shade300),
                            ),
                            child: Text('✓ $act', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: Color(0xFF166534))),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 8),
            ],
            ServicePendingAlertsBanner(
              invoice: liveInvoice,
              highlightStageKey: 'reception',
              onNavigate: onNavigateToModule == null
                  ? null
                  : (route) {
                      Navigator.of(context).pop();
                      onNavigateToModule!(route);
                    },
            ),
            const Divider(height: 20),
            // Printable Content Area
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: AlMabadiDocumentFrame(
                  bannerTitle: 'فاتورة ضريبية مبسطة - Simplified Tax Invoice',
                  barcodeValue: barcode,
                  qrData: ZatcaQrHelper.encodeTlvBase64(
                    sellerName: ClinicIdentity.nameAr,
                    vatNumber: ClinicIdentity.vatNumber,
                    timestamp: DateTime.tryParse(date) ?? DateTime.now(),
                    totalWithVat: grandTotal,
                    vatAmount: taxAmount,
                  ),
                  rightColumnPairs: [
                    MapEntry('اسم المالك / العميل', clientName),
                    MapEntry('اسم الحيوان / القطيع', animalName),
                    MapEntry('نطاق الفاتورة', scopeLabel),
                    MapEntry('المنطقة', region),
                  ],
                  leftColumnPairs: [
                    MapEntry('رقم الفاتورة', invoiceId),
                    MapEntry('جوال العميل', phone),
                    MapEntry('الفصيلة / العدد', '$species${headCount > 1 ? " ($headCount رأس)" : ""}'),
                    MapEntry('تاريخ الفاتورة', '$date $time'.trim()),
                  ],
                  directorLabel: 'المحاسب / الإدارة المالية',
                  notesText:
                      'فاتورة ضريبية مبسطة صادرة إلكترونياً عن مختبر وعيادة المبادئ البيطري (الرقم الضريبي: ${ClinicIdentity.vatNumber}). حالة السداد: $paymentStatus.',
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                          constraints: const BoxConstraints(maxWidth: 340, minWidth: 220),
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
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 10,
                              runSpacing: 4,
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
                    if (labMatrix.length > 1 || labMatrix.any((m) => m.tests.length > 1)) ...[
                      const SizedBox(height: 16),
                      HerdAnimalsReportTable(matrixRows: labMatrix),
                    ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Dialog Footer Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final path = await LabExportService.exportTaxInvoiceHtml(
                        {
                          'id': invoiceId,
                          'customer': clientName,
                          'phone': phone,
                          'region': region,
                          'animal': animalName,
                          'species': species,
                          'animalScope': animalScope,
                          'headCount': headCount,
                          'scopeLabel': scopeLabel,
                          'serviceType': serviceType,
                          'date': '$date $time'.trim(),
                          'status': paymentStatus,
                          'method': paymentHistory.isNotEmpty
                              ? (paymentHistory.last['method'] ?? 'نقدي / شبكة')
                              : 'نقدي / شبكة',
                          'subtotal': subtotal,
                          'vat': taxAmount,
                          'discount': discount,
                          'total': grandTotal,
                          'items': items,
                        },
                        linkedLabOrders: linkedLabOrders,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('تم تجهيز وفتح الفاتورة الضريبية #$invoiceId للطباعة ($path)'),
                          backgroundColor: const Color(0xFF0F6224),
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

  Widget _buildSummaryLine(String label, String value, {bool isBold = false, Color? color, double fontSize = 11.5}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: isBold ? 'TajawalM' : 'TajawalR',
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: AppColors.textDark,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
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
