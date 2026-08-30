import 'package:flutter/material.dart';
import '../models/lab_models.dart';

class LabProvider extends ChangeNotifier {
  // Devices
  final List<LabDevice> _devices = [
    LabDevice(
      id: 'DEV-CPC-01',
      name: 'جهاز CBC لكريات الدم البيطري (Mindray BC-5000 Vet)',
      type: LabDeviceType.cpc,
      protocol: ConnectionProtocol.hl7,
      address: 'COM3 (Serial Port)',
      baudRate: 9600,
      status: DeviceStatus.connected,
      lastSync: DateTime.now().subtract(const Duration(minutes: 5)),
      supportedParameters: ['WBC', 'RBC', 'HGB', 'PLT', 'HCT', 'MCV', 'MCH'],
    ),
    LabDevice(
      id: 'DEV-CHEM-02',
      name: 'جهاز كيمياء الدم البيطري (VetScan VS2 Biochemistry)',
      type: LabDeviceType.chemistry,
      protocol: ConnectionProtocol.tcpIp,
      address: '192.168.1.105:8080',
      baudRate: 115200,
      status: DeviceStatus.connected,
      lastSync: DateTime.now().subtract(const Duration(minutes: 12)),
      supportedParameters: ['ALT', 'AST', 'Urea', 'Creatinine', 'Glucose', 'Total Protein'],
    ),
    LabDevice(
      id: 'DEV-URINE-03',
      name: 'جهاز تحليل البول البيطري (Clinitek Status+)',
      type: LabDeviceType.urine,
      protocol: ConnectionProtocol.astm,
      address: 'COM4 (Serial Port)',
      baudRate: 19200,
      status: DeviceStatus.disconnected,
      lastSync: DateTime.now().subtract(const Duration(hours: 2)),
      supportedParameters: ['pH', 'Protein', 'Glucose', 'Ketones', 'Leukocytes'],
    ),
  ];

  // Live Console Logs from Devices Gateway
  final List<String> _consoleLogs = [
    '[10:40:12] [LIS-Bridge] Listening on serial COM3 (Baud: 9600)... Connected.',
    '[10:40:15] [CBC-VET-01] MSH|^~\\&|CBC_BC5000|VET_LAB|ERP|20260818104015||ORU^R01|MSG0001|P|2.3.1',
    '[10:40:15] [CBC-VET-01] PID|||SMP-2026-901||أبوفروة (حصان عربي)||M|Species:Equine',
    '[10:40:16] [CBC-VET-01] OBX|1|NM|WBC||12.5|10^9/L|4.0-10.0|H|||F',
    '[10:40:16] [CBC-VET-01] OBX|2|NM|RBC||6.8|10^12/L|5.5-10.0|N|||F',
    '[10:40:16] [CBC-VET-01] OBX|3|NM|HGB||14.2|g/dL|11.0-17.0|N|||F',
    '[10:40:16] [CBC-VET-01] OBX|4|NM|PLT||340|10^9/L|100-400|N|||F',
    '[10:40:17] [CBC-VET-01] Raw data parsed -> Sent to Vet Doctor Verification Queue.',
    '[10:45:00] [VetScan-Chem] TCP connection established with 192.168.1.105:8080',
    '[10:45:02] [VetScan-Chem] Received ASTM: H|\\^&|||VetScan_VS2||||||P|1|Species:Equine',
    '[10:45:02] [VetScan-Chem] ASTM R|1|^^^ALT|65|U/L|10-55|H - [EQUINE REF RANGE]',
    '[10:45:03] [VetScan-Chem] ASTM R|2|^^^Creatinine|1.8|mg/dL|0.8-1.5|H',
    '[10:45:03] [VetScan-Chem] Sample SMP-2026-902 Biochem complete. Pushed to Vet LIS.',
  ];

  // Sample Orders - بيانات بيطرية حقيقية مع بيانات الحيوان
  final List<LabSampleOrder> _orders = [
    LabSampleOrder(
      id: 'LAB-101',
      barcode: 'SMP-2026-901',
      invoiceId: 'INV-2026-0881',
      patientName: 'أبوفروة',
      speciesOrType: 'خيول',
      doctorName: 'د. خالد العمري',
      testCategory: 'صورة دم كاملة (CBC)',
      deviceName: 'جهاز CBC لكريات الدم البيطري (Mindray BC-5000 Vet)',
      orderDate: DateTime.now().subtract(const Duration(minutes: 45)),
      status: SampleStatus.pendingApproval,
      testPrice: 180.0,
      patientInfo: const VetPatientInfo(
        animalName: 'أبوفروة',
        species: 'خيل عربي أصيل',
        breed: 'عربي أصيل',
        age: '4 سنوات',
        gender: 'ذكر',
        weight: '420 كغ',
        chipNumber: 'EQN-966-2022-0412',
      ),
      results: [
        TestResultParameter(code: 'WBC', nameAr: 'كريات الدم البيضاء', nameEn: 'White Blood Cells', value: 12.5, unit: '10^9/L', minRef: 4.0, maxRef: 10.0),
        TestResultParameter(code: 'RBC', nameAr: 'كريات الدم الحمراء', nameEn: 'Red Blood Cells', value: 6.8, unit: '10^12/L', minRef: 5.5, maxRef: 10.0),
        TestResultParameter(code: 'HGB', nameAr: 'الهيموجلوبين', nameEn: 'Hemoglobin', value: 14.2, unit: 'g/dL', minRef: 11.0, maxRef: 17.0),
        TestResultParameter(code: 'PLT', nameAr: 'الصفائح الدموية', nameEn: 'Platelets', value: 340.0, unit: '10^9/L', minRef: 100.0, maxRef: 400.0),
        TestResultParameter(code: 'HCT', nameAr: 'مكداس الدم', nameEn: 'Hematocrit', value: 42.1, unit: '%', minRef: 35.0, maxRef: 50.0),
        TestResultParameter(code: 'MCV', nameAr: 'متوسط حجم الكريات', nameEn: 'Mean Corpuscular Volume', value: 47.0, unit: 'fL', minRef: 37.0, maxRef: 58.5),
      ],
    ),
    LabSampleOrder(
      id: 'LAB-102',
      barcode: 'SMP-2026-902',
      invoiceId: 'INV-2026-0881',
      patientName: 'أبوفروة',
      speciesOrType: 'خيول',
      doctorName: 'د. خالد العمري',
      testCategory: 'كيمياء الدم الشاملة',
      deviceName: 'جهاز كيمياء الدم البيطري (VetScan VS2 Biochemistry)',
      orderDate: DateTime.now().subtract(const Duration(minutes: 30)),
      status: SampleStatus.pendingApproval,
      testPrice: 270.0,
      patientInfo: const VetPatientInfo(
        animalName: 'أبوفروة',
        species: 'خيل عربي أصيل',
        breed: 'عربي أصيل',
        age: '4 سنوات',
        gender: 'ذكر',
        weight: '420 كغ',
        chipNumber: 'EQN-966-2022-0412',
      ),
      results: [
        TestResultParameter(code: 'ALT', nameAr: 'أنزيم الكبد ALT', nameEn: 'Alanine Aminotransferase', value: 65.0, unit: 'U/L', minRef: 10.0, maxRef: 55.0),
        TestResultParameter(code: 'AST', nameAr: 'أنزيم الكبد AST', nameEn: 'Aspartate Aminotransferase', value: 32.0, unit: 'U/L', minRef: 12.0, maxRef: 40.0),
        TestResultParameter(code: 'GGT', nameAr: 'جاما جلوتاميل ترانسفيراز', nameEn: 'Gamma-Glutamyl Transferase', value: 18.0, unit: 'U/L', minRef: 4.0, maxRef: 44.0),
        TestResultParameter(code: 'Urea', nameAr: 'يوريا الدم', nameEn: 'Blood Urea Nitrogen', value: 45.0, unit: 'mg/dL', minRef: 15.0, maxRef: 50.0),
        TestResultParameter(code: 'Creatinine', nameAr: 'الكرياتينين', nameEn: 'Serum Creatinine', value: 1.8, unit: 'mg/dL', minRef: 0.8, maxRef: 1.5),
        TestResultParameter(code: 'Glucose', nameAr: 'سكر الدم', nameEn: 'Glucose', value: 95.0, unit: 'mg/dL', minRef: 70.0, maxRef: 115.0),
        TestResultParameter(code: 'TP', nameAr: 'البروتين الكلي', nameEn: 'Total Protein', value: 7.2, unit: 'g/dL', minRef: 5.8, maxRef: 8.7),
        TestResultParameter(code: 'Alb', nameAr: 'الألبومين', nameEn: 'Albumin', value: 3.4, unit: 'g/dL', minRef: 2.6, maxRef: 3.7),
      ],
    ),
    LabSampleOrder(
      id: 'LAB-103',
      barcode: 'SMP-2026-903',
      invoiceId: 'INV-2026-0882',
      patientName: 'شعران',
      speciesOrType: 'كلاب',
      doctorName: 'د. سارة محمود',
      testCategory: 'صورة دم كاملة (CBC)',
      deviceName: 'جهاز CBC لكريات الدم البيطري (Mindray BC-5000 Vet)',
      orderDate: DateTime.now().subtract(const Duration(hours: 3)),
      status: SampleStatus.approved,
      approvedBy: 'د. طارق الحكيم (استشاري التحاليل البيطرية)',
      approvedAt: DateTime.now().subtract(const Duration(hours: 2)),
      pathologistNotes: 'النتائج ضمن الحدود الطبيعية للكلب. لا توجد مؤشرات التهاب حاد. يُنصح بإعادة الفحص بعد 30 يوماً.',
      testPrice: 150.0,
      patientInfo: const VetPatientInfo(
        animalName: 'شعران',
        species: 'كلب',
        breed: 'جيرمان شيبرد',
        age: '2 سنوات',
        gender: 'ذكر',
        weight: '28 كغ',
        chipNumber: 'DOG-966-2024-1108',
      ),
      results: [
        TestResultParameter(code: 'WBC', nameAr: 'كريات الدم البيضاء', nameEn: 'White Blood Cells', value: 7.2, unit: '10^9/L', minRef: 6.0, maxRef: 12.0),
        TestResultParameter(code: 'RBC', nameAr: 'كريات الدم الحمراء', nameEn: 'Red Blood Cells', value: 6.1, unit: '10^12/L', minRef: 5.5, maxRef: 8.5),
        TestResultParameter(code: 'HGB', nameAr: 'الهيموجلوبين', nameEn: 'Hemoglobin', value: 15.0, unit: 'g/dL', minRef: 12.0, maxRef: 18.0),
        TestResultParameter(code: 'PLT', nameAr: 'الصفائح الدموية', nameEn: 'Platelets', value: 280.0, unit: '10^9/L', minRef: 200.0, maxRef: 500.0),
        TestResultParameter(code: 'HCT', nameAr: 'مكداس الدم', nameEn: 'Hematocrit', value: 45.0, unit: '%', minRef: 37.0, maxRef: 55.0),
      ],
    ),
    LabSampleOrder(
      id: 'LAB-104',
      barcode: 'SMP-2026-904',
      invoiceId: 'INV-2026-0885',
      patientName: 'لوسي',
      speciesOrType: 'قطط',
      doctorName: 'د. محمد حسن',
      testCategory: 'كيمياء الدم الكلوية والكبدية',
      deviceName: 'جهاز كيمياء الدم البيطري (VetScan VS2 Biochemistry)',
      orderDate: DateTime.now().subtract(const Duration(minutes: 10)),
      status: SampleStatus.pendingDevice,
      testPrice: 220.0,
      patientInfo: const VetPatientInfo(
        animalName: 'لوسي',
        species: 'قطة',
        breed: 'شيرازي',
        age: '3 سنوات',
        gender: 'أنثى',
        weight: '3.8 كغ',
        chipNumber: 'CAT-966-2023-0307',
      ),
      results: [],
    ),
    LabSampleOrder(
      id: 'LAB-105',
      barcode: 'SMP-2026-905',
      invoiceId: 'INV-2026-0882',
      patientName: 'شعران',
      speciesOrType: 'كلاب',
      doctorName: 'د. سارة محمود',
      testCategory: 'تحليل البول الشامل',
      deviceName: 'جهاز تحليل البول البيطري (Clinitek Status+)',
      orderDate: DateTime.now().subtract(const Duration(hours: 3)),
      status: SampleStatus.approved,
      approvedBy: 'د. طارق الحكيم (استشاري التحاليل البيطرية)',
      approvedAt: DateTime.now().subtract(const Duration(hours: 2)),
      pathologistNotes: 'لا يوجد بروتين أو دم في البول. pH طبيعي.',
      testPrice: 80.0,
      patientInfo: const VetPatientInfo(
        animalName: 'شعران',
        species: 'كلب',
        breed: 'جيرمان شيبرد',
        age: '2 سنوات',
        gender: 'ذكر',
        weight: '28 كغ',
        chipNumber: 'DOG-966-2024-1108',
      ),
      results: [
        TestResultParameter(code: 'pH', nameAr: 'الحموضة (pH)', nameEn: 'pH', value: 6.5, unit: '', minRef: 5.5, maxRef: 8.0),
        TestResultParameter(code: 'PRO', nameAr: 'البروتين', nameEn: 'Protein', value: 0.0, unit: 'mg/dL', minRef: 0.0, maxRef: 15.0),
        TestResultParameter(code: 'GLU', nameAr: 'الجلوكوز', nameEn: 'Glucose', value: 0.0, unit: 'mg/dL', minRef: 0.0, maxRef: 10.0),
        TestResultParameter(code: 'LEU', nameAr: 'كريات الدم البيضاء', nameEn: 'Leukocytes', value: 0.0, unit: 'cells/µL', minRef: 0.0, maxRef: 10.0),
      ],
    ),
  ];

  // Invoices Linked with Lab Orders
  List<LabInvoiceLink> get invoices {
    final Map<String, List<LabSampleOrder>> grouped = {};
    for (var order in _orders) {
      grouped.putIfAbsent(order.invoiceId, () => []).add(order);
    }

    return [
      LabInvoiceLink(
        invoiceId: 'INV-2026-0881',
        customerName: 'مزرعة الأمل - الشيخ سلطان بن محمد',
        customerPhone: '0501234567',
        date: DateTime.now().subtract(const Duration(hours: 1)),
        totalAmount: 450.0,
        labOrders: grouped['INV-2026-0881'] ?? [],
        referenceVetClinic: 'عيادة المبادئ البيطرية - الرياض',
        paymentStatus: 'مدفوعة',
      ),
      LabInvoiceLink(
        invoiceId: 'INV-2026-0882',
        customerName: 'أحمد سليمان الحربي',
        customerPhone: '0559876543',
        date: DateTime.now().subtract(const Duration(hours: 3)),
        totalAmount: 230.0,
        labOrders: grouped['INV-2026-0882'] ?? [],
        referenceVetClinic: 'عيادة المبادئ البيطرية - الرياض',
        paymentStatus: 'مدفوعة',
      ),
      LabInvoiceLink(
        invoiceId: 'INV-2026-0885',
        customerName: 'مريم خالد العتيبي',
        customerPhone: '0543322110',
        date: DateTime.now().subtract(const Duration(minutes: 20)),
        totalAmount: 220.0,
        labOrders: grouped['INV-2026-0885'] ?? [],
        referenceVetClinic: 'عيادة المبادئ البيطرية - الرياض',
        paymentStatus: 'قيد الدفع',
      ),
    ];
  }

  // Getters
  List<LabDevice> get devices => List.unmodifiable(_devices);
  List<String> get consoleLogs => List.unmodifiable(_consoleLogs);
  List<LabSampleOrder> get orders => List.unmodifiable(_orders);

  List<LabSampleOrder> get pendingApprovalOrders =>
      _orders.where((o) => o.status == SampleStatus.pendingApproval).toList();

  List<LabSampleOrder> get approvedOrders =>
      _orders.where((o) => o.status == SampleStatus.approved).toList();

  // Actions
  void toggleDeviceStatus(String id) {
    final dev = _devices.firstWhere((d) => d.id == id);
    if (dev.status == DeviceStatus.connected) {
      dev.status = DeviceStatus.disconnected;
      _addLog('[${dev.name}] تم قطع الاتصال يدوياً.');
    } else {
      dev.status = DeviceStatus.connected;
      dev.lastSync = DateTime.now();
      _addLog('[${dev.name}] متصل على ${dev.address}. جاهز لاستقبال عينات HL7/ASTM البيطرية.');
    }
    notifyListeners();
  }

  void simulateDeviceDataStream(String deviceId) {
    final dev = _devices.firstWhere((d) => d.id == deviceId);
    if (dev.status != DeviceStatus.connected) {
      _addLog('[ERROR] لا يمكن تشغيل المحاكاة. الجهاز ${dev.name} غير متصل.');
      notifyListeners();
      return;
    }

    final pending = _orders.firstWhere(
      (o) => o.status == SampleStatus.pendingDevice,
      orElse: () => _orders.first,
    );

    dev.lastSync = DateTime.now();
    if (dev.type == LabDeviceType.cpc) {
      _addLog('[${dev.name}] -> RECEIVE HL7 MSG for Barcode: ${pending.barcode} | Animal: ${pending.patientName}');
      _addLog('[CBC-VET-Data] WBC: 14.8 10^9/L (HIGH), RBC: 6.2 10^12/L, HGB: 13.5 g/dL, PLT: 310 10^9/L');
      pending.results = [
        TestResultParameter(code: 'WBC', nameAr: 'كريات الدم البيضاء', nameEn: 'White Blood Cells', value: 14.8, unit: '10^9/L', minRef: 4.0, maxRef: 10.0),
        TestResultParameter(code: 'RBC', nameAr: 'كريات الدم الحمراء', nameEn: 'Red Blood Cells', value: 6.2, unit: '10^12/L', minRef: 5.5, maxRef: 10.0),
        TestResultParameter(code: 'HGB', nameAr: 'الهيموجلوبين', nameEn: 'Hemoglobin', value: 13.5, unit: 'g/dL', minRef: 11.0, maxRef: 17.0),
        TestResultParameter(code: 'PLT', nameAr: 'الصفائح الدموية', nameEn: 'Platelets', value: 310.0, unit: '10^9/L', minRef: 100.0, maxRef: 400.0),
      ];
      pending.status = SampleStatus.pendingApproval;
    } else if (dev.type == LabDeviceType.chemistry) {
      _addLog('[${dev.name}] -> RECEIVE ASTM Packet for Barcode: ${pending.barcode} | Animal: ${pending.patientName}');
      _addLog('[VetScan-Chem] ALT: 72.0 U/L (HIGH), AST: 38.0 U/L, Creatinine: 1.2 mg/dL');
      pending.results = [
        TestResultParameter(code: 'ALT', nameAr: 'أنزيم الكبد ALT', nameEn: 'Alanine Aminotransferase', value: 72.0, unit: 'U/L', minRef: 10.0, maxRef: 55.0),
        TestResultParameter(code: 'AST', nameAr: 'أنزيم الكبد AST', nameEn: 'Aspartate Aminotransferase', value: 38.0, unit: 'U/L', minRef: 12.0, maxRef: 40.0),
        TestResultParameter(code: 'Urea', nameAr: 'يوريا الدم', nameEn: 'Blood Urea Nitrogen', value: 42.0, unit: 'mg/dL', minRef: 15.0, maxRef: 50.0),
        TestResultParameter(code: 'Creatinine', nameAr: 'الكرياتينين', nameEn: 'Serum Creatinine', value: 1.2, unit: 'mg/dL', minRef: 0.8, maxRef: 1.5),
      ];
      pending.status = SampleStatus.pendingApproval;
    }

    _addLog('[LIS Router] Sample ${pending.barcode} parsed successfully -> Pushed to Vet Doctor Review.');
    notifyListeners();
  }

  void approveSampleOrder(String sampleId, String pathologistName, String notes) {
    final idx = _orders.indexWhere((o) => o.id == sampleId);
    if (idx != -1) {
      _orders[idx].status = SampleStatus.approved;
      _orders[idx].approvedBy = pathologistName.isNotEmpty
          ? pathologistName
          : 'د. طارق الحكيم (استشاري التحاليل البيطرية)';
      _orders[idx].approvedAt = DateTime.now();
      _orders[idx].pathologistNotes = notes;
      _addLog('[APPROVAL] عينة ${_orders[idx].barcode} معتمدة من ${_orders[idx].approvedBy} - مربوطة بالفاتورة ${_orders[idx].invoiceId}.');
      notifyListeners();
    }
  }

  void updateParameterValue(String sampleId, String paramCode, double newValue) {
    final sample = _orders.firstWhere((o) => o.id == sampleId);
    final param = sample.results.firstWhere((p) => p.code == paramCode);
    param.value = newValue;
    notifyListeners();
  }

  void _addLog(String log) {
    final timeStr = DateTime.now().toString().substring(11, 19);
    _consoleLogs.insert(0, '[$timeStr] $log');
    if (_consoleLogs.length > 50) _consoleLogs.removeLast();
  }

  void addDevice(LabDevice dev) {
    _devices.add(dev);
    _addLog('[SYSTEM] تم إضافة جهاز جديد: ${dev.name} (${dev.address})');
    notifyListeners();
  }
}
