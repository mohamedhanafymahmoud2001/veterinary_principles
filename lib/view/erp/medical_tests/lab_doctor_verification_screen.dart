import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/al_mabadi_document_frame.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/invoice_journey_tracker.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../models/lab_models_enhanced.dart' show SamplePriority;
import '../../../prov/accounting_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../../../services/lab_erp_workflow.dart';
import '../erp_shared_widgets.dart';
import 'lab_measured_result_dialog.dart';

class LabDoctorVerificationScreen extends StatefulWidget {
  final ValueChanged<String>? onNavigate;
  const LabDoctorVerificationScreen({super.key, this.onNavigate});

  @override
  State<LabDoctorVerificationScreen> createState() => _LabDoctorVerificationScreenState();
}

class _LabDoctorVerificationScreenState extends State<LabDoctorVerificationScreen> {
  String _filterStatus = 'open';
  String _searchQuery = '';

  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _doctorNameCtrl =
      TextEditingController(text: 'د. طارق الحكيم (استشاري التحاليل البيطرية)');

  @override
  void dispose() {
    _searchCtrl.dispose();
    _doctorNameCtrl.dispose();
    super.dispose();
  }

  LabErpWorkflow _workflow(BuildContext context) => LabErpWorkflow(
    lab: context.read<LabProvider>(),
    veterinary: context.read<VeterinaryProvider>(),
    accounting: context.read<AccountingProvider>(),
  );

  Widget _buildStructuredDataPreview(LabSampleOrder order) {
    final sd = order.structuredData;
    if (sd == null || sd.isEmpty) return const SizedBox.shrink();

    final tmpl = order.reportTemplateType ?? '';
    if (tmpl == 'culture') {
      final sensitive = List<String>.from(sd['sensitive'] ?? const []);
      final moderate = List<String>.from(sd['moderate'] ?? const []);
      final resistant = List<String>.from(sd['resistant'] ?? const []);
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('نتيجة التزريع البكتيري والحساسية:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Color(0xFF800020))),
            const SizedBox(height: 6),
            Text('العينة: ${sd['sample'] ?? '-'}  |  الميكروب: ${sd['organismA'] ?? sd['organism'] ?? '-'}  |  التعداد: ${sd['colonyCount'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
            const SizedBox(height: 4),
            Text('حساس (Sensitive): ${sensitive.join('، ')}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Color(0xFF0F6224))),
            if (moderate.isNotEmpty) Text('متوسط (Moderate): ${moderate.join('، ')}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.orange)),
            if (resistant.isNotEmpty) Text('مقاوم (Resistant): ${resistant.join('، ')}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.red)),
          ],
        ),
      );
    }

    if (tmpl == 'brucella_elisa') {
      final samples = (sd['samples'] as List?) ?? const [];
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text((sd['assayTitle'] ?? sd['testItem'])?.toString() ?? 'نتائج فحص ELISA / المالطية', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Color(0xFF800020))),
            const SizedBox(height: 6),
            ...samples.map((s) {
              final row = s is Map ? s : const {};
              final res = row['result']?.toString() ?? '-';
              final isSick = res.contains('مصاب') || res.contains('Positive');
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  'عينة ${row['sampleNo'] ?? '-'} | معرف الحيوان: ${row['animalId'] ?? '-'} | النتيجة: $res | النسبة: ${row['incidenceRate'] ?? '-'}',
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: isSick ? Colors.red.shade700 : const Color(0xFF0F6224)),
                ),
              );
            }),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: sd.entries.map((e) => Text('${e.key}: ${e.value}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5))).toList(),
      ),
    );
  }

  void _showOfficialSampleReportModal(BuildContext context, LabSampleOrder order) {
    final labProv = context.read<LabProvider>();
    final matchingInv = labProv.invoices.where((i) => i.invoiceId == order.invoiceId).toList();
    final invLink = matchingInv.isNotEmpty
        ? matchingInv.first
        : LabInvoiceLink(
            invoiceId: order.invoiceId,
            customerName: order.patientName,
            customerPhone: '-',
            date: order.orderDate,
            totalAmount: order.testPrice,
            labOrders: [order],
          );

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 820,
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf_rounded, color: AlMabadiPalette.maroon),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'التقرير الرسمي - ${order.barcode}',
                          style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        flex: 0,
                        child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AlMabadiPalette.maroon, foregroundColor: Colors.white),
                        onPressed: () async {
                          final htmlPreview = LabExportService.buildInvoiceHtml(invLink);
                          final path = await LabExportService.exportInvoiceHtml(invLink);
                          if (!ctx.mounted) return;
                          labProv.recordGeneratedReport(
                            name: 'تقرير ${order.testCategory} - ${order.barcode}',
                            orderId: order.id,
                            template: order.reportTemplateType ?? 'standard',
                            format: 'HTML/PDF',
                            size: '${(htmlPreview.length / 1024).clamp(1, 99999).ceil()} KB',
                          );
                          labProv.recordAudit(
                            action: 'PRINT',
                            entityType: 'LabOrder',
                            entityId: order.barcode,
                            newValues: {'invoiceId': order.invoiceId, 'path': path},
                          );
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text('تم تصدير التقرير الرسمي PDF/HTML: $path'),
                              backgroundColor: const Color(0xFF0F6224),
                            ),
                          );
                        },
                        icon: const Icon(Icons.print_rounded, size: 16),
                        label: const Text('طباعة / PDF', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Builder(
                      builder: (_) {
                        final invoiceOrders = invLink.labOrders.isNotEmpty ? invLink.labOrders : [order];
                        final matrixRows = LabExportService.buildHerdAnimalMatrix(invoiceOrders);
                        return AlMabadiDocumentFrame(
                          bannerTitle: '${order.testCategory} - General Analysis Report',
                          barcodeValue: order.barcode,
                          qrData: 'ALMABADI|INV:${order.invoiceId}|BARCODE:${order.barcode}',
                          rightColumnPairs: [
                            MapEntry('الباركــــــــــــــــود', order.barcode),
                            MapEntry('اســــم الحيـوان', order.patientInfo?.animalName ?? order.patientName),
                            MapEntry('فصيلة الحيوان', order.speciesOrType),
                            if ((order.patientInfo?.headCount ?? 1) > 1)
                              MapEntry('نطاق الفحــــص', order.patientInfo!.scopeLabel),
                          ],
                          leftColumnPairs: [
                            MapEntry('الطبيب المعالـج', order.approvedBy ?? order.doctorName),
                            MapEntry('رقـم الفاتــــورة', order.invoiceId),
                            MapEntry('السعـــر المعتمـد', '${order.testPrice.toStringAsFixed(2)} ر.س'),
                            MapEntry('الجـــــــــهاز', order.deviceName),
                            if (matrixRows.length > 1)
                              MapEntry('عدد الرؤوس', '${matrixRows.length} رأس'),
                          ],
                          body: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (order.results.isNotEmpty)
                                ...order.results.map((r) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: const BoxDecoration(
                                        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(flex: 3, child: Text('${r.nameEn} - ${r.nameAr}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              r.isQualitative ? (r.textResult ?? '-') : '${r.value} ${r.unit}',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: AlMabadiPalette.maroon),
                                            ),
                                          ),
                                          Expanded(flex: 2, child: Text('${r.minRef} - ${r.maxRef} ${r.unit}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray))),
                                        ],
                                      ),
                                    ))
                              else
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(order.pathologistNotes ?? 'نتيجة معتمدة - ${order.testCategory}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                                ),
                              if (matrixRows.length > 1) ...[
                                const SizedBox(height: 16),
                                HerdAnimalsReportTable(matrixRows: matrixRows),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openVerificationDialog(BuildContext context, LabSampleOrder order) {
    final parentContext = context;
    final labProv = context.read<LabProvider>();
    final List<Map<String, dynamic>> confirmedMaterials = labProv.suggestMaterialsForOrder(order);
    // Only measured values enter the editable draft or the approval workflow.
    List<TestResultParameter> measuredResults(LabSampleOrder sample) =>
        sample.simulatedResults ? [] : sample.results.map((r) => r.clone()).toList();
    var draftResults = measuredResults(order);
    var edited = false;
    final invalidReadings = <TestResultParameter>{};
    final sampleId = order.id;
    final barcode = order.barcode;
    final invoiceId = order.invoiceId;
    final initialStatus = order.status;
    var sourceResults = order.results;
    var wasTraining = order.simulatedResults;
    final int heads = (order.patientInfo?.headCount ?? 1).clamp(1, 10000);
    final List<Map<String, dynamic>> perHeadSamples =
        heads > 1 ? labProv.buildDefaultPerHeadSamples(order) : <Map<String, dynamic>>[];
    bool showPerHeadEditor = false;
    String headFilter = '';
    String? dialogError;
    String? quickSupplyNotice;
    var previousViolation = labProv.getLatestDeviceQCViolation(order.deviceName);
    bool overrideQcViolation = false;
    final priceCtrl = TextEditingController(text: order.testPrice.toStringAsFixed(2));
    final dialogNotesCtrl = TextEditingController(text: order.pathologistNotes ?? '');
    final dialogDoctorCtrl = TextEditingController(text: _doctorNameCtrl.text);

    Future<void> addMeasurement(BuildContext context, StateSetter setS, [TestResultParameter? parameter]) async {
      final source = sourceResults;
      final result = await showMeasuredResultDialog(
        context, code: parameter?.code, nameAr: parameter?.nameAr,
        nameEn: parameter?.nameEn, unitLabel: parameter?.unit,
      );
      if (result == null || !context.mounted) return;
      setS(() {
        if (!identical(source, sourceResults)) {
          dialogError = 'وصلت نتائج جديدة أثناء الإدخال. راجعها قبل تعديلها.';
          return;
        }
        final index = draftResults.indexWhere((p) => p.code.toUpperCase() == result.code);
        if (index == -1) {
          draftResults.add(result);
        } else {
          invalidReadings.remove(draftResults[index]);
          draftResults[index] = result;
        }
        edited = true;
        dialogError = null;
      });
    }

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [priceCtrl, dialogNotesCtrl, dialogDoctorCtrl],
        child: ListenableBuilder(
          listenable: labProv,
          builder: (context, _) {
            final current = labProv.orders.where((o) => o.id == sampleId).firstOrNull;
            final changed = current != null &&
                (!identical(sourceResults, current.results) || wasTraining != current.simulatedResults);
            if (current == null || current.barcode != barcode || current.invoiceId != invoiceId ||
                !identical(current, order) || (changed && edited) ||
                (current.status != initialStatus && current.status != SampleStatus.pendingApproval)) {
              return AlertDialog(
                content: const Text('تغيّرت بيانات العينة أثناء المراجعة. أعد فتحها لعرض أحدث النتائج قبل الحفظ.'),
                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))],
              );
            }
            if (changed) {
              sourceResults = current.results;
              wasTraining = current.simulatedResults;
              draftResults = measuredResults(current);
              dialogError = null;
            }
            final qcViolation = labProv.getLatestDeviceQCViolation(current.deviceName);
            if (qcViolation != previousViolation) {
              previousViolation = qcViolation;
              overrideQcViolation = false;
            }
            return StatefulBuilder(
          builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 860,
                maxHeight: MediaQuery.of(ctx).size.height * 0.90,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Pinned Dialog Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 22),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'اعتماد ومراجعة نتائج التحليل - باركود: ${order.barcode}',
                                      style: const TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textDark,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                    Text(
                                      'العميل/المريض: ${order.patientName} (${order.speciesOrType}) | رقم الفاتورة: ${order.invoiceId}',
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: AppColors.textGray),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Scrollable Body (prevents vertical overflow on any screen height)
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Machine Info Banner
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              runSpacing: 6,
                              spacing: 12,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.memory_rounded, color: Colors.blueGrey, size: 18),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'جهاز المصدر: ${order.deviceName}',
                                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'نوع الفحص: ${order.testCategory}${heads > 1 ? " | نطاق: ${order.patientInfo?.scopeLabel ?? "قطيع ($heads رأس)"}" : ""}',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),
                          ServicePendingAlertsBanner(
                            invoiceId: order.invoiceId,
                            highlightStageKey: 'lab',
                            onNavigate: widget.onNavigate == null
                                ? null
                                : (route) {
                                    Navigator.of(context).pop();
                                    widget.onNavigate!(route);
                                  },
                          ),
                          const SizedBox(height: 10),

                          // بوابة الجودة اللينة (QC Soft Gate) عند فشل آخر قراءة ضبط جودة للجهاز
                          if (qcViolation != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.red.shade400, width: 1.5),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.gpp_bad_rounded, color: Colors.red.shade800, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'تحذير ضبط الجودة (Westgard QC Violation) للجهاز: ${order.deviceName}',
                                          style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: Colors.red.shade900),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'آخر قراءة ضبط جودة مرفوضة (${qcViolation.violatedRules.isNotEmpty ? qcViolation.violatedRules.map((r) => r.name).join('، ') : "خارج الحدود"}) — القيمة: ${qcViolation.value} | يُنصح بإعادة معايرة الجهاز أو تأكيد التجاوز الصريح تحت مسؤولية الطبيب.',
                                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.red.shade800),
                                  ),
                                  Material(
                                    color: Colors.transparent,
                                    child: CheckboxListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      activeColor: Colors.red.shade700,
                                      value: overrideQcViolation,
                                      onChanged: (v) => setS(() {
                                        overrideQcViolation = v ?? false;
                                        if (overrideQcViolation) dialogError = null;
                                      }),
                                      title: Text(
                                        'أؤكد تجاوز تنبيه ضبط الجودة واعتماد النتيجة على مسؤوليتي الطبية (سيُسجّل في سجل التدقيق)',
                                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.red.shade900),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          if (heads > 1 && perHeadSamples.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8E1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.amber.shade300),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.groups_rounded, size: 17, color: Colors.amber.shade900),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              'اعتماد وتوزيع النتائج لكل رأس بالقطيع ($heads رأس) — ${order.testCategory}',
                                              style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Colors.brown.shade900),
                                            ),
                                          ),
                                        ],
                                      ),
                                      TextButton.icon(
                                        onPressed: () => setS(() => showPerHeadEditor = !showPerHeadEditor),
                                        icon: Icon(showPerHeadEditor ? Icons.expand_less : Icons.expand_more, size: 18),
                                        label: Text(
                                          showPerHeadEditor ? 'إخفاء قائمة الرؤوس' : 'مراجعة / تعديل ($heads رأس)',
                                          style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (showPerHeadEditor) ...[
                                    const SizedBox(height: 6),
                                    TextField(
                                      onChanged: (v) => setS(() => headFilter = v.trim()),
                                      decoration: InputDecoration(
                                        hintText: 'ابحث برقم الرأس (#01 .. #$heads) أو الباركود...',
                                        isDense: true,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(maxHeight: 160),
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: perHeadSamples.length,
                                        itemBuilder: (_, hIdx) {
                                          final sm = perHeadSamples[hIdx];
                                          final aId = sm['animalId'].toString();
                                          final sNo = sm['sampleNo'].toString();
                                          if (headFilter.isNotEmpty &&
                                              !aId.contains(headFilter) &&
                                              !sNo.contains(headFilter)) {
                                            return const SizedBox.shrink();
                                          }
                                          final bool isAbn = sm['isAbnormal'] == true;
                                          return Container(
                                            margin: const EdgeInsets.only(bottom: 4),
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: isAbn ? Colors.red.shade200 : Colors.grey.shade300),
                                            ),
                                            child: Row(
                                              children: [
                                                SizedBox(
                                                  width: 100,
                                                  child: Text(
                                                    '$aId\n$sNo',
                                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: TextFormField(
                                                    initialValue: (sm['result'] ?? '').toString(),
                                                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                                                    decoration: const InputDecoration(
                                                      isDense: true,
                                                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                      border: OutlineInputBorder(),
                                                    ),
                                                    onChanged: (val) => sm['result'] = val,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                ChoiceChip(
                                                  label: Text(
                                                    isAbn ? 'غير طبيعي' : 'سليم',
                                                    style: TextStyle(
                                                      fontFamily: 'TajawalB',
                                                      fontSize: 10,
                                                      color: isAbn ? Colors.white : const Color(0xFF0F6224),
                                                    ),
                                                  ),
                                                  selected: isAbn,
                                                  selectedColor: Colors.red.shade700,
                                                  onSelected: (v) => setS(() {
                                                    sm['isAbnormal'] = v;
                                                    final curRes = (sm['result'] ?? '').toString();
                                                    if (v && curRes.startsWith('سليم')) {
                                                      sm['result'] = curRes.replaceFirst('سليم', 'مصاب / غير طبيعي');
                                                    } else if (!v && curRes.startsWith('مصاب / غير طبيعي')) {
                                                      sm['result'] = curRes.replaceFirst('مصاب / غير طبيعي', 'سليم');
                                                    }
                                                  }),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          if (order.structuredData != null && order.structuredData!.isNotEmpty)
                            _buildStructuredDataPreview(order),

                          if (order.intakeDetails.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text([
                                if (order.intakeDetails['specimen'] != null) 'العينة ${order.intakeDetails['specimen']}',
                                if (order.intakeDetails['priority'] != null) 'الأولوية ${order.intakeDetails['priority']}',
                                if (order.intakeDetails['externalReference'] != null) 'مرجع الإرسالية ${order.intakeDetails['externalReference']}',
                              ].join(' • ')),
                            ),
                          if (order.simulatedResults) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('قراءات تدريبية (${order.results.length}) • لا تدخل في التقرير',
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Text('أدخل القياس الفعلي أو استقبل قراءة الجهاز بنفس الباركود قبل الاعتماد.'),
                                  for (final p in order.results)
                                    Row(children: [
                                      Expanded(child: Text('${p.code} • ${p.nameAr}')),
                                      Expanded(child: Text(
                                        '${p.isQualitative ? p.textResult : p.value} ${p.unit}'.trim(),
                                        textDirection: TextDirection.ltr,
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      )),
                                      if (order.status == SampleStatus.pendingApproval && order.readyForAnalysis)
                                        IconButton(
                                          tooltip: 'إدخال قياس فعلي • ${p.code}',
                                          icon: const Icon(Icons.edit_note_rounded),
                                          onPressed: () => addMeasurement(context, setS, p),
                                        ),
                                    ]),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (draftResults.isNotEmpty)
                              const Text('النتائج الفعلية التي ستحل محل المحاكاة عند الحفظ'),
                          ],
                          if (order.status != SampleStatus.approved && order.status != SampleStatus.rejected &&
                              order.readyForAnalysis)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: OutlinedButton.icon(
                                onPressed: () => addMeasurement(context, setS),
                                icon: const Icon(Icons.playlist_add_rounded),
                                label: const Text('إضافة نتيجة'),
                              ),
                            ),

                          // Parameter Table (flows naturally inside outer scroll without squashing bottom inputs)
                          if (!order.simulatedResults || draftResults.isNotEmpty)
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade200),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: draftResults.isEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            order.structuredData != null ? Icons.assignment_turned_in_outlined : Icons.hourglass_empty_rounded,
                                            size: 36,
                                            color: order.structuredData != null ? Colors.green.shade700 : Colors.orange.shade600,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            order.structuredData != null
                                                ? 'تقرير وصفي / قالبي جاهز للمراجعة والاعتماد أعلاه'
                                                : 'لا توجد قراءات رقمية مسجلة لهذه العينة بعد (بانتظار الجهاز أو الإدخال)',
                                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textGray),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    )
                                  : SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: SizedBox(
                                        width: 680,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              color: Colors.grey.shade100,
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                              child: const Row(
                                                children: [
                                                  Expanded(flex: 3, child: Text('اسم المعامل / التحليل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                                  Expanded(flex: 2, child: Text('النتيجة المسجلة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                                  Expanded(flex: 2, child: Text('الوحدة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                                  Expanded(flex: 3, child: Text('المعدل الطبيعي (Ref Range)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                                  Expanded(flex: 2, child: Text('التشخيص والتقييم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                                                ],
                                              ),
                                            ),
                                            ...draftResults.map((param) {
                                              final st = param.status;
                                              Color statusBg = Colors.green.shade50;
                                              Color statusFg = Colors.green.shade800;
                                              String statusLabel = param.statusLabel ?? (param.minRef == 0 && param.maxRef == 0 ? 'مسجّلة' : 'ضمن المرجع');

                                              if (st == ParameterStatus.high) {
                                                statusBg = Colors.amber.shade50;
                                                statusFg = Colors.amber.shade900;
                                                statusLabel = param.statusLabel ?? 'مرتفع High ⬆';
                                              } else if (st == ParameterStatus.critical) {
                                                statusBg = Colors.red.shade50;
                                                statusFg = Colors.red.shade900;
                                                statusLabel = param.statusLabel ?? 'حرج Critical 🚨';
                                              } else if (st == ParameterStatus.low) {
                                                statusBg = Colors.orange.shade50;
                                                statusFg = Colors.orange.shade900;
                                                statusLabel = param.statusLabel ?? 'منخفض Low ⬇';
                                              }

                                              return Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                                decoration: BoxDecoration(
                                                  border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 3,
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(param.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark)),
                                                          Text(param.nameEn, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      flex: 2,
                                                      child: param.isQualitative
                                                          ? Text(
                                                              param.textResult ?? '-',
                                                              style: TextStyle(
                                                                fontFamily: 'TajawalM',
                                                                fontSize: 12.5,
                                                                fontWeight: FontWeight.bold,
                                                                color: statusFg,
                                                              ),
                                                            )
                                                          : Row(
                                                              children: [
                                                                SizedBox(
                                                                  width: 74,
                                                                  height: 34,
                                                                  child: TextFormField(
                                                    key: ObjectKey(param),
                                                    initialValue: param.value.toString(),
                                                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                                    style: TextStyle(
                                                                      fontFamily: 'TajawalM',
                                                                      fontSize: 13,
                                                                      fontWeight: FontWeight.bold,
                                                                      color: st == ParameterStatus.normal ? AppColors.textDark : statusFg,
                                                                    ),
                                                                    decoration: InputDecoration(
                                                                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                                                    ),
                                                                    onChanged: (v) {
                                                                      final val = double.tryParse(normalizeAsciiDigits(v));
                                                      setS(() {
                                                        edited = true;
                                                        if (val == null || !val.isFinite) {
                                                          invalidReadings.add(param);
                                                        } else {
                                                          invalidReadings.remove(param);
                                                          param.value = val;
                                                        }
                                                      });
                                                                    },
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                    ),
                                                    Expanded(flex: 2, child: Text(param.unit, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                                    Expanded(
                                                      flex: 3,
                                                      child: Text(
                                                        param.isQualitative ? (param.notes ?? '-') : '${param.minRef} - ${param.maxRef}',
                                                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      flex: 2,
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                        decoration: BoxDecoration(
                                                          color: statusBg,
                                                          borderRadius: BorderRadius.circular(6),
                                                        ),
                                                        child: Text(
                                                          statusLabel,
                                                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: statusFg, fontWeight: FontWeight.bold),
                                                          textAlign: TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }),
                                          ],
                                        ),
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Doctor Confirmation of Consumed Lab Reagents & Consumables
                          if (order.status != SampleStatus.approved) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.science_outlined, size: 17, color: AppColors.primary),
                                          SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              'تأكيد المواد الكاشفة والمستهلكات المستخدمة في التحليل',
                                              style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Wrap(
                                        spacing: 4,
                                        runSpacing: 4,
                                        children: [
                                          if (confirmedMaterials.any((m) => ((m['uses'] as num?)?.toInt() ?? 0) > ((m['availableUses'] as num?)?.toInt() ?? 0)) ||
                                              labProv.totalSupplyAlertCount > 0)
                                            TextButton.icon(
                                              onPressed: () {
                                                if (widget.onNavigate != null) {
                                                  Navigator.of(context).pop();
                                                  widget.onNavigate!('create_lab_supply_order');
                                                  return;
                                                }
                                                final targetIds = confirmedMaterials
                                                    .where((m) =>
                                                        ((m['uses'] as num?)?.toInt() ?? 0) > ((m['availableUses'] as num?)?.toInt() ?? 0) ||
                                                        ((m['availableUses'] as num?)?.toInt() ?? 0) <= ((m['reorderLevel'] as num?)?.toInt() ?? 0))
                                                    .map((m) => (m['id'] ?? '').toString())
                                                    .where((id) => id.isNotEmpty)
                                                    .toList();
                                                final supItems = labProv.buildLabSupplyRequestItems(
                                                  targetIds: targetIds.isNotEmpty ? targetIds : null,
                                                );
                                                if (supItems.isEmpty) return;
                                                ctx.read<VeterinaryProvider>().addSupplyOrder(
                                                  UniqueIdGenerator.next('LAB-SUP'),
                                                  'المختبر البيطري المركزي',
                                                  ClinicIdentity.mainAddressAr,
                                                  ClinicIdentity.phone,
                                                  supItems,
                                                  department: 'lab',
                                                );
                                                ScaffoldMessenger.of(ctx).showSnackBar(
                                                  SnackBar(
                                                    content: Text('تم إرسال طلب إمداد للمختبر (${supItems.length} صنف) للمخزن الرئيسي'),
                                                    backgroundColor: const Color(0xFF0F6224),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(Icons.add_shopping_cart_rounded, size: 15, color: Color(0xFFB45309)),
                                              label: const Text('طلب إمداد للمخزن', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: Color(0xFFB45309))),
                                            ),
                                          TextButton.icon(
                                            onPressed: () {
                                              final allItems = [
                                                ...labProv.reagents.map((r) => {
                                                      'kind': 'reagent',
                                                      'id': r.id,
                                                      'code': r.code,
                                                      'name': r.name,
                                                      'uses': 1,
                                                      'availableUses': r.availableQuantity,
                                                      'packsOnHand': r.packsOnHand,
                                                      'unit': r.unit,
                                                      'reorderLevel': r.reorderLevel,
                                                      'costPerUse': r.costPerTest,
                                                    }),
                                                ...labProv.consumables.map((c) => {
                                                      'kind': 'consumable',
                                                      'id': c.id,
                                                      'code': c.code,
                                                      'name': c.name,
                                                      'uses': 1,
                                                      'availableUses': c.totalAvailableUses,
                                                      'packsOnHand': c.quantityOnHand,
                                                      'unit': c.unit,
                                                      'reorderLevel': c.reorderLevel,
                                                      'costPerUse': c.costPerUse,
                                                    }),
                                              ];
                                              final unused = allItems.where((it) => !confirmedMaterials.any((m) => m['id'] == it['id'])).toList();
                                              if (unused.isEmpty) {
                                                ScaffoldMessenger.of(ctx).showSnackBar(
                                                  const SnackBar(content: Text('لا توجد مواد أو مستهلكات إضافية متاحة للإضافة')),
                                                );
                                                return;
                                              }
                                              Map<String, dynamic> picked = unused.first;
                                              final usesCtrl = TextEditingController(text: '1');
                                              String? usesError;
                                              showDialog(
                                                context: context,
                                                builder: (addCtx) => ErpManagedControllers(
                                                  controllers: [usesCtrl],
                                                  child: StatefulBuilder(
                                                    builder: (addCtx, setAddState) => Directionality(
                                                      textDirection: TextDirection.rtl,
                                                      child: AlertDialog(
                                                        title: const Text('إضافة مادة/مستهلك مستخدم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 15)),
                                                        content: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            DropdownButtonFormField<String>(
                                                              initialValue: picked['id'].toString(),
                                                              isExpanded: true,
                                                              items: unused
                                                                  .map((u) {
                                                                    final availU = (u['availableUses'] as num?)?.toInt() ?? 0;
                                                                    return DropdownMenuItem(
                                                                      value: u['id'].toString(),
                                                                      child: Text(
                                                                        '${u['name']} (${availU <= 0 ? 'منتهي - 0 استخدام' : 'متاح: ${u['packsOnHand']} ${u['unit']} / $availU استخدام'})',
                                                                        overflow: TextOverflow.ellipsis,
                                                                      ),
                                                                    );
                                                                  })
                                                                  .toList(),
                                                              onChanged: (v) {
                                                                if (v != null) {
                                                                  setAddState(() {
                                                                    picked = unused.firstWhere((e) => e['id'] == v);
                                                                    usesError = null;
                                                                  });
                                                                }
                                                              },
                                                            ),
                                                            const SizedBox(height: 12),
                                                            TextField(
                                                              controller: usesCtrl,
                                                              keyboardType: TextInputType.number,
                                                              decoration: InputDecoration(
                                                                labelText: 'عدد الاستخدامات المطلوب خصمها (المتاح: ${picked['availableUses']})',
                                                                errorText: usesError,
                                                                border: const OutlineInputBorder(),
                                                              ),
                                                              onChanged: (_) {
                                                                if (usesError != null) setAddState(() => usesError = null);
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                        actions: [
                                                          TextButton(onPressed: () => Navigator.pop(addCtx), child: const Text('إلغاء')),
                                                          ElevatedButton(
                                                            onPressed: () {
                                                              final qty = int.tryParse(normalizeAsciiDigits(usesCtrl.text));
                                                              final avail = (picked['availableUses'] as num?)?.toInt() ?? 0;
                                                              if (qty == null || qty < 1) {
                                                                setAddState(() => usesError = 'أدخل عدداً صحيحاً (1 فأكثر)');
                                                                return;
                                                              }
                                                              if (qty > avail) {
                                                                setAddState(() => usesError = 'الكمية تتجاوز المتاح ($avail) — اطلب إمداداً أولاً');
                                                                return;
                                                              }
                                                              final entry = Map<String, dynamic>.from(picked);
                                                              entry['uses'] = qty;
                                                              setS(() {
                                                                confirmedMaterials.add(entry);
                                                                dialogError = null;
                                                              });
                                                              Navigator.pop(addCtx);
                                                            },
                                                            child: const Text('إضافة'),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.add_circle_outline, size: 16),
                                            label: const Text('إضافة مادة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  if (confirmedMaterials.isEmpty)
                                    const Text(
                                      'لا توجد مواد محددة للخصم — يمكنك إضافة مادة أو المتابعة.',
                                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                                    )
                                  else ...[
                                    ...confirmedMaterials.asMap().entries.map((entry) {
                                      final mIdx = entry.key;
                                      final mat = entry.value;
                                      final uses = (mat['uses'] as num).toInt();
                                      final avail = (mat['availableUses'] as num).toInt();
                                      final packs = (mat['packsOnHand'] as num?)?.toInt();
                                      final unit = (mat['unit'] ?? 'عبوة').toString();
                                      final packLabel = packs != null ? '$packs $unit • ' : '';
                                      final hasShortage = uses > avail;
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 6),
                                        child: Row(
                                          children: [
                                            Icon(
                                              mat['kind'] == 'reagent' ? Icons.science : Icons.inventory_2_outlined,
                                              size: 15,
                                              color: hasShortage ? Colors.red : (mat['kind'] == 'reagent' ? Colors.blue : Colors.purple),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                '${mat['name']} (متاح: $packLabel$avail استخدام${hasShortage ? " — عجز ${uses - avail}" : ""})',
                                                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: hasShortage ? Colors.red.shade800 : AppColors.textDark),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.remove_circle_outline, size: 17, color: Colors.red),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                              onPressed: uses > 1
                                                  ? () => setS(() => mat['uses'] = uses - 1)
                                                  : () => setS(() => confirmedMaterials.removeAt(mIdx)),
                                            ),
                                            Text('$uses استخدام', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                            IconButton(
                                              icon: const Icon(Icons.add_circle_outline, size: 17, color: Color(0xFF0F6224)),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                              onPressed: uses < avail ? () => setS(() => mat['uses'] = uses + 1) : null,
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                    if (confirmedMaterials.any((m) =>
                                        ((m['uses'] as num?)?.toInt() ?? 0) > ((m['availableUses'] as num?)?.toInt() ?? 0)))
                                      Container(
                                        margin: const EdgeInsets.only(top: 6),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Colors.amber.shade300),
                                        ),
                                        child: Wrap(
                                          alignment: WrapAlignment.spaceBetween,
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: [
                                            Text(
                                              'تنبيه عجز مخزون: عند الاعتماد سيتم خصم الرصيد المتاح فقط وتسجيل تنبيه لتعويض العجز.',
                                              style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.brown.shade900),
                                            ),
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: [
                                                TextButton(
                                                  onPressed: () {
                                                    setS(() {
                                                      for (int idx = confirmedMaterials.length - 1; idx >= 0; idx--) {
                                                        final availU = (confirmedMaterials[idx]['availableUses'] as num?)?.toInt() ?? 0;
                                                        final reqU = (confirmedMaterials[idx]['uses'] as num?)?.toInt() ?? 0;
                                                        if (availU <= 0) {
                                                          confirmedMaterials.removeAt(idx);
                                                        } else if (reqU > availU) {
                                                          confirmedMaterials[idx]['uses'] = availU;
                                                        }
                                                      }
                                                    });
                                                  },
                                                  child: const Text('ضبط على المتاح', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11)),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    final targetIds = confirmedMaterials
                                                        .where((m) =>
                                                            ((m['uses'] as num?)?.toInt() ?? 0) > ((m['availableUses'] as num?)?.toInt() ?? 0) ||
                                                            ((m['availableUses'] as num?)?.toInt() ?? 0) <= ((m['reorderLevel'] as num?)?.toInt() ?? 0))
                                                        .map((m) => (m['id'] ?? '').toString())
                                                        .where((id) => id.isNotEmpty)
                                                        .toList();
                                                    final supItems = labProv.buildLabSupplyRequestItems(
                                                      targetIds: targetIds.isNotEmpty ? targetIds : null,
                                                    );
                                                    if (supItems.isEmpty) return;
                                                    parentContext.read<VeterinaryProvider>().addSupplyOrder(
                                                      UniqueIdGenerator.next('LAB-SUP'),
                                                      'المختبر البيطري المركزي',
                                                      ClinicIdentity.mainAddressAr,
                                                      ClinicIdentity.phone,
                                                      supItems,
                                                      department: 'lab',
                                                    );
                                                    setS(() {
                                                      quickSupplyNotice = 'تم إرسال طلب إمداد للمختبر (${supItems.length} صنف) للمخزن الرئيسي — يمكنك الآن اعتماد التحليل مباشرة.';
                                                    });
                                                  },
                                                  child: const Text('إرسال طلب إمداد سريع', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: Color(0xFFB45309))),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (quickSupplyNotice != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          quickSupplyNotice!,
                                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF0F6224)),
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Pathologist Notes, Editable Test Price & Doctor Signature
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final notesField = TextField(
                                controller: dialogNotesCtrl,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  labelText: 'ملاحظات الطبيب البيطري للتقرير النهائي',
                                  hintText: 'أدخل أي تعليق تشخيصي بيطري إضافي لصاحب الحيوان...',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                              final priceField = TextField(
                                controller: priceCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: heads > 1 ? 'تعديل سعر التحليل ($heads رأس) ر.س' : 'تعديل سعر التحليل (ر.س)',
                                  prefixIcon: const Icon(Icons.price_change_outlined, size: 18),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                              final doctorField = TextField(
                                controller: dialogDoctorCtrl,
                                decoration: InputDecoration(
                                  labelText: 'اسم الطبيب البيطري المعتمد',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                              if (constraints.maxWidth < 520) {
                                return Column(
                                  children: [
                                    notesField,
                                    const SizedBox(height: 10),
                                    priceField,
                                    const SizedBox(height: 10),
                                    doctorField,
                                  ],
                                );
                              }
                              return Row(
                                children: [
                                  Expanded(flex: 2, child: notesField),
                                  const SizedBox(width: 10),
                                  Expanded(child: priceField),
                                  const SizedBox(width: 10),
                                  Expanded(child: doctorField),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Inline Validation Banner inside Modal
                  if (dialogError != null || invalidReadings.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline_rounded, size: 18, color: Colors.red.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              invalidReadings.isNotEmpty ? 'أكمل القيم الرقمية قبل الحفظ أو الاعتماد' : dialogError!,
                              style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red.shade800),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Pinned Action Buttons Footer
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Colors.grey.shade200)),
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM')),
                        ),
                        if (draftResults.isNotEmpty && order.status != SampleStatus.approved &&
                            order.status != SampleStatus.rejected && order.readyForAnalysis)
                          OutlinedButton.icon(
                            icon: const Icon(Icons.save_outlined, size: 17),
                            label: const Text('حفظ للمراجعة'),
                            onPressed: invalidReadings.isNotEmpty ? null : () {
                              try {
                                labProv.saveRecordedResults(order.id, draftResults);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(parentContext).showSnackBar(const SnackBar(
                                  content: Text('حُفظت النتائج وبانتظار الاعتماد'),
                                ));
                              } on Exception catch (error) {
                                setS(() => dialogError = error.toString().replaceFirst('Exception: ', ''));
                              }
                            },
                          ),
                        if (order.status != SampleStatus.rejected)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                              side: BorderSide(color: Colors.red.shade300),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              try {
                                _workflow(parentContext).reject(order.id, dialogDoctorCtrl.text.trim(), dialogNotesCtrl.text);
                                Navigator.of(context).pop();
                              } on Exception catch (error) {
                                setS(() => dialogError = error.toString().replaceFirst('Exception: ', ''));
                              }
                            },
                            icon: const Icon(Icons.cancel_outlined, size: 18),
                            label: const Text('رفض العينة / إعادة سحب', style: TextStyle(fontFamily: 'TajawalM')),
                          ),
                        if (order.status == SampleStatus.rejected)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.orange.shade800,
                              side: BorderSide(color: Colors.orange.shade300),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              try {
                                _workflow(parentContext).reopen(order.id, dialogDoctorCtrl.text.trim());
                                Navigator.of(context).pop();
                              } on Exception catch (error) {
                                setS(() => dialogError = error.toString().replaceFirst('Exception: ', ''));
                              }
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('طلب إعادة سحب', style: TextStyle(fontFamily: 'TajawalM')),
                          ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: invalidReadings.isNotEmpty || (order.simulatedResults && draftResults.isEmpty) ? null : () {
                            if (order.status == SampleStatus.rejected) {
                              setS(() => dialogError = 'العينة مرفوضة — أعد إرسالها للجهاز أولاً قبل الاعتماد');
                              return;
                            }
                            if (order.status == SampleStatus.pendingDevice &&
                                draftResults.isEmpty &&
                                (order.structuredData == null || order.structuredData!.isEmpty)) {
                              setS(() => dialogError = 'العينة بانتظار قراءة الجهاز — لا توجد نتائج مسجلة للاعتماد');
                              return;
                            }
                            if (qcViolation != null && !overrideQcViolation) {
                              setS(() => dialogError = 'آخر فحص ضبط جودة (QC) لهذا الجهاز مرفوض — يرجى تفعيل خيار تأكيد التجاوز الطبي أولاً');
                              return;
                            }
                            final rawPrice = normalizeAsciiDigits(priceCtrl.text);
                            final adjustedPrice = rawPrice.isEmpty ? order.testPrice : double.tryParse(rawPrice);
                            if (adjustedPrice == null || adjustedPrice < 0 || !adjustedPrice.isFinite) {
                              setS(() => dialogError = 'الرجاء إدخال سعر تحليل صحيح (صفر فأكثر)');
                              return;
                            }

                            final Map<String, dynamic> approvalRes;
                            try {
                              approvalRes = _workflow(parentContext).approve(
                                sampleId: order.id,
                                reviewer: dialogDoctorCtrl.text.trim(),
                                notes: dialogNotesCtrl.text.trim(),
                                materials: confirmedMaterials,
                                results: edited ? draftResults : null,
                                perHeadSamples: heads > 1 ? perHeadSamples : null,
                                price: adjustedPrice,
                                qcOverride: overrideQcViolation,
                                allowStockShortage: quickSupplyNotice?.startsWith('تم إرسال طلب إمداد') == true,
                              );
                            } on Exception catch (error) {
                              setS(() => dialogError = error.toString().replaceFirst('Exception: ', ''));
                              return;
                            }
                            final lowAlerts = (approvalRes['lowStockAlerts'] as List?)?.cast<String>() ?? const [];
                            final depleted = (approvalRes['depletedItems'] as List?)?.cast<String>() ?? const [];
                            Navigator.of(context).pop();
                            if (!parentContext.mounted) return;
                            ScaffoldMessenger.of(parentContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  [
                                    'تم اعتماد العينة ${order.barcode} وتحديث الفاتورة ${order.invoiceId}',
                                    if (depleted.isNotEmpty)
                                      'نفاذ/عجز مخزون: ${depleted.join("، ")} — يرجى طلب إمداد من المخزن الرئيسي'
                                    else if (lowAlerts.isNotEmpty)
                                      'تنبيه قرب نفاذ: ${lowAlerts.join("، ")}',
                                  ].join(' | '),
                                  style: const TextStyle(fontFamily: 'TajawalM'),
                                ),
                                backgroundColor: (depleted.isNotEmpty || lowAlerts.isNotEmpty)
                                    ? Colors.orange.shade800
                                    : Colors.green.shade700,
                                duration: Duration(seconds: (depleted.isNotEmpty || lowAlerts.isNotEmpty) ? 6 : 4),
                                action: widget.onNavigate != null
                                    ? SnackBarAction(
                                        label: (depleted.isNotEmpty || lowAlerts.isNotEmpty) ? 'طلب إمداد للمختبر' : 'عرض الفواتير والنتائج',
                                        textColor: Colors.white,
                                        onPressed: () => widget.onNavigate!(
                                          (depleted.isNotEmpty || lowAlerts.isNotEmpty) ? 'create_lab_supply_order' : 'lab_results',
                                        ),
                                      )
                                    : null,
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                          label: const Text(
                            'تأكيد واعتماد التحليل وإصدار التقرير البيطري للفاتورة',
                            style: TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDoctorSupplyBanner(BuildContext context, LabProvider labProv) {
    final vetProv = context.watch<VeterinaryProvider>();
    final dispatched = vetProv.dispatchedLabSupplyOrders;
    final lowCount = labProv.totalSupplyAlertCount;
    if (dispatched.isEmpty && lowCount == 0) return const SizedBox.shrink();

    final hasDispatched = dispatched.isNotEmpty;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: hasDispatched ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hasDispatched ? Colors.green.shade300 : Colors.orange.shade300),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasDispatched ? Icons.local_shipping_outlined : Icons.science_outlined,
                color: hasDispatched ? const Color(0xFF0F6224) : Colors.orange.shade900,
                size: 19,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  hasDispatched
                      ? 'وصلت ${dispatched.length} شحنة محاليل/مستهلكات من المخزن الرئيسي — بانتظار تأكيد استلام دكتور المختبر.'
                      : 'تنبيه مخزون المختبر: $lowCount صنف (محاليل/مستهلكات) وصل لحد إعادة الطلب أو نفد.',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 12,
                    color: hasDispatched ? const Color(0xFF0F6224) : Colors.brown.shade900,
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (hasDispatched)
                ElevatedButton.icon(
                  onPressed: () async {
                    final order = dispatched.first;
                    final items = ((order['items'] as List?) ?? const []).whereType<Map>().toList();
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dlgCtx) => Directionality(
                        textDirection: TextDirection.rtl,
                        child: AlertDialog(
                          title: Text('تأكيد استلام دكتور المختبر - ${order['id']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15)),
                          content: SizedBox(
                            width: 420,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('المستلم: ${_doctorNameCtrl.text.trim()}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: Color(0xFF0F6224))),
                                const SizedBox(height: 8),
                                ...items.map((it) => Text('• ${it['name']}: ${it['qty']} ${it['unit'] ?? 'عبوة'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                              ],
                            ),
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(dlgCtx, false), child: const Text('إلغاء')),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                              onPressed: () => Navigator.pop(dlgCtx, true),
                              child: const Text('تأكيد الاستلام وإضافة للعبوات'),
                            ),
                          ],
                        ),
                      ),
                    );
                    if (confirmed != true || !context.mounted) return;
                    final orderId = order['id'].toString();
                    final Map<String, dynamic>? rec;
                    try {
                      rec = vetProv.confirmSupplyOrderReceipt(orderId,
                        receivedBy: _doctorNameCtrl.text.trim(),
                        receiveLabItems: (items) => labProv.receiveLabSupplyOrder(items, orderId: orderId));
                    } on Exception catch (error) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(error.toString().replaceFirst('Exception: ', '')),
                        backgroundColor: Colors.red,
                      ));
                      return;
                    }
                    if (rec != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('تم تأكيد استلام الشحنة ${order['id']} وإضافة العبوات إلى مخزون المختبر'),
                          backgroundColor: const Color(0xFF0F6224),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.verified_rounded, size: 16),
                  label: const Text('تأكيد استلام الإمداد', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6224),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              if (lowCount > 0)
                OutlinedButton.icon(
                  onPressed: () {
                    if (widget.onNavigate != null) {
                      widget.onNavigate!('create_lab_supply_order');
                      return;
                    }
                    final items = labProv.buildLabSupplyRequestItems();
                    if (items.isEmpty) return;
                    vetProv.addSupplyOrder(
                      UniqueIdGenerator.next('LAB-SUP'),
                      'المختبر البيطري المركزي',
                      ClinicIdentity.mainAddressAr,
                      ClinicIdentity.phone,
                      items,
                      department: 'lab',
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم إرسال طلب إمداد للمختبر (${items.length} صنف) للمخزن الرئيسي'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 15),
                  label: const Text('طلب إمداد للمختبر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHerdBatchActionBar(BuildContext context, LabProvider labProv, List<LabSampleOrder> available) {
    final Map<String, List<LabSampleOrder>> unapprovedGroups = {};
    for (final o in available) {
      if (o.status != SampleStatus.approved && o.status != SampleStatus.rejected) {
        unapprovedGroups.putIfAbsent(o.invoiceId, () => []).add(o);
      }
    }
    final batchEntries = unapprovedGroups.entries.where((e) => e.value.length >= 2).toList();
    if (batchEntries.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.layers_rounded, color: Colors.amber.shade900, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'دفعات القطيع المجمّعة بانتظار المراجعة السريعة (${batchEntries.length} فاتورة):',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: Colors.brown.shade900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...batchEntries.take(4).map((entry) {
            final invId = entry.key;
            final samples = entry.value;
            final pendingDeviceCount = samples.where((s) => s.status == SampleStatus.pendingDevice).length;
            final readyCount = samples.where((s) => s.hasReportableResults).length;
            final invMeta = labProv.invoices.where((i) => i.invoiceId == invId).toList();
            final clientName = invMeta.isNotEmpty ? invMeta.first.customerName : samples.first.patientName;

            return Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  Text(
                    'فاتورة $invId — $clientName (${samples.length} عينة)',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (kDebugMode && pendingDeviceCount > 0)
                        OutlinedButton.icon(
                          onPressed: () {
                            final count = labProv.simulateDeviceBatchForInvoice(invId);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم تمرير قراءات محاكاة لـ $count عينة على الفاتورة $invId'),
                                  backgroundColor: Colors.blue.shade700,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.memory_rounded, size: 15),
                          label: Text('محاكاة قراءات ($pendingDeviceCount)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                        ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F6224),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onPressed: readyCount == 0 ? null : () async {
                          final readySamples = samples.where((sample) => sample.hasReportableResults).toList();
                          if (readySamples.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('لا توجد عينات جاهزة بقراءات للاعتماد — اسحب قراءات الجهاز أولاً'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          final qcViolations = <String>[];
                          for (final s in readySamples) {
                            final v = labProv.getLatestDeviceQCViolation(s.deviceName);
                            if (v != null && !qcViolations.contains(s.deviceName)) {
                              qcViolations.add(s.deviceName);
                            }
                          }
                          bool qcOverrideAccepted = false;
                          if (qcViolations.isNotEmpty) {
                            final confirmedOverride = await showDialog<bool>(
                              context: context,
                              builder: (dCtx) => Directionality(
                                textDirection: TextDirection.rtl,
                                child: AlertDialog(
                                  title: Row(
                                    children: [
                                      Icon(Icons.gpp_bad_rounded, color: Colors.red.shade700),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text('تنبيه ضبط الجودة (QC Soft Gate)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
                                      ),
                                    ],
                                  ),
                                  content: Text(
                                    'توجد مخالفة ضبط جودة (Westgard QC) نشطة على الأجهزة التالية: ${qcViolations.join("، ")}.\nهل تؤكد تجاوز التنبيه واعتماد الدفعة على مسؤوليتك الطبية؟ (سيُسجّل ذلك في سجل التدقيق)',
                                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                                  ),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('إلغاء')),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
                                      onPressed: () => Navigator.pop(dCtx, true),
                                      child: const Text('تأكيد التجاوز والاعتماد'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                            if (confirmedOverride != true || !context.mounted) return;
                            qcOverrideAccepted = true;
                          }
                          final Map<String, dynamic>? res;
                          try {
                            res = _workflow(context).approveBatch(invId, _doctorNameCtrl.text.trim(),
                              'اعتماد دفعة عينات (${readySamples.length} عينة)',
                              qcOverride: qcOverrideAccepted);
                          } on Exception catch (error) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(error.toString().replaceFirst('Exception: ', '')),
                              backgroundColor: Colors.red,
                            ));
                            return;
                          }
                          if (res == null) return;
                          final lowAlerts = (res['lowStockAlerts'] as List?)?.cast<String>() ?? const [];
                          final depleted = (res['depletedItems'] as List?)?.cast<String>() ?? const [];
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  [
                                    'تم اعتماد الدفعة (${res['approvedCount'] ?? readySamples.length} عينة) للفاتورة $invId',
                                    if (depleted.isNotEmpty) 'عجز مستهلكات: ${depleted.join("، ")}',
                                    if (lowAlerts.isNotEmpty) 'تنبيه قرب نفاذ: ${lowAlerts.join("، ")}',
                                  ].join(' | '),
                                ),
                                backgroundColor: (depleted.isNotEmpty || lowAlerts.isNotEmpty)
                                    ? Colors.orange.shade800
                                    : const Color(0xFF0F6224),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.done_all_rounded, size: 16),
                        label: Text('اعتماد الجاهز ($readyCount)', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final vet = context.watch<VeterinaryProvider>();
    final invoices = {for (final link in labProv.invoices) link.invoiceId: link};
    final cancelled = {for (final inv in vet.invoicesList) if (inv['paymentStatus'] == 'ملغاة') inv['id']};
    final allOrders = labProv.orders.where((order) => order.readyForAnalysis &&
        !cancelled.contains(order.invoiceId) && invoices[order.invoiceId]?.paymentStatus != 'ملغاة').toList();
    int count(SampleStatus status) => allOrders.where((order) => order.status == status).length;

    final filtered = allOrders.where((order) {
      if (_filterStatus == 'open' && (order.status == SampleStatus.approved || order.status == SampleStatus.rejected)) return false;
      if (_filterStatus == 'pending' && order.status != SampleStatus.pendingApproval) return false;
      if (_filterStatus == 'device' && order.status != SampleStatus.pendingDevice) return false;
      if (_filterStatus == 'approved' && order.status != SampleStatus.approved) return false;
      if (_filterStatus == 'rejected' && order.status != SampleStatus.rejected) return false;

      final query = _searchQuery.toLowerCase();
      if (query.isEmpty) return true;
      final invOwner = invoices[order.invoiceId]?.customerName ?? '';
      return order.patientName.toLowerCase().contains(query) ||
          order.barcode.toLowerCase().contains(query) ||
          order.invoiceId.toLowerCase().contains(query) ||
          order.doctorName.toLowerCase().contains(query) ||
          order.testCategory.toLowerCase().contains(query) ||
          (order.patientInfo?.animalName.toLowerCase().contains(query) ?? false) ||
          (order.patientInfo?.chipNumber?.toLowerCase().contains(query) ?? false) ||
          (invoices[order.invoiceId]?.customerPhone.contains(query) ?? false) ||
          invOwner.toLowerCase().contains(query);
    }).toList();
    int rank(LabSampleOrder order) {
      if (order.status == SampleStatus.approved || order.status == SampleStatus.rejected) return 3;
      final priority = order.intakeDetails['priority'];
      return priority == SamplePriority.stat.nameAr ? 0 : priority == SamplePriority.urgent.nameAr ? 1 : 2;
    }
    final position = {for (int i = 0; i < filtered.length; i++) filtered[i]: i};
    filtered.sort((a, b) {
      final compare = rank(a).compareTo(rank(b));
      return compare != 0 ? compare : position[a]!.compareTo(position[b]!);
    });

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header & Filter Bar
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'محطة اعتماد ومراجعة الطبيب البيطري للتحاليل (Veterinary Verification Workbench)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'مراجعة وتأكيد القيم القادمة من أجهزة CBC والكيمياء الحيوية قبل اعتمادها ونشرها بالفاتورة البيطرية',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                    ),
                  ],
                ),

                // Status Tabs
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _buildFilterChip('العينات المفتوحة', 'open'),
                    _buildFilterChip('بانتظار الاعتماد (${count(SampleStatus.pendingApproval)})', 'pending'),
                    _buildFilterChip('بانتظار النتائج (${count(SampleStatus.pendingDevice)})', 'device'),
                    _buildFilterChip('المعتمدة (${count(SampleStatus.approved)})', 'approved'),
                    _buildFilterChip('المرفوضة (${count(SampleStatus.rejected)})', 'rejected'),
                    _buildFilterChip('الكل (${allOrders.length})', 'all'),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Search Bar
            LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                width: constraints.maxWidth < 460 ? double.infinity : 380,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'بحث بالمريض/العميل، الباركود، الفاتورة، الطبيب أو الفحص...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.textGray),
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
            ),

            const SizedBox(height: 12),

            // Scrollable Alerts, Supply Receipt Banner, Batch Bar, and Sample Orders List
            Expanded(
              child: ListView(
                children: [
                  _buildDoctorSupplyBanner(context, labProv),
                  DepartmentPendingAlertsSummary(
                    stageKey: 'lab',
                    stageLabel: 'المختبر البيطري',
                    onNavigate: widget.onNavigate,
                  ),
                  _buildHerdBatchActionBar(context, labProv, allOrders),
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.textGray),
                            SizedBox(height: 12),
                            Text(
                              'لا توجد نتائج تحاليل مطابقة بحاجة للاعتماد حالياً',
                              style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...filtered.map((order) {
                      final isApproved = order.status == SampleStatus.approved;
                      final isRejected = order.status == SampleStatus.rejected;
                      final isDeviceWait = order.status == SampleStatus.pendingDevice;
                      final Color borderColor = isApproved
                          ? Colors.green.shade300
                          : isRejected
                              ? Colors.red.shade300
                              : isDeviceWait
                                  ? Colors.orange.shade300
                                  : AppColors.primary.withValues(alpha: 0.3);

                      final iconBox = Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isApproved ? Colors.green.shade50 : AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          isApproved ? Icons.verified_rounded : Icons.qr_code_scanner_rounded,
                          color: isApproved ? Colors.green.shade700 : AppColors.primary,
                          size: 26,
                        ),
                      );

                      final patientBlock = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                order.patientName,
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
                                child: Text(order.speciesOrType, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark)),
                              ),
                              if ((order.patientInfo?.headCount ?? 1) > 1 || (order.patientInfo?.isGroupScope ?? false))
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Colors.amber.shade300),
                                  ),
                                  child: Text(
                                    order.patientInfo?.scopeLabel ?? 'قطيع',
                                    style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: Colors.brown.shade900),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'الباركود: ${order.barcode} | الفاتورة: ${order.invoiceId} | الطبيب المعالج: ${order.doctorName}',
                            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                          ),
                          const SizedBox(height: 6),
                          ServicePendingAlertsBanner(
                            invoiceId: order.invoiceId,
                            compact: true,
                            highlightStageKey: 'lab',
                          ),
                        ],
                      );

                      final testDeviceBlock = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(order.testCategory, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.primary)),
                          const SizedBox(height: 4),
                          Text(order.deviceName, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          if (order.simulatedResults)
                            Text('محاكاة • ${order.results.length} قراءة تدريبية', style: TextStyle(color: Colors.brown.shade800)),
                        ],
                      );

                      final statusPill = Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isApproved
                              ? Colors.green.shade50
                              : isRejected
                                  ? Colors.red.shade50
                                  : isDeviceWait
                                      ? Colors.orange.shade50
                                      : Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isApproved
                                ? Colors.green.shade300
                                : isRejected
                                    ? Colors.red.shade300
                                    : isDeviceWait
                                        ? Colors.orange.shade300
                                        : Colors.amber.shade400,
                          ),
                        ),
                        child: Text(
                          isApproved
                              ? 'معتمد ✅'
                              : isRejected
                                  ? 'مرفوض ❌'
                                  : isDeviceWait
                                      ? 'بانتظار الجهاز 🔌'
                                      : 'قيد المراجعة ⏳',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 12,
                            color: isApproved
                                ? Colors.green.shade800
                                : isRejected
                                    ? Colors.red.shade800
                                    : isDeviceWait
                                        ? Colors.orange.shade900
                                        : Colors.amber.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );

                      final actionBtn = ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isApproved ? Colors.grey.shade800 : AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => isApproved
                            ? _showOfficialSampleReportModal(context, order)
                            : _openVerificationDialog(context, order),
                        icon: Icon(isApproved ? Icons.visibility_rounded : Icons.edit_note_rounded, color: Colors.white, size: 16),
                        label: Text(
                          isApproved ? 'معاينة التقرير الرسمي' : (order.status == SampleStatus.pendingDevice ? 'إدخال النتائج' : 'مراجعة واعتماد'),
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.white),
                        ),
                      );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor, width: 1),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 3)),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, cardConstraints) {
                            if (cardConstraints.maxWidth < 760) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      iconBox,
                                      const SizedBox(width: 12),
                                      Expanded(child: patientBlock),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  testDeviceBlock,
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      statusPill,
                                      actionBtn,
                                    ],
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                iconBox,
                                const SizedBox(width: 16),
                                Expanded(flex: 3, child: patientBlock),
                                const SizedBox(width: 12),
                                Expanded(flex: 2, child: testDeviceBlock),
                                const SizedBox(width: 12),
                                statusPill,
                                const SizedBox(width: 16),
                                actionBtn,
                              ],
                            );
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'TajawalM',
          fontSize: 12,
          color: isSelected ? Colors.white : AppColors.textDark,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.grey.shade200,
      onSelected: (_) => setState(() => _filterStatus = value),
    );
  }
}
