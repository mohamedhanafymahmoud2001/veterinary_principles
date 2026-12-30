import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../compnanet/app_colors.dart';
import '../core/clinic_identity.dart';
import '../core/qr_barcode_encoder.dart';
import '../models/lab_models.dart';
import '../models/lab_models_enhanced.dart';
import 'lab_file_saver_stub.dart'
    if (dart.library.io) 'lab_file_saver_io.dart'
    if (dart.library.js_interop) 'lab_file_saver_web.dart' as file_saver;

/// خيارات إظهار عناصر التقرير المطبوع والمصدّر
class LabReportOptions {
  final bool includeHeader;
  final bool includeFooter;
  final bool includeLogo;
  final bool includeQrCode;
  final bool includeBarcode;
  final bool includeSignature;
  final bool includeWatermark;
  final bool includeReferenceRange;
  final bool includeNotes;

  const LabReportOptions({
    this.includeHeader = true,
    this.includeFooter = true,
    this.includeLogo = true,
    this.includeQrCode = true,
    this.includeBarcode = true,
    this.includeSignature = true,
    this.includeWatermark = true,
    this.includeReferenceRange = true,
    this.includeNotes = true,
  });
}

/// نموذج قسم جدول في المستندات الرسمية العامة
class OfficialDocumentSection {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final bool highlightLastColumnStatus;

  const OfficialDocumentSection({
    required this.title,
    required this.headers,
    required this.rows,
    this.highlightLastColumnStatus = false,
  });
}

/// صف نتيجة حيوان فردي داخل تقرير القطيع
class HerdAnimalReportRow {
  final int index;
  final String animalLabel;
  final String barcodeOrTag;
  final String testCategory;
  final String resultSummary;
  final String statusLabel;
  final bool isAbnormal;

  const HerdAnimalReportRow({
    required this.index,
    required this.animalLabel,
    required this.barcodeOrTag,
    required this.testCategory,
    required this.resultSummary,
    required this.statusLabel,
    this.isAbnormal = false,
  });
}

/// نتيجة تحليل واحد لحيوان محدد داخل القطيع
class HerdAnimalTestOutcome {
  final String testCategory;
  final String barcodeOrTag;
  final String resultSummary;
  final String statusLabel;
  final bool isAbnormal;

  const HerdAnimalTestOutcome({
    required this.testCategory,
    required this.barcodeOrTag,
    required this.resultSummary,
    required this.statusLabel,
    this.isAbnormal = false,
  });
}

/// صف موحّد لحيوان داخل القطيع يجمع نتائج جميع التحاليل الخاصة بهذا الرأس
class HerdAnimalMatrixRow {
  final int index;
  final String animalLabel;
  final String barcodeOrTag;
  final List<HerdAnimalTestOutcome> tests;
  final bool isAbnormal;
  final String overallStatusLabel;

  const HerdAnimalMatrixRow({
    required this.index,
    required this.animalLabel,
    required this.barcodeOrTag,
    required this.tests,
    this.isAbnormal = false,
    required this.overallStatusLabel,
  });
}

/// Shared export, printable HTML/PDF-ready report, CSV, HL7 and deterministic QR renderer.
class LabExportService {
  static LabInvoiceLink _reportForRelease(LabInvoiceLink invoice) {
    if (!invoice.canReleaseResults) {
      throw Exception('التقرير متاح للتصدير بعد اعتماد النتائج الفعلية');
    }
    return invoice.releasedResults;
  }
  static String? _cachedLogoDataUri;

  static Future<void> _ensureLogoLoaded() async {
    if (_cachedLogoDataUri != null) return;
    try {
      final bytes = await rootBundle.load('assets/images/logo.png');
      final slice = bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
      _cachedLogoDataUri = 'data:image/png;base64,${base64Encode(slice)}';
    } catch (_) {
      _cachedLogoDataUri = '';
    }
  }

  static Future<String> exportInvoiceHtml(
    LabInvoiceLink invoice, {
    bool openForPrint = true,
  }) async {
    await _ensureLogoLoaded();
    final html = buildInvoiceHtml(_reportForRelease(invoice));
    final fileName =
        'vet_lab_${invoice.invoiceId}_${DateTime.now().millisecondsSinceEpoch}.html';
    return file_saver.saveAndOpenLabFile(
      fileName: fileName,
      content: html,
      mimeType: 'text/html',
      openFile: openForPrint,
    );
  }

  static Future<String> saveRawFile({
    required String fileName,
    required String content,
    required String mimeType,
    bool openFile = false,
  }) {
    return file_saver.saveAndOpenLabFile(
      fileName: fileName,
      content: content,
      mimeType: mimeType,
      openFile: openFile,
    );
  }

  static final RegExp _numericValuePattern = RegExp(r'^-?\d+(?:\.\d+)?$');

  /// CSV cell formatter with UTF-8/Excel escaping and CWE-1236 formula-injection protection.
  static String _csvCell(dynamic raw) {
    var s = (raw ?? '').toString().replaceAll('\r\n', ' ').replaceAll('\r', ' ').replaceAll('\n', ' ');
    final trimmed = s.trimLeft();
    if (trimmed.isNotEmpty && !_numericValuePattern.hasMatch(s.trim())) {
      final first = trimmed[0];
      if (first == '=' || first == '+' || first == '-' || first == '@' || first == '\t') {
        s = "'$s";
      }
    }
    return '"${s.replaceAll('"', '""')}"';
  }

  /// HL7 v2 field delimiter escaper (\, |, ^, ~, &)
  static String _hl7Esc(String raw) => raw
      .replaceAll('\\', r'\E\')
      .replaceAll('|', r'\F\')
      .replaceAll('^', r'\S\')
      .replaceAll('~', r'\R\')
      .replaceAll('&', r'\T\')
      .replaceAll('\r\n', ' ')
      .replaceAll('\n', ' ')
      .replaceAll('\r', ' ');

  static String _stripNegatedHealthyPhrases(String lower) => lower
      .replaceAll('غير مصابة', ' ')
      .replaceAll('غير مصاب', ' ')
      .replaceAll('خالي من', ' ')
      .replaceAll('خالية من', ' ')
      .replaceAll('non-reactive', ' ')
      .replaceAll('non reactive', ' ');

  static final RegExp _abnormalWordRegex = RegExp(
    r'(?:^|[^a-z])(positive|pos|abnormal|reactive|high|low|critical|few|turbid|\+ve)(?:$|[^a-z])',
    caseSensitive: false,
  );
  static final RegExp _cancelledArabicRegex = RegExp(r'(?:^|[\s\-/(])(ملغى|ملغاة|ملغي)(?:$|[\s\-/)])');

  static bool _isAbnormalResultLabel(String raw) {
    final cleaned = _stripNegatedHealthyPhrases(raw.toLowerCase().trim());
    if (cleaned.isEmpty) return false;
    return cleaned.contains('غير سليم') ||
        cleaned.contains('غير طبيعي') ||
        cleaned.contains('غير مدفوعة') ||
        cleaned.contains('غير متوفر') ||
        cleaned.contains('يتطلب متابعة') ||
        cleaned.contains('مصاب') ||
        cleaned.contains('حرج') ||
        cleaned.contains('مرتفع') ||
        cleaned.contains('منخفض') ||
        cleaned.contains('مرفوض') ||
        _cancelledArabicRegex.hasMatch(cleaned) ||
        cleaned.contains('إيجابي') ||
        cleaned.contains('+ ve') ||
        _abnormalWordRegex.hasMatch(cleaned);
  }

  static bool _isHealthyStatusLabel(String raw) {
    final lower = raw.toLowerCase().trim();
    if (lower.isEmpty || _isAbnormalResultLabel(raw)) return false;
    return lower.contains('سليم') ||
        lower.contains('مدفوعة') ||
        lower.contains('متوفر') ||
        lower.contains('معتمد') ||
        lower.contains('normal') ||
        lower.contains('negative') ||
        lower.contains('neg');
  }

  static Future<String> exportInvoiceCsv(LabInvoiceLink invoice) async {
    final report = _reportForRelease(invoice);
    final buf = StringBuffer('\uFEFF');
    buf.writeln(
        'InvoiceID,OrderID,Barcode,Patient,Species,Category,ParamCode,ParamName,Value,Unit,RefRange,Status');
    for (final order in report.labOrders) {
      if (order.results.isEmpty) {
        buf.writeln([
          _csvCell(invoice.invoiceId),
          _csvCell(order.id),
          _csvCell(order.barcode),
          _csvCell(order.patientName),
          _csvCell(order.speciesOrType),
          _csvCell(order.testCategory),
          _csvCell(''),
          _csvCell(''),
          _csvCell(''),
          _csvCell(''),
          _csvCell(''),
          _csvCell(order.status.name),
        ].join(','));
      } else {
        for (final p in order.results) {
          final valStr = p.isQualitative ? (p.textResult ?? '-') : p.value.toString();
          final refStr = p.isQualitative ? (p.notes ?? '-') : '${p.minRef}-${p.maxRef}';
          buf.writeln([
            _csvCell(invoice.invoiceId),
            _csvCell(order.id),
            _csvCell(order.barcode),
            _csvCell(order.patientName),
            _csvCell(order.speciesOrType),
            _csvCell(order.testCategory),
            _csvCell(p.code),
            _csvCell(p.nameAr),
            _csvCell(valStr),
            _csvCell(p.unit),
            _csvCell(refStr),
            _csvCell(p.status.name),
          ].join(','));
        }
      }
    }
    final csv = buf.toString();
    final fileName =
        'vet_lab_${invoice.invoiceId}_${DateTime.now().millisecondsSinceEpoch}.csv';
    final savedPath = await file_saver.saveAndOpenLabFile(
      fileName: fileName,
      content: csv,
      mimeType: 'text/csv;charset=utf-8',
    );
    try {
      await Clipboard.setData(ClipboardData(text: csv));
    } catch (_) {}
    return savedPath;
  }

  static Future<String> exportInvoiceHl7(LabInvoiceLink invoice) async {
    final hl7 = buildHl7ForOrders(_reportForRelease(invoice).labOrders);
    final fileName =
        'vet_lab_${invoice.invoiceId}_${DateTime.now().millisecondsSinceEpoch}.hl7';
    final savedPath = await file_saver.saveAndOpenLabFile(
      fileName: fileName,
      content: hl7,
      mimeType: 'text/plain',
    );
    try {
      await Clipboard.setData(ClipboardData(text: hl7));
    } catch (_) {}
    return savedPath;
  }

  static Future<String> exportOrderReport(
    LabSampleOrderEnhanced order, {
    required ReportFormat format,
    required ReportTemplate template,
    LabReportOptions options = const LabReportOptions(),
  }) async {
    if (!order.isComplete) throw Exception('اعتمد نتيجة العينة قبل تصدير التقرير');
    final ts = DateTime.now().millisecondsSinceEpoch;
    String content;
    String ext;
    String mime;
    bool open = false;

    switch (format) {
      case ReportFormat.csv:
      case ReportFormat.excel:
        ext = 'csv';
        mime = 'text/csv;charset=utf-8';
        final buf = StringBuffer('\uFEFF')
          ..writeln('OrderID,Barcode,Patient,Species,Doctor,Category,Code,Name,Value,Unit,MinRef,MaxRef,Status');
        if (order.results.isEmpty) {
          buf.writeln([
            _csvCell(order.id),
            _csvCell(order.barcode),
            _csvCell(order.patientName),
            _csvCell(order.species),
            _csvCell(order.doctorName),
            _csvCell(order.testCategory),
            _csvCell(''),
            _csvCell(''),
            _csvCell(''),
            _csvCell(''),
            _csvCell(''),
            _csvCell(''),
            _csvCell(order.status.nameAr),
          ].join(','));
        } else {
          for (final r in order.results) {
            final valStr = r.isQualitative ? (r.textResult ?? '-') : r.value.toString();
            buf.writeln([
              _csvCell(order.id),
              _csvCell(order.barcode),
              _csvCell(order.patientName),
              _csvCell(order.species),
              _csvCell(order.doctorName),
              _csvCell(order.testCategory),
              _csvCell(r.code),
              _csvCell(r.nameAr),
              _csvCell(valStr),
              _csvCell(r.unit),
              _csvCell(r.isQualitative ? '' : r.minRef),
              _csvCell(r.isQualitative ? '' : r.maxRef),
              _csvCell(r.status.name),
            ].join(','));
          }
        }
        content = buf.toString();
        break;
      case ReportFormat.hl7:
        ext = 'hl7';
        mime = 'text/plain';
        content = buildHl7ForEnhancedOrder(order);
        break;
      case ReportFormat.pdf:
      case ReportFormat.html:
        await _ensureLogoLoaded();
        ext = 'html';
        mime = 'text/html';
        open = true;
        content = buildOrderHtml(order, template: template, options: options);
        break;
    }

    final savedPath = await file_saver.saveAndOpenLabFile(
      fileName: 'report_${order.accessionNumber}_$ts.$ext',
      content: content,
      mimeType: mime,
      openFile: open,
    );
    try {
      await Clipboard.setData(ClipboardData(text: content));
    } catch (_) {}
    return savedPath;
  }

  static String _hl7TimestampNow() {
    final compact = DateTime.now().toIso8601String().replaceAll(RegExp(r'[-:T.]'), '');
    return compact.length >= 14 ? compact.substring(0, 14) : compact.padRight(14, '0');
  }

  static String _buildObxLine(int index, TestResultParameter r) {
    final valueType = r.isQualitative ? 'ST' : 'NM';
    final obsValue = r.isQualitative ? _hl7Esc(r.textResult ?? '-') : '${r.value}';
    final refRange = r.isQualitative ? _hl7Esc(r.notes ?? '') : '${r.minRef}-${r.maxRef}';
    return 'OBX|$index|$valueType|${_hl7Esc(r.code)}^${_hl7Esc(r.nameEn)}||$obsValue|${_hl7Esc(r.unit)}|$refRange|${r.status.name.toUpperCase()}|||F';
  }

  static String buildHl7ForOrders(List<LabSampleOrder> orders) {
    final nowStr = _hl7TimestampNow();
    final buf = StringBuffer();
    for (final o in orders) {
      buf.writeln('MSH|^~\\&|ALMABADI_LIS|VET_LAB|ERP|$nowStr||ORU^R01|${_hl7Esc(o.id)}|P|2.3.1');
      buf.writeln('PID|||${_hl7Esc(o.barcode)}||${_hl7Esc(o.patientName)}||${_hl7Esc(o.speciesOrType)}');
      buf.writeln('OBR|1|${_hl7Esc(o.id)}|${_hl7Esc(o.barcode)}|${_hl7Esc(o.testCategory)}|||');
      for (int i = 0; i < o.results.length; i++) {
        buf.writeln(_buildObxLine(i + 1, o.results[i]));
      }
      buf.writeln('');
    }
    return buf.toString();
  }

  static String buildHl7ForEnhancedOrder(LabSampleOrderEnhanced o) {
    final nowStr = _hl7TimestampNow();
    final buf = StringBuffer()
      ..writeln('MSH|^~\\&|ALMABADI_LIS|VET_LAB|ERP|$nowStr||ORU^R01|${_hl7Esc(o.id)}|P|2.3.1')
      ..writeln('PID|||${_hl7Esc(o.barcode)}||${_hl7Esc(o.patientName)}||${_hl7Esc(o.species)}')
      ..writeln('OBR|1|${_hl7Esc(o.accessionNumber)}|${_hl7Esc(o.barcode)}|${_hl7Esc(o.testCategory)}|||');
    for (int i = 0; i < o.results.length; i++) {
      buf.writeln(_buildObxLine(i + 1, o.results[i]));
    }
    return buf.toString();
  }

  /// تصدير فاتورة ضريبية رسمية بهوية مختبر المبادئ البيطري
  static Future<String> exportTaxInvoiceHtml(
    Map<String, dynamic> invoice, {
    bool openForPrint = true,
    List<LabSampleOrder> linkedLabOrders = const [],
  }) async {
    await _ensureLogoLoaded();
    final html = buildTaxInvoiceHtml(invoice, linkedLabOrders: linkedLabOrders);
    final invId = (invoice['id'] ?? 'INV').toString();
    final fileName = 'tax_invoice_${invId}_${DateTime.now().millisecondsSinceEpoch}.html';
    return file_saver.saveAndOpenLabFile(
      fileName: fileName,
      content: html,
      mimeType: 'text/html',
      openFile: openForPrint,
    );
  }

  /// تصدير أي مستند أو تقرير مالي / إداري / مخزني بالهوية الرسمية الموحدة
  static Future<String> exportOfficialDocumentHtml({
    required String filePrefix,
    required String docTitle,
    required String bannerTitle,
    required String docNumber,
    required List<MapEntry<String, String>> rightColumnPairs,
    required List<MapEntry<String, String>> leftColumnPairs,
    required List<OfficialDocumentSection> sections,
    List<MapEntry<String, String>> summaryRows = const [],
    String? notes,
    String directorLabel = 'المدير المالي / المعتمد',
    bool openForPrint = true,
  }) async {
    await _ensureLogoLoaded();
    final html = buildOfficialDocumentHtml(
      docTitle: docTitle,
      bannerTitle: bannerTitle,
      docNumber: docNumber,
      rightColumnPairs: rightColumnPairs,
      leftColumnPairs: leftColumnPairs,
      sections: sections,
      summaryRows: summaryRows,
      notes: notes,
      directorLabel: directorLabel,
    );
    final fileName = '${filePrefix}_${docNumber}_${DateTime.now().millisecondsSinceEpoch}.html';
    return file_saver.saveAndOpenLabFile(
      fileName: fileName,
      content: html,
      mimeType: 'text/html',
      openFile: openForPrint,
    );
  }

  static String buildTaxInvoiceHtml(
    Map<String, dynamic> invoice, {
    List<LabSampleOrder> linkedLabOrders = const [],
  }) {
    final id = (invoice['id'] ?? 'INV-2026').toString();
    final customer = (invoice['customer'] ?? invoice['clientName'] ?? 'عميل نقدي').toString();
    final phone = (invoice['phone'] ?? '-').toString();
    final region = (invoice['region'] ?? ClinicIdentity.mainCity).toString();
    final animal = (invoice['animal'] ?? invoice['animalName'] ?? '-').toString();
    final species = (invoice['species'] ?? '').toString();
    final serviceType = (invoice['serviceType'] ?? 'خدمات بيطرية ومخبرية').toString();
    final date = (invoice['date'] ?? '').toString();
    final status = (invoice['status'] ?? invoice['paymentStatus'] ?? 'مدفوعة').toString();
    final method = (invoice['method'] ?? invoice['paymentMethod'] ?? 'نقدي / مدى').toString();
    final headCount = SafeCast.toInt(invoice['headCount'], 1).clamp(1, 100000);
    final animalScope = (invoice['animalScope'] ?? (headCount > 1 ? 'herd' : 'single')).toString();
    final scopeLabel = (invoice['scopeLabel'] ??
            (animalScope == 'all'
                ? 'جميع حيوانات العميل ($headCount رأس)'
                : (animalScope == 'herd' || headCount > 1 ? 'قطيع ($headCount رأس)' : 'حيوان واحد')))
        .toString();
    final subtotal = SafeCast.toDouble(invoice['subtotal']);
    final discount = SafeCast.toDouble(invoice['discount']).clamp(0.0, double.infinity);
    final rawVat = invoice['vat'] ?? invoice['taxAmount'];
    final netTaxable = (subtotal - discount).clamp(0.0, double.infinity);
    final vat = rawVat != null ? SafeCast.toDouble(rawVat) : SafeCast.roundMoney(netTaxable * 0.15);
    final rawTotal = invoice['total'] ?? invoice['grandTotal'];
    final total = rawTotal != null ? SafeCast.toDouble(rawTotal) : SafeCast.roundMoney(netTaxable + vat);
    final rawItems = invoice['items'];
    final items = rawItems is List ? rawItems : const [];

    final List<List<String>> rows = items.asMap().entries.map((entry) {
      final idx = entry.key + 1;
      final item = entry.value is Map ? Map<String, dynamic>.from(entry.value as Map) : <String, dynamic>{};
      final name = (item['name'] ?? 'بند خدمة').toString();
      final category = (item['category'] ?? serviceType).toString();
      final qty = SafeCast.toDouble(item['qty'], 1.0);
      final qtyStr = qty == qty.roundToDouble() ? '${qty.toInt()}' : qty.toStringAsFixed(2);
      final price = SafeCast.toDouble(item['unitPrice'] ?? item['price']);
      final lineTotal = item['total'] != null ? SafeCast.toDouble(item['total']) : SafeCast.roundMoney(qty * price);
      return <String>[
        '$idx',
        name,
        category,
        qtyStr,
        '${price.toStringAsFixed(2)} ر.س',
        '${lineTotal.toStringAsFixed(2)} ر.س',
      ];
    }).toList();

    final zatcaTimestamp = DateTime.tryParse(date.trim()) ?? DateTime.now();
    final zatcaQr = ZatcaQrHelper.encodeTlvBase64(
      timestamp: zatcaTimestamp,
      totalWithVat: total,
      vatAmount: vat,
    );

    return buildOfficialDocumentHtml(
      docTitle: 'فاتورة ضريبية مبسطة - $id',
      bannerTitle: 'فاتورة ضريبية مبسطة - Simplified Tax Invoice',
      docNumber: id,
      qrData: zatcaQr,
      rightColumnPairs: [
        MapEntry('رقم الفاتورة', id),
        MapEntry('اسم المالك / العميل', customer),
        MapEntry('اسم الحيوان / القطيع', animal),
        MapEntry('نطاق الفاتورة', scopeLabel),
      ],
      leftColumnPairs: [
        MapEntry('المنطقة / الفرع', region),
        MapEntry('جوال العميل', phone),
        MapEntry('الفصيلة / العدد', '${species.isEmpty ? serviceType : species}${headCount > 1 ? " ($headCount رأس)" : ""}'),
        MapEntry('التاريخ والحالة', '$date — $method ($status)'),
      ],
      sections: [
        OfficialDocumentSection(
          title: 'بنود الفاتورة والخدمات الضريبية - Invoice Line Items',
          headers: const ['#', 'البيان / الخدمة', 'التصنيف', 'الكمية', 'سعر الوحدة', 'الإجمالي'],
          rows: rows.isEmpty ? const <List<String>>[const ['-', 'لا توجد بنود', '-', '-', '-', '0.00 ر.س']] : rows,
        ),
        if (linkedLabOrders.isNotEmpty) ...() {
          final matrixRows = buildHerdAnimalMatrix(linkedLabOrders);
          if (matrixRows.isEmpty) return const <OfficialDocumentSection>[];
          return [
            OfficialDocumentSection(
              title: 'نتائج التحاليل المخبرية المرتبطة بالفاتورة (${matrixRows.length} رأس × ${linkedLabOrders.length} تحليل)',
              headers: const ['#', 'الحيوان / الرأس', 'الباركود', 'نتائج جميع التحاليل للرأس', 'الحالة'],
              rows: matrixRows
                  .map((m) => [
                        '${m.index}',
                        m.animalLabel,
                        m.barcodeOrTag,
                        m.tests.map((t) => '${t.testCategory}: ${t.resultSummary} [${t.statusLabel}]').join('  |  '),
                        m.overallStatusLabel,
                      ])
                  .toList(),
              highlightLastColumnStatus: true,
            ),
          ];
        }(),
      ],
      summaryRows: [
        MapEntry('المجموع الخاضع للضريبة', '${subtotal.toStringAsFixed(2)} ر.س'),
        if (discount > 0) MapEntry('الخصم الممنوح', '- ${discount.toStringAsFixed(2)} ر.س'),
        MapEntry('ضريبة القيمة المضافة (15%)', '${vat.toStringAsFixed(2)} ر.س'),
        MapEntry('الإجمالي النهائي شامل الضريبة', '${total.toStringAsFixed(2)} ر.س'),
      ],
      directorLabel: 'المسؤول المالي / أمين الصندوق',
      notes: 'الرقم الضريبي: ${ClinicIdentity.vatNumber} | هذه الفاتورة الضريبية المبسطة صادرة إلكترونياً وفق متطلبات هيئة الزكاة والضريبة والجمارك (ZATCA) ومعايير الجودة ISO 9001:2015.',
    );
  }

  /// منشئ المستند الرسمي الموحد لأي تقرير مالي أو مخزني أو إداري
  static String buildOfficialDocumentHtml({
    required String docTitle,
    required String bannerTitle,
    required String docNumber,
    String? qrData,
    required List<MapEntry<String, String>> rightColumnPairs,
    required List<MapEntry<String, String>> leftColumnPairs,
    required List<OfficialDocumentSection> sections,
    List<MapEntry<String, String>> summaryRows = const [],
    String? notes,
    String directorLabel = 'المدير المالي / المعتمد',
    LabReportOptions options = const LabReportOptions(),
  }) {
    final bodyBuf = StringBuffer();
    for (final sec in sections) {
      final headerCells = sec.headers.map((h) => '<th>${_esc(h)}</th>').join();
      final rowHtml = sec.rows.map((row) {
        final cells = row.asMap().entries.map((e) {
          final val = e.value;
          final isLast = e.key == row.length - 1;
          String style = '';
          if (sec.highlightLastColumnStatus && isLast) {
            if (_isAbnormalResultLabel(val)) {
              style = 'color:#b91c1c;font-weight:bold;text-align:center;';
            } else if (_isHealthyStatusLabel(val)) {
              style = 'background:#16a34a;color:#fff;font-weight:bold;text-align:center;';
            }
          }
          return '<td style="$style">${_esc(val)}</td>';
        }).join();
        return '<tr>$cells</tr>';
      }).join();

      bodyBuf.writeln('''
        <div class="sec-box">
          <div class="sec-subhdr">${_esc(sec.title)}</div>
          <table class="data-table">
            <thead><tr>$headerCells</tr></thead>
            <tbody>${rowHtml.isEmpty ? '<tr><td colspan="${sec.headers.length}" style="text-align:center;">لا توجد بيانات</td></tr>' : rowHtml}</tbody>
          </table>
        </div>
      ''');
    }

    if (summaryRows.isNotEmpty) {
      final sumHtml = summaryRows.asMap().entries.map((entry) {
        final isLast = entry.key == summaryRows.length - 1;
        return '<div class="${isLast ? 'sum-row grand' : 'sum-row'}"><span>${_esc(entry.value.key)}</span><strong>${_esc(entry.value.value)}</strong></div>';
      }).join();
      bodyBuf.writeln('<div class="totals-box">$sumHtml</div>');
    }

    return _wrapAlMabadiOfficialDocument(
      pageTitle: docTitle,
      bannerTitle: bannerTitle,
      barcodeValue: docNumber,
      qrData: qrData ?? 'ALMABADI|$docNumber|$bannerTitle',
      rightColumnPairs: rightColumnPairs,
      leftColumnPairs: leftColumnPairs,
      bodyHtml: bodyBuf.toString(),
      directorLabel: directorLabel,
      notesText: notes,
      options: options,
    );
  }

  /// بناء HTML تقرير الفحوصات المخبرية المطابق تماماً للقالب الرسمي القديم (5 أنواع تقارير)
  static String buildInvoiceHtml(LabInvoiceLink invoice) {
    final firstOrder = invoice.labOrders.isNotEmpty ? invoice.labOrders.first : null;
    final pInfo = firstOrder?.patientInfo;
    final barcode = firstOrder?.barcode ?? invoice.invoiceId;
    final region = invoice.region ?? pInfo?.region ?? '';
    final sampleTime = firstOrder?.orderDate ?? DateTime.now();
    final formattedDate =
        '${sampleTime.year}-${sampleTime.month.toString().padLeft(2, '0')}-${sampleTime.day.toString().padLeft(2, '0')} '
        '${(sampleTime.hour % 12 == 0 ? 12 : sampleTime.hour % 12).toString().padLeft(2, '0')}:${sampleTime.minute.toString().padLeft(2, '0')} ${sampleTime.hour >= 12 ? 'PM' : 'AM'}';

    final bannerTitle = _resolveBannerTitleForOrders(invoice.labOrders);
    final bodyHtml = _buildLabOrdersBodyHtml(invoice.labOrders, invoice.invoiceId);
    final headCount = invoice.totalHeadCount;
    final scopeDisplay = pInfo?.scopeLabel ?? (headCount > 1 ? 'قطيع ($headCount رأس)' : 'حيوان واحد');

    return _wrapAlMabadiOfficialDocument(
      pageTitle: 'مختبر المبادئ البيطري - تقرير ${invoice.invoiceId}',
      bannerTitle: bannerTitle,
      barcodeValue: barcode,
      qrData: 'ALMABADI|INV:${invoice.invoiceId}|BARCODE:$barcode|OWNER:${invoice.customerName}|HEADS:$headCount',
      rightColumnPairs: [
        MapEntry('الباركــــــــــــــــود', barcode),
        MapEntry('اســــم المـالك', invoice.customerName),
        MapEntry('اســــم الحيـوان', pInfo?.animalName ?? (firstOrder?.patientName ?? '-')),
        MapEntry('فصيلة الحيوان', pInfo?.species ?? (firstOrder?.speciesOrType ?? '-')),
        if (headCount > 1 || pInfo?.isGroupScope == true)
          MapEntry('نطاق الفحــــص', scopeDisplay),
      ],
      leftColumnPairs: [
        MapEntry('المنطــقة', region),
        MapEntry('جـوال المالك', invoice.customerPhone),
        MapEntry('النــــــــــــــــوع', pInfo?.gender ?? '-'),
        MapEntry('تاريخ الفحص', formattedDate),
        if (headCount > 1 || pInfo?.isGroupScope == true)
          MapEntry('عــدد الرؤوس', '$headCount رأس'),
      ],
      bodyHtml: bodyHtml,
      directorLabel: 'Lab Director',
    );
  }

  static String _resolveBannerTitleForOrders(List<LabSampleOrder> orders) {
    if (orders.isEmpty) return 'تقرير الفحص الشامل - General Analysis Report';
    final tmpl = orders.first.reportTemplateType;
    switch (tmpl) {
      case 'brucella_elisa':
        return 'تقرير فحص المالطية - Brucella Test Report';
      case 'semen':
        return 'تقرير فحص السائل المنوي - Semen Analysis';
      case 'culture':
        return 'تقرير التزريع البكتيري';
      case 'urine':
        return 'Urine Examination';
      default:
        return orders.length > 1
            ? 'تقرير الفحص الشامل - General Analysis Report'
            : '${orders.first.testCategory} - General Analysis Report';
    }
  }

  static String _buildLabOrdersBodyHtml(List<LabSampleOrder> orders, String invoiceId) {
    if (orders.isEmpty) {
      return '<p style="text-align:center;color:#64748b;">لا توجد فحوصات مسجلة</p>';
    }

    final matrixRows = buildHerdAnimalMatrix(orders);

    final isSingleAnimalMultiTest = matrixRows.length <= 1 &&
        orders.every((o) => (o.patientInfo?.headCount ?? 1) <= 1 && o.patientInfo?.animalScope != 'herd');
    if (orders.length > 4 && !isSingleAnimalMultiTest) {
      final totalBatchPrice = orders.fold<double>(0.0, (s, o) => s + o.testPrice);
      return _buildHerdMatrixHtmlSection(
        matrixRows,
        'تفاصيل ونتائج كل حيوان في القطيع — فاتورة $invoiceId (${orders.length} عينة | ${matrixRows.length} رأس | الإجمالي: ${totalBatchPrice.toStringAsFixed(2)} ر.س)',
      );
    }

    String coreBodyHtml;
    // إذا كان هناك تقريران أو أكثر من نوع general_panel (CBC + Chemistry + Parasites) نعرضهما بعمودين متجاورين كما في التقرير الشامل
    final generalOrders = orders.where((o) =>
        o.reportTemplateType == 'general_panel' ||
        o.reportTemplateType == 'hematology' ||
        o.reportTemplateType == 'chemistry' ||
        o.reportTemplateType == 'parasites').toList();

    if (generalOrders.length >= 2 && generalOrders.length == orders.length) {
      final hemaAndParasite = <LabSampleOrder>[];
      final bioChem = <LabSampleOrder>[];
      for (final o in generalOrders) {
        final cat = o.testCategory.toLowerCase();
        if (cat.contains('كيمياء') || cat.contains('chem') || cat.contains('biochem')) {
          bioChem.add(o);
        } else {
          hemaAndParasite.add(o);
        }
      }
      if (hemaAndParasite.isNotEmpty && bioChem.isNotEmpty) {
        final leftCol = hemaAndParasite.map(_buildSingleOrderHtml).join('<div style="height:10px;"></div>');
        final rightCol = bioChem.map(_buildSingleOrderHtml).join('<div style="height:10px;"></div>');
        coreBodyHtml = '''
          <div class="two-col-grid">
            <div class="col-pane">$rightCol</div>
            <div class="col-pane">$leftCol</div>
          </div>
        ''';
      } else {
        coreBodyHtml = orders.map((order) {
          final multiHeader = orders.length > 1
              ? '<div class="sec-subhdr" style="margin-top:8px;">${_esc(order.testCategory)} — ${_esc(order.patientName)} (${_esc(order.barcode)})</div>'
              : '';
          return '$multiHeader${_buildSingleOrderHtml(order)}';
        }).join('<div style="height:14px;"></div>');
      }
    } else {
      coreBodyHtml = orders.map((order) {
        final multiHeader = orders.length > 1
            ? '<div class="sec-subhdr" style="margin-top:8px;">${_esc(order.testCategory)} — ${_esc(order.patientName)} (${_esc(order.barcode)})</div>'
            : '';
        return '$multiHeader${_buildSingleOrderHtml(order)}';
      }).join('<div style="height:14px;"></div>');
    }

    if (matrixRows.length > 1) {
      final herdHtml = _buildHerdMatrixHtmlSection(
        matrixRows,
        'تفاصيل ونتائج كل حيوان في القطيع (${matrixRows.length} رأس) - Individual Herd Animals Results',
      );
      return '$herdHtml<div style="height:12px;"></div>$coreBodyHtml';
    }

    return coreBodyHtml;
  }

  static String _buildHerdMatrixHtmlSection(List<HerdAnimalMatrixRow> matrixRows, String title) {
    final List<String> allCategories = [];
    for (final m in matrixRows) {
      for (final t in m.tests) {
        if (!allCategories.contains(t.testCategory)) {
          allCategories.add(t.testCategory);
        }
      }
    }
    final bool useColumnPerTest = allCategories.length >= 2 && allCategories.length <= 4;

    final headerCols = useColumnPerTest
        ? allCategories.map((c) => '<th>${_esc(c)}</th>').join()
        : '<th>التحاليل والنتائج لكل رأس</th>';

    final rowsHtml = matrixRows.map((row) {
      final healthyOverall = _isHealthyStatusLabel(row.overallStatusLabel);
      final statusBg = row.isAbnormal ? '#fee2e2' : (healthyOverall ? '#dcfce7' : '#f8fafc');
      final statusFg = row.isAbnormal ? '#991b1b' : (healthyOverall ? '#166534' : '#334155');

      String testCellsHtml;
      if (useColumnPerTest) {
        testCellsHtml = allCategories.map((cat) {
          final matched = row.tests.where((t) => t.testCategory == cat).toList();
          if (matched.isEmpty) {
            return '<td style="text-align:center;color:#94a3b8;">-</td>';
          }
          final cellContent = matched.map((m) {
            final col = m.isAbnormal ? '#991b1b' : '#166534';
            return '<div style="margin-bottom:2px;"><span style="direction:ltr;display:inline-block;">${_esc(m.resultSummary)}</span> <strong style="color:$col;">[${_esc(m.statusLabel)}]</strong></div>';
          }).join();
          return '<td style="font-size:11px;text-align:center;">$cellContent</td>';
        }).join();
      } else {
        final joined = row.tests.map((m) {
          final col = m.isAbnormal ? '#991b1b' : '#166534';
          return '<div style="margin:2px 0;padding:2px 5px;border-radius:4px;background:#f8fafc;border:1px solid #e2e8f0;">'
              '<strong>${_esc(m.testCategory)}:</strong> '
              '<span style="direction:ltr;display:inline-block;">${_esc(m.resultSummary)}</span> '
              '<strong style="color:$col;">[${_esc(m.statusLabel)}]</strong></div>';
        }).join();
        testCellsHtml = '<td style="font-size:11px;">$joined</td>';
      }

      return '''
        <tr>
          <td style="text-align:center;">#${row.index.toString().padLeft(2, '0')}</td>
          <td style="font-weight:bold;">${_esc(row.animalLabel)}</td>
          <td style="text-align:center;direction:ltr;">${_esc(row.barcodeOrTag)}</td>
          $testCellsHtml
          <td style="text-align:center;background:$statusBg;color:$statusFg;font-weight:bold;">${_esc(row.overallStatusLabel)}</td>
        </tr>
      ''';
    }).join('\n');

    return '''
      <div class="sec-box">
        <div class="sec-subhdr">${_esc(title)}</div>
        <table class="data-table">
          <thead>
            <tr class="light-subhdr">
              <th>#</th>
              <th>الحيوان بالقطيع</th>
              <th>الباركود / الشريحة</th>
              $headerCols
              <th>الحالة العامة</th>
            </tr>
          </thead>
          <tbody>$rowsHtml</tbody>
        </table>
      </div>
    ''';
  }

  static List<HerdAnimalTestOutcome> _extractOutcomesForOrder(
    LabSampleOrder o, {
    Map? perHeadSample,
    required String barcodeOrTag,
  }) {
    final defaultAbn = o.results.any((r) => r.status != ParameterStatus.normal) || o.status == SampleStatus.rejected;
    final defaultStatus = o.status == SampleStatus.approved
        ? (defaultAbn ? 'معتمد (غير طبيعي)' : 'معتمد / سليم')
        : (o.status == SampleStatus.rejected ? 'مرفوض' : 'قيد الفحص');

    if (perHeadSample != null && perHeadSample['testResults'] is List && (perHeadSample['testResults'] as List).isNotEmpty) {
      return (perHeadSample['testResults'] as List).whereType<Map>().map((tr) {
        final tName = (tr['testCategory'] ?? o.testCategory).toString();
        final tRes = (tr['result'] ?? '-').toString();
        final tAbn = tr['isAbnormal'] == true || _isAbnormalResultLabel(tRes);
        final tStatus = (tr['statusLabel'] ?? (tAbn ? 'غير طبيعي / مصاب' : 'معتمد / سليم')).toString();
        return HerdAnimalTestOutcome(
          testCategory: tName,
          barcodeOrTag: barcodeOrTag,
          resultSummary: tRes,
          statusLabel: tStatus,
          isAbnormal: tAbn,
        );
      }).toList();
    }

    final explicitResult = (perHeadSample?['result'] ?? '').toString().trim();
    final explicitRate = (perHeadSample?['incidenceRate'] ?? '').toString().trim();
    final bool hasExplicitStatus = explicitResult.isNotEmpty;
    final bool explicitAbn = _isAbnormalResultLabel(explicitResult);
    final String effectiveStatus = hasExplicitStatus
        ? (explicitAbn ? 'مصاب / غير طبيعي' : 'سليم / معتمد')
        : defaultStatus;
    final bool effectiveAbn = hasExplicitStatus ? explicitAbn : defaultAbn;

    if (o.results.isNotEmpty) {
      // Group parameters by groupName when multiple panels exist inside one order
      final Map<String, List<TestResultParameter>> byGroup = {};
      for (final r in o.results) {
        final grp = (r.groupName ?? '').trim().isNotEmpty ? r.groupName!.trim() : o.testCategory;
        byGroup.putIfAbsent(grp, () => []).add(r);
      }

      if (byGroup.length > 1) {
        return byGroup.entries.map((entry) {
          final grpAbn = entry.value.any((r) => r.status != ParameterStatus.normal) || effectiveAbn;
          final paramsText = entry.value
              .map((r) => '${r.code}: ${r.isQualitative ? r.textResult : r.value} ${r.unit}'.trim())
              .join(' | ');
          final summary = hasExplicitStatus
              ? '$explicitResult${explicitRate.isNotEmpty ? " ($explicitRate)" : ""} — $paramsText'
              : paramsText;
          return HerdAnimalTestOutcome(
            testCategory: entry.key,
            barcodeOrTag: barcodeOrTag,
            resultSummary: summary,
            statusLabel: grpAbn ? (hasExplicitStatus ? effectiveStatus : 'غير طبيعي') : effectiveStatus,
            isAbnormal: grpAbn,
          );
        }).toList();
      }

      final allParamsText = o.results
          .map((r) => '${r.code}: ${r.isQualitative ? r.textResult : r.value} ${r.unit}'.trim())
          .join(' | ');
      final summary = hasExplicitStatus
          ? '$explicitResult${explicitRate.isNotEmpty ? " ($explicitRate)" : ""} — $allParamsText'
          : allParamsText;
      return [
        HerdAnimalTestOutcome(
          testCategory: o.testCategory,
          barcodeOrTag: barcodeOrTag,
          resultSummary: summary,
          statusLabel: effectiveStatus,
          isAbnormal: effectiveAbn,
        ),
      ];
    }

    final fallbackSummary = hasExplicitStatus
        ? (explicitRate.isNotEmpty ? '$explicitResult ($explicitRate)' : explicitResult)
        : ((o.pathologistNotes ?? '').trim().isNotEmpty
            ? o.pathologistNotes!.trim()
            : (o.status == SampleStatus.approved ? 'سليم / معتمد' : 'بانتظار القراءة'));

    return [
      HerdAnimalTestOutcome(
        testCategory: o.testCategory,
        barcodeOrTag: barcodeOrTag,
        resultSummary: fallbackSummary,
        statusLabel: effectiveStatus,
        isAbnormal: effectiveAbn,
      ),
    ];
  }

  static String? _extractNormalizedHeadKey(LabSampleOrder o) {
    final name = (o.patientInfo?.animalName ?? o.patientName).trim();
    final match = RegExp(r'#(\d+)').firstMatch(name);
    if (match != null) {
      return 'HEAD#${int.tryParse(match.group(1) ?? '') ?? match.group(1)}';
    }
    final chip = (o.patientInfo?.chipNumber ?? '').trim();
    if (chip.isNotEmpty) return 'CHIP:$chip';
    if (name.isNotEmpty) return 'NAME:$name';
    return null;
  }

  /// بناء مصفوفة النتائج المجمعة: لكل حيوان في القطيع، نتيجة كل تحليل على حدة
  static List<HerdAnimalMatrixRow> buildHerdAnimalMatrix(List<LabSampleOrder> orders) {
    if (orders.isEmpty) return const [];

    final pooledOrders = orders.where((o) => (o.patientInfo?.headCount ?? 1) > 1).toList();
    final singleOrders = orders.where((o) => (o.patientInfo?.headCount ?? 1) <= 1).toList();
    final List<HerdAnimalMatrixRow> resultRows = [];
    int seq = 1;

    if (pooledOrders.isNotEmpty) {
      final maxHeads = pooledOrders
          .map((o) => (o.patientInfo?.headCount ?? 1).clamp(1, 500))
          .reduce((a, b) => a > b ? a : b);
      final padLen = maxHeads >= 100 ? 3 : 2;
      final firstOrder = pooledOrders.first;
      final baseName = (firstOrder.patientInfo?.animalName ?? firstOrder.patientName)
          .replaceAll(RegExp(r'\s*\(.*?\)'), '')
          .trim();
      final cleanBase = baseName.isEmpty ? 'حيوان من القطيع' : baseName;

      // Index single orders by head number if any exist alongside pooled orders
      final Map<int, List<LabSampleOrder>> singlesByHeadNum = {};
      final List<LabSampleOrder> unmatchedSingles = [];
      for (final s in singleOrders) {
        final m = RegExp(r'#(\d+)').firstMatch(s.patientInfo?.animalName ?? s.patientName);
        final numVal = m != null ? int.tryParse(m.group(1) ?? '') : null;
        if (numVal != null && numVal >= 1 && numVal <= maxHeads) {
          singlesByHeadNum.putIfAbsent(numVal, () => []).add(s);
        } else {
          unmatchedSingles.add(s);
        }
      }

      for (int i = 0; i < maxHeads; i++) {
        final headNo = i + 1;
        final tagNo = headNo.toString().padLeft(padLen, '0');
        String animalIdStr = '$cleanBase #$tagNo';
        String primaryBarcode = '${firstOrder.barcode}-$tagNo';
        final List<HerdAnimalTestOutcome> outcomes = [];

        for (final po in pooledOrders) {
          final poHeads = (po.patientInfo?.headCount ?? 1).clamp(1, 500);
          if (i >= poHeads) continue;
          final sd = po.structuredData ?? const <String, dynamic>{};
          final explicitSamples = (sd['samples'] as List?) ?? const [];
          final Map? sampleMap = (i < explicitSamples.length && explicitSamples[i] is Map)
              ? explicitSamples[i] as Map
              : null;
          final sampleCode = (sampleMap?['sampleNo'] ?? '').toString().trim().isNotEmpty
              ? sampleMap!['sampleNo'].toString().trim()
              : '${po.barcode}-$tagNo';
          final aId = (sampleMap?['animalId'] ?? '').toString().trim();
          if (aId.isNotEmpty) animalIdStr = '$cleanBase ($aId)';
          outcomes.addAll(_extractOutcomesForOrder(
            po,
            perHeadSample: sampleMap,
            barcodeOrTag: sampleCode,
          ));
        }

        for (final so in singlesByHeadNum[headNo] ?? const <LabSampleOrder>[]) {
          final tag = (so.patientInfo?.chipNumber ?? '').isNotEmpty
              ? '${so.barcode} (${so.patientInfo!.chipNumber})'
              : so.barcode;
          outcomes.addAll(_extractOutcomesForOrder(so, barcodeOrTag: tag));
        }

        final anyAbnormal = outcomes.any((t) => t.isAbnormal);
        final allDone = outcomes.isNotEmpty &&
            outcomes.every((t) => !t.statusLabel.contains('بانتظار') && !t.statusLabel.contains('قيد'));
        resultRows.add(HerdAnimalMatrixRow(
          index: seq++,
          animalLabel: animalIdStr,
          barcodeOrTag: primaryBarcode,
          tests: outcomes,
          isAbnormal: anyAbnormal,
          overallStatusLabel: anyAbnormal
              ? 'يتطلب متابعة (غير طبيعي)'
              : (allDone ? 'معتمد / سليم' : 'قيد الفحص'),
        ));
      }

      for (final uo in unmatchedSingles) {
        final tag = (uo.patientInfo?.chipNumber ?? '').isNotEmpty
            ? '${uo.barcode} (${uo.patientInfo!.chipNumber})'
            : uo.barcode;
        final outcomes = _extractOutcomesForOrder(uo, barcodeOrTag: tag);
        final anyAbnormal = outcomes.any((t) => t.isAbnormal);
        final statusText = uo.status == SampleStatus.rejected
            ? 'مرفوضة'
            : anyAbnormal
                ? 'غير طبيعي'
                : (uo.status == SampleStatus.approved ? 'معتمد / سليم' : 'قيد الفحص');
        resultRows.add(HerdAnimalMatrixRow(
          index: seq++,
          animalLabel: uo.patientInfo?.animalName ?? uo.patientName,
          barcodeOrTag: tag,
          tests: outcomes,
          isAbnormal: anyAbnormal,
          overallStatusLabel: statusText,
        ));
      }
      return resultRows;
    }

    // Group individual per-head orders by normalized animal key so each head shows ALL its tests together
    final Map<String, List<LabSampleOrder>> groupedByAnimal = {};
    for (final s in singleOrders) {
      final key = _extractNormalizedHeadKey(s) ?? s.id;
      groupedByAnimal.putIfAbsent(key, () => []).add(s);
    }

    for (final entry in groupedByAnimal.entries) {
      final groupOrders = entry.value;
      final first = groupOrders.first;
      final List<HerdAnimalTestOutcome> outcomes = [];
      for (final o in groupOrders) {
        final tag = (o.patientInfo?.chipNumber ?? '').isNotEmpty
            ? '${o.barcode} (${o.patientInfo!.chipNumber})'
            : o.barcode;
        outcomes.addAll(_extractOutcomesForOrder(o, barcodeOrTag: tag));
      }
      final anyAbnormal = outcomes.any((t) => t.isAbnormal);
      final allApproved = groupOrders.every((o) => o.status == SampleStatus.approved);
      resultRows.add(HerdAnimalMatrixRow(
        index: seq++,
        animalLabel: first.patientInfo?.animalName ?? first.patientName,
        barcodeOrTag: groupOrders.map((o) => o.barcode).toSet().join(' / '),
        tests: outcomes,
        isAbnormal: anyAbnormal,
        overallStatusLabel: anyAbnormal
            ? 'يتطلب متابعة (غير طبيعي)'
            : (allApproved ? 'معتمد / سليم' : 'قيد الفحص'),
      ));
    }

    return resultRows;
  }

  static List<HerdAnimalMatrixRow> buildHerdAnimalMatrixFromEnhanced(LabSampleOrderEnhanced order) {
    final heads = extractHeadCountFromEnhanced(order).clamp(1, 500);
    if (heads <= 1) return const [];
    final mapped = LabSampleOrder(
      id: order.id,
      barcode: order.barcode,
      invoiceId: order.invoiceId,
      patientName: order.patientName,
      speciesOrType: order.species,
      doctorName: order.doctorName,
      testCategory: order.testCategory,
      deviceName: order.deviceId ?? 'Lab Analyzer',
      orderDate: order.orderDate,
      status: order.isComplete ? SampleStatus.approved : SampleStatus.pendingApproval,
      results: order.results,
      pathologistNotes: order.pathologistNotes,
      approvedBy: order.verifiedBy,
      structuredData: order.metadata['structuredData'] is Map<String, dynamic>
          ? order.metadata['structuredData'] as Map<String, dynamic>
          : (order.metadata['structuredData'] is Map
              ? Map<String, dynamic>.from(order.metadata['structuredData'] as Map)
              : null),
      patientInfo: VetPatientInfo(
        animalName: order.patientName,
        species: order.species,
        breed: order.breed ?? '',
        age: order.age ?? '$heads رأس',
        gender: order.gender ?? 'قطيع',
        weight: order.weight ?? '-',
        chipNumber: order.chipNumber,
        animalScope: (order.metadata['animalScope'] ?? 'herd').toString(),
        headCount: heads,
      ),
    );
    return buildHerdAnimalMatrix([mapped]);
  }

  static int extractHeadCountFromEnhanced(LabSampleOrderEnhanced order) {
    final metaHeads = (order.metadata['headCount'] as num?)?.toInt();
    if (metaHeads != null && metaHeads > 1) return metaHeads;
    final combined = '${order.age ?? ''} ${order.patientName}';
    final match = RegExp(r'(\d+)\s*(?:رأس|رؤوس|راس)').firstMatch(combined);
    if (match != null) {
      final parsed = int.tryParse(match.group(1) ?? '');
      if (parsed != null && parsed > 1) return parsed;
    }
    return 1;
  }

  static String _summarizeOrderParameters(LabSampleOrder o) {
    if (o.results.isNotEmpty) {
      return o.results
          .map((r) => '${r.code}: ${r.isQualitative ? r.textResult : r.value} ${r.unit}'.trim())
          .join(' | ');
    }
    if ((o.pathologistNotes ?? '').trim().isNotEmpty) {
      return o.pathologistNotes!.trim();
    }
    return o.status == SampleStatus.approved ? 'سليم / معتمد' : 'بانتظار القراءة';
  }

  static List<HerdAnimalReportRow> buildHerdAnimalRowsFromOrders(List<LabSampleOrder> orders) {
    if (orders.isEmpty) return const [];
    final List<HerdAnimalReportRow> rows = [];
    int seq = 1;

    for (final o in orders) {
      final heads = (o.patientInfo?.headCount ?? 1).clamp(1, 500);
      final sd = o.structuredData ?? const <String, dynamic>{};
      final explicitSamples = (sd['samples'] as List?) ?? const [];
      final bool isMultiHeadPooled = heads > 1;

      if (!isMultiHeadPooled) {
        final hasAbn = o.results.any((r) => r.status != ParameterStatus.normal);
        final statusStr = o.status == SampleStatus.approved
            ? (hasAbn ? 'معتمد (غير طبيعي)' : 'معتمد / سليم')
            : (o.status == SampleStatus.rejected ? 'مرفوض' : 'قيد الفحص');
        rows.add(HerdAnimalReportRow(
          index: seq++,
          animalLabel: o.patientInfo?.animalName ?? o.patientName,
          barcodeOrTag: (o.patientInfo?.chipNumber ?? '').isNotEmpty
              ? '${o.barcode} (${o.patientInfo!.chipNumber})'
              : o.barcode,
          testCategory: o.testCategory,
          resultSummary: _summarizeOrderParameters(o),
          statusLabel: statusStr,
          isAbnormal: hasAbn || o.status == SampleStatus.rejected,
        ));
      } else {
        final padLen = heads >= 100 ? 3 : 2;
        final baseName = (o.patientInfo?.animalName ?? o.patientName)
            .replaceAll(RegExp(r'\s*\(.*?\)'), '')
            .trim();
        final cleanBase = baseName.isEmpty ? 'حيوان من القطيع' : baseName;
        final baseSummary = _summarizeOrderParameters(o);
        final defaultAbn = o.results.any((r) => r.status != ParameterStatus.normal);
        final defaultStatus = o.status == SampleStatus.approved
            ? (defaultAbn ? 'معتمد (غير طبيعي)' : 'معتمد / سليم')
            : (o.status == SampleStatus.rejected ? 'مرفوض' : 'قيد الفحص');

        for (int i = 0; i < heads; i++) {
          final tagNo = (i + 1).toString().padLeft(padLen, '0');
          String sampleCode = '${o.barcode}-$tagNo';
          String animalIdStr = '$cleanBase #$tagNo';
          String resStr = baseSummary;
          String stStr = defaultStatus;
          bool abn = defaultAbn;

          if (i < explicitSamples.length && explicitSamples[i] is Map) {
            final sm = explicitSamples[i] as Map;
            final sNo = (sm['sampleNo'] ?? '').toString();
            final aId = (sm['animalId'] ?? '').toString();
            final sRes = (sm['result'] ?? '').toString();
            final inc = (sm['incidenceRate'] ?? '').toString();
            if (sNo.isNotEmpty) sampleCode = sNo;
            if (aId.isNotEmpty) animalIdStr = '$cleanBase ($aId)';
            resStr = inc.isNotEmpty ? '$sRes ($inc)' : (sRes.isNotEmpty ? sRes : baseSummary);
            if (sRes.isNotEmpty) {
              abn = _isAbnormalResultLabel(sRes);
              stStr = abn ? 'مصاب (Positive)' : 'سليم (Negative)';
            }
          }

          rows.add(HerdAnimalReportRow(
            index: seq++,
            animalLabel: animalIdStr,
            barcodeOrTag: sampleCode,
            testCategory: o.testCategory,
            resultSummary: resStr,
            statusLabel: stStr,
            isAbnormal: abn,
          ));
        }
      }
    }
    return rows;
  }

  static List<HerdAnimalReportRow> buildHerdAnimalRowsFromEnhanced(LabSampleOrderEnhanced order) {
    final heads = extractHeadCountFromEnhanced(order).clamp(1, 500);
    if (heads <= 1) return const [];
    final padLen = heads >= 100 ? 3 : 2;
    final cleanBase = order.patientName.replaceAll(RegExp(r'\s*\(.*?\)'), '').trim();
    final animalTitle = cleanBase.isEmpty ? 'حيوان من القطيع' : cleanBase;
    final sd = order.metadata['structuredData'] is Map ? order.metadata['structuredData'] as Map : const {};
    final explicitSamples = (sd['samples'] as List?) ?? const [];

    final baseSummary = order.results.isNotEmpty
        ? order.results
            .take(4)
            .map((r) => '${r.code}: ${r.isQualitative ? r.textResult : r.value} ${r.unit}'.trim())
            .join(' | ')
        : ((order.pathologistNotes ?? '').trim().isNotEmpty
            ? order.pathologistNotes!.trim()
            : order.status.nameAr);
    final hasAbn = order.results.any((r) => r.status != ParameterStatus.normal);

    return List<HerdAnimalReportRow>.generate(heads, (i) {
      final tagNo = (i + 1).toString().padLeft(padLen, '0');
      String sampleCode = '${order.barcode}-$tagNo';
      String animalStr = '$animalTitle #$tagNo';
      String resStr = baseSummary;
      String stStr = order.status == SampleCollectionStatus.verified ||
              order.status == SampleCollectionStatus.reported ||
              order.status == SampleCollectionStatus.completed
          ? (hasAbn ? 'معتمد (غير طبيعي)' : 'معتمد / سليم')
          : order.status.nameAr;
      bool abn = hasAbn;

      if (i < explicitSamples.length && explicitSamples[i] is Map) {
        final sm = explicitSamples[i] as Map;
        final sNo = (sm['sampleNo'] ?? '').toString();
        final aId = (sm['animalId'] ?? '').toString();
        final sRes = (sm['result'] ?? '').toString();
        final inc = (sm['incidenceRate'] ?? '').toString();
        if (sNo.isNotEmpty) sampleCode = sNo;
        if (aId.isNotEmpty) animalStr = '$animalTitle ($aId)';
        resStr = inc.isNotEmpty ? '$sRes ($inc)' : (sRes.isNotEmpty ? sRes : baseSummary);
        if (sRes.isNotEmpty) {
          abn = _isAbnormalResultLabel(sRes);
          stStr = abn ? 'مصاب (Positive)' : 'سليم (Negative)';
        }
      }

      return HerdAnimalReportRow(
        index: i + 1,
        animalLabel: animalStr,
        barcodeOrTag: sampleCode,
        testCategory: order.testCategory,
        resultSummary: resStr,
        statusLabel: stStr,
        isAbnormal: abn,
      );
    });
  }

  static String _buildSingleOrderHtml(LabSampleOrder order) {
    final tmpl = order.reportTemplateType;
    final sd = order.structuredData ?? const <String, dynamic>{};

    if (tmpl == 'culture') {
      final sens = (sd['sensitive'] is List)
          ? (sd['sensitive'] as List).map((e) => e.toString()).toList()
          : const <String>[];
      final mod = (sd['moderate'] is List)
          ? (sd['moderate'] as List).map((e) => e.toString()).toList()
          : const <String>[];
      final res = (sd['resistant'] is List)
          ? (sd['resistant'] as List).map((e) => e.toString()).toList()
          : const <String>[];
      String bullets(List<String> list) =>
          list.isEmpty ? '-' : '<ul style="margin:4px 16px;padding:0;text-align:left;direction:ltr;">${list.map((e) => '<li>${_esc(e)}</li>').join()}</ul>';
      return '''
        <div class="culture-meta">
          <div><strong>Sample :</strong> ${_esc((sd['sample'] ?? '-').toString())}</div>
          <div><strong>Organism A :</strong> ${_esc((sd['organismA'] ?? sd['organism'] ?? '-').toString())}</div>
          <div><strong>Result :</strong> ${_esc((sd['resultType'] ?? '-').toString())}</div>
          <div><strong>Colony Count :</strong> ${_esc((sd['colonyCount'] ?? '-').toString())}</div>
        </div>
        <table class="data-table">
          <thead>
            <tr><th colspan="3" style="background:#f1f5f9;color:#111;border-bottom:1px solid #cbd5e1;">Sensitivity For ( Organism A )</th></tr>
            <tr class="light-subhdr"><th>Sensitive</th><th>Moderate</th><th>Resistant</th></tr>
          </thead>
          <tbody>
            <tr>
              <td style="vertical-align:top;">${bullets(sens)}</td>
              <td style="vertical-align:top;">${bullets(mod)}</td>
              <td style="vertical-align:top;">${bullets(res)}</td>
            </tr>
          </tbody>
        </table>
      ''';
    }

    if (tmpl == 'brucella_elisa') {
      final rawSamples = sd['samples'];
      final samples = rawSamples is List
          ? rawSamples.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : const <Map<String, dynamic>>[];
      final sRows = samples.map((s) {
        final resStr = (s['result'] ?? '-').toString();
        final isSafe = !_isAbnormalResultLabel(resStr);
        return '''
          <tr>
            <td style="text-align:center;">${_esc((s['sampleNo'] ?? '1').toString())}</td>
            <td style="text-align:center;background:${isSafe ? '#008000' : '#b91c1c'};color:#fff;font-weight:bold;">${_esc(resStr)}</td>
            <td style="text-align:center;">${_esc((s['animalId'] ?? '').toString())}</td>
            <td style="text-align:center;">${_esc((s['incidenceRate'] ?? '').toString())}</td>
          </tr>
        ''';
      }).join();
      final fallbackRows = sRows.isNotEmpty
          ? sRows
          : '<tr><td colspan="4" style="text-align:center;color:#64748b;">لا توجد عينات مسجلة في هذا التقرير بعد</td></tr>';
      return '''
        <table class="data-table">
          <thead>
            <tr class="light-subhdr"><th>Sample No</th><th>Result</th><th>Animal ID</th><th>Incidence rate</th></tr>
          </thead>
          <tbody>$fallbackRows</tbody>
        </table>
        ${order.results.isNotEmpty ? _buildParamHtmlTable(order.results) : ''}
      ''';
    }

    if (tmpl == 'semen') {
      final Map<String, List<TestResultParameter>> grouped = {};
      for (final r in order.results) {
        grouped.putIfAbsent(r.groupName ?? 'Semen Analysis', () => []).add(r);
      }
      return grouped.entries.map((g) {
        final rows = g.value.map((r) {
          final valText = r.isQualitative ? (r.textResult ?? '-') : '${r.value} ${r.unit}'.trim();
          return '''
            <tr>
              <td style="text-align:left;direction:ltr;font-weight:bold;">${_esc(r.nameEn)} - ${_esc(r.nameAr)}</td>
              <td style="text-align:center;">${_esc(valText)}</td>
            </tr>
          ''';
        }).join();
        return '''
          <div class="sec-box">
            <div class="sec-subhdr">${_esc(g.key)}</div>
            <table class="data-table">
              <thead><tr class="light-subhdr"><th>Test</th><th>Result</th></tr></thead>
              <tbody>$rows</tbody>
            </table>
          </div>
        ''';
      }).join();
    }

    if (tmpl == 'urine') {
      final Map<String, List<TestResultParameter>> grouped = {};
      for (final r in order.results) {
        grouped.putIfAbsent(r.groupName ?? 'PHYSICAL EXAMINATION', () => []).add(r);
      }
      final rowsBuf = StringBuffer();
      for (final g in grouped.entries) {
        rowsBuf.writeln('<tr><td colspan="4" style="background:#f8fafc;font-weight:bold;text-align:center;">${_esc(g.key)}</td></tr>');
        for (final r in g.value) {
          final valText = r.isQualitative ? (r.textResult ?? '-') : '${r.value} ${r.unit}'.trim();
          final refText = r.isQualitative ? (r.notes ?? '-') : '${r.minRef} - ${r.maxRef}';
          final statusText = r.statusLabel ?? (r.isAbnormalQualitative ? 'مصابة' : 'سليمة');
          final isAbn = _isAbnormalResultLabel(statusText) || r.status != ParameterStatus.normal;
          rowsBuf.writeln('''
            <tr>
              <td><div class="bi-cell"><span>${_esc(r.nameEn)}</span><span>${_esc(r.nameAr)}</span></div></td>
              <td style="text-align:center;color:${isAbn ? '#dc2626' : '#111'};font-weight:${isAbn ? 'bold' : 'normal'};">${_esc(valText)}</td>
              <td style="text-align:center;">${_esc(refText)}</td>
              <td style="text-align:center;color:${isAbn ? '#dc2626' : '#111'};font-weight:${isAbn ? 'bold' : 'normal'};">${_esc(statusText)}</td>
            </tr>
          ''');
        }
      }
      return '''
        <table class="data-table">
          <thead><tr class="light-subhdr"><th>Test</th><th>Result</th><th>Reference range</th><th>Status</th></tr></thead>
          <tbody>${rowsBuf.toString()}</tbody>
        </table>
      ''';
    }

    // Default / General Analysis (Hematology, BioChemistry grouped, Blood Parasites)
    final hasGroups = order.results.any((r) => r.groupName != null && r.groupName!.isNotEmpty);
    final catTitle = order.testCategory;
    if (order.results.isNotEmpty && order.results.every((r) => r.isQualitative)) {
      final rows = order.results.map((r) {
        final resVal = r.textResult ?? '-';
        final isPos = resVal.contains('+') || r.isAbnormalQualitative;
        return '''
          <tr>
            <td><div class="bi-cell"><span>${_esc(r.nameEn)}</span><span>${_esc(r.nameAr)}</span></div></td>
            <td style="text-align:center;color:${isPos ? '#dc2626' : '#111'};font-weight:${isPos ? 'bold' : 'normal'};">${_esc(resVal)}</td>
          </tr>
        ''';
      }).join();
      return '''
        <div class="sec-box">
          <div class="sec-subhdr">${_esc(catTitle)}</div>
          <table class="data-table"><tbody>$rows</tbody></table>
        </div>
      ''';
    }

    if (hasGroups) {
      final Map<String, List<TestResultParameter>> grouped = {};
      for (final r in order.results) {
        grouped.putIfAbsent(r.groupName ?? 'نتائج التحليل', () => []).add(r);
      }
      final rowsBuf = StringBuffer();
      for (final g in grouped.entries) {
        rowsBuf.writeln('<tr><td colspan="4" class="group-hdr">${_esc(g.key)}</td></tr>');
        rowsBuf.writeln(_buildNumericParamRows(g.value));
      }
      return '''
        <div class="sec-box">
          <div class="sec-subhdr">${_esc(catTitle)}</div>
          <table class="data-table">
            <thead><tr class="light-subhdr"><th>Test</th><th>Result</th><th>Unit</th><th>R.Range</th></tr></thead>
            <tbody>${rowsBuf.toString()}</tbody>
          </table>
        </div>
      ''';
    }

    return '''
      <div class="sec-box">
        <div class="sec-subhdr">${_esc(catTitle)}</div>
        ${_buildParamHtmlTable(order.results)}
      </div>
    ''';
  }

  static String _buildNumericParamRows(List<TestResultParameter> params) {
    return params.map((r) {
      if (r.isQualitative) {
        final isAbn = r.isAbnormalQualitative;
        return '''
          <tr>
            <td><div class="bi-cell"><span>${_esc(r.nameEn)}</span><span>${_esc(r.nameAr)}</span></div></td>
            <td style="text-align:center;color:${isAbn ? '#dc2626' : '#111'};font-weight:${isAbn ? 'bold' : 'normal'};">${_esc(r.textResult ?? '-')}</td>
            <td style="text-align:center;">-</td>
            <td style="text-align:center;">${_esc(r.notes ?? '-')}</td>
          </tr>
        ''';
      }
      final isHigh = r.status == ParameterStatus.high || (r.status == ParameterStatus.critical && r.value > r.maxRef);
      final isLow = r.status == ParameterStatus.low || (r.status == ParameterStatus.critical && r.value < r.minRef);
      final arrow = isHigh ? '↑ ' : (isLow ? '↓ ' : '');
      final isAbn = isHigh || isLow || r.status != ParameterStatus.normal;
      return '''
        <tr>
          <td><div class="bi-cell"><span>${_esc(r.nameEn)}</span><span>${_esc(r.nameAr)}</span></div></td>
          <td style="text-align:center;color:${isAbn ? '#dc2626' : '#111'};font-weight:${isAbn ? 'bold' : 'normal'};direction:ltr;">$arrow${r.value}</td>
          <td style="text-align:center;direction:ltr;">${_esc(r.unit)}</td>
          <td style="text-align:center;direction:ltr;">${r.minRef} - ${r.maxRef}</td>
        </tr>
      ''';
    }).join();
  }

  static String _buildParamHtmlTable(List<TestResultParameter> params) {
    final rows = _buildNumericParamRows(params);
    return '''
      <table class="data-table">
        <thead>
          <tr class="light-subhdr"><th>Test</th><th>Result</th><th>Unit</th><th>R.Range</th></tr>
        </thead>
        <tbody>${rows.isEmpty ? '<tr><td colspan="4" style="text-align:center;">بانتظار قراءة الجهاز</td></tr>' : rows}</tbody>
      </table>
    ''';
  }

  static String buildOrderHtml(
    LabSampleOrderEnhanced order, {
    required ReportTemplate template,
    LabReportOptions options = const LabReportOptions(),
  }) {
    final rows = order.results.map((r) {
      final isHigh = !r.isQualitative &&
          (r.status == ParameterStatus.high || (r.status == ParameterStatus.critical && r.value > r.maxRef));
      final isLow = !r.isQualitative &&
          (r.status == ParameterStatus.low || (r.status == ParameterStatus.critical && r.value < r.minRef));
      final arrow = isHigh ? '↑ ' : (isLow ? '↓ ' : '');
      final resultText = r.isQualitative ? (r.textResult ?? '-') : '$arrow${r.value}';
      final refText = r.isQualitative ? (r.notes ?? '-') : '${r.minRef} - ${r.maxRef}';
      final statusText = r.statusLabel ?? r.status.name.toUpperCase();
      return options.includeReferenceRange
          ? ['${r.nameEn} - ${r.nameAr} (${r.code})', resultText, r.unit, refText, statusText]
          : ['${r.nameEn} - ${r.nameAr} (${r.code})', resultText, r.unit, statusText];
    }).toList();

    final matrixRows = buildHerdAnimalMatrixFromEnhanced(order);
    return buildOfficialDocumentHtml(
      docTitle: 'تقرير مختبري - ${order.accessionNumber}',
      bannerTitle: '${order.testCategory} - ${template.nameAr}',
      docNumber: order.barcode,
      qrData: 'ALMABADI|ORD:${order.accessionNumber}|BARCODE:${order.barcode}',
      rightColumnPairs: [
        MapEntry('الباركود', order.barcode),
        MapEntry('رقم الطلب', order.accessionNumber),
        MapEntry('اسم الحيوان / القطيع', order.patientName),
        MapEntry('فصيلة الحيوان', order.species),
      ],
      leftColumnPairs: [
        MapEntry('الطبيب المعالج', order.doctorName),
        MapEntry('الحالة', order.status.nameAr),
        MapEntry('نوع العينة', order.testCategory),
        MapEntry('تاريخ التقرير', DateTime.now().toIso8601String().split('T').first),
        if (matrixRows.length > 1) MapEntry('عدد الرؤوس', '${matrixRows.length} رأس'),
      ],
      sections: [
        if (matrixRows.length > 1)
          OfficialDocumentSection(
            title: 'تفاصيل ونتائج كل حيوان في القطيع (${matrixRows.length} رأس) - Individual Herd Animals Results',
            headers: const ['#', 'الحيوان بالقطيع', 'الباركود / الشريحة', 'التحاليل والنتائج لكل رأس', 'الحالة العامة'],
            rows: matrixRows
                .map((h) => [
                      '#${h.index.toString().padLeft(2, '0')}',
                      h.animalLabel,
                      h.barcodeOrTag,
                      h.tests.map((t) => '${t.testCategory}: ${t.resultSummary} [${t.statusLabel}]').join(' | '),
                      h.overallStatusLabel,
                    ])
                .toList(),
            highlightLastColumnStatus: true,
          ),
        OfficialDocumentSection(
          title: 'نتائج الفحص المخبري - Laboratory Results',
          headers: options.includeReferenceRange
              ? const ['Test / المؤشر', 'Result', 'Unit', 'R.Range', 'Status']
              : const ['Test / المؤشر', 'Result', 'Unit', 'Status'],
          rows: rows,
          highlightLastColumnStatus: true,
        ),
      ],
      notes: order.pathologistNotes,
      directorLabel: 'Lab Director',
      options: options,
    );
  }

  /// الغلاف الموحد الرسمي لكل وثائق وتقارير وفواتير النظام (مطابق لتصميم النظام القديم)
  static String _wrapAlMabadiOfficialDocument({
    required String pageTitle,
    required String bannerTitle,
    required String barcodeValue,
    required String qrData,
    required List<MapEntry<String, String>> rightColumnPairs,
    required List<MapEntry<String, String>> leftColumnPairs,
    required String bodyHtml,
    required String directorLabel,
    String? notesText,
    LabReportOptions options = const LabReportOptions(),
  }) {
    final logoTag = !options.includeLogo
        ? ''
        : ((_cachedLogoDataUri != null && _cachedLogoDataUri!.isNotEmpty)
            ? '<img src="$_cachedLogoDataUri" alt="Logo" class="logo-img" />'
            : _fallbackLogoSvg());

    final watermarkTag = !options.includeWatermark
        ? ''
        : ((_cachedLogoDataUri != null && _cachedLogoDataUri!.isNotEmpty)
            ? '<img src="$_cachedLogoDataUri" alt="" class="wm-img" />'
            : _fallbackLogoSvg(isWatermark: true));

    String buildMetaRows(List<MapEntry<String, String>> pairs, {bool withBarcode = false}) {
      return pairs.asMap().entries.map((entry) {
        final idx = entry.key;
        final p = entry.value;
        final barcodeSvg = (options.includeBarcode && withBarcode && idx == 0)
            ? '${_buildBarcodeSvg(barcodeValue)}<br/>'
            : '';
        return '''
          <div class="meta-row">
            <span class="meta-lbl">${_esc(p.key)}</span>
            <div class="meta-val">$barcodeSvg${_esc(p.value.isEmpty ? '-' : p.value)}</div>
          </div>
        ''';
      }).join();
    }

    final defaultNotes =
        'يقر المختبر بتسلمه هذه العينة الواردة بغرض الفحص والتحليل، ويتعهد بالتعامل معها وفقاً لأعلى معايير الجودة والدقة.<br/>'
        'يرجى ملاحظة أن المختبر غير مسؤول عن أي ملابسات أو أخطاء قد تكون ناتجة عن طريقة جمع العينة أو ظروف النقل التي تمت خارج نطاق إشراف المختبر.';

    final headerHtml = options.includeHeader
        ? '''
      <div class="top-header">
        <div class="hdr-right">$logoTag</div>
        <div class="hdr-center">
          <h1>${_esc(ClinicIdentity.nameAr)}</h1>
          <div class="en-sub">${_esc(ClinicIdentity.nameEn)}</div>
          <div class="lic">ترخيص : ${_esc(ClinicIdentity.licenseNumber)}</div>
          <div class="sadu-strip"></div>
        </div>
        <div class="hdr-left">
          ${_animalSilhouettesSvg()}
          ${_isoBadgeSvg()}
        </div>
      </div>'''
        : '';

    final footerHtml = options.includeFooter
        ? '''
    <div class="doc-footer">
      ${options.includeSignature ? '''
      <div class="stamp-area">
        <div class="stamp-card">
          <div class="dir-lbl">${_esc(directorLabel)}</div>
          ${_officialStampSvg()}
        </div>
      </div>''' : ''}
      ${options.includeNotes ? '''
      <div class="notes-box">
        <div class="notes-title">ملاحظات:</div>
        <div>${notesText != null && notesText.trim().isNotEmpty ? _esc(notesText).replaceAll('\n', '<br/>') : defaultNotes}</div>
      </div>''' : ''}
      <div class="sadu-strip"></div>
      <div class="contact-bar">
        <div>${_esc(ClinicIdentity.email)} &nbsp;✉&nbsp; - &nbsp;www.almabadi.sa &nbsp;🌐&nbsp; - &nbsp;${_esc(ClinicIdentity.phone)} &nbsp;📞</div>
        <div>السعودية، حفر الباطن حي الصناعية، شارع الصمان &nbsp;📍</div>
      </div>
    </div>'''
        : '';

    return '''<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8" />
<title>${_esc(pageTitle)}</title>
<style>
  @page { size: A4; margin: 10mm 12mm; }
  * { box-sizing: border-box; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
  body { font-family: Tahoma, Arial, sans-serif; margin: 0; padding: 18px 24px; color: #111827; background: #fff; font-size: 12px; }
  .page-wrap { max-width: 940px; margin: 0 auto; position: relative; min-height: 95vh; display: flex; flex-direction: column; }
  .watermark { position: fixed; top: 52%; left: 50%; transform: translate(-50%, -50%); opacity: 0.09; pointer-events: none; z-index: 0; }
  .wm-img { width: 340px; height: 340px; border-radius: 50%; object-fit: cover; filter: grayscale(20%); }
  .content-layer { position: relative; z-index: 1; flex: 1; }

  /* Header */
  .top-header { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding-bottom: 6px; border-bottom: 1.5px solid #111; }
  .hdr-right { display: flex; align-items: center; gap: 10px; }
  .logo-img { width: 74px; height: 74px; border-radius: 50%; border: 2px solid #8B1A1A; object-fit: cover; }
  .hdr-center { flex: 1; text-align: center; }
  .hdr-center h1 { margin: 0; color: #8B1A1A; font-size: 23px; font-weight: bold; }
  .hdr-center .en-sub { color: #94a3b8; font-size: 13px; letter-spacing: 1px; margin-top: 2px; }
  .hdr-center .lic { color: #8B1A1A; font-size: 12px; font-weight: bold; margin: 3px 0 6px; }
  .hdr-left { display: flex; align-items: center; gap: 8px; }
  .print-btn { position: fixed; top: 12px; left: 12px; z-index: 999; background: #8B1A1A; color: #fff; border: none; padding: 8px 16px; border-radius: 6px; cursor: pointer; font-family: Tahoma, Arial; font-weight: bold; box-shadow: 0 2px 6px rgba(0,0,0,0.2); }

  /* Sadu Pattern */
  .sadu-strip { width: 100%; height: 11px; background-color: #7A0C0C; background-image: url("data:image/svg+xml,${Uri.encodeComponent('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="11"><rect width="24" height="11" fill="#7A0C0C"/><polygon points="12,0 23,5.5 12,11 1,5.5" fill="#ffffff"/><polygon points="12,2.2 19,5.5 12,8.8 5,5.5" fill="#1B5E20"/></svg>')}"); background-repeat: repeat-x; }

  /* Metadata + QR Box */
  .meta-section { display: flex; align-items: stretch; justify-content: space-between; gap: 14px; margin: 12px 0; }
  .meta-col { flex: 1; display: flex; flex-direction: column; gap: 5px; }
  .meta-row { display: flex; align-items: center; gap: 8px; }
  .meta-lbl { width: 92px; font-weight: bold; font-size: 11.5px; color: #111; white-space: nowrap; }
  .meta-val { flex: 1; border: 1px solid #111; padding: 3px 8px; text-align: center; font-weight: bold; font-size: 11.5px; min-height: 24px; background: #fff; word-break: break-word; }
  .qr-box { display: flex; align-items: center; justify-content: center; border: 1px solid #cbd5e1; padding: 4px; background: #fff; }

  /* Main Burgundy Banner */
  .banner { background: #991B1B; color: #fff; text-align: center; font-weight: bold; font-size: 13.5px; padding: 6px 12px; margin: 8px 0 10px; }

  /* Two-Column General Analysis */
  .two-col-grid { display: flex; gap: 12px; align-items: flex-start; }
  .col-pane { flex: 1; min-width: 0; }

  /* Tables & Subheaders */
  .sec-box { margin-bottom: 10px; }
  .sec-subhdr { background: #7A1C1C; color: #fff; text-align: center; font-weight: bold; font-size: 12px; padding: 4px 8px; break-after: avoid; page-break-after: avoid; }
  .data-table { width: 100%; border-collapse: collapse; background: rgba(255,255,255,0.86); }
  .data-table thead { display: table-header-group; }
  .data-table th, .data-table td { border: 1px solid #cbd5e1; padding: 4px 7px; font-size: 11.5px; word-break: break-word; }
  .data-table th { background: #7A1C1C; color: #fff; text-align: center; font-weight: bold; }
  .data-table tr { break-inside: avoid; page-break-inside: avoid; }
  .data-table tr.light-subhdr th { background: #f1f5f9; color: #111; border-bottom: 1.5px solid #94a3b8; }
  .group-hdr { background: #f8fafc; font-weight: bold; text-align: center; color: #111; }
  .bi-cell { display: flex; justify-content: space-between; align-items: center; gap: 8px; direction: ltr; }
  .bi-cell span:first-child { font-weight: bold; text-align: left; }
  .bi-cell span:last-child { text-align: right; direction: rtl; }
  .culture-meta { display: grid; grid-template-columns: 1fr 1fr; gap: 6px 18px; margin: 8px 0 12px; direction: ltr; font-size: 12px; }

  /* Totals Box */
  .totals-box { width: 320px; margin-right: auto; margin-top: 12px; border: 1px solid #94a3b8; background: #fff; break-inside: avoid; page-break-inside: avoid; }
  .sum-row { display: flex; justify-content: space-between; padding: 6px 10px; border-bottom: 1px solid #e2e8f0; font-size: 12px; }
  .sum-row.grand { background: #8B1A1A; color: #fff; border-bottom: none; font-size: 13px; }

  /* Footer */
  .doc-footer { margin-top: auto; padding-top: 16px; position: relative; z-index: 1; break-inside: avoid; page-break-inside: avoid; }
  .stamp-area { display: flex; justify-content: flex-end; margin-bottom: 6px; }
  .stamp-card { text-align: center; width: 130px; }
  .stamp-card .dir-lbl { font-weight: bold; font-size: 11px; margin-bottom: 2px; }
  .notes-box { margin-bottom: 8px; font-size: 10.5px; line-height: 1.5; }
  .notes-box .notes-title { color: #8B1A1A; font-weight: bold; font-size: 11.5px; margin-bottom: 2px; }
  .contact-bar { background: #8B1A1A; color: #fff; text-align: center; padding: 7px 10px; font-size: 11.5px; line-height: 1.6; margin-top: 2px; }

  @media print {
    .print-btn { display: none; }
    body { padding: 0; }
    .page-wrap { min-height: auto; }
  }
</style>
</head>
<body>
  <button class="print-btn" onclick="window.print()">طباعة / حفظ PDF</button>
  <div class="page-wrap">
    ${watermarkTag.isNotEmpty ? '<div class="watermark">$watermarkTag</div>' : ''}
    <div class="content-layer">
      $headerHtml

      <div class="meta-section">
        <div class="meta-col">${buildMetaRows(rightColumnPairs, withBarcode: true)}</div>
        <div class="meta-col">${buildMetaRows(leftColumnPairs)}</div>
        ${options.includeQrCode ? '<div class="qr-box">${_buildQrSvg(qrData, size: 84)}</div>' : ''}
      </div>

      <div class="banner">${_esc(bannerTitle)}</div>

      $bodyHtml
    </div>

    $footerHtml
  </div>
</body>
</html>''';
  }

  static String _fallbackLogoSvg({bool isWatermark = false}) {
    final size = isWatermark ? 320 : 72;
    return '''<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" viewBox="0 0 100 100">
      <circle cx="50" cy="50" r="46" fill="#8B1A1A" stroke="#fff" stroke-width="3"/>
      <circle cx="50" cy="50" r="32" fill="#fff"/>
      <path d="M35,55 C38,38 52,32 64,38 C56,42 54,48 58,54 C52,55 46,60 40,66 Z" fill="#8B1A1A"/>
      <text x="50" y="91" font-size="7" text-anchor="middle" fill="#fff" font-family="Arial">AL-MABADI VET LAB</text>
    </svg>''';
  }

  static String _isoBadgeSvg() {
    return '''<svg xmlns="http://www.w3.org/2000/svg" width="62" height="62" viewBox="0 0 80 80">
      <circle cx="40" cy="40" r="36" fill="#fff" stroke="#155E95" stroke-width="4"/>
      <circle cx="40" cy="40" r="29" fill="none" stroke="#155E95" stroke-width="1.5"/>
      <text x="40" y="21" font-size="7.5" font-weight="bold" text-anchor="middle" fill="#155E95" font-family="Arial">CERTIFIED</text>
      <text x="40" y="39" font-size="11" font-weight="bold" text-anchor="middle" fill="#155E95" font-family="Arial">ISO</text>
      <text x="40" y="50" font-size="8.5" font-weight="bold" text-anchor="middle" fill="#155E95" font-family="Arial">9001:2015</text>
      <text x="40" y="64" font-size="7.5" font-weight="bold" text-anchor="middle" fill="#155E95" font-family="Arial">COMPANY</text>
    </svg>''';
  }

  static String _animalSilhouettesSvg() {
    return '''<svg xmlns="http://www.w3.org/2000/svg" width="70" height="58" viewBox="0 0 90 70">
      <path d="M12,56 L12,35 C12,28 17,24 22,22 L25,12 L30,10 L32,16 C36,15 41,22 44,28 L46,56 L42,56 L40,39 L34,39 L32,56 L28,56 L28,40 L18,40 L16,56 Z" fill="#111"/>
      <path d="M52,56 L53,36 C53,29 58,25 65,24 L70,13 L77,15 L74,23 C79,25 82,31 82,39 L80,56 L76,56 L75,40 L67,40 L65,56 L61,56 L61,40 L56,40 L55,56 Z" fill="#111"/>
    </svg>''';
  }

  static String _officialStampSvg() {
    return '''<svg xmlns="http://www.w3.org/2000/svg" width="84" height="62" viewBox="0 0 110 80">
      <path d="M15,18 Q35,5 55,15 T95,12" fill="none" stroke="#1e3a8a" stroke-width="1.6"/>
      <circle cx="55" cy="48" r="24" fill="none" stroke="#1e3a8a" stroke-width="2" stroke-dasharray="2,1"/>
      <circle cx="55" cy="48" r="18" fill="none" stroke="#1e3a8a" stroke-width="1"/>
      <text x="55" y="45" font-size="7" font-weight="bold" text-anchor="middle" fill="#1e3a8a" font-family="Tahoma">مختبر المبادئ</text>
      <text x="55" y="55" font-size="6" font-weight="bold" text-anchor="middle" fill="#1e3a8a" font-family="Arial">AL-MABADI LAB</text>
    </svg>''';
  }

  static String _buildBarcodeSvg(String code) {
    final modules = QrBarcodeEncoder.encodeCode128B(code);
    final bars = StringBuffer();
    const quiet = 6;
    final totalW = modules.length + quiet * 2;
    int runStart = -1;
    for (int i = 0; i <= modules.length; i++) {
      final isBar = i < modules.length && modules[i];
      if (isBar && runStart == -1) {
        runStart = i;
      } else if (!isBar && runStart != -1) {
        final w = i - runStart;
        bars.write('<rect x="${quiet + runStart}" y="0" width="$w" height="24" fill="#111"/>');
        runStart = -1;
      }
    }
    return '<svg xmlns="http://www.w3.org/2000/svg" width="150" height="24" viewBox="0 0 $totalW 24" preserveAspectRatio="none"><rect width="$totalW" height="24" fill="#fff"/>$bars</svg>';
  }

  static String _buildQrSvg(String data, {double size = 84}) {
    final matrix = QrBarcodeEncoder.encodeQrMatrix(data);
    final gridSize = matrix.length;
    const quiet = 2;
    final total = gridSize + quiet * 2;
    final rects = StringBuffer('<rect width="$total" height="$total" fill="#fff"/>');
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (matrix[r][c]) {
          rects.write('<rect x="${c + quiet}" y="${r + quiet}" width="1" height="1" fill="#111"/>');
        }
      }
    }
    return '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" viewBox="0 0 $total $total" shape-rendering="crispEdges">$rects</svg>';
  }

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
}

/// ISO/IEC 18004 compliant QR Code widget rendered via CustomPaint (Pure Dart).
class LabQrCodeWidget extends StatelessWidget {
  final String data;
  final double size;

  const LabQrCodeWidget({
    super.key,
    required this.data,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: CustomPaint(
        painter: _LabQrPainter(data: data),
      ),
    );
  }
}

class _LabQrPainter extends CustomPainter {
  final String data;
  final List<List<bool>> _matrix;

  _LabQrPainter({required this.data})
      : _matrix = QrBarcodeEncoder.encodeQrMatrix(data);

  @override
  void paint(Canvas canvas, Size size) {
    final gridSize = _matrix.length;
    if (gridSize == 0) return;
    final cellSize = size.width / gridSize;
    final paint = Paint()
      ..color = AppColors.textDark
      ..isAntiAlias = false;

    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_matrix[r][c]) {
          canvas.drawRect(
            Rect.fromLTWH(c * cellSize, r * cellSize, cellSize + 0.2, cellSize + 0.2),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LabQrPainter oldDelegate) =>
      oldDelegate.data != data;
}
