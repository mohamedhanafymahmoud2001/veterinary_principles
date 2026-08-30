enum LabDeviceType { cpc, chemistry, hormone, urine }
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

  TestResultParameter({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.value,
    required this.unit,
    required this.minRef,
    required this.maxRef,
    this.notes,
  });

  ParameterStatus get status {
    if (value < minRef) return ParameterStatus.low;
    if (value > maxRef * 1.5) return ParameterStatus.critical;
    if (value > maxRef) return ParameterStatus.high;
    return ParameterStatus.normal;
  }
}

/// بيانات الحيوان البيطري في طلب التحليل
class VetPatientInfo {
  final String animalName;
  final String species;       // نوع الحيوان (كلب، قطة، خيل...)
  final String breed;         // السلالة
  final String age;           // العمر
  final String gender;        // الجنس
  final String weight;        // الوزن بالكيلوجرام
  final String? chipNumber;   // رقم الشريحة الإلكترونية

  const VetPatientInfo({
    required this.animalName,
    required this.species,
    required this.breed,
    required this.age,
    required this.gender,
    required this.weight,
    this.chipNumber,
  });
}

class LabSampleOrder {
  final String id;
  final String barcode;
  final String invoiceId;
  final String patientName;       // اسم الحيوان للعرض المختصر
  final String speciesOrType;
  final String doctorName;
  final String testCategory;      // فئة التحليل
  final String deviceName;
  final DateTime orderDate;
  SampleStatus status;
  List<TestResultParameter> results;
  String? pathologistNotes;
  String? approvedBy;
  DateTime? approvedAt;
  final double testPrice;         // سعر التحليل بالريال
  final VetPatientInfo? patientInfo; // بيانات الحيوان التفصيلية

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
  });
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

  LabInvoiceLink({
    required this.invoiceId,
    required this.customerName,
    required this.customerPhone,
    required this.date,
    required this.totalAmount,
    required this.labOrders,
    this.referenceVetClinic,
    this.paymentStatus = 'مدفوعة',
  });

  bool get allApproved => labOrders.every((order) => order.status == SampleStatus.approved);

  double get calculatedTotal => labOrders.fold(0.0, (sum, o) => sum + o.testPrice);
}
