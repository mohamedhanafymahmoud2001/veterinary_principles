enum LabDeviceType { cpc, chemistry, hormone, urine, elisa, androscope, microbiology }
enum ConnectionProtocol { hl7, astm, serialCom, tcpIp }
enum DeviceStatus { connected, disconnected, syncing }
enum SampleStatus { pendingDevice, pendingApproval, approved, rejected }
enum ParameterStatus { normal, high, low, critical }

class LabDevice {
  final String id;
  final String name;
  final LabDeviceType type;
  final ConnectionProtocol protocol;
  final String address; // e.g. "COM3" or "192.168.1.150:8080"
  final int baudRate;
  final String? listenOn;
  DeviceStatus status;
  DateTime? lastSync;
  final List<String> supportedParameters;

  LabDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.protocol,
    required this.address,
    this.baudRate = 9600,
    this.listenOn,
    this.status = DeviceStatus.disconnected,
    this.lastSync,
    required this.supportedParameters,
  });
}

class TestResultParameter {
  final String code;
  final String nameAr;
  final String nameEn;
  double value;
  final String unit;
  final double minRef;
  final double maxRef;
  String? notes;
  final String? groupName;   // مثل: الكبد - Liver، الكلى - Kidney، PHYSICAL EXAMINATION
  String? textResult;        // للنتائج الوصفية مثل: Yellow, (+ VE), (- VE), سليم
  String? statusLabel;       // مثل: سليمة / مصابة

  TestResultParameter({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.value,
    required this.unit,
    required this.minRef,
    required this.maxRef,
    this.notes,
    this.groupName,
    this.textResult,
    this.statusLabel,
  });

  TestResultParameter clone() => TestResultParameter(
        code: code,
        nameAr: nameAr,
        nameEn: nameEn,
        value: value,
        unit: unit,
        minRef: minRef,
        maxRef: maxRef,
        notes: notes,
        groupName: groupName,
        textResult: textResult,
        statusLabel: statusLabel,
      );

  bool get isQualitative => textResult != null && textResult!.isNotEmpty;

  bool get isAbnormalQualitative {
    final rawT = (textResult ?? '').toLowerCase().trim();
    final rawS = (statusLabel ?? '').toLowerCase().trim();
    if (rawT.isEmpty && rawS.isEmpty) return false;
    final cleanT = rawT
        .replaceAll('غير مصابة', '')
        .replaceAll('غير مصاب', '')
        .replaceAll('خالي من', '')
        .replaceAll('non-reactive', '');
    final cleanS = rawS
        .replaceAll('غير مصابة', '')
        .replaceAll('غير مصاب', '')
        .replaceAll('خالي من', '')
        .replaceAll('non-reactive', '');
    bool check(String v) =>
        v.contains('+ ve') ||
        v.contains('+ve') ||
        v.contains('positive') ||
        v.contains('إيجابي') ||
        v.contains('غير سليم') ||
        v.contains('غير طبيعي') ||
        v.contains('مرتفع') ||
        v.contains('منخفض') ||
        v.contains('حرج') ||
        v.contains('مصابة') ||
        v.contains('مصاب') ||
        v.contains('reactive') ||
        v.contains('abnormal') ||
        v.contains('few') ||
        v.contains('turbid');
    return check(cleanT) || check(cleanS);
  }

  ParameterStatus get status {
    final hasNumericRange = maxRef > 0 || minRef > 0;
    final trimmedText = (textResult ?? '').trim();
    final isNumericFormattedText = trimmedText.isNotEmpty &&
        RegExp(r'^[+-]?\d+(\.\d+)?\s*%?$').hasMatch(trimmedText);
    if (isQualitative && !(hasNumericRange && isNumericFormattedText)) {
      return isAbnormalQualitative ? ParameterStatus.high : ParameterStatus.normal;
    }
    if (!hasNumericRange) return ParameterStatus.normal;
    if (minRef > 0 && value < minRef * 0.5) return ParameterStatus.critical;
    if (value < minRef) return ParameterStatus.low;
    if (maxRef > 0 && value > maxRef * 1.5) return ParameterStatus.critical;
    if (value > maxRef) return ParameterStatus.high;
    return ParameterStatus.normal;
  }
}

/// بيانات الحيوان / القطيع البيطري في طلب التحليل
class VetPatientInfo {
  final String animalName;
  final String species;       // نوع الحيوان (الإبل، الأغنام والماعز، الخيل...)
  final String breed;         // السلالة
  final String age;           // العمر
  final String gender;        // الجنس
  final String weight;        // الوزن بالكيلوجرام
  final String? chipNumber;   // رقم الشريحة الإلكترونية
  final String? region;       // المنطقة (حفر الباطن، الصمان، القيصومة...)
  final String animalScope;   // 'single' | 'herd' | 'all'
  final int headCount;        // عدد الرؤوس (1 للفردي، N للقطيع أو جميع حيوانات العميل)

  const VetPatientInfo({
    required this.animalName,
    required this.species,
    required this.breed,
    required this.age,
    required this.gender,
    required this.weight,
    this.chipNumber,
    this.region,
    this.animalScope = 'single',
    this.headCount = 1,
  });

  bool get isGroupScope => animalScope != 'single' || headCount > 1;

  String get scopeLabel {
    if (animalScope == 'all') {
      return 'جميع حيوانات العميل ($headCount رأس)';
    }
    if (animalScope == 'herd' || headCount > 1) {
      return 'قطيع ($headCount رأس)';
    }
    return 'حيوان واحد';
  }
}

class LabSampleOrder {
  final String id;
  final String barcode;
  final String invoiceId;
  final String patientName;       // اسم الحيوان للعرض المختصر
  final String speciesOrType;
  final String doctorName;
  final String testCategory;      // فئة التحليل
  String deviceName;
  final DateTime orderDate;
  SampleStatus status;
  List<TestResultParameter> results;
  String? pathologistNotes;
  String? approvedBy;
  DateTime? approvedAt;
  double testPrice;         // سعر التحليل بالريال (قابل للتعديل من الطبيب)
  final VetPatientInfo? patientInfo; // بيانات الحيوان التفصيلية
  final String? reportTemplateType; // 'general', 'culture', 'urine', 'semen', 'brucella_elisa'
  Map<String, dynamic>? structuredData;
  Map<String, dynamic> intakeDetails;
  bool simulatedResults;

  LabSampleOrder({
    required this.id,
    required this.barcode,
    required this.invoiceId,
    required this.patientName,
    required this.speciesOrType,
    required this.doctorName,
    required this.testCategory,
    required this.deviceName,
    required this.orderDate,
    this.status = SampleStatus.pendingDevice,
    required this.results,
    this.pathologistNotes,
    this.approvedBy,
    this.approvedAt,
    this.testPrice = 0.0,
    this.patientInfo,
    this.reportTemplateType,
    this.structuredData,
    this.intakeDetails = const {},
    this.simulatedResults = false,
  });

  bool get isIntakePlaceholder => status == SampleStatus.pendingDevice &&
      results.isEmpty &&
      (testCategory.contains('الحجز') || testCategory.contains('حجز جديد') || barcode.trim().isEmpty);

  bool get awaitingCollection => status == SampleStatus.pendingDevice &&
      intakeDetails['awaitingCollection'] == true;

  bool get readyForAnalysis => !isIntakePlaceholder && !awaitingCollection;

  bool get hasReportableResults => readyForAnalysis && !simulatedResults &&
      (results.isNotEmpty || (structuredData?.isNotEmpty ?? false));

  LabSampleOrder withBilling({SampleStatus? status, double? price}) => LabSampleOrder(
    id: id,
    barcode: barcode,
    invoiceId: invoiceId,
    patientName: patientName,
    speciesOrType: speciesOrType,
    doctorName: doctorName,
    testCategory: testCategory,
    deviceName: deviceName,
    orderDate: orderDate,
    status: status ?? this.status,
    results: results,
    pathologistNotes: pathologistNotes,
    approvedBy: approvedBy,
    approvedAt: approvedAt,
    testPrice: price ?? testPrice,
    patientInfo: patientInfo,
    reportTemplateType: reportTemplateType,
    structuredData: structuredData,
    intakeDetails: intakeDetails,
    simulatedResults: simulatedResults,
  );
}

class LabInvoiceLink {
  final String invoiceId;
  final String customerName;
  final String customerPhone;
  final DateTime date;
  final double totalAmount;
  final List<LabSampleOrder> labOrders;
  final String? referenceVetClinic;   // العيادة البيطرية المحيلة
  final String? paymentStatus;        // حالة الدفع
  final String? region;               // المنطقة
  final String? sourceMode;           // استقبال مختبر / طلب أطباء / طلب مزودي خدمة خارجيين

  LabInvoiceLink({
    required this.invoiceId,
    required this.customerName,
    required this.customerPhone,
    required this.date,
    required this.totalAmount,
    required this.labOrders,
    this.referenceVetClinic,
    this.paymentStatus = 'مدفوعة',
    this.region,
    this.sourceMode,
  });

  bool get allApproved =>
      labOrders.isNotEmpty &&
      labOrders.every((order) => order.status == SampleStatus.approved && order.hasReportableResults);

  bool get canReleaseResults => paymentStatus != 'ملغاة' &&
      labOrders.any((order) => order.status == SampleStatus.approved && order.hasReportableResults) &&
      labOrders.every((order) => order.status == SampleStatus.rejected ||
          (order.status == SampleStatus.approved && order.hasReportableResults));

  LabInvoiceLink get releasedResults => LabInvoiceLink(
    invoiceId: invoiceId, customerName: customerName, customerPhone: customerPhone,
    date: date, totalAmount: totalAmount, referenceVetClinic: referenceVetClinic,
    paymentStatus: paymentStatus, region: region, sourceMode: sourceMode,
    labOrders: labOrders.where((order) => order.status == SampleStatus.approved && order.hasReportableResults).toList(),
  );

  double get calculatedTotal => labOrders
      .where((order) => order.status != SampleStatus.rejected)
      .fold(0.0, (sum, o) => sum + o.testPrice);

  int get totalHeadCount {
    if (labOrders.isEmpty) return 1;
    final pooled = labOrders.where((o) => (o.patientInfo?.headCount ?? 1) > 1);
    final int pooledMax = pooled.isEmpty
        ? 0
        : pooled.map((o) => o.patientInfo?.headCount ?? 1).reduce((a, b) => a > b ? a : b);
    final singles = labOrders.where((o) => (o.patientInfo?.headCount ?? 1) <= 1);
    final distinctSingleKeys = <String>{};
    for (final s in singles) {
      final rawName = (s.patientInfo?.animalName ?? s.patientName).trim();
      final m = RegExp(r'#(\d+)').firstMatch(rawName);
      if (m != null) {
        final numVal = int.tryParse(m.group(1) ?? '');
        if (pooledMax > 0 && numVal != null && numVal >= 1 && numVal <= pooledMax) {
          continue;
        }
        distinctSingleKeys.add('HEAD#$numVal');
      } else {
        final chip = (s.patientInfo?.chipNumber ?? '').trim();
        distinctSingleKeys.add(chip.isNotEmpty ? 'CHIP:$chip' : 'NAME:${rawName.isNotEmpty ? rawName : s.id}');
      }
    }
    final total = pooledMax + distinctSingleKeys.length;
    return total > 0 ? total : 1;
  }

  String get animalScope => labOrders.isEmpty ? 'single' : (labOrders.first.patientInfo?.animalScope ?? 'single');

  String get scopeLabel {
    if (labOrders.isEmpty) return 'حيوان واحد';
    if (labOrders.first.patientInfo?.animalScope == 'all') {
      return 'جميع حيوانات العميل ($totalHeadCount رأس)';
    }
    if (totalHeadCount > 1 || (labOrders.first.patientInfo?.isGroupScope ?? false)) {
      return 'قطيع ($totalHeadCount رأس)';
    }
    return 'حيوان واحد';
  }
}
