import 'dart:convert';
import '../models/lab_models.dart';

class AnalyzerReading {
  final String barcode;
  final String messageId;
  final List<TestResultParameter> results;
  AnalyzerReading(this.barcode, this.messageId, this.results);

  static AnalyzerReading parse(String raw, ConnectionProtocol protocol) {
    if (raw.length > 524288)
      throw const FormatException('رسالة أكبر من الحد المسموح');
    final hl7 = protocol == ConnectionProtocol.hl7;
    if (!hl7 && protocol != ConnectionProtocol.astm)
      throw const FormatException('حدد صيغة HL7 أو ASTM');
    final rows = raw
        .trim()
        .split(RegExp(r'[\r\n]+'))
        .map((s) => s.split('|'))
        .toList();
    String field(List<String> r, int i) => i < r.length ? r[i].trim() : '';
    final header = rows.first;
    if (header.first != (hl7 ? 'MSH' : 'H') ||
        (hl7 &&
            (field(header, 8).split('^').take(2).join('^') != 'ORU^R01' ||
                field(header, 9).isEmpty ||
                field(header, 10) != 'P')) ||
        (!hl7 && rows.last.first != 'L')) {
      throw const FormatException('رسالة غير مكتملة أو ليست نتائج تشغيلية');
    }
    String? barcode;
    final codes = <String>{};
    final results = <TestResultParameter>[];
    for (final r in rows.skip(1)) {
      if (r.first == (hl7 ? 'MSH' : 'H') ||
          (barcode != null && r.first == (hl7 ? 'PID' : 'P'))) {
        throw const FormatException('أرسل كل عينة في رسالة مستقلة');
      }
      if (r.first == (hl7 ? 'OBR' : 'O')) {
        if (barcode != null)
          throw const FormatException('الرسالة تحتوي أكثر من طلب');
        barcode = field(
          r,
          hl7 && field(r, 3).isNotEmpty ? 3 : 2,
        ).split('^').first.trim();
        if (barcode.isEmpty) throw const FormatException('الباركود مفقود');
        continue;
      }
      if (r.first != (hl7 ? 'OBX' : 'R')) continue;
      final parts = field(r, hl7 ? 3 : 2).split('^');
      final code =
          (hl7
                  ? parts.first
                  : parts.where((v) => v.isNotEmpty).firstOrNull ?? '')
              .trim();
      final name = hl7 && parts.length > 1 && parts[1].isNotEmpty
          ? parts[1]
          : code;
      final value = field(r, hl7 ? 5 : 3);
      final number = double.tryParse(value);
      final type = field(r, 2);
      final unit = field(r, hl7 ? 6 : 4).split('^').first;
      final ref = field(r, hl7 ? 7 : 5);
      final flag = field(r, hl7 ? 8 : 6);
      final status = field(r, hl7 ? 11 : 8);
      if (barcode == null ||
          value.isEmpty ||
          code.isEmpty ||
          !codes.add(code.toUpperCase()) ||
          value.contains('~') ||
          status != 'F' ||
          (number != null && !number.isFinite) ||
          (hl7 &&
              (type == 'NM'
                  ? number == null
                  : !['ST', 'TX', 'CE', 'CWE'].contains(type)))) {
        throw const FormatException('نتيجة مكررة أو غير نهائية أو غير صالحة');
      }
      final range = RegExp(
        r'^(-?\d+(?:\.\d+)?)\s*-\s*(-?\d+(?:\.\d+)?)$',
      ).firstMatch(ref);
      final low = double.tryParse(range?[1] ?? '') ?? 0.0;
      final high = double.tryParse(range?[2] ?? '') ?? 0.0;
      if (!low.isFinite || !high.isFinite || high < low)
        throw const FormatException('مجال مرجعي غير صالح');
      results.add(
        TestResultParameter(
          code: code,
          nameAr: name,
          nameEn: name,
          value: number ?? 0,
          textResult: number == null ? value : null,
          unit: unit,
          minRef: low,
          maxRef: high,
          statusLabel: flag.isEmpty ? null : flag,
          notes: [
            if (ref.isNotEmpty) 'مرجع الجهاز $ref',
            if (flag.isNotEmpty) 'إشارة الجهاز $flag',
          ].join(' • '),
        ),
      );
    }
    if (barcode == null || results.isEmpty)
      throw const FormatException('لا توجد قراءات للعينة');
    return AnalyzerReading(
      barcode,
      hl7 ? field(header, 9) : field(header, 2),
      results,
    );
  }
}

typedef DeliverReading = Future<void> Function(String message);

class AnalyzerWire {
  AnalyzerWire(this.protocol, this.deliver);
  final ConnectionProtocol protocol;
  final DeliverReading deliver;
  final List<int> _bytes = [];
  final List<int> _records = [];
  int? _next;
  String? _lastFrame;
  bool _complete = false;

  Future<void> feed(List<int> chunk, void Function(List<int>) send) async {
    for (final b in chunk) {
      if (_bytes.length + _records.length > 524288)
        throw const FormatException('تجاوز حجم الرسالة');
      if (protocol == ConnectionProtocol.hl7) {
        if (_bytes.isEmpty && b != 11) continue;
        _bytes.add(b);
        if (_bytes.length < 3 || b != 13 || _bytes[_bytes.length - 2] != 28)
          continue;
        final message = utf8.decode(_bytes.sublist(1, _bytes.length - 2));
        _bytes.clear();
        final head = message.split('\r').first.split('|');
        final id = head.length > 9 ? head[9] : '';
        var ack = 'AA';
        try {
          await deliver(message);
        } catch (_) {
          ack = 'AE';
        }
        final now = DateTime.now()
            .toUtc()
            .toIso8601String()
            .replaceAll(RegExp(r'\D'), '')
            .substring(0, 14);
        final sender = head.length > 3 ? '${head[2]}|${head[3]}' : '|';
        send(
          utf8.encode(
            '\x0bMSH|^~\\&|VET|LIS|$sender|$now||ACK^R01|${DateTime.now().microsecondsSinceEpoch}|P|2.5\rMSA|$ack|$id\r\x1c\r',
          ),
        );
        continue;
      }
      if (b == 5 || b == 4) {
        _records.clear();
        _bytes.clear();
        _lastFrame = null;
        _complete = false;
        _next = b == 5 ? 1 : null;
        if (b == 5) send([6]);
        continue;
      }
      if (_next == null || (_bytes.isEmpty && b != 2)) continue;
      _bytes.add(b);
      if (b != 10 || _bytes.length < 7 || _bytes[_bytes.length - 2] != 13)
        continue;
      final frame = _bytes.toList();
      _bytes.clear();
      final end = frame.length - 5;
      final checksum = frame
          .sublist(1, end + 1)
          .fold<int>(0, (a, b) => (a + b) & 255);
      final expected = int.tryParse(
        String.fromCharCodes(frame.sublist(end + 1, end + 3)),
        radix: 16,
      );
      final key = base64Encode(frame);
      if (key == _lastFrame) {
        send([6]);
        continue;
      }
      if (checksum != expected ||
          frame[1] - 48 != _next ||
          ![3, 23].contains(frame[end]) ||
          _complete) {
        send([21]);
        continue;
      }
      final data = [..._records, ...frame.sublist(2, end)];
      if (frame[end] == 3 &&
          RegExp(r'(?:^|\r)L\|[^\r]*\r?$').hasMatch(latin1.decode(data))) {
        try {
          await deliver(utf8.decode(data));
          _complete = true;
        } catch (_) {
          send([21]);
          continue;
        }
      } else {
        _records.addAll(frame.sublist(2, end));
      }
      _lastFrame = key;
      _next = (_next! + 1) % 8;
      send([6]);
    }
  }
}
