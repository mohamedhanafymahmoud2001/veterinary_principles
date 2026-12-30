import 'dart:convert';
import 'dart:typed_data';

/// Canonical clinic/lab identity, contact details, and safe parsing utilities
/// shared across all ERP, Laboratory, Accounting, Export, and Portfolio views.
class ClinicIdentity {
  ClinicIdentity._();

  static const String nameAr = 'مختبر المبادئ البيطري';
  static const String companyLegalNameAr = 'شركة المبادئ للخدمات الطبية البيطرية';
  static const String nameEn = 'AL-MABADI VETERINARY LAB';
  static const String subtitleEn = 'Veterinary Laboratory & LIS Center';
  static const String vatNumber = '310456789000003';
  static const String licenseNumber = '25/05/754411/360';
  static const String accreditations = 'ترخيص: $licenseNumber | اعتماد ISO 17025:2017';
  static const String email = 'info@almabadi.sa';
  static const String website = 'https://almabadi.sa';
  static const String phone = '055 802 8254';
  static const String phoneIntl = '+966 55 802 8254';
  static const String mainCity = 'حفر الباطن';
  static const String mainBranchName = 'الفرع الرئيسي';
  static const String mainAddressAr = 'حفر الباطن - المملكة العربية السعودية';
  static const String headerAddressLineAr =
      'حفر الباطن، المملكة العربية السعودية | $accreditations';

  /// Official branch directory kept consistent across About, Contact, and ERP.
  static const List<Map<String, String>> branchDirectory = [
    {
      'name': 'فرع حفر الباطن (الفرع الرئيسي)',
      'city': 'حفر الباطن',
      'address': 'حفر الباطن - طريق الملك عبدالعزيز',
      'phone': '0558028254',
    },
    {
      'name': 'فرع حي الصناعية',
      'city': 'حفر الباطن',
      'address': 'حفر الباطن - حي الصناعية',
      'phone': '0593347161',
    },
    {
      'name': 'فرع المنطقة الشرقية - الدمام',
      'city': 'الدمام',
      'address': 'الدمام - حي الفيصلية - الطريق الدائري',
      'phone': '0560300721',
    },
  ];
}

/// Safe defensive conversion and formatting helpers to prevent runtime type,
/// range, and file-system exceptions across UI and providers.
class SafeCast {
  SafeCast._();

  /// Safely converts dynamic values (`int`, `double`, `String`, `null`) to `double`.
  static double toDouble(dynamic value, [double fallback = 0.0]) {
    if (value == null) return fallback;
    if (value is num) {
      final d = value.toDouble();
      return d.isFinite ? d : fallback;
    }
    if (value is String) {
      final d = double.tryParse(value.trim());
      if (d != null && d.isFinite) return d;
    }
    return fallback;
  }

  /// Safely converts dynamic values (`int`, `double`, `String`, `null`) to `int`.
  static int toInt(dynamic value, [int fallback = 0]) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num && value.isFinite) return value.toInt();
    if (value is String) {
      final trimmed = value.trim();
      final asInt = int.tryParse(trimmed);
      if (asInt != null) return asInt;
      final asDouble = double.tryParse(trimmed);
      if (asDouble != null && asDouble.isFinite) return asDouble.toInt();
    }
    return fallback;
  }

  /// Safely returns the first [count] characters of [input] without throwing [RangeError].
  static String prefix(dynamic input, int count, [String fallback = '--']) {
    if (count <= 0) return fallback;
    final s = input?.toString().trim() ?? '';
    if (s.isEmpty) return fallback;
    if (s.length <= count) return s;
    return s.substring(0, count);
  }

  static final RegExp _windowsReservedNames = RegExp(
    r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\..*)?$',
    caseSensitive: false,
  );

  /// Strips path separators and Windows-reserved characters from export file names.
  static String sanitizeFileName(String rawName, {String fallback = 'export'}) {
    final base = rawName.split('/').last.split('\\').last.trim();
    var cleaned = base
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'\.{2,}'), '_')
        .replaceAll(RegExp(r'^[_.\s]+|[_.\s]+$'), '');
    if (cleaned.isEmpty) return fallback;
    if (_windowsReservedNames.hasMatch(cleaned)) {
      cleaned = '_$cleaned';
    }
    return cleaned;
  }

  /// Rounds a currency amount cleanly to 2 decimal places.
  static double roundMoney(double value) {
    if (!value.isFinite) return 0.0;
    return double.parse(value.toStringAsFixed(2));
  }

  /// Formats [date] as YYYY-MM-DD consistently across reports and ledgers.
  static String formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

/// ZATCA Phase-1 compliant Base64 TLV QR payload encoder.
class ZatcaQrHelper {
  ZatcaQrHelper._();

  static void _writeTag(BytesBuilder builder, int tag, String value) {
    final rawBytes = utf8.encode(value);
    int len = rawBytes.length;
    if (len > 255) {
      len = 255;
      // Avoid splitting a multi-byte UTF-8 character across the 255-byte boundary.
      while (len > 0 && (rawBytes[len] & 0xC0) == 0x80) {
        len--;
      }
    }
    builder.addByte(tag);
    builder.addByte(len);
    builder.add(rawBytes.sublist(0, len));
  }

  static String encodeTlvBase64({
    String? sellerName,
    String? vatNumber,
    required DateTime timestamp,
    required double totalWithVat,
    required double vatAmount,
  }) {
    final safeTotal = totalWithVat.isFinite ? totalWithVat : 0.0;
    final safeVat = vatAmount.isFinite ? vatAmount : 0.0;
    final builder = BytesBuilder();
    _writeTag(builder, 1, sellerName?.trim().isNotEmpty == true ? sellerName!.trim() : ClinicIdentity.nameAr);
    _writeTag(builder, 2, vatNumber?.trim().isNotEmpty == true ? vatNumber!.trim() : ClinicIdentity.vatNumber);
    _writeTag(builder, 3, timestamp.toUtc().toIso8601String());
    _writeTag(builder, 4, safeTotal.toStringAsFixed(2));
    _writeTag(builder, 5, safeVat.toStringAsFixed(2));
    return base64Encode(builder.toBytes());
  }
}

/// Generates collision-resistant sequential/unique IDs even within sub-millisecond loops.
class UniqueIdGenerator {
  UniqueIdGenerator._();

  static int _counter = 0;

  static String next(String prefix, {int pad = 4}) {
    _counter = (_counter + 1) % 1000000;
    final ts = DateTime.now().microsecondsSinceEpoch;
    final seq = _counter.toString().padLeft(pad, '0');
    return '$prefix-$ts-$seq';
  }
}
