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

class LabInvoiceResultsScreen extends StatefulWidget {
  final ValueChanged<String>? onNavigate;
  const LabInvoiceResultsScreen({super.key, this.onNavigate});

  @override
  State<LabInvoiceResultsScreen> createState() => _LabInvoiceResultsScreenState();
}

class _LabInvoiceResultsScreenState extends State<LabInvoiceResultsScreen> {
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'approved', 'pending', 'rejected'
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _isInvoiceRejected(LabInvoiceLink inv) =>
      inv.labOrders.isNotEmpty &&
      inv.labOrders.every((o) => o.status == SampleStatus.rejected);

  Color _paymentStatusColor(String? status) {
    final s = (status ?? '').trim();
    if (s == 'مدفوعة' || s == 'مسددة' || s.toLowerCase() == 'paid') {
      return Colors.green.shade700;
    }
    if (s.contains('ملغا') || s.contains('مرفوض')) {
      return Colors.red.shade700;
    }
    return Colors.orange.shade800;
  }

  Map<String, dynamic> _resolveTaxInvoiceMap(
    BuildContext context,
    LabInvoiceLink invoice,
  ) {
    final vetInvoices = context.read<VeterinaryProvider>().invoicesList;
    final match = vetInvoices.where((v) => v['id'] == invoice.invoiceId);
    if (match.isNotEmpty) {
      return match.first;
    }
    final netSub = SafeCast.roundMoney(
      invoice.calculatedTotal,
    );
    final total = SafeCast.roundMoney(
      invoice.totalAmount > 0 ? invoice.totalAmount : netSub,
    );
    final vat = total > netSub
        ? SafeCast.roundMoney(total - netSub)
        : SafeCast.roundMoney(netSub * 0.15);
    final grandTotal = total > netSub ? total : SafeCast.roundMoney(netSub + vat);
    final isPaid = (invoice.paymentStatus ?? '') == 'مدفوعة';
    return {
      'id': invoice.invoiceId,
      'clientName': invoice.customerName,
      'phone': invoice.customerPhone,
      'region': invoice.region ?? ClinicIdentity.mainCity,
      'date': SafeCast.formatDate(invoice.date),
      'paymentStatus': invoice.paymentStatus ?? 'غير مدفوعة',
      'paymentMethod': 'نقدي / مدى',
      'headCount': invoice.totalHeadCount,
      'subtotal': netSub,
      'discount': 0.0,
      'taxRate': 0.15,
      'taxAmount': vat,
      'vat': vat,
      'grandTotal': grandTotal,
      'total': grandTotal,
      'paidAmount': isPaid ? grandTotal : 0.0,
      'remainingAmount': isPaid ? 0.0 : grandTotal,
      'items': invoice.labOrders.where((o) => o.status != SampleStatus.rejected)
          .map((o) => {
                'name': 'تحليل: ${o.testCategory} [${o.barcode}]',
                'category': 'المختبر البيطري',
                'qty': o.patientInfo?.headCount ?? 1,
                'unitPrice': SafeCast.roundMoney(
                  o.testPrice / ((o.patientInfo?.headCount ?? 1).clamp(1, 100000)),
                ),
                'total': SafeCast.roundMoney(o.testPrice),
              })
          .toList(),
    };
  }

  String _kbSize(String content) =>
      '${(content.length / 1024).clamp(1, 99999).ceil()} KB';

  void _showPrintReportModal(BuildContext context, LabInvoiceLink original) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) {
        ctx.watch<VeterinaryProvider>();
        final invoice = ctx.watch<LabProvider>().invoices
            .where((i) => i.invoiceId == original.invoiceId).firstOrNull;
        if (invoice == null || invoice.paymentStatus == 'ملغاة') {
          return AlertDialog(title: const Text('الفاتورة لم تعد متاحة'),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق'))]);
        }
        return Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(maxWidth: 980, maxHeight: MediaQuery.of(context).size.height * 0.95),
            width: MediaQuery.of(context).size.width * 0.98,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Modal Top Bar Actions
                LayoutBuilder(
                  builder: (context, modalConstraints) {
                    final titleRow = Row(
                      children: [
                        const Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            invoice.canReleaseResults ? 'معاينة التقرير الطبي البيطري المعتمد والفاتورة' : 'مسودة للمراجعة • النتائج غير معتمدة',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                    final actionButtons = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.teal,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: !invoice.canReleaseResults ? null : () async {
                            final html = LabExportService.buildInvoiceHtml(invoice.releasedResults);
                            final path = await LabExportService.exportInvoiceHtml(invoice);
                            if (context.mounted) {
                              final labProv = context.read<LabProvider>();
                              labProv.recordGeneratedReport(
                                name: 'التقرير الطبي المعتمد - ${invoice.invoiceId}',
                                orderId: invoice.invoiceId,
                                template: 'invoice_report',
                                format: 'HTML/PDF',
                                size: _kbSize(html),
                              );
                              labProv.recordAudit(
                                action: 'PRINT',
                                entityType: 'LabInvoice',
                                entityId: invoice.invoiceId,
                                newValues: {'format': 'HTML/PDF', 'path': path},
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم فتح التقرير القابل للطباعة / حفظ PDF ($path)', style: const TextStyle(fontFamily: 'TajawalM')),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 16),
                          label: const Text('تصدير PDF', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.purple,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: !invoice.canReleaseResults ? null : () async {
                            final path = await LabExportService.exportInvoiceCsv(invoice);
                            if (context.mounted) {
                              final labProv = context.read<LabProvider>();
                              labProv.recordGeneratedReport(
                                name: 'بيانات التحاليل - ${invoice.invoiceId}',
                                orderId: invoice.invoiceId,
                                template: 'csv_export',
                                format: 'CSV',
                                size: '${(invoice.labOrders.length * 2).clamp(1, 999)} KB',
                              );
                              labProv.recordAudit(
                                action: 'PRINT',
                                entityType: 'LabInvoice',
                                entityId: invoice.invoiceId,
                                newValues: {'format': 'CSV/Excel', 'path': path},
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم تصدير ملف CSV متوافق مع Excel ونسخه للحافظة ($path)', style: const TextStyle(fontFamily: 'TajawalM')),
                                  backgroundColor: Colors.deepPurple,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.table_chart_rounded, color: Colors.white, size: 16),
                          label: const Text('تصدير Excel', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.info,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: !invoice.canReleaseResults ? null : () async {
                            final hl7 = LabExportService.buildHl7ForOrders(invoice.releasedResults.labOrders);
                            final path = await LabExportService.exportInvoiceHl7(invoice);
                            if (context.mounted) {
                              final labProv = context.read<LabProvider>();
                              labProv.recordGeneratedReport(
                                name: 'رسالة HL7 ORU^R01 - ${invoice.invoiceId}',
                                orderId: invoice.invoiceId,
                                template: 'hl7_message',
                                format: 'HL7',
                                size: _kbSize(hl7),
                              );
                              labProv.recordAudit(
                                action: 'PRINT',
                                entityType: 'LabInvoice',
                                entityId: invoice.invoiceId,
                                newValues: {'format': 'HL7', 'path': path},
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم تصدير رسالة HL7 ORU^R01 ونسخها للحافظة ($path)', style: const TextStyle(fontFamily: 'TajawalM')),
                                  backgroundColor: Colors.blue,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.integration_instructions_rounded, color: Colors.white, size: 16),
                          label: const Text('HL7 Export', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () async {
                            final taxMap = _resolveTaxInvoiceMap(context, invoice);
                            final html = LabExportService.buildTaxInvoiceHtml(
                              taxMap,
                              linkedLabOrders: invoice.labOrders,
                            );
                            final path = await LabExportService.exportTaxInvoiceHtml(
                              taxMap,
                              linkedLabOrders: invoice.labOrders,
                            );
                            if (context.mounted) {
                              final labProv = context.read<LabProvider>();
                              labProv.recordGeneratedReport(
                                name: 'الفاتورة الضريبية - ${invoice.invoiceId}',
                                orderId: invoice.invoiceId,
                                template: 'tax_invoice',
                                format: 'HTML/PDF',
                                size: _kbSize(html),
                              );
                              labProv.recordAudit(
                                action: 'PRINT',
                                entityType: 'LabInvoice',
                                entityId: invoice.invoiceId,
                                newValues: {'format': 'TaxInvoiceHTML', 'path': path},
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم تجهيز الفاتورة الضريبية المبسطة ($path)', style: const TextStyle(fontFamily: 'TajawalM')),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.print_rounded, color: Colors.white, size: 16),
                          label: const Text('الفاتورة الضريبية', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppColors.textGray),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    );

                    if (modalConstraints.maxWidth < 760) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: titleRow),
                            ],
                          ),
                          const SizedBox(height: 10),
                          actionButtons,
                        ],
                      );
                    }
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: titleRow),
                        const SizedBox(width: 12),
                        actionButtons,
                      ],
                    );
                  },
                ),

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),

                // Printable Certificate Layout
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: _buildProfessionalReport(invoice.canReleaseResults ? invoice.releasedResults : invoice),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      },
    );
  }

  static const Color _alMabadiMaroon = Color(0xFF800020);
  static const Color _alMabadiGreen = Color(0xFF0F6224);

  String _resolveLabBannerTitle(LabInvoiceLink invoice, LabSampleOrder? firstOrder) {
    if (invoice.labOrders.length > 1) {
      return 'تقرير الفحص المخبري الشامل - Laboratory Report';
    }
    switch (firstOrder?.reportTemplateType) {
      case 'general':
      case 'general_panel':
      case 'hematology':
      case 'chemistry':
        return 'تقرير الفحص الشامل - General Analysis Report';
      case 'brucella_elisa':
        return 'تقرير فحص المالطية - Brucella Test Report';
      case 'semen':
        return 'تقرير فحص السائل المنوي - Semen Analysis';
      case 'culture':
        return 'تقرير التزريع البكتيري - Bacteriological Culture Report';
      case 'urine':
        return 'تقرير تحليل البول - Urine Examination Report';
      default:
        return 'تقرير الفحص المخبري - Laboratory Test Report';
    }
  }

  Widget _buildProfessionalReport(LabInvoiceLink invoice) {
    final firstOrder = invoice.labOrders.isNotEmpty ? invoice.labOrders.first : null;
    final patientInfo = firstOrder?.patientInfo;
    final barcode = firstOrder?.barcode ?? invoice.invoiceId;
    final region = invoice.region ?? patientInfo?.region ?? 'حفر الباطن';
    final headCount = invoice.totalHeadCount;
    final dateStr =
        '${invoice.date.year}-${invoice.date.month.toString().padLeft(2, '0')}-${invoice.date.day.toString().padLeft(2, '0')}';

    final matrixRows = LabExportService.buildHerdAnimalMatrix(invoice.labOrders);
    return AlMabadiDocumentFrame(
      bannerTitle: _resolveLabBannerTitle(invoice, firstOrder),
      barcodeValue: barcode,
      qrData:
          'ALMABADI|INV:${invoice.invoiceId}|BARCODE:$barcode|OWNER:${invoice.customerPhone}|HEADS:$headCount|STATUS:${invoice.canReleaseResults ? "APPROVED" : "PENDING"}',
      rightColumnPairs: [
        MapEntry('اسم المالك', invoice.customerName),
        MapEntry('اسم الحيوان / القطيع', patientInfo?.animalName ?? (firstOrder?.patientName ?? '-')),
        MapEntry('فصيلة الحيوان', patientInfo?.species ?? 'غير محدد'),
        MapEntry('المنطقة', region),
        if (headCount > 1 || (patientInfo?.isGroupScope ?? false))
          MapEntry('نطاق الفحص', invoice.scopeLabel),
      ],
      leftColumnPairs: [
        MapEntry('الباركود', barcode),
        MapEntry('جوال المالك', invoice.customerPhone),
        MapEntry('النوع', patientInfo?.gender ?? 'غير محدد'),
        MapEntry('تاريخ الفحص', dateStr),
        if (headCount > 1 || (patientInfo?.isGroupScope ?? false))
          MapEntry('عدد الرؤوس', '$headCount رأس'),
      ],
      directorLabel: 'Lab Director',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFinancialBreakdown(invoice),
          if (matrixRows.length > 1 || matrixRows.any((m) => m.tests.length > 1)) ...[
            const SizedBox(height: 16),
            HerdAnimalsReportTable(matrixRows: matrixRows),
          ],
          const SizedBox(height: 16),
          ..._buildTestPanels(invoice),
          const SizedBox(height: 16),
          _buildPathologistSection(invoice),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, {bool bold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _buildFinancialBreakdown(LabInvoiceLink invoice) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تفاصيل الفحوصات البيطرية وأسعار الفاتورة:',
          style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 700),
            child: Table(
              border: TableBorder.all(color: Colors.grey.shade300, width: 1),
              columnWidths: const {
                0: FlexColumnWidth(0.5),
                1: FlexColumnWidth(3),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(2.5),
                4: FlexColumnWidth(1.5),
                5: FlexColumnWidth(1.5),
                6: FlexColumnWidth(1.5),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08)),
                  children: const [
                    Padding(padding: EdgeInsets.all(10), child: Text('#', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(10), child: Text('الفحص / اللوحة المخبرية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(10), child: Text('الباركود / رمز العينة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(10), child: Text('الجهاز المستخدم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(10), child: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(10), child: Text('السعر (ر.س)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(10), child: Text('عدد البارامترات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                  ],
                ),
                ...invoice.labOrders.asMap().entries.map((entry) {
                  final idx = entry.key + 1;
                  final order = entry.value;
                  return TableRow(
                    children: [
                      Padding(padding: const EdgeInsets.all(10), child: Text('$idx', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                      Padding(padding: const EdgeInsets.all(10), child: Text(order.testCategory, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark))),
                      Padding(padding: const EdgeInsets.all(10), child: Text(order.barcode, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                      Padding(padding: const EdgeInsets.all(10), child: Text(order.deviceName, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5))),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: _buildStatusChip(order),
                      ),
                      Padding(padding: const EdgeInsets.all(10), child: Text('${(order.status == SampleStatus.rejected ? 0.0 : order.testPrice).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.bold))),
                      Padding(padding: const EdgeInsets.all(10), child: Text('${order.results.length} بارامتر', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (bCtx) {
            final taxMap = _resolveTaxInvoiceMap(bCtx, invoice);
            final sub = SafeCast.toDouble(taxMap['subtotal'], invoice.calculatedTotal);
            final rawVat = taxMap['taxAmount'] ?? taxMap['vat'];
            final rate = SafeCast.toDouble(taxMap['taxRate'], 0.15);
            final vat = rawVat != null ? SafeCast.toDouble(rawVat) : SafeCast.roundMoney(sub * rate);
            final rawTotal = taxMap['grandTotal'] ?? taxMap['total'];
            final total = rawTotal != null ? SafeCast.toDouble(rawTotal) : SafeCast.roundMoney(sub + vat);
            final payStatus = (taxMap['paymentStatus'] ?? invoice.paymentStatus ?? 'قيد الدفع').toString();
            final payColor = _paymentStatusColor(payStatus);
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: payColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: payColor.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    'حالة السداد: $payStatus',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: payColor),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      Text('قبل الضريبة: ${sub.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                      Text('الضريبة (${(rate * 100).toStringAsFixed(2)}%): ${vat.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                      const Text('الإجمالي النهائي: ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark)),
                      Text(
                        '${total.toStringAsFixed(2)} ر.س',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatusChip(LabSampleOrder order) {
    final config = switch (order.status) {
      SampleStatus.approved => {'label': 'معتمد ✅', 'color': Colors.green.shade800, 'bg': Colors.green.shade50},
      SampleStatus.pendingApproval => {'label': 'بانتظار الاعتماد ⏳', 'color': Colors.amber.shade900, 'bg': Colors.amber.shade50},
      SampleStatus.pendingDevice => {'label': order.readyForAnalysis ? 'قيد المعالجة' : 'بانتظار السحب', 'color': Colors.blue.shade800, 'bg': Colors.blue.shade50},
      SampleStatus.rejected => {'label': 'مرفوض ❌', 'color': Colors.red.shade800, 'bg': Colors.red.shade50},
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: config['bg'] as Color, borderRadius: BorderRadius.circular(6)),
      child: Text(config['label'] as String, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: config['color'] as Color, fontWeight: FontWeight.bold)),
    );
  }

  // ========== BUILD TEST PANELS BY CATEGORY ==========
  List<Widget> _buildTestPanels(LabInvoiceLink invoice) {
    final panels = <String, List<LabSampleOrder>>{};
    for (final order in invoice.labOrders) {
      final category = _getPanelCategory(order.testCategory);
      panels.putIfAbsent(category, () => []).add(order);
    }

    return panels.entries.map((entry) {
      final panelName = entry.key;
      final orders = entry.value;
      return _buildPanelSection(panelName, orders);
    }).toList();
  }

  String _getPanelCategory(String testCategory) {
    final categoryLower = testCategory.toLowerCase();
    if (categoryLower.contains('كيمياء') || categoryLower.contains('كبد') || categoryLower.contains('كلى') || categoryLower.contains('بيو') || categoryLower.contains('إنزيم') || categoryLower.contains('إلكتروليت')) {
      return '🧪 لوحة الكيمياء الحيوية (Biochemistry Panel)';
    } else if (categoryLower.contains('دم') || categoryLower.contains('cbc') || categoryLower.contains('كامل') || categoryLower.contains('هيمو')) {
      return '🩸 لوحة علم الدم (Hematology / CBC)';
    } else if (categoryLower.contains('بول') || categoryLower.contains('يورن')) {
      return '💧 لوحة تحليل البول (Urinalysis Panel)';
    } else if (categoryLower.contains('ميكرو') || categoryLower.contains('زراعة') || categoryLower.contains('حساسية') || categoryLower.contains('بكتيريا')) {
      return '🦠 لوحة الميكروبيولوجيا (Microbiology C&S)';
    } else if (categoryLower.contains('طفيلي') || categoryLower.contains('دم طفيلي') || categoryLower.contains('براز')) {
      return '🔬 لوحة الطفيليات (Parasitology)';
    } else if (categoryLower.contains('هرمون') || categoryLower.contains('غدة') || categoryLower.contains('تي 4') || categoryLower.contains('كورتيزول')) {
      return '⚗️ لوحة الغدد الصماء (Endocrinology)';
    } else if (categoryLower.contains('مناعة') || categoryLower.contains('بروسيلا') || categoryLower.contains('سيرولوجيا') || categoryLower.contains('أجسام مضادة')) {
      return '🛡️ لوحة المناعة والسيرولوجيا (Immunology/Serology)';
    } else if (categoryLower.contains('سائل منوي') || categoryLower.contains('سائل') || categoryLower.contains('تناسل') || categoryLower.contains('سمن')) {
      return '🧬 تحليل السائل المنوي (Semen Analysis)';
    } else if (categoryLower.contains('باثولوجي') || categoryLower.contains('نسيج') || categoryLower.contains('خزعة')) {
      return '🔬 لوحة الباثولوجيا (Pathology)';
    } else {
      return '📋 فحوصات عامة (General Tests)';
    }
  }

  Widget _buildPanelSection(String panelName, List<LabSampleOrder> orders) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Panel Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10)),
              border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.science_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    panelName,
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey.shade300)),
                  child: Text('${orders.length} عينة', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textGray)),
                ),
              ],
            ),
          ),

          // Orders in this panel
          ...orders.map((order) => _buildOrderResultsInPanel(order)).toList(),
        ],
      ),
    );
  }

  Widget _buildOrderResultsInPanel(LabSampleOrder order) {
    final template = order.reportTemplateType;
    final structured = order.structuredData ?? const <String, dynamic>{};

    return Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order header
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _alMabadiMaroon.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(order.testCategory, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: _alMabadiMaroon)),
                  ),
                ],
              ),
              Text('الحيوان: ${order.patientName}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark)),
              Text('الطبيب: ${order.doctorName}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
              Text('الباركود: ${order.barcode}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: _alMabadiMaroon)),
              Text('الجهاز: ${order.deviceName}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
              _buildStatusChip(order),
            ],
          ),
          const SizedBox(height: 12),

          if (template == 'culture') ...[
            _buildCultureSensitivityReport(order, structured),
          ] else if (template == 'urine') ...[
            _buildUrineExaminationReport(order),
          ] else if (template == 'semen') ...[
            _buildSemenAnalysisReport(order, structured),
          ] else if (template == 'brucella_elisa') ...[
            _buildBrucellaElisaReport(order, structured),
          ] else if (order.results.isEmpty && structured.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber.shade200)),
              child: const Row(
                children: [
                  Icon(Icons.hourglass_top_rounded, color: Colors.amber, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text('نتائج هذا الفحص تحت المعالجة - الجهاز لم يرسل البيانات بعد', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.brown)),
                  ),
                ],
              ),
            ),
          ] else if (order.results.any((r) => r.groupName != null && r.groupName!.isNotEmpty)) ...[
            _buildGroupedGeneralReport(order),
          ] else ...[
            _buildStandardParameterTable(order.results),
          ],

          // Pathologist notes for this order
          if (order.pathologistNotes != null && order.pathologistNotes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.medical_services_outlined, color: Colors.amber, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('التشخيص والتعليق البيطري:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.brown)),
                        const SizedBox(height: 4),
                        Text(order.pathologistNotes!, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.brown)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupedGeneralReport(LabSampleOrder order) {
    final Map<String, List<TestResultParameter>> grouped = {};
    for (final p in order.results) {
      final key = (p.groupName != null && p.groupName!.isNotEmpty) ? p.groupName! : 'نتائج الفحص - General';
      grouped.putIfAbsent(key, () => []).add(p);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        final isParasites = entry.key.toLowerCase().contains('parasite') || entry.key.contains('طفيليات');
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isParasites ? _alMabadiGreen.withValues(alpha: 0.12) : _alMabadiMaroon.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
                ),
                child: Text(
                  entry.key,
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isParasites ? _alMabadiGreen : _alMabadiMaroon,
                  ),
                ),
              ),
              if (isParasites)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: entry.value.map((p) {
                      final isPos = p.isAbnormalQualitative;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isPos ? Colors.red.shade50 : Colors.green.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: isPos ? Colors.red.shade300 : Colors.green.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${p.nameEn} (${p.nameAr}): ', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark)),
                            Text(
                              p.textResult ?? '(- VE)',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isPos ? Colors.red.shade800 : Colors.green.shade800,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                )
              else
                _buildStandardParameterTable(entry.value),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStandardParameterTable(List<TestResultParameter> params) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 640),
        child: Table(
          border: TableBorder.all(color: Colors.grey.shade300, width: 0.8),
          columnWidths: const {
            0: FlexColumnWidth(2.6),
            1: FlexColumnWidth(1.5),
            2: FlexColumnWidth(1.2),
            3: FlexColumnWidth(2.2),
            4: FlexColumnWidth(1.6),
            5: FlexColumnWidth(1.5),
          },
          children: [
            TableRow(
              decoration: BoxDecoration(color: Colors.grey.shade100),
              children: const [
                Padding(padding: EdgeInsets.all(8), child: Text('البارامتر / Parameter', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                Padding(padding: EdgeInsets.all(8), child: Text('النتيجة Result', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                Padding(padding: EdgeInsets.all(8), child: Text('الوحدة Unit', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                Padding(padding: EdgeInsets.all(8), child: Text('المعدل المرجعي Normal', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                Padding(padding: EdgeInsets.all(8), child: Text('المؤشر / Flag', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                Padding(padding: EdgeInsets.all(8), child: Text('ملاحظات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              ],
            ),
            ...params.map((param) {
              if (param.isQualitative) {
                final isAbnormal = param.isAbnormalQualitative;
                final flagColor = isAbnormal ? Colors.red.shade800 : _alMabadiGreen;
                return TableRow(
                  decoration: BoxDecoration(color: isAbnormal ? Colors.red.shade50 : Colors.white),
                  children: [
                    Padding(padding: const EdgeInsets.all(8), child: Text('${param.nameAr} (${param.nameEn})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    Padding(padding: const EdgeInsets.all(8), child: Text(param.textResult ?? '-', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: flagColor))),
                    Padding(padding: const EdgeInsets.all(8), child: Text(param.unit, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5))),
                    const Padding(padding: EdgeInsets.all(8), child: Text('وصفي / سليم', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray))),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(color: flagColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                        child: Text(param.statusLabel ?? (isAbnormal ? 'غير طبيعي' : 'سليمة'), style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, fontWeight: FontWeight.bold, color: flagColor)),
                      ),
                    ),
                    Padding(padding: const EdgeInsets.all(8), child: Text(param.notes?.isNotEmpty == true ? param.notes! : '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray))),
                  ],
                );
              }

              final status = param.status;
              final isCritical = status == ParameterStatus.critical;
              final isHigh = status == ParameterStatus.high;
              final isLow = status == ParameterStatus.low;

              Color flagColor;
              String flagText;
              String arrowText = '';
              if (isCritical) {
                flagColor = Colors.red.shade900;
                flagText = 'حرج CRITICAL';
                arrowText = param.value > param.maxRef ? ' ↑↑' : ' ↓↓';
              } else if (isHigh) {
                flagColor = Colors.red.shade800;
                flagText = 'مرتفع HIGH ↑';
                arrowText = ' ↑';
              } else if (isLow) {
                flagColor = Colors.amber.shade900;
                flagText = 'منخفض LOW ↓';
                arrowText = ' ↓';
              } else {
                flagColor = _alMabadiGreen;
                flagText = 'طبيعي NORMAL';
              }

              return TableRow(
                decoration: isCritical ? BoxDecoration(color: Colors.red.shade50) : const BoxDecoration(color: Colors.white),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('${param.nameEn} - ${param.nameAr} (${param.code})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      '${param.value}$arrowText',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isCritical || isHigh ? Colors.red.shade800 : (isLow ? Colors.amber.shade900 : AppColors.textDark),
                      ),
                    ),
                  ),
                  Padding(padding: const EdgeInsets.all(8), child: Text(param.unit, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  Padding(padding: const EdgeInsets.all(8), child: Text('${param.minRef} - ${param.maxRef}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(color: flagColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(5), border: Border.all(color: flagColor.withValues(alpha: 0.3))),
                      child: Text(flagText, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, fontWeight: FontWeight.bold, color: flagColor)),
                    ),
                  ),
                  Padding(padding: const EdgeInsets.all(8), child: Text(param.notes ?? '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray))),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCultureSensitivityReport(LabSampleOrder order, Map<String, dynamic> structured) {
    final sample = structured['sample']?.toString() ?? 'Swab';
    final resultType = structured['resultType']?.toString() ?? 'Aerobic';
    final colonyCount = structured['colonyCount']?.toString() ?? '-';
    final organismA = (structured['organismA'] ?? structured['organism'])?.toString() ?? '-';
    final organismB = structured['organismB']?.toString() ?? '-';
    final sensitive = List<String>.from(structured['sensitive'] ?? const []);
    final moderate = List<String>.from(structured['moderate'] ?? const []);
    final resistant = List<String>.from(structured['resistant'] ?? const []);
    final maxRows = [sensitive.length, moderate.length, resistant.length].fold<int>(0, (m, v) => v > m ? v : m);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: _alMabadiMaroon,
              borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
            ),
            child: const Text(
              'تقرير التزريع البكتيري واختبار الحساسية (Bacterial Culture & Sensitivity Report)',
              style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                _buildDetailItem('نوع العينة (Sample)', sample, bold: true),
                _buildDetailItem('النتيجة (Result)', resultType),
                _buildDetailItem('التعداد البكتيري (Colony Count)', colonyCount),
                _buildDetailItem('الميكروب A (Organism A)', organismA, bold: true),
                if (organismB != '-' && organismB.isNotEmpty)
                  _buildDetailItem('الميكروب B (Organism B)', organismB),
              ],
            ),
          ),
          if (maxRows > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Table(
                border: TableBorder.all(color: Colors.grey.shade300),
                children: [
                  TableRow(
                    children: [
                      Container(
                        color: _alMabadiGreen.withValues(alpha: 0.14),
                        padding: const EdgeInsets.all(8),
                        child: const Text('حساس (Sensitive)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: _alMabadiGreen)),
                      ),
                      Container(
                        color: Colors.amber.shade50,
                        padding: const EdgeInsets.all(8),
                        child: Text('متوسط (Moderate)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.amber.shade900)),
                      ),
                      Container(
                        color: Colors.red.shade50,
                        padding: const EdgeInsets.all(8),
                        child: Text('مقاوم (Resistant)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.red.shade900)),
                      ),
                    ],
                  ),
                  ...List.generate(maxRows, (i) {
                    return TableRow(
                      children: [
                        Padding(padding: const EdgeInsets.all(8), child: Text(i < sensitive.length ? sensitive[i] : '-', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark))),
                        Padding(padding: const EdgeInsets.all(8), child: Text(i < moderate.length ? moderate[i] : '-', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark))),
                        Padding(padding: const EdgeInsets.all(8), child: Text(i < resistant.length ? resistant[i] : '-', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                      ],
                    );
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUrineExaminationReport(LabSampleOrder order) {
    final Map<String, List<TestResultParameter>> grouped = {};
    for (final p in order.results) {
      final key = p.groupName ?? 'URINE EXAMINATION';
      grouped.putIfAbsent(key, () => []).add(p);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: grouped.entries.map((entry) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: _alMabadiMaroon.withValues(alpha: 0.12),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
                ),
                child: Text(entry.key, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: _alMabadiMaroon)),
              ),
              Table(
                border: TableBorder.all(color: Colors.grey.shade300, width: 0.8),
                columnWidths: const {
                  0: FlexColumnWidth(2.6),
                  1: FlexColumnWidth(1.5),
                  2: FlexColumnWidth(1.8),
                  3: FlexColumnWidth(1.2),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey.shade100),
                    children: const [
                      Padding(padding: EdgeInsets.all(8), child: Text('الفحص (Test)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                      Padding(padding: EdgeInsets.all(8), child: Text('النتيجة (Result)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                      Padding(padding: EdgeInsets.all(8), child: Text('المعدل الطبيعي (Ref. Range)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                      Padding(padding: EdgeInsets.all(8), child: Text('الحالة (Status)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                    ],
                  ),
                  ...entry.value.map((p) {
                    final isAbn = p.isAbnormalQualitative;
                    final statusStr = p.statusLabel ?? (isAbn ? 'مصابة' : 'سليمة');
                    final c = isAbn ? Colors.red.shade800 : _alMabadiGreen;
                    return TableRow(
                      decoration: BoxDecoration(color: isAbn ? Colors.red.shade50 : Colors.white),
                      children: [
                        Padding(padding: const EdgeInsets.all(8), child: Text('${p.nameEn} (${p.nameAr})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                        Padding(padding: const EdgeInsets.all(8), child: Text(p.textResult ?? p.value.toString(), style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: c))),
                        Padding(padding: const EdgeInsets.all(8), child: Text(p.notes ?? '${p.minRef} - ${p.maxRef}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray))),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(5)),
                            child: Text(statusStr, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, fontWeight: FontWeight.bold, color: c)),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSemenAnalysisReport(LabSampleOrder order, Map<String, dynamic> structured) {
    final sections = <String, dynamic>{
      'تقييم الخصوبة العامة (Breeding Soundness)': structured['breedingSoundness'],
      'فحص الجهاز التناسلي (Genital System)': structured['genitalSystem'],
      'الفحص الظاهري للسائل المنوي (Semen Macroscopically)': structured['macroscopic'],
      'الفحص المجهري للسائل المنوي (Semen Microscopically)': structured['microscopic'],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...sections.entries.where((e) => e.value is Map).map((entry) {
          final map = Map<String, dynamic>.from(entry.value as Map);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: _alMabadiMaroon.withValues(alpha: 0.1), borderRadius: const BorderRadius.vertical(top: Radius.circular(7))),
                  child: Text(entry.key, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: _alMabadiMaroon)),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: map.entries.map((kv) => _buildDetailItem(kv.key, kv.value.toString(), bold: true)).toList(),
                  ),
                ),
              ],
            ),
          );
        }),
        if (order.results.isNotEmpty) _buildStandardParameterTable(order.results),
      ],
    );
  }

  Widget _buildBrucellaElisaReport(LabSampleOrder order, Map<String, dynamic> structured) {
    final samples = List<Map<String, dynamic>>.from(
      (structured['samples'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)),
    );
    final assayTitle = (structured['assayTitle'] ?? structured['testItem'])?.toString() ?? 'تقرير فحص المالطية / ELISA (Brucella & Microplate Assay)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (samples.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: const BoxDecoration(color: _alMabadiMaroon, borderRadius: BorderRadius.vertical(top: Radius.circular(7))),
                  child: Text(assayTitle, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                Table(
                  border: TableBorder.all(color: Colors.grey.shade300, width: 0.8),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(color: Colors.grey.shade100),
                      children: const [
                        Padding(padding: EdgeInsets.all(8), child: Text('Sample No', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                        Padding(padding: EdgeInsets.all(8), child: Text('Animal ID', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                        Padding(padding: EdgeInsets.all(8), child: Text('Result (النتيجة)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                        Padding(padding: EdgeInsets.all(8), child: Text('Incidence Rate / S/P%', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                      ],
                    ),
                    ...samples.map((s) {
                      final resStr = s['result']?.toString() ?? '-';
                      final isPos = resStr.contains('مصاب') || resStr.toUpperCase().contains('POS') || resStr.contains('+VE');
                      return TableRow(
                        decoration: BoxDecoration(color: isPos ? Colors.red.shade50 : Colors.white),
                        children: [
                          Padding(padding: const EdgeInsets.all(8), child: Text(s['sampleNo']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                          Padding(padding: const EdgeInsets.all(8), child: Text(s['animalId']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(resStr, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: isPos ? Colors.red.shade800 : _alMabadiGreen)),
                          ),
                          Padding(padding: const EdgeInsets.all(8), child: Text(s['incidenceRate']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                        ],
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        if (order.results.isNotEmpty) _buildStandardParameterTable(order.results),
      ],
    );
  }

  Widget _buildPathologistSection(LabInvoiceLink invoice) {
    final ordersWithNotes = invoice.labOrders.where((o) => o.pathologistNotes != null && o.pathologistNotes!.isNotEmpty).toList();

    if (ordersWithNotes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'التقرير التشخيصي الشامل (Pathologist Comprehensive Interpretation):',
          style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.amber.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.medical_services_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Text('تفسير النتائج والتوصيات السريرية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Colors.brown)),
                ],
              ),
              const SizedBox(height: 16),
              ...ordersWithNotes.map((order) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('فحص: ${order.testCategory} - الحيوان: ${order.patientName}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 4),
                    Text(order.pathologistNotes!, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.brown, height: 1.5)),
                  ],
                ),
              )),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final invoices = labProv.invoices.where((i) => i.paymentStatus != 'ملغاة').toList();

    final filtered = invoices.where((inv) {
      final query = _searchQuery.toLowerCase();
      final matchesSearch = query.isEmpty ||
          inv.invoiceId.toLowerCase().contains(query) ||
          inv.customerName.toLowerCase().contains(query) ||
          inv.customerPhone.toLowerCase().contains(query) ||
          inv.labOrders.any((o) =>
              o.patientName.toLowerCase().contains(query) ||
              o.barcode.toLowerCase().contains(query) ||
              o.testCategory.toLowerCase().contains(query) ||
              o.doctorName.toLowerCase().contains(query) ||
              (o.patientInfo?.animalName.toLowerCase().contains(query) ?? false));

      if (_statusFilter == 'approved') {
        return matchesSearch && inv.canReleaseResults;
      } else if (_statusFilter == 'pending') {
        return matchesSearch && !inv.canReleaseResults && !_isInvoiceRejected(inv);
      } else if (_statusFilter == 'rejected') {
        return matchesSearch && _isInvoiceRejected(inv);
      }
      return matchesSearch;
    }).toList();

    final totalInvoicesCount = invoices.length;
    final approvedCount = invoices.where((i) => i.canReleaseResults).length;
    final rejectedCount = invoices.where(_isInvoiceRejected).length;
    final pendingCount = totalInvoicesCount - approvedCount - rejectedCount;
    final totalRevenue = invoices
        .where((i) => !_isInvoiceRejected(i) && !(i.paymentStatus ?? '').contains('ملغا'))
        .fold(0.0, (sum, i) => sum + i.totalAmount);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 700;
          final isMedium = constraints.maxWidth < 1100;

          return Padding(
            padding: EdgeInsets.all(isNarrow ? 12 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Screen Title & Description Header
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'فواتير ونتائج التحاليل البيطرية (Vet Lab Invoices & LIS Reports)',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'ربط العمليات المخبرية بالفواتير، واستعراض نتائج الحيوانات المرضى وطباعة التقرير الطبي المعتمد للعميل',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Statistics Cards
                if (isNarrow)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisExtent: 86,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      _buildStatCard('إجمالي الفواتير', '$totalInvoicesCount فاتورة', Icons.receipt_long_rounded, AppColors.primary),
                      _buildStatCard('التقارير المعتمدة', '$approvedCount تقرير', Icons.check_circle_rounded, Colors.green.shade700),
                      _buildStatCard('الفحوصات المعلقة', '$pendingCount فحص', Icons.hourglass_top_rounded, Colors.amber.shade800),
                      _buildStatCard('إيرادات المختبر', '${totalRevenue.toStringAsFixed(2)} ر.س', Icons.monetization_on_rounded, Colors.teal.shade800),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('إجمالي فواتير التحاليل', '$totalInvoicesCount فاتورة', Icons.receipt_long_rounded, AppColors.primary)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildStatCard('التقارير المعتمدة والمكتملة', '$approvedCount تقرير', Icons.check_circle_rounded, Colors.green.shade700)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildStatCard('الفحوصات المعلقة تحت الإجراء', '$pendingCount فحص', Icons.hourglass_top_rounded, Colors.amber.shade800)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildStatCard('إجمالي إيرادات المختبر البيطري', '${totalRevenue.toStringAsFixed(2)} ر.س', Icons.monetization_on_rounded, Colors.teal.shade800)),
                    ],
                  ),

                const SizedBox(height: 18),

                // Search & Filter Toolbar
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: isNarrow ? double.infinity : 380,
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _searchQuery = v.trim()),
                        decoration: InputDecoration(
                          hintText: 'بحث برقم الفاتورة، العميل، الحيوان، أو الباركود...',
                          hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                          prefixIcon: const Icon(Icons.search, color: AppColors.textGray, size: 18),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),

                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _buildFilterChip('الكل ($totalInvoicesCount)', 'all'),
                        _buildFilterChip('المعتمدة ✅ ($approvedCount)', 'approved'),
                        _buildFilterChip('المعلقة ⏳ ($pendingCount)', 'pending'),
                        _buildFilterChip('المرفوضة ❌ ($rejectedCount)', 'rejected'),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Scrollable Alerts & Invoices Cards List
                Expanded(
                  child: ListView(
                    children: [
                      DepartmentPendingAlertsSummary(
                        stageKey: 'lab',
                        stageLabel: 'المختبر البيطري',
                        onNavigate: widget.onNavigate,
                      ),
                      if (filtered.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.inventory_2_outlined, size: 56, color: Colors.grey.shade400),
                                const SizedBox(height: 16),
                                const Text('لا توجد فواتير مربوطة بتحاليل بيطرية مطابقة للبحث', style: TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textGray)),
                                const SizedBox(height: 8),
                                const Text('جرب تعديل البحث أو تغيير الفلتر', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                        )
                      else
                        ...filtered.map((inv) => _buildInvoiceCard(inv, isMedium, isNarrow)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInvoiceCard(LabInvoiceLink inv, bool isMedium, bool isNarrow) {
    final isAllApproved = inv.canReleaseResults;
    final needsCollection = inv.labOrders.any((o) => !o.readyForAnalysis);
    final action = needsCollection ? 'استلام العينات' : (_isInvoiceRejected(inv) ? 'مراجعة الرفض' : 'مراجعة النتائج');
    final firstOrder = inv.labOrders.isNotEmpty ? inv.labOrders.first : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(isNarrow ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isAllApproved ? Colors.green.shade200 : Colors.amber.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: isMedium
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isAllApproved ? Colors.green.shade50 : Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: isAllApproved ? Colors.green.shade700 : Colors.amber.shade900,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            'الفاتورة رقم: ${inv.invoiceId}',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                            child: Text('العيادة: ${inv.referenceVetClinic ?? "الرئيسية"}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusPill(inv),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Text(
                  'العميل: ${inv.customerName} | الجوال: ${inv.customerPhone}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark),
                ),
                if (firstOrder != null && firstOrder.patientInfo != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.pets, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'الحيوان: ${firstOrder.patientInfo!.animalName} (${firstOrder.patientInfo!.species} - ${firstOrder.patientInfo!.breed})',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'الفحوصات (${inv.labOrders.length} عينة / ${inv.totalHeadCount} رأس): ${inv.labOrders.map((o) => o.testCategory).toSet().join(" ، ")}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('الإجمالي: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                        Text(
                          '${inv.totalAmount.toStringAsFixed(2)} ر.س',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          inv.paymentStatus ?? 'قيد الدفع',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 10.5,
                            color: _paymentStatusColor(inv.paymentStatus),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (!isAllApproved && widget.onNavigate != null)
                          OutlinedButton.icon(
                            onPressed: () => widget.onNavigate!(needsCollection ? 'lab_reception' : 'lab_verification'),
                            icon: const Icon(Icons.verified_user_outlined, size: 15),
                            label: Text(action, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                          ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isAllApproved ? AppColors.primary : Colors.grey.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _showPrintReportModal(context, inv),
                          icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 15),
                          label: const Text(
                            'معاينة وتفريغ التقرير',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isAllApproved ? Colors.green.shade50 : Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: isAllApproved ? Colors.green.shade700 : Colors.amber.shade900,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            'الفاتورة رقم: ${inv.invoiceId}',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                            child: Text('العيادة: ${inv.referenceVetClinic ?? "الرئيسية"}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'العميل: ${inv.customerName} | الجوال: ${inv.customerPhone}',
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (firstOrder != null && firstOrder.patientInfo != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.pets, size: 14, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'الحيوان: ${firstOrder.patientInfo!.animalName} (${firstOrder.patientInfo!.species} - ${firstOrder.patientInfo!.breed})',
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'عدد العينات: ${inv.labOrders.length} (${inv.scopeLabel})',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الفحوصات: ${inv.labOrders.map((o) => o.testCategory).toSet().join(" ، ")}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                      const SizedBox(height: 4),
                      ServicePendingAlertsBanner(
                        invoiceId: inv.invoiceId,
                        compact: true,
                        highlightStageKey: 'lab',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إجمالي القيمة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    Text(
                      '${inv.totalAmount.toStringAsFixed(2)} ر.س',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Text(
                      inv.paymentStatus ?? 'قيد الدفع',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 10,
                        color: _paymentStatusColor(inv.paymentStatus),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                _buildStatusPill(inv),
                const SizedBox(width: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (!isAllApproved && widget.onNavigate != null)
                      OutlinedButton.icon(
                        onPressed: () => widget.onNavigate!(needsCollection ? 'lab_reception' : 'lab_verification'),
                        icon: const Icon(Icons.verified_user_outlined, size: 15),
                        label: Text(action, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                      ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAllApproved ? AppColors.primary : Colors.grey.shade700,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _showPrintReportModal(context, inv),
                      icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 16),
                      label: const Text(
                        'معاينة وطباعة التقرير',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildStatusPill(LabInvoiceLink inv) {
    final isAllApproved = inv.canReleaseResults;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isAllApproved ? Colors.green.shade50 : Colors.amber.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isAllApproved ? Colors.green.shade300 : Colors.amber.shade300),
      ),
      child: Text(
        isAllApproved ? 'معتمد ✅' : _isInvoiceRejected(inv) ? 'مرفوضة' :
            inv.labOrders.any((o) => !o.readyForAnalysis) ? 'بانتظار السحب' : 'تحت الإجراء ⏳',
        style: TextStyle(
          fontFamily: 'TajawalM',
          fontSize: 11.5,
          color: isAllApproved ? Colors.green.shade800 : Colors.amber.shade900,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final active = _statusFilter == key;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: active ? Colors.white : AppColors.textDark)),
      selected: active,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.grey.shade100,
      onSelected: (_) => setState(() => _statusFilter = key),
    );
  }
}
