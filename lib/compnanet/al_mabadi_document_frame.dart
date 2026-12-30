import 'package:flutter/material.dart';
import '../core/clinic_identity.dart';
import '../core/qr_barcode_encoder.dart';
import '../services/lab_export_service.dart';

/// الألوان الرسمية المعتمدة لهوية مختبر المبادئ البيطري
class AlMabadiPalette {
  static const Color maroon = Color(0xFF8B1A1A);
  static const Color maroonDark = Color(0xFF7A0C0C);
  static const Color green = Color(0xFF0F6224);
  static const Color isoBlue = Color(0xFF155E95);
  static const Color borderGrey = Color(0xFFCBD5E1);
  static const Color tableHeaderBg = Color(0xFFF1F5F9);
}

/// شريط السدو التراثي المعتمد في الترويسة والتذييل
class AlMabadiSaduStrip extends StatelessWidget {
  final double height;
  const AlMabadiSaduStrip({super.key, this.height = 10});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SaduStripPainter(),
      ),
    );
  }
}

class _SaduStripPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = AlMabadiPalette.maroonDark;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final whitePaint = Paint()..color = Colors.white;
    final greenPaint = Paint()..color = AlMabadiPalette.green;

    const double step = 18.0;
    final int count = (size.width / step).ceil() + 1;
    for (int i = 0; i < count; i++) {
      final double x = i * step;
      final double midX = x + step / 2;
      final double midY = size.height / 2;

      // White outer diamond
      final diamond = Path()
        ..moveTo(midX, 0)
        ..lineTo(x + step - 1, midY)
        ..lineTo(midX, size.height)
        ..lineTo(x + 1, midY)
        ..close();
      canvas.drawPath(diamond, whitePaint);

      // Alternating green/maroon inner diamond
      final inner = Path()
        ..moveTo(midX, size.height * 0.22)
        ..lineTo(x + step * 0.78, midY)
        ..lineTo(midX, size.height * 0.78)
        ..lineTo(x + step * 0.22, midY)
        ..close();
      canvas.drawPath(inner, i.isEven ? greenPaint : bgPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// الترويسة الرسمية لمختبر المبادئ البيطري (الشعار + العنوان والترخيص + السدو + ISO & الحيوانات)
class AlMabadiOfficialHeader extends StatelessWidget {
  final String licenseNumber;
  const AlMabadiOfficialHeader({
    super.key,
    this.licenseNumber = ClinicIdentity.licenseNumber,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool compact = constraints.maxWidth < 460;
        final double logoSize = compact ? 44 : 68;
        final double isoSize = compact ? 42 : 58;
        final double gap = compact ? 6 : 12;

        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // الشعار الدائري للمختبر (يمين في RTL)
                Container(
                  width: logoSize,
                  height: logoSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AlMabadiPalette.maroonDark, width: 2),
                    color: Colors.white,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.verified_rounded,
                        color: AlMabadiPalette.maroon,
                        size: compact ? 24 : 36,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: gap),

                // العنوان الرئيسي + الترخيص + شريط السدو
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'مختبر المبادئ البيطري',
                          style: TextStyle(
                            fontFamily: 'TajawalB',
                            fontSize: compact ? 15 : 20,
                            fontWeight: FontWeight.bold,
                            color: AlMabadiPalette.maroon,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Text(
                        'AL-MABADI VETERINARY LAB',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: compact ? 9.5 : 12,
                          letterSpacing: compact ? 0.4 : 1.1,
                          color: const Color(0xFF94A3B8),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ترخيص : $licenseNumber',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: compact ? 9.5 : 11.5,
                          fontWeight: FontWeight.bold,
                          color: AlMabadiPalette.maroon,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      const AlMabadiSaduStrip(height: 9),
                    ],
                  ),
                ),
                SizedBox(width: gap),

                // شارة الإبل والخيل + شارة ISO 9001:2015 (يسار في RTL)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!compact) ...[
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AlMabadiPalette.borderGrey),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.pets_rounded, size: 22, color: Colors.black87),
                            SizedBox(width: 4),
                            Icon(Icons.biotech_rounded, size: 22, color: AlMabadiPalette.maroon),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Container(
                      width: isoSize,
                      height: isoSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AlMabadiPalette.isoBlue, width: 2),
                        color: Colors.white,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'CERTIFIED',
                                style: TextStyle(fontSize: 6.5, fontWeight: FontWeight.bold, color: AlMabadiPalette.isoBlue),
                              ),
                              Text(
                                'ISO\n9001:2015',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.bold, color: AlMabadiPalette.isoBlue, height: 1.1),
                              ),
                              Text(
                                'COMPANY',
                                style: TextStyle(fontSize: 6.5, fontWeight: FontWeight.bold, color: AlMabadiPalette.isoBlue),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(height: 1.2, color: Colors.black87),
          ],
        );
      },
    );
  }
}

/// صندوق بيانات العينة / المستند ذو العمودين مع الباركود والـ QR
class AlMabadiMetadataBox extends StatelessWidget {
  final String barcodeValue;
  final String qrData;
  final List<MapEntry<String, String>> rightColumnPairs;
  final List<MapEntry<String, String>> leftColumnPairs;

  const AlMabadiMetadataBox({
    super.key,
    required this.barcodeValue,
    required this.qrData,
    required this.rightColumnPairs,
    required this.leftColumnPairs,
  });

  Widget _buildValueBox(String value, {bool showBarcode = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black87, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showBarcode && barcodeValue.isNotEmpty) ...[
            SizedBox(
              height: 12,
              width: 110,
              child: CustomPaint(painter: _MiniBarcodePainter(barcodeValue)),
            ),
            const SizedBox(height: 1),
          ],
          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildColumnRows(List<MapEntry<String, String>> pairs, {bool firstHasBarcode = false}) {
    return Column(
      children: pairs.asMap().entries.map((entry) {
        final idx = entry.key;
        final pair = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(
            children: [
              SizedBox(
                width: 82,
                child: Text(
                  pair.key,
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildValueBox(pair.value, showBarcode: firstHasBarcode && idx == 0),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 560;
        if (isCompact) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildColumnRows(rightColumnPairs, firstHasBarcode: true)),
                  const SizedBox(width: 10),
                  LabQrCodeWidget(data: qrData, size: 78),
                ],
              ),
              const SizedBox(height: 4),
              _buildColumnRows(leftColumnPairs),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 5, child: _buildColumnRows(rightColumnPairs, firstHasBarcode: true)),
            const SizedBox(width: 14),
            Expanded(flex: 5, child: _buildColumnRows(leftColumnPairs)),
            const SizedBox(width: 14),
            LabQrCodeWidget(data: qrData, size: 84),
          ],
        );
      },
    );
  }
}

class _MiniBarcodePainter extends CustomPainter {
  final String code;
  final List<bool> _modules;
  _MiniBarcodePainter(this.code) : _modules = QrBarcodeEncoder.encodeCode128B(code);

  @override
  void paint(Canvas canvas, Size size) {
    if (_modules.isEmpty || size.width <= 0 || size.height <= 0) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    final moduleW = size.width / _modules.length;
    for (int i = 0; i < _modules.length; i++) {
      if (_modules[i]) {
        canvas.drawRect(Rect.fromLTWH(i * moduleW, 0, moduleW + 0.15, size.height), paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MiniBarcodePainter oldDelegate) => oldDelegate.code != code;
}

/// شريط العنوان العنابي الرسمي للتقرير أو الفاتورة
class AlMabadiSectionBanner extends StatelessWidget {
  final String title;
  const AlMabadiSectionBanner({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      color: AlMabadiPalette.maroon,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'TajawalB',
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// العلامة المائية الدائرية الشفافة في خلفية المستند
class AlMabadiWatermark extends StatelessWidget {
  const AlMabadiWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Opacity(
          opacity: 0.08,
          child: SizedBox(
            width: 240,
            height: 240,
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.biotech_rounded,
                  size: 180,
                  color: AlMabadiPalette.maroon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// التذييل الرسمي: توقيع المدير والختم الدائري + الملاحظات + شريط السدو + الشريط العنابي للتواصل
class AlMabadiOfficialFooter extends StatelessWidget {
  final String directorLabel;
  final String notesText;

  const AlMabadiOfficialFooter({
    super.key,
    this.directorLabel = 'Lab Director',
    this.notesText =
        'يقر المختبر بتسلمه هذه العينة الواردة بغرض الفحص والتحليل، ويتعهد بالتعامل معها وفقاً لأعلى معايير الجودة والدقة.\nيرجى ملاحظة أن المختبر غير مسؤول عن أي ملابسات أو أخطاء قد تكون ناتجة عن طريقة جمع العينة أو ظروف النقل التي تمت خارج نطاق إشراف المختبر.',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // توقيع وختم المدير
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            children: [
              Text(
                directorLabel,
                style: const TextStyle(
                  fontFamily: 'TajawalB',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                '✍️ معتمد',
                style: TextStyle(fontSize: 11, color: AlMabadiPalette.isoBlue, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AlMabadiPalette.isoBlue.withValues(alpha: 0.7), width: 1.8),
                ),
                child: const Center(
                  child: Text(
                    'مختبر\nالمبادئ\nالبيطري',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'TajawalB',
                      fontSize: 8,
                      color: AlMabadiPalette.isoBlue,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // ملاحظات
        const Text(
          'ملاحظات:',
          style: TextStyle(
            fontFamily: 'TajawalB',
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: AlMabadiPalette.maroon,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          notesText,
          style: const TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 10.5,
            color: Colors.black87,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),

        const AlMabadiSaduStrip(height: 9),
        const SizedBox(height: 2),

        // الشريط العنابي للتواصل
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: AlMabadiPalette.maroon,
          child: const Column(
            children: [
              Text(
                '${ClinicIdentity.email}  ✉  -  www.almabadi.sa  🌐  -  ${ClinicIdentity.phone}  📞',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 11,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'السعودية، حفر الباطن - حي الصناعية، طريق الملك عبدالعزيز  📍',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 11,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// إطار المستند الرسمي الموحد للعرض داخل شاشات الفلاتر (فواتير، تحاليل، تقارير مالية، سندات)
class AlMabadiDocumentFrame extends StatelessWidget {
  final String bannerTitle;
  final String barcodeValue;
  final String qrData;
  final List<MapEntry<String, String>> rightColumnPairs;
  final List<MapEntry<String, String>> leftColumnPairs;
  final Widget body;
  final String directorLabel;
  final String notesText;

  const AlMabadiDocumentFrame({
    super.key,
    required this.bannerTitle,
    required this.barcodeValue,
    required this.qrData,
    required this.rightColumnPairs,
    required this.leftColumnPairs,
    required this.body,
    this.directorLabel = 'Lab Director',
    this.notesText =
        'يقر المختبر بتسلمه هذه العينة الواردة بغرض الفحص والتحليل، ويتعهد بالتعامل معها وفقاً لأعلى معايير الجودة والدقة.\nيرجى ملاحظة أن المختبر غير مسؤول عن أي ملابسات أو أخطاء قد تكون ناتجة عن طريقة جمع العينة أو ظروف النقل التي تمت خارج نطاق إشراف المختبر.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(child: AlMabadiWatermark()),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AlMabadiOfficialHeader(),
              const SizedBox(height: 12),
              AlMabadiMetadataBox(
                barcodeValue: barcodeValue,
                qrData: qrData,
                rightColumnPairs: rightColumnPairs,
                leftColumnPairs: leftColumnPairs,
              ),
              const SizedBox(height: 10),
              AlMabadiSectionBanner(title: bannerTitle),
              const SizedBox(height: 10),
              body,
              const SizedBox(height: 16),
              AlMabadiOfficialFooter(
                directorLabel: directorLabel,
                notesText: notesText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// جدول نتائج وتفاصيل كل حيوان داخل القطيع في التقرير المخبري الرسمي
class HerdAnimalsReportTable extends StatelessWidget {
  final List<HerdAnimalReportRow> rows;
  final List<HerdAnimalMatrixRow> matrixRows;

  const HerdAnimalsReportTable({
    super.key,
    this.rows = const [],
    this.matrixRows = const [],
  });

  @override
  Widget build(BuildContext context) {
    final bool useMatrix = matrixRows.isNotEmpty;
    final int count = useMatrix ? matrixRows.length : rows.length;
    if (count <= 1 && !(useMatrix && matrixRows.any((m) => m.tests.length > 1))) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AlMabadiPalette.tableHeaderBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            border: Border.all(color: AlMabadiPalette.borderGrey),
          ),
          child: Row(
            children: [
              const Icon(Icons.pets_rounded, size: 15, color: AlMabadiPalette.maroon),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'تفاصيل ونتائج كل حيوان في القطيع ($count رأس)',
                  style: const TextStyle(
                    fontFamily: 'TajawalB',
                    fontSize: 12,
                    color: AlMabadiPalette.maroon,
                  ),
                ),
              ),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final tableWidth = constraints.maxWidth >= 560 ? constraints.maxWidth : 560.0;
            final tableBody = Container(
              width: tableWidth,
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: AlMabadiPalette.borderGrey),
                  right: BorderSide(color: AlMabadiPalette.borderGrey),
                  bottom: BorderSide(color: AlMabadiPalette.borderGrey),
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    color: const Color(0xFFF3F4F6),
                    child: Row(
                      children: [
                        const SizedBox(width: 36, child: Text('#', style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AlMabadiPalette.maroon))),
                        const Expanded(flex: 2, child: Text('الحيوان بالقطيع', style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AlMabadiPalette.maroon))),
                        const Expanded(flex: 2, child: Text('الباركود / الشريحة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AlMabadiPalette.maroon))),
                        if (!useMatrix)
                          const Expanded(flex: 2, child: Text('التحليل', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AlMabadiPalette.maroon))),
                        Expanded(
                          flex: useMatrix ? 5 : 3,
                          child: Text(
                            useMatrix ? 'النتائج التفصيلية لكل تحليل على هذا الرأس' : 'النتيجة / القراءات',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AlMabadiPalette.maroon),
                          ),
                        ),
                        const Expanded(flex: 2, child: Text('الحالة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AlMabadiPalette.maroon))),
                      ],
                    ),
                  ),
                  if (useMatrix)
                    ...matrixRows.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final row = entry.value;
                      final statusColor = row.isAbnormal ? Colors.red.shade700 : AlMabadiPalette.green;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: idx.isEven ? Colors.white : const Color(0xFFFAFAFA),
                          border: const Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                '#${row.index.toString().padLeft(2, '0')}',
                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AlMabadiPalette.maroon),
                              ),
                            ),
                            Expanded(flex: 2, child: Text(row.animalLabel, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                            Expanded(
                              flex: 2,
                              child: Text(
                                row.barcodeOrTag,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: Color(0xFF475569)),
                              ),
                            ),
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: row.tests.map((t) {
                                  final tColor = t.isAbnormal ? Colors.red.shade700 : AlMabadiPalette.green;
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 3),
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: t.isAbnormal ? const Color(0xFFFEF2F2) : const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: t.isAbnormal ? Colors.red.shade200 : const Color(0xFFE2E8F0)),
                                    ),
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: Color(0xFF1E293B)),
                                        children: [
                                          TextSpan(text: '${t.testCategory}: ', style: const TextStyle(fontFamily: 'TajawalB', color: AlMabadiPalette.maroon)),
                                          TextSpan(text: '${t.resultSummary} '),
                                          TextSpan(text: '[${t.statusLabel}]', style: TextStyle(fontFamily: 'TajawalB', color: tColor)),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                row.overallStatusLabel,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: statusColor),
                              ),
                            ),
                          ],
                        ),
                      );
                    })
                  else
                    ...rows.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final row = entry.value;
                      final statusColor = row.isAbnormal ? Colors.red.shade700 : AlMabadiPalette.green;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: idx.isEven ? Colors.white : const Color(0xFFFAFAFA),
                          border: const Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                '#${row.index.toString().padLeft(2, '0')}',
                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AlMabadiPalette.maroon),
                              ),
                            ),
                            Expanded(flex: 2, child: Text(row.animalLabel, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                            Expanded(
                              flex: 2,
                              child: Text(
                                row.barcodeOrTag,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: Color(0xFF475569)),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                row.testCategory,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: Color(0xFF475569)),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                row.resultSummary,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                row.statusLabel,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: statusColor),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            );
            if (constraints.maxWidth >= 560) return tableBody;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: tableBody,
            );
          },
        ),
      ],
    );
  }
}
