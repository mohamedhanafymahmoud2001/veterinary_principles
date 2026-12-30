import 'dart:async';
import 'dart:convert';
import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:flutter/material.dart';
import '../services/analyzer_protocol.dart';
import '../services/local_socket.dart';
import '../core/clinic_identity.dart';
import '../models/lab_models.dart';
import '../models/lab_models_enhanced.dart';
import '../services/app_storage_service.dart';
import 'veterinary_provider.dart';

part 'lab_analyzer.dart';

class _InvoiceMetadata {
  final String customerName;
  final String customerPhone;
  final String? referenceVetClinic;
  final String paymentStatus;
  final String? region;
  final String? sourceMode;

  const _InvoiceMetadata({
    required this.customerName,
    required this.customerPhone,
    this.referenceVetClinic,
    this.paymentStatus = 'مدفوعة',
    this.region,
    this.sourceMode,
  });
}

class LabProvider extends ChangeNotifier {
  static const String _storageKey = 'lab';
  final _connections = <String,LocalSocket>{};
  final _opening = <String>{};
  bool _disposedLab = false;
  void _signalAnalyzer() => super.notifyListeners();
  void _saveAnalyzer() => notifyListeners();

  final VeterinaryProvider? _veterinary;

  LabProvider({VeterinaryProvider? veterinary}) : _veterinary = veterinary {
    _restore();
    _refreshPayments();
    _veterinary?.addListener(_refreshPayments);
  }

  @override
  void dispose() {
    _disposedLab = true;
    for(final link in _connections.values) { unawaited(link.close()); }
    _connections.clear();
    _veterinary?.removeListener(_refreshPayments);
    super.dispose();
  }

  void _refreshPayments() {
    final veterinary = _veterinary;
    if (veterinary == null || _orders.isEmpty) return;
    final ids = _orders.map((o) => o.invoiceId).toSet();
    for (final invoice in veterinary.invoicesList) {
      final id = invoice['id']?.toString() ?? '';
      final status = invoice['paymentStatus']?.toString() ?? '';
      if (ids.contains(id) && status.isNotEmpty && status != _invoiceMetadata[id]?.paymentStatus) {
        updateInvoicePaymentStatus(id, status);
      }
    }
  }

  @override
  void notifyListeners() {
    AppStorageService.instance.scheduleSave(_storageKey, _toJson);
    super.notifyListeners();
  }
  // ==========================================
  // DEVICES
  // ==========================================

  final List<LabDevice> _devices = [
    LabDevice(
      id: 'DEV-CPC-01',
      name: 'جهاز CBC لكريات الدم البيطري (Mindray BC-5000 Vet)',
      type: LabDeviceType.cpc,
      protocol: ConnectionProtocol.hl7,
      address: 'COM3 (Serial Port)',
      baudRate: 9600,
      status: DeviceStatus.disconnected,

      supportedParameters: ['WBC', 'RBC', 'HGB', 'PLT', 'HCT', 'MCV', 'MCH'],
    ),
    LabDevice(
      id: 'DEV-CHEM-02',
      name: 'جهاز كيمياء الدم البيطري (VetScan VS2 Biochemistry)',
      type: LabDeviceType.chemistry,
      protocol: ConnectionProtocol.tcpIp,
      address: '192.168.1.105:8080',
      baudRate: 115200,
      status: DeviceStatus.disconnected,

      supportedParameters: [
        'ALT',
        'AST',
        'Urea',
        'Creatinine',
        'Glucose',
        'Total Protein',
      ],
    ),
    LabDevice(
      id: 'DEV-URINE-03',
      name: 'جهاز تحليل البول البيطري (Clinitek Status+)',
      type: LabDeviceType.urine,
      protocol: ConnectionProtocol.astm,
      address: 'COM4 (Serial Port)',
      baudRate: 19200,
      status: DeviceStatus.disconnected,

      supportedParameters: ['pH', 'Protein', 'Glucose', 'Ketones', 'Leukocytes'],
    ),
    LabDevice(
      id: 'DEV-HORM-04',
      name: 'جهاز الهرمونات البيطري (Immulite 2000 Vet)',
      type: LabDeviceType.hormone,
      protocol: ConnectionProtocol.hl7,
      address: '192.168.1.112:9100',
      baudRate: 115200,
      status: DeviceStatus.disconnected,

      supportedParameters: ['TSH', 'T4', 'CORT', 'PROG'],
    ),
    LabDevice(
      id: 'DEV-ELISA-05',
      name: 'قارئ شرائح ELISA (HumaReader HS 96-Well)',
      type: LabDeviceType.elisa,
      protocol: ConnectionProtocol.tcpIp,
      address: '192.168.1.120:4500',
      baudRate: 115200,
      status: DeviceStatus.disconnected,

      supportedParameters: ['Q-FEV', 'TOXOPLASMA', 'CHLAMY', 'FMD', 'BRUCELLA'],
    ),
    LabDevice(
      id: 'DEV-CASA-06',
      name: 'محلل السائل المنوي (AndroScope CASA Minitube)',
      type: LabDeviceType.androscope,
      protocol: ConnectionProtocol.tcpIp,
      address: '192.168.1.125:7000',
      baudRate: 115200,
      status: DeviceStatus.disconnected,

      supportedParameters: ['MOTILITY', 'PROGRESSIVE', 'CONC', 'VCL', 'VSL', 'VAP'],
    ),
    LabDevice(
      id: 'DEV-MIC-07',
      name: 'محطة التزريع البكتيري والحساسية (Microbiology C&S)',
      type: LabDeviceType.microbiology,
      protocol: ConnectionProtocol.serialCom,
      address: 'Manual / LIS Template',
      baudRate: 9600,
      status: DeviceStatus.disconnected,

      supportedParameters: ['ORGANISM', 'COLONY_COUNT', 'SENSITIVE', 'MODERATE', 'RESISTANT'],
    ),
  ];

  // ==========================================
  // QUALITY CONTROL MATERIALS & RESULTS
  // ==========================================

  final List<QCMaterial> _qcMaterials = [
    QCMaterial(
      id: 'QC-MAT-DEV-CPC-01',
      name: 'Bio-Rad Liquichek Hematology Control (Level 1)',
      lotNumber: 'LOT-HEM-2601',
      type: QCMaterialType.control,
      analyte: 'WBC',
      targetMean: 7.5,
      targetSD: 0.5,
      expiryDate: DateTime.now().add(const Duration(days: 90)),
      openedDate: DateTime.now().subtract(const Duration(days: 10)),
      manufacturer: 'Bio-Rad',
      level: 'Level 1',
    ),
    QCMaterial(
      id: 'QC-MAT-DEV-CHEM-02',
      name: 'Abaxis VetScan Chemistry Control (Level 2)',
      lotNumber: 'LOT-CHM-2602',
      type: QCMaterialType.control,
      analyte: 'ALT',
      targetMean: 45.0,
      targetSD: 3.0,
      expiryDate: DateTime.now().add(const Duration(days: 60)),
      openedDate: DateTime.now().subtract(const Duration(days: 5)),
      manufacturer: 'Zoetis',
      level: 'Level 2',
    ),
    QCMaterial(
      id: 'QC-MAT-DEV-URINE-03',
      name: 'Siemens Chek-Stix Urinalysis Control',
      lotNumber: 'LOT-URN-2603',
      type: QCMaterialType.calibrator,
      analyte: 'pH',
      targetMean: 6.5,
      targetSD: 0.3,
      expiryDate: DateTime.now().add(const Duration(days: 120)),
      openedDate: DateTime.now().subtract(const Duration(days: 3)),
      manufacturer: 'Siemens',
      level: 'Level 1',
    ),
  ];

  final Map<String, List<QCResult>> _deviceQC = {
    'DEV-CPC-01': [
      QCResult(
        id: 'QC-1001',
        qcMaterialId: 'QC-MAT-DEV-CPC-01',
        deviceId: 'DEV-CPC-01',
        runDateTime: DateTime.now().subtract(const Duration(hours: 6)),
        value: 7.4,
        techId: 'أحمد العتيبي',
        comment: 'تشغيل صباحي روتيني - ضمن المدى',
        isAccepted: true,
      ),
      QCResult(
        id: 'QC-1002',
        qcMaterialId: 'QC-MAT-DEV-CPC-01',
        deviceId: 'DEV-CPC-01',
        runDateTime: DateTime.now().subtract(const Duration(hours: 2)),
        value: 8.6,
        techId: 'أحمد العتيبي',
        violatedRules: [QCRule.rule1_2s],
        comment: 'تحذير 1:2s - تمت المراقبة',
        isAccepted: true,
      ),
    ],
    'DEV-CHEM-02': [
      QCResult(
        id: 'QC-1003',
        qcMaterialId: 'QC-MAT-DEV-CHEM-02',
        deviceId: 'DEV-CHEM-02',
        runDateTime: DateTime.now().subtract(const Duration(hours: 4)),
        value: 46.2,
        techId: 'سارة الغامدي',
        comment: 'معايرة قبل تشغيل عينات الكبد',
        isAccepted: true,
      ),
    ],
  };

  // ==========================================
  // LIVE CONSOLE LOGS FROM DEVICES GATEWAY
  // ==========================================

  final List<String> _consoleLogs = [
    '[تجريبي] [10:45:03] [VetScan-Chem] Sample SMP-2026-902 Biochem complete. Pushed to Vet LIS.',
    '[تجريبي] [10:45:02] [VetScan-Chem] ASTM R|2|^^^Creatinine|1.8|mg/dL|0.8-1.5|H',
    '[تجريبي] [10:45:02] [VetScan-Chem] ASTM R|1|^^^ALT|65|U/L|10-55|H - [EQUINE REF RANGE]',
    '[تجريبي] [10:45:00] [VetScan-Chem] Received ASTM: H|^&|||VetScan_VS2||||||P|1|Species:Equine',
    '[تجريبي] [10:45:00] [VetScan-Chem] TCP connection established with 192.168.1.105:8080',
    '[تجريبي] [10:40:17] [CBC-VET-01] Raw data parsed -> Sent to Vet Doctor Verification Queue.',
    '[تجريبي] [10:40:16] [CBC-VET-01] OBX|4|NM|PLT||340|10^9/L|100-400|N|||F',
    '[تجريبي] [10:40:16] [CBC-VET-01] OBX|3|NM|HGB||14.2|g/dL|11.0-17.0|N|||F',
    '[تجريبي] [10:40:16] [CBC-VET-01] OBX|2|NM|RBC||6.8|10^12/L|5.5-10.0|N|||F',
    '[تجريبي] [10:40:16] [CBC-VET-01] OBX|1|NM|WBC||12.5|10^9/L|4.0-10.0|H|||F',
    '[تجريبي] [10:40:15] [CBC-VET-01] PID|||SMP-2026-901||أبوفروة (حصان عربي)||M|Species:Equine',
    '[تجريبي] [10:40:15] [CBC-VET-01] MSH|^~\\&|CBC_BC5000|VET_LAB|ERP|20260818104015||ORU^R01|MSG0001|P|2.3.1',
    '[تجريبي] [10:40:12] [LIS-Bridge] Listening on serial COM3 (Baud: 9600)... Connected.',
  ];

  // ==========================================
  // SAMPLE ORDERS & INVOICE METADATA
  // ==========================================

  final Map<String, _InvoiceMetadata> _invoiceMetadata = {
    'INV-2026-2608169': const _InvoiceMetadata(
      customerName: 'فالح المطيري',
      customerPhone: '+966555194060',
      referenceVetClinic: 'استقبال مختبر المبادئ البيطري',
      paymentStatus: 'مدفوعة',
      region: 'حفر الباطن - الصمان',
      sourceMode: 'استقبال مختبر',
    ),
    'INV-2026-26031139': const _InvoiceMetadata(
      customerName: 'فهد العتيبي',
      customerPhone: '+9660533591353',
      referenceVetClinic: 'طلب أطباء - العيادة البيطرية',
      paymentStatus: 'مدفوعة',
      region: 'حفر الباطن',
      sourceMode: 'طلب أطباء',
    ),
    'INV-2026-2609106': const _InvoiceMetadata(
      customerName: 'ممدوح المطيري',
      customerPhone: '+966508877661',
      referenceVetClinic: 'استقبال مختبر المبادئ البيطري',
      paymentStatus: 'مدفوعة',
      region: 'القيصومة',
      sourceMode: 'استقبال مختبر',
    ),
    'INV-2026-26031413': const _InvoiceMetadata(
      customerName: 'رطان أبو محمد',
      customerPhone: '+966502468825',
      referenceVetClinic: 'طلب مزودي خدمة خارجيين - عيادة المراعي',
      paymentStatus: 'مدفوعة',
      region: 'حفر الباطن - حي الصناعية',
      sourceMode: 'طلب مزودي خدمة خارجيين',
    ),
    'INV-2026-20260409': const _InvoiceMetadata(
      customerName: 'محمد عيدان',
      customerPhone: '+966554433221',
      referenceVetClinic: 'استقبال مختبر المبادئ البيطري',
      paymentStatus: 'مدفوعة',
      region: 'حفر الباطن',
      sourceMode: 'استقبال مختبر',
    ),
    'INV-2026-0885': const _InvoiceMetadata(
      customerName: 'مريم خالد العتيبي',
      customerPhone: '0543322110',
      referenceVetClinic: 'عيادة المبادئ البيطرية - حفر الباطن',
      paymentStatus: 'قيد الدفع',
      region: 'حفر الباطن',
      sourceMode: 'طلب أطباء',
    ),
    'INV-2026-0886': const _InvoiceMetadata(
      customerName: 'سعود بن فيصل القحطاني',
      customerPhone: '0551122334',
      referenceVetClinic: 'عيادة المبادئ البيطرية - الرياض',
      paymentStatus: 'مدفوعة',
      region: 'الرياض',
      sourceMode: 'طلب أطباء',
    ),
    'INV-2026-0887': const _InvoiceMetadata(
      customerName: 'مزرعة النخبة للإبل',
      customerPhone: '0509988776',
      referenceVetClinic: 'استقبال مختبر المبادئ البيطري',
      paymentStatus: 'مدفوعة',
      region: 'الصمان',
      sourceMode: 'استقبال مختبر',
    ),
  };

  final List<LabSampleOrder> _orders = [
    // 1. فالح المطيري - تقرير الفحص الشامل للإبل (صورة الدم + كيمياء الدم بالأعضاء + طفيليات الدم)
    LabSampleOrder(
      id: 'LAB-2608169',
      barcode: '2608169',
      invoiceId: 'INV-2026-2608169',
      patientName: 'ناقه',
      speciesOrType: 'الابل - ناقه',
      doctorName: 'د. طارق الحكيم',
      testCategory: 'تقرير الفحص الشامل (General Analysis Report)',
      deviceName: 'Mindray BC-5000 Vet + VetScan VS2',
      orderDate: DateTime(2026, 8, 16, 16, 43),
      status: SampleStatus.approved,
      reportTemplateType: 'general',
      results: [
        // Hematology - صورة الدم
        TestResultParameter(code: 'RBC', nameAr: 'كرات الدم الحمراء', nameEn: 'RBC', value: 8.8, unit: '10³/µl', minRef: 7.0, maxRef: 11.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'HGB', nameAr: 'الهيموجلوبين', nameEn: 'HGB', value: 11.6, unit: 'g/dL', minRef: 11.0, maxRef: 16.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'HCT', nameAr: 'الدم', nameEn: 'HCT', value: 26.6, unit: '%', minRef: 25.0, maxRef: 33.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'MCV', nameAr: 'حجم كريات الدم الحمراء', nameEn: 'MCV', value: 30.0, unit: 'FL', minRef: 26.0, maxRef: 35.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'MCH', nameAr: 'متوسط كتلة الهيموجلوبين', nameEn: 'MCH', value: 13.3, unit: 'Pg', minRef: 12.0, maxRef: 17.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'MCHC', nameAr: 'تركيز الهيموجلوبين', nameEn: 'MCHC', value: 43.6, unit: 'g/dL', minRef: 40.0, maxRef: 50.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'WBC', nameAr: 'المناعة', nameEn: 'WBC', value: 13.4, unit: '10³/µl', minRef: 8.0, maxRef: 16.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'LYM%', nameAr: 'خلايا لمفاوية', nameEn: 'LYM%', value: 26.2, unit: '%', minRef: 30.0, maxRef: 45.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'MON%', nameAr: 'خلايا أحادية', nameEn: 'MON%', value: 4.0, unit: '%', minRef: 2.0, maxRef: 8.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'NEU%', nameAr: 'خلايا متعادلة', nameEn: 'NEU%', value: 66.2, unit: '%', minRef: 30.0, maxRef: 70.0, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'EOS%', nameAr: 'خلايا حامضية', nameEn: 'EOS%', value: 3.6, unit: '%', minRef: 0.50, maxRef: 10.00, groupName: 'Hematology - صورة الدم'),
        TestResultParameter(code: 'PLT', nameAr: 'صفائح الدم', nameEn: 'PLT', value: 550.0, unit: '10³/µl', minRef: 150.0, maxRef: 500.0, groupName: 'Hematology - صورة الدم'),

        // BioChemistry - Liver - الكبد
        TestResultParameter(code: 'ALT', nameAr: 'الكبد 2', nameEn: 'ALT (GPT)', value: 10.6, unit: 'IU/L', minRef: 6.0, maxRef: 25.0, groupName: 'Liver - الكبد'),
        TestResultParameter(code: 'AST', nameAr: 'الكبد 1', nameEn: 'AST (GOT)', value: 107.0, unit: 'IU/L', minRef: 30.0, maxRef: 135.0, groupName: 'Liver - الكبد'),
        TestResultParameter(code: 'ALP', nameAr: 'انزيم متعدد 2', nameEn: 'ALP', value: 257.6, unit: 'IU/L', minRef: 32.0, maxRef: 110.0, groupName: 'Liver - الكبد'),
        TestResultParameter(code: 'GGT', nameAr: 'الكبد 3', nameEn: 'GGT', value: 298.5, unit: 'IU/L', minRef: 10.0, maxRef: 50.0, groupName: 'Liver - الكبد'),
        TestResultParameter(code: 'T.PROTEINS', nameAr: 'البروتين الكلي', nameEn: 'T.PROTEINS', value: 7.7, unit: 'g/dL', minRef: 6.3, maxRef: 8.3, groupName: 'Liver - الكبد'),
        TestResultParameter(code: 'ALBUMIN', nameAr: 'الألبومين', nameEn: 'ALBUMIN', value: 4.2, unit: 'g/dL', minRef: 2.5, maxRef: 4.5, groupName: 'Liver - الكبد'),

        // BioChemistry - Kidney - الكلى
        TestResultParameter(code: 'CREATININ', nameAr: 'كرياتينين', nameEn: 'CREATININ', value: 2.3, unit: 'mg/dL', minRef: 0.5, maxRef: 2.5, groupName: 'Kidney - الكلى'),
        TestResultParameter(code: 'UREA', nameAr: 'اليوريا', nameEn: 'UREA', value: 8.4, unit: 'mg/dL', minRef: 7.0, maxRef: 28.0, groupName: 'Kidney - الكلى'),

        // BioChemistry - Muscles - العضلات
        TestResultParameter(code: 'CK', nameAr: 'إنزيم القلب', nameEn: 'CK', value: 105.8, unit: 'IU/L', minRef: 40.0, maxRef: 120.0, groupName: 'Muscles - العضلات'),
        TestResultParameter(code: 'LDH', nameAr: 'إنزيم العضلات', nameEn: 'LDH', value: 429.8, unit: 'IU/L', minRef: 250.0, maxRef: 450.0, groupName: 'Muscles - العضلات'),

        // BioChemistry - Electrolytes - الأملاح
        TestResultParameter(code: 'IRON', nameAr: 'الحديد', nameEn: 'IRON', value: 77.0, unit: 'µg/dL', minRef: 70.0, maxRef: 150.0, groupName: 'Electrolytes - الأملاح'),
        TestResultParameter(code: 'PHOSPHORUS', nameAr: 'الفوسفور', nameEn: 'PHOSPHORUS', value: 5.7, unit: 'mg/dL', minRef: 3.8, maxRef: 6.8, groupName: 'Electrolytes - الأملاح'),
        TestResultParameter(code: 'CALCIUM', nameAr: 'كالسيوم', nameEn: 'CALCIUM', value: 10.4, unit: 'mg/dL', minRef: 8.5, maxRef: 12.5, groupName: 'Electrolytes - الأملاح'),

        // BioChemistry - Pancreas - البنكرياس
        TestResultParameter(code: 'GLUCOSE', nameAr: 'الجلوكوز', nameEn: 'GLUCOSE', value: 136.0, unit: 'mg/dL', minRef: 60.0, maxRef: 140.0, groupName: 'Pancreas - البنكرياس'),

        // Blood Parasites - طفيليات دم
        TestResultParameter(code: 'ANAPLASMA', nameAr: 'أنا بلازما', nameEn: 'Anaplasma', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Blood Parasites - طفيليات دم', textResult: '( - VE )', statusLabel: 'سليم'),
        TestResultParameter(code: 'THEILERIA', nameAr: 'ثاليريا', nameEn: 'Theileria', value: 1, unit: '', minRef: 0, maxRef: 0, groupName: 'Blood Parasites - طفيليات دم', textResult: '( + VE )', statusLabel: 'مصابة'),
        TestResultParameter(code: 'TRYPANOSOMA', nameAr: 'تريبانوزوما', nameEn: 'Trypanosoma', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Blood Parasites - طفيليات دم', textResult: '( - VE )', statusLabel: 'سليم'),
        TestResultParameter(code: 'BABESIA', nameAr: 'بابيزيا', nameEn: 'Babesia', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Blood Parasites - طفيليات دم', textResult: '( - VE )', statusLabel: 'سليم'),
        TestResultParameter(code: 'PIROPLASMA', nameAr: 'بايرو بلازما', nameEn: 'Piroplasma', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Blood Parasites - طفيليات دم', textResult: '( - VE )', statusLabel: 'سليم'),
      ],
      pathologistNotes: 'وجود إصابة بطفيلي الثاليريا (Theileria +VE) مع ارتفاع إنزيمات الكبد ALP وGGT وصفائح الدم PLT؛ يوصى ببروتوكول علاج الثاليريا ودعم وظائف الكبد.',
      approvedBy: 'د. طارق الحكيم (Lab Director)',
      approvedAt: DateTime(2026, 8, 16, 17, 15),
      testPrice: 450.0,
      patientInfo: const VetPatientInfo(
        animalName: 'ناقه',
        species: 'الابل',
        breed: 'مغاتير',
        age: '6 سنوات',
        gender: 'أنثى',
        weight: '480 كغ',
        region: 'حفر الباطن - الصمان',
      ),
    ),

    // 2. فهد العتيبي - تقرير التزريع البكتيري للبعير
    LabSampleOrder(
      id: 'LAB-26031139',
      barcode: '26031139',
      invoiceId: 'INV-2026-26031139',
      patientName: 'بعير',
      speciesOrType: 'الابل - بعير',
      doctorName: 'د. خالد العمري',
      testCategory: 'تقرير التزريع البكتيري (Bacterial Culture & Sensitivity)',
      deviceName: 'محطة التزريع البكتيري والحساسية (Microbiology C&S)',
      orderDate: DateTime(2026, 3, 11, 23, 29),
      status: SampleStatus.approved,
      reportTemplateType: 'culture',
      structuredData: {
        'sample': 'swab',
        'organism': 'Gram Negative bacilli',
        'organismA': 'Gram Negative bacilli',
        'resultType': 'Aerobic',
        'colonyCount': 'More than 10,000 Bacterial/mL',
        'sensitive': [
          'Amoxicillin',
          'Gentamycin',
          'Sulphonamides',
          'Trimethoprim and Sulfamethoxazole',
          'Norfloxacin',
          'Ciprofloxacin',
        ],
        'moderate': ['Tetracycline', 'Vancomycin'],
        'resistant': ['Ampicillin', 'Penicillin'],
      },
      results: [
        TestResultParameter(code: 'ORG', nameAr: 'الميكروب المعزول', nameEn: 'Organism A', value: 1, unit: '', minRef: 0, maxRef: 0, groupName: 'Microbiology', textResult: 'Gram Negative bacilli', statusLabel: 'معزول'),
        TestResultParameter(code: 'SENS', nameAr: 'المضادات الحساسة', nameEn: 'Sensitive', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Sensitivity', textResult: 'Amoxicillin, Gentamycin, Sulphonamides, TMP-SMX, Norfloxacin, Ciprofloxacin', statusLabel: 'حساس'),
        TestResultParameter(code: 'MOD', nameAr: 'المضادات متوسطة الحساسية', nameEn: 'Moderate', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Sensitivity', textResult: 'Tetracycline, Vancomycin', statusLabel: 'متوسط'),
        TestResultParameter(code: 'RES', nameAr: 'المضادات المقاومة', nameEn: 'Resistant', value: 1, unit: '', minRef: 0, maxRef: 0, groupName: 'Sensitivity', textResult: 'Ampicillin, Penicillin', statusLabel: 'مقاوم'),
      ],
      pathologistNotes: 'يوصى باستخدام Amoxicillin أو Gentamycin أو Ciprofloxacin حسب حساسية العزلة البكتيرية وتجنب البنسلين والأمبيسلين.',
      approvedBy: 'د. طارق الحكيم (Lab Director)',
      approvedAt: DateTime(2026, 3, 12, 0, 15),
      testPrice: 200.0,
      patientInfo: const VetPatientInfo(
        animalName: 'بعير',
        species: 'الابل',
        breed: 'عربي',
        age: '5 سنوات',
        gender: 'ذكر',
        weight: '540 كغ',
        region: 'حفر الباطن',
      ),
    ),

    // 3. ممدوح - تقرير فحص البول الشامل
    LabSampleOrder(
      id: 'LAB-2609106',
      barcode: '2609106',
      invoiceId: 'INV-2026-2609106',
      patientName: 'ابل',
      speciesOrType: 'الابل',
      doctorName: 'د. سارة محمود',
      testCategory: 'تقرير فحص البول (Urine Examination)',
      deviceName: 'Clinitek Status+',
      orderDate: DateTime(2026, 9, 10, 13, 19),
      status: SampleStatus.approved,
      reportTemplateType: 'urine',
      results: [
        // PHYSICAL EXAMINATION
        TestResultParameter(code: 'COLOR', nameAr: 'اللون', nameEn: 'Color', value: 1, unit: '', minRef: 0, maxRef: 0, groupName: 'PHYSICAL EXAMINATION', textResult: 'Yellow', notes: 'Straw Yellow', statusLabel: 'مصابة'),
        TestResultParameter(code: 'APP', nameAr: 'الشفافية', nameEn: 'Appearance', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'PHYSICAL EXAMINATION', textResult: 'Clear', notes: 'Clear', statusLabel: 'سليمة'),
        TestResultParameter(code: 'TURB', nameAr: 'العكارة', nameEn: 'Turbidity', value: 1, unit: '', minRef: 0, maxRef: 0, groupName: 'PHYSICAL EXAMINATION', textResult: 'Lightly Turbid', notes: 'Clear', statusLabel: 'مصابة'),
        // CHEMICAL EXAMINATION
        TestResultParameter(code: 'PH', nameAr: 'الحموضة', nameEn: 'pH', value: 6.0, unit: '', minRef: 6.0, maxRef: 7.4, groupName: 'CHEMICAL EXAMINATION', textResult: 'Acidic / pH 6.0', notes: '6.0 - 7.4', statusLabel: 'سليمة'),
        TestResultParameter(code: 'URO', nameAr: 'اليوروبيلينوجين', nameEn: 'Urobilinogen', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'CHEMICAL EXAMINATION', textResult: 'Normal', notes: 'Normal', statusLabel: 'سليمة'),
        TestResultParameter(code: 'LEU', nameAr: 'خلايا الدم البيضاء', nameEn: 'Leucocytes', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'CHEMICAL EXAMINATION', textResult: 'Absent', notes: 'Absent', statusLabel: 'سليمة'),
        TestResultParameter(code: 'NIT', nameAr: 'النتريت', nameEn: 'Nitrite', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'CHEMICAL EXAMINATION', textResult: 'Absent', notes: 'Absent', statusLabel: 'سليمة'),
        TestResultParameter(code: 'SG', nameAr: 'الكثافة النوعية', nameEn: 'Specific Gravity', value: 1.025, unit: '', minRef: 1.015, maxRef: 1.030, groupName: 'CHEMICAL EXAMINATION', textResult: '1.025', notes: '1.015 - 1.030', statusLabel: 'سليمة'),
        TestResultParameter(code: 'PRO', nameAr: 'البروتين', nameEn: 'Protein', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'CHEMICAL EXAMINATION', textResult: 'Negative', notes: 'Negative', statusLabel: 'سليمة'),
        TestResultParameter(code: 'GLU', nameAr: 'السكر', nameEn: 'Glucose', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'CHEMICAL EXAMINATION', textResult: 'Normal', notes: 'Normal', statusLabel: 'سليمة'),
        TestResultParameter(code: 'KET', nameAr: 'الكيتون', nameEn: 'Ketone', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'CHEMICAL EXAMINATION', textResult: 'Absent', notes: 'Absent', statusLabel: 'سليمة'),
        // MICROSCOPIC EXAMINATION
        TestResultParameter(code: 'PUS', nameAr: 'خلايا صديد', nameEn: 'Pus Cells', value: 17, unit: '/HPF', minRef: 0, maxRef: 1, groupName: 'MICROSCOPIC EXAMINATION', textResult: '15 - 20', notes: '0 - 1 / HPF', statusLabel: 'مصابة'),
        TestResultParameter(code: 'HB', nameAr: 'الهيموجلوبين', nameEn: 'Hemoglobin', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'MICROSCOPIC EXAMINATION', textResult: 'Normal', notes: 'Normal', statusLabel: 'سليمة'),
        TestResultParameter(code: 'RBC_U', nameAr: 'خلايا دموية', nameEn: 'R.B.Cs', value: 1, unit: '/HPF', minRef: 0, maxRef: 3, groupName: 'MICROSCOPIC EXAMINATION', textResult: '0 - 2', notes: '0 - 3 / HPF', statusLabel: 'سليمة'),
        TestResultParameter(code: 'BAC', nameAr: 'بكتيريا', nameEn: 'Bacteria', value: 1, unit: '', minRef: 0, maxRef: 0, groupName: 'MICROSCOPIC EXAMINATION', textResult: '++ (Few)', notes: 'Absent', statusLabel: 'مصابة'),
        TestResultParameter(code: 'CRY', nameAr: 'أملاح', nameEn: 'Crystal', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'MICROSCOPIC EXAMINATION', textResult: 'Absent', notes: 'Absent', statusLabel: 'سليمة'),
        TestResultParameter(code: 'CAS', nameAr: 'أسطوانات', nameEn: 'Casts', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'MICROSCOPIC EXAMINATION', textResult: 'Absent', notes: 'Absent', statusLabel: 'سليمة'),
        TestResultParameter(code: 'EPI', nameAr: 'خلايا طلائية', nameEn: 'Epithelial Cells', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'MICROSCOPIC EXAMINATION', textResult: 'Absent', notes: 'Absent', statusLabel: 'سليمة'),
        TestResultParameter(code: 'OVA', nameAr: 'بيض', nameEn: 'Ova', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'MICROSCOPIC EXAMINATION', textResult: 'Absent', notes: 'Absent', statusLabel: 'سليمة'),
      ],
      pathologistNotes: 'ارتفاع خلايا الصديد (15-20/HPF) ووجود بكتيريا (++ Few) وعكارة خفيفة؛ يشير إلى التهاب مسالك بولية، ينصح بعمل تزريع بكتيري للبول.',
      approvedBy: 'د. طارق الحكيم (Lab Director)',
      approvedAt: DateTime(2026, 9, 10, 14, 0),
      testPrice: 100.0,
      patientInfo: const VetPatientInfo(
        animalName: 'ابل',
        species: 'الابل',
        breed: 'مجاهيم',
        age: '4 سنوات',
        gender: 'أنثى',
        weight: '430 كغ',
        region: 'القيصومة',
      ),
    ),

    // 4. رطان أبو محمد - فحص المالطية + فحص السائل المنوي + التزريع البكتيري (متعدد الصفحات في فاتورة واحدة)
    LabSampleOrder(
      id: 'LAB-26031413-A',
      barcode: '26031413',
      invoiceId: 'INV-2026-26031413',
      patientName: 'فحل',
      speciesOrType: 'الاغنام والماعز - فحل',
      doctorName: 'د. خالد العمري',
      testCategory: 'تقرير فحص المالطية (Brucella Test Report)',
      deviceName: 'HumaReader HS (ELISA 96-Well)',
      orderDate: DateTime(2026, 3, 14, 23, 52),
      status: SampleStatus.approved,
      reportTemplateType: 'brucella_elisa',
      structuredData: {
        'testItem': 'Brucella Test Report - فحص المالطية',
        'assayTitle': 'Brucella Test Report - فحص المالطية',
        'samples': [
          {'sampleNo': '1', 'result': 'سليم', 'animalId': '26031413', 'incidenceRate': 'Negative (<35% S/P)'},
        ],
      },
      results: [
        TestResultParameter(code: 'BRU-1', nameAr: 'فحص الحمى المالطية (Sample 1)', nameEn: 'Brucella Test', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Brucella Test Report', textResult: 'سليم', statusLabel: 'سليم'),
      ],
      pathologistNotes: 'العينة سلبية للحمى المالطية (Brucella Negative).',
      approvedBy: 'د. طارق الحكيم (Lab Director)',
      approvedAt: DateTime(2026, 3, 15, 0, 10),
      testPrice: 80.0,
      patientInfo: const VetPatientInfo(
        animalName: 'فحل',
        species: 'الاغنام والماعز',
        breed: 'نعيمي',
        age: '3 سنوات',
        gender: 'ذكر',
        weight: '75 كغ',
        region: 'حفر الباطن - حي الصناعية',
      ),
    ),
    LabSampleOrder(
      id: 'LAB-26031413-B',
      barcode: '26031413',
      invoiceId: 'INV-2026-26031413',
      patientName: 'فحل',
      speciesOrType: 'الاغنام والماعز - فحل',
      doctorName: 'د. خالد العمري',
      testCategory: 'تقرير فحص السائل المنوي (Semen Analysis)',
      deviceName: 'AndroScope CASA (Minitube)',
      orderDate: DateTime(2026, 3, 14, 23, 52),
      status: SampleStatus.approved,
      reportTemplateType: 'semen',
      results: [
        TestResultParameter(code: 'REACT', nameAr: 'وقت التفاعل', nameEn: 'Reaction Time', value: 2, unit: 'minutes', minRef: 0, maxRef: 5, groupName: 'Breeding soundness examination - تحليل السلامة التناسلية', textResult: '2 minutes'),
        TestResultParameter(code: 'LIBIDO', nameAr: 'مؤشر الرغبة', nameEn: 'Libido Index', value: 6, unit: '', minRef: 4, maxRef: 10, groupName: 'Breeding soundness examination - تحليل السلامة التناسلية', textResult: '6 Moderate libido'),
        TestResultParameter(code: 'EXH', nameAr: 'الانهاك', nameEn: 'Exhaustion', value: 2, unit: '', minRef: 0, maxRef: 0, groupName: 'Breeding soundness examination - تحليل السلامة التناسلية', textResult: 'TWO TIME'),

        TestResultParameter(code: 'SCROT', nameAr: 'فحص كيس الصفن', nameEn: 'Examination of Scrotum', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Genital System examination - فحص الأعضاء التناسلية', textResult: 'Normal'),
        TestResultParameter(code: 'TESTES', nameAr: 'فحص الخصى', nameEn: 'Examination of testes', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Genital System examination - فحص الأعضاء التناسلية', textResult: 'Normal'),
        TestResultParameter(code: 'EPID', nameAr: 'فحص البربخ', nameEn: 'Examination of epididymis', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Genital System examination - فحص الأعضاء التناسلية', textResult: 'Normal'),
        TestResultParameter(code: 'PREP', nameAr: 'فحص القلفة', nameEn: 'Examination of prepuce', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Genital System examination - فحص الأعضاء التناسلية', textResult: 'Apparently normal'),

        TestResultParameter(code: 'VOL', nameAr: 'الحجم', nameEn: 'Volume', value: 0.5, unit: 'ml', minRef: 0.5, maxRef: 2.0, groupName: 'Semen macroscopically analysis - الفحص العياني', textResult: '0.5ml'),
        TestResultParameter(code: 'SCOL', nameAr: 'اللون', nameEn: 'Color', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Semen macroscopically analysis - الفحص العياني', textResult: 'White creamy'),
        TestResultParameter(code: 'VISC', nameAr: 'اللزوجة', nameEn: 'Viscosity', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Semen macroscopically analysis - الفحص العياني', textResult: 'Low'),
        TestResultParameter(code: 'FM', nameAr: 'المواد الغريبة', nameEn: 'Foreign material', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Semen macroscopically analysis - الفحص العياني', textResult: 'Absent'),
        TestResultParameter(code: 'SPH', nameAr: 'الحموضة', nameEn: 'PH', value: 7.3, unit: '', minRef: 6.5, maxRef: 7.5, groupName: 'Semen macroscopically analysis - الفحص العياني', textResult: '7.3'),

        TestResultParameter(code: 'MOT', nameAr: 'نسبة الحركة', nameEn: 'Motility', value: 60.25, unit: '%', minRef: 60.0, maxRef: 100.0, groupName: 'Semen microscopically analysis - الفحص الميكروسكوبي', textResult: '60.25%'),
        TestResultParameter(code: 'LIV', nameAr: 'نسبة الحيوية', nameEn: 'Livability', value: 49.35, unit: '%', minRef: 60.0, maxRef: 100.0, groupName: 'Semen microscopically analysis - الفحص الميكروسكوبي', textResult: '49.35%'),
        TestResultParameter(code: 'ABN', nameAr: 'نسبة التشوهات', nameEn: 'Abnormality', value: 39.75, unit: '%', minRef: 0.0, maxRef: 20.0, groupName: 'Semen microscopically analysis - الفحص الميكروسكوبي', textResult: '39.75%', statusLabel: 'مصابة'),
        TestResultParameter(code: 'CONC', nameAr: 'التركيز', nameEn: 'Concentrations', value: 56.52, unit: 'x10^6/ml', minRef: 50.0, maxRef: 300.0, groupName: 'Semen microscopically analysis - الفحص الميكروسكوبي', textResult: '56.52x10^6/ml'),
        TestResultParameter(code: 'SPUS', nameAr: 'الخلايا القيحية', nameEn: 'Pus cells', value: 0, unit: '', minRef: 0, maxRef: 0, groupName: 'Semen microscopically analysis - الفحص الميكروسكوبي', textResult: 'absent'),
      ],
      pathologistNotes: 'الخصوبة متوسطة مع ملاحظة ارتفاع نسبة التشوهات (39.75%)؛ ينصح بمتابعة الفحص بعد 30 يوماً مع الفيتامينات الداعمة.',
      approvedBy: 'د. طارق الحكيم (Lab Director)',
      approvedAt: DateTime(2026, 3, 15, 0, 10),
      testPrice: 250.0,
      patientInfo: const VetPatientInfo(
        animalName: 'فحل',
        species: 'الاغنام والماعز',
        breed: 'نعيمي',
        age: '3 سنوات',
        gender: 'ذكر',
        weight: '75 كغ',
        region: 'حفر الباطن - حي الصناعية',
      ),
    ),
    LabSampleOrder(
      id: 'LAB-26031413-C',
      barcode: '26031413',
      invoiceId: 'INV-2026-26031413',
      patientName: 'فحل',
      speciesOrType: 'الاغنام والماعز - فحل',
      doctorName: 'د. خالد العمري',
      testCategory: 'تقرير التزريع البكتيري (Bacterial Culture & Sensitivity)',
      deviceName: 'محطة التزريع البكتيري والحساسية (Microbiology C&S)',
      orderDate: DateTime(2026, 3, 14, 23, 52),
      status: SampleStatus.approved,
      reportTemplateType: 'culture',
      structuredData: {
        'sample': 'swab',
        'organism': 'Gram Negative bacilli',
        'organismA': 'Gram Negative bacilli',
        'resultType': 'Aerobic',
        'colonyCount': 'More than 10,000 Bacterial/mL',
        'sensitive': ['Trimethoprim and Sulfamethoxazole', 'Amoxicillin', 'Gentamycin', 'Norfloxacin'],
        'moderate': ['Vancomycin', 'Tetracycline'],
        'resistant': ['Penicillin', 'Ampicillin', 'Azithromycin'],
      },
      results: [
        TestResultParameter(code: 'ORG', nameAr: 'الميكروب المعزول', nameEn: 'Organism A', value: 1, unit: '', minRef: 0, maxRef: 0, groupName: 'Microbiology', textResult: 'Gram Negative bacilli', statusLabel: 'معزول'),
      ],
      pathologistNotes: 'تم عزل بكتيريا سالبة الجرام هوائية؛ العلاج الأنسب TMP-SMX أو Amoxicillin.',
      approvedBy: 'د. طارق الحكيم (Lab Director)',
      approvedAt: DateTime(2026, 3, 15, 0, 10),
      testPrice: 180.0,
      patientInfo: const VetPatientInfo(
        animalName: 'فحل',
        species: 'الاغنام والماعز',
        breed: 'نعيمي',
        age: '3 سنوات',
        gender: 'ذكر',
        weight: '75 كغ',
        region: 'حفر الباطن - حي الصناعية',
      ),
    ),

    // 5. محمد عيدان - ELISA + AndroScope CASA
    LabSampleOrder(
      id: 'LAB-20260409',
      barcode: '124',
      invoiceId: 'INV-2026-20260409',
      patientName: 'فحل أغنام #124',
      speciesOrType: 'Small ruminants - الأغنام والماعز',
      doctorName: 'د. محمد حسن',
      testCategory: 'تحليل ELISA المناعي + AndroScope CASA',
      deviceName: 'HumaReader HS + AndroScope CASA',
      orderDate: DateTime(2026, 9, 20, 17, 27),
      status: SampleStatus.approved,
      reportTemplateType: 'brucella_elisa',
      structuredData: {
        'testItem': 'ELISA Panel (Q FEV / TOXOPLASMA / CHLAMY) & CASA',
        'assayTitle': 'ELISA Panel (Q FEV / TOXOPLASMA / CHLAMY) & CASA',
        'plateNo': '162 / 164',
        'wavelength': '450 / 630 nm',
        'cutOff': '0.350',
        'samples': [
          {'sampleNo': '1 (Q-FEV)', 'result': 'سليم', 'animalId': '124-A', 'incidenceRate': 'OD: 0.1619 | S/CO: 0.4626 (Negative)'},
          {'sampleNo': '2 (TOXOPLASMA)', 'result': 'مصابة', 'animalId': '124-B', 'incidenceRate': 'OD: 0.9571 | S/CO: 3.1903 (Positive)'},
          {'sampleNo': '3 (CHLAMY)', 'result': 'سليم', 'animalId': '124-C', 'incidenceRate': 'OD: 0.0847 | S/CO: 0.2420 (Negative)'},
        ],
      },
      results: [
        TestResultParameter(code: 'QFEV', nameAr: 'حمى كيو (Q-Fever ELISA)', nameEn: 'Q FEV (450nm)', value: 0.1619, unit: 'OD', minRef: 0.0, maxRef: 0.350, groupName: 'ELISA Serology', textResult: 'Negative (OD 0.1619)', statusLabel: 'سليم'),
        TestResultParameter(code: 'TOXO', nameAr: 'التوكسوبلازما (Toxoplasma ELISA)', nameEn: 'TOXOPLASMA (450nm)', value: 0.9571, unit: 'OD', minRef: 0.0, maxRef: 0.300, groupName: 'ELISA Serology', textResult: 'Positive (OD 0.9571)', statusLabel: 'مصابة'),
        TestResultParameter(code: 'CHLAMY', nameAr: 'الكلاميديا (Chlamydia ELISA)', nameEn: 'Chlamy (450nm)', value: 0.0847, unit: 'OD', minRef: 0.0, maxRef: 0.350, groupName: 'ELISA Serology', textResult: 'Negative (OD 0.0847)', statusLabel: 'سليم'),
        TestResultParameter(code: 'CASA_CONC', nameAr: 'تركيز السائل المنوي (AndroScope)', nameEn: 'Concentration', value: 11.62, unit: '10⁶/ml', minRef: 5.0, maxRef: 100.0, groupName: 'AndroScope CASA'),
        TestResultParameter(code: 'CASA_MOT', nameAr: 'الحركة الكلية (Total Motility)', nameEn: 'Total motility', value: 5.40, unit: '%', minRef: 50.0, maxRef: 100.0, groupName: 'AndroScope CASA'),
        TestResultParameter(code: 'CASA_PROG', nameAr: 'الحركة التقدمية (Progressive)', nameEn: 'Progressive motility', value: 2.51, unit: '%', minRef: 30.0, maxRef: 100.0, groupName: 'AndroScope CASA'),
      ],
      pathologistNotes: 'إيجابية للتوكسوبلازما (TOXOPLASMA Positive OD=0.9571) وانخفاض حاد في حركة السائل المنوي عبر AndroScope (Total Motility 5.40%).',
      approvedBy: 'د. طارق الحكيم (Lab Director)',
      approvedAt: DateTime(2026, 9, 20, 18, 0),
      testPrice: 380.0,
      patientInfo: const VetPatientInfo(
        animalName: 'فحل أغنام #124',
        species: 'الاغنام والماعز',
        breed: 'Small ruminants',
        age: '2 سنوات',
        gender: 'ذكر',
        weight: '62 كغ',
        region: 'حفر الباطن',
      ),
    ),

    // عينة معلقة جاهزة للتجربة الحية من الأجهزة
    LabSampleOrder(
      id: 'LAB-104',
      barcode: 'SMP-2026-904',
      invoiceId: 'INV-2026-0885',
      patientName: 'لوسي',
      speciesOrType: 'قطط - شيرازي',
      doctorName: 'د. محمد حسن',
      testCategory: 'كيمياء الدم الكلوية والكبدية',
      deviceName: 'VetScan VS2 Biochemistry',
      orderDate: DateTime.now().subtract(const Duration(minutes: 10)),
      status: SampleStatus.pendingDevice,
      reportTemplateType: 'general',
      results: [],
      pathologistNotes: null,
      approvedBy: null,
      approvedAt: null,
      testPrice: 220.0,
      patientInfo: const VetPatientInfo(
        animalName: 'لوسي',
        species: 'قطط',
        breed: 'شيرازي',
        age: '3 سنوات',
        gender: 'أنثى',
        weight: '3.8 كغ',
        chipNumber: 'CAT-966-2023-0307',
        region: 'حفر الباطن',
      ),
    ),

    // عينة بانتظار اعتماد الطبيب البيطري (قراءات جاهزة من جهاز CBC)
    LabSampleOrder(
      id: 'LAB-102',
      barcode: 'SMP-2026-902',
      invoiceId: 'INV-2026-0886',
      patientName: 'أصيلة',
      speciesOrType: 'الخيول - فرس عربي',
      doctorName: 'د. ياسر الغامدي',
      testCategory: 'صورة دم كاملة (CBC)',
      deviceName: 'Mindray BC-5000 Vet',
      orderDate: DateTime.now().subtract(const Duration(minutes: 45)),
      status: SampleStatus.pendingApproval,
      reportTemplateType: 'general',
      results: [
        TestResultParameter(
          code: 'WBC',
          nameAr: 'كريات الدم البيضاء',
          nameEn: 'WBC',
          value: 14.6,
          unit: '10^9/L',
          minRef: 5.5,
          maxRef: 12.5,
          groupName: 'Hematology - صورة الدم',
        ),
        TestResultParameter(
          code: 'RBC',
          nameAr: 'كريات الدم الحمراء',
          nameEn: 'RBC',
          value: 8.2,
          unit: '10^12/L',
          minRef: 6.5,
          maxRef: 11.5,
          groupName: 'Hematology - صورة الدم',
        ),
        TestResultParameter(
          code: 'HGB',
          nameAr: 'الهيموجلوبين',
          nameEn: 'HGB',
          value: 13.8,
          unit: 'g/dL',
          minRef: 11.0,
          maxRef: 17.0,
          groupName: 'Hematology - صورة الدم',
        ),
        TestResultParameter(
          code: 'PLT',
          nameAr: 'الصفائح الدموية',
          nameEn: 'PLT',
          value: 245.0,
          unit: '10^9/L',
          minRef: 100.0,
          maxRef: 350.0,
          groupName: 'Hematology - صورة الدم',
        ),
      ],
      pathologistNotes: 'ارتفاع طفيف في كريات الدم البيضاء؛ بانتظار المراجعة والاعتماد.',
      testPrice: 180.0,
      patientInfo: const VetPatientInfo(
        animalName: 'أصيلة',
        species: 'خيول',
        breed: 'عربي أصيل',
        age: '5 سنوات',
        gender: 'أنثى',
        weight: '430 كغ',
        chipNumber: 'EQN-966-2021-0114',
        region: 'الرياض',
      ),
    ),

    // عينة ثانية بانتظار اعتماد الطبيب البيطري (كيمياء الدم)
    LabSampleOrder(
      id: 'LAB-103',
      barcode: 'SMP-2026-903',
      invoiceId: 'INV-2026-0887',
      patientName: 'مبروك',
      speciesOrType: 'الابل - جمل',
      doctorName: 'د. سارة فهد',
      testCategory: 'كيمياء الدم الكلوية والكبدية',
      deviceName: 'VetScan VS2 Biochemistry',
      orderDate: DateTime.now().subtract(const Duration(minutes: 25)),
      status: SampleStatus.pendingApproval,
      reportTemplateType: 'general',
      results: [
        TestResultParameter(
          code: 'ALT',
          nameAr: 'إنزيم الكبد ALT',
          nameEn: 'ALT',
          value: 32.0,
          unit: 'IU/L',
          minRef: 6.0,
          maxRef: 25.0,
          groupName: 'Liver - الكبد',
        ),
        TestResultParameter(
          code: 'AST',
          nameAr: 'إنزيم الكبد AST',
          nameEn: 'AST',
          value: 118.0,
          unit: 'IU/L',
          minRef: 30.0,
          maxRef: 135.0,
          groupName: 'Liver - الكبد',
        ),
        TestResultParameter(
          code: 'CREA',
          nameAr: 'الكرياتينين',
          nameEn: 'Creatinine',
          value: 1.9,
          unit: 'mg/dL',
          minRef: 0.5,
          maxRef: 2.5,
          groupName: 'Kidney - الكلى',
        ),
      ],
      testPrice: 240.0,
      patientInfo: const VetPatientInfo(
        animalName: 'مبروك',
        species: 'الإبل',
        breed: 'مجاهيم',
        age: '7 سنوات',
        gender: 'ذكر',
        weight: '520 كغ',
        region: 'الصمان',
      ),
    ),
  ];

  // ==========================================
  // TEST DEFINITIONS CATALOG
  // ==========================================

  final List<LabTestDefinition> _testDefinitions = [
    LabTestDefinition(
      id: 'TEST-001',
      code: 'WBC',
      nameAr: 'كريات الدم البيضاء',
      nameEn: 'White Blood Cells',
      category: TestCategory.hematology,
      specimenType: SpecimenType.wholeBlood,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-CPC-01'],
      basePrice: 25,
      speciesPricing: {'كلاب': 25, 'قطط': 30, 'خيول': 35, 'إبل': 35},
      referenceRanges: [
        SpeciesReferenceRange(
          species: 'كلاب',
          minValue: 6.0,
          maxValue: 17.0,
          unit: '10^9/L',
          criticalLow: 2.0,
          criticalHigh: 30.0,
        ),
        SpeciesReferenceRange(
          species: 'قطط',
          minValue: 5.5,
          maxValue: 19.5,
          unit: '10^9/L',
          criticalLow: 2.0,
          criticalHigh: 30.0,
        ),
        SpeciesReferenceRange(
          species: 'خيول',
          minValue: 5.5,
          maxValue: 12.5,
          unit: '10^9/L',
          criticalLow: 2.0,
          criticalHigh: 30.0,
        ),
      ],
      preparationAr: 'لا يتطلب صيام، عينة EDTA',
      preparationEn: 'No fasting required, EDTA sample',
      turnaroundTimeHours: 1,
      isActive: true,
      loincCode: '6690-2',
      snomedCode: '113208004',
      materialConsumptions: const [
        {'kind': 'reagent', 'code': 'CBC-DILUENT', 'name': 'CBC Diluent (مخفف CBC)', 'usesPerTest': 1},
        {'kind': 'reagent', 'code': 'CBC-LYSE', 'name': 'CBC Lyse (محلل CBC)', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'TUBE-EDTA-3ML', 'name': 'أنابيب EDTA 3 مل', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'PIPETTE-TIPS-1000', 'name': 'رؤوس ماصات ميكروية (Tips)', 'usesPerTest': 2},
      ],
    ),
    LabTestDefinition(
      id: 'TEST-002',
      code: 'ALT',
      nameAr: 'إنزيم ألانين أمينوترانسفيراز (ALT)',
      nameEn: 'Alanine Aminotransferase',
      category: TestCategory.biochemistry,
      specimenType: SpecimenType.serum,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-CHEM-02'],
      basePrice: 30,
      speciesPricing: {'كلاب': 30, 'قطط': 35, 'خيول': 40, 'إبل': 40},
      referenceRanges: [
        SpeciesReferenceRange(
          species: 'كلاب',
          minValue: 10,
          maxValue: 100,
          unit: 'U/L',
          criticalHigh: 500,
        ),
        SpeciesReferenceRange(
          species: 'قطط',
          minValue: 10,
          maxValue: 100,
          unit: 'U/L',
          criticalHigh: 500,
        ),
        SpeciesReferenceRange(
          species: 'خيول',
          minValue: 5,
          maxValue: 30,
          unit: 'U/L',
          criticalHigh: 200,
        ),
      ],
      preparationAr: 'يستحسن الصيام 8-12 ساعة',
      preparationEn: '8-12 hour fasting preferred',
      turnaroundTimeHours: 2,
      isActive: true,
      loincCode: '1742-6',
      snomedCode: '323251009',
      materialConsumptions: const [
        {'kind': 'reagent', 'code': 'ALT-REAG', 'name': 'ALT Reagent (كاشف إنزيم ALT)', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'TUBE-GEL-5ML', 'name': 'أنابيب جيل فاصل 5 مل', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'PIPETTE-TIPS-1000', 'name': 'رؤوس ماصات ميكروية (Tips)', 'usesPerTest': 2},
      ],
    ),
    LabTestDefinition(
      id: 'TEST-003',
      code: 'CREA',
      nameAr: 'الكرياتينين (Creatinine)',
      nameEn: 'Creatinine',
      category: TestCategory.biochemistry,
      specimenType: SpecimenType.serum,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-CHEM-02'],
      basePrice: 28,
      speciesPricing: {'كلاب': 28, 'قطط': 33, 'خيول': 38},
      referenceRanges: [
        SpeciesReferenceRange(
          species: 'كلاب',
          minValue: 0.5,
          maxValue: 1.5,
          unit: 'mg/dL',
          criticalHigh: 5.0,
        ),
        SpeciesReferenceRange(
          species: 'قطط',
          minValue: 0.8,
          maxValue: 2.4,
          unit: 'mg/dL',
          criticalHigh: 5.0,
        ),
        SpeciesReferenceRange(
          species: 'خيول',
          minValue: 0.9,
          maxValue: 1.8,
          unit: 'mg/dL',
          criticalHigh: 5.0,
        ),
      ],
      preparationAr: 'يستحسن الصيام 8-12 ساعة',
      preparationEn: '8-12 hour fasting preferred',
      turnaroundTimeHours: 2,
      isActive: true,
      loincCode: '2160-0',
      snomedCode: '21088007',
      materialConsumptions: const [
        {'kind': 'reagent', 'code': 'CREA-REAG', 'name': 'Creatinine Reagent (كاشف الكرياتينين)', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'TUBE-GEL-5ML', 'name': 'أنابيب جيل فاصل 5 مل', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'PIPETTE-TIPS-1000', 'name': 'رؤوس ماصات ميكروية (Tips)', 'usesPerTest': 2},
      ],
    ),
    LabTestDefinition(
      id: 'TEST-004',
      code: 'TSH',
      nameAr: 'هرمون محفز الغدة الدرقية (TSH)',
      nameEn: 'Thyroid Stimulating Hormone',
      category: TestCategory.endocrinology,
      specimenType: SpecimenType.serum,
      defaultUrgency: TestUrgency.urgent,
      supportedDevices: ['DEV-HORM-04'],
      basePrice: 80,
      speciesPricing: {'كلاب': 80, 'قطط': 90},
      referenceRanges: [
        SpeciesReferenceRange(
          species: 'كلاب',
          minValue: 0.1,
          maxValue: 0.6,
          unit: 'mIU/L',
          criticalLow: 0.01,
          criticalHigh: 50.0,
        ),
        SpeciesReferenceRange(
          species: 'قطط',
          minValue: 0.1,
          maxValue: 0.5,
          unit: 'mIU/L',
          criticalLow: 0.01,
          criticalHigh: 50.0,
        ),
      ],
      preparationAr: 'لا يتطلب صيام',
      preparationEn: 'No fasting required',
      turnaroundTimeHours: 4,
      isActive: true,
      loincCode: '3016-3',
      snomedCode: '31946003',
      materialConsumptions: const [
        {'kind': 'reagent', 'code': 'TSH-REAG', 'name': 'TSH Reagent (كاشف هرمون TSH)', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'TUBE-GEL-5ML', 'name': 'أنابيب جيل فاصل 5 مل', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'PIPETTE-TIPS-1000', 'name': 'رؤوس ماصات ميكروية (Tips)', 'usesPerTest': 2},
      ],
    ),
    LabTestDefinition(
      id: 'TEST-005',
      code: 'CBC',
      nameAr: 'صورة دم كاملة (CBC)',
      nameEn: 'Complete Blood Count',
      category: TestCategory.hematology,
      specimenType: SpecimenType.wholeBlood,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-CPC-01'],
      basePrice: 150,
      speciesPricing: {'كلاب': 150, 'قطط': 150, 'خيول': 180, 'إبل': 50},
      referenceRanges: [
        SpeciesReferenceRange(
          species: 'كلاب',
          minValue: 6.0,
          maxValue: 17.0,
          unit: '10^9/L',
          criticalLow: 2.0,
          criticalHigh: 30.0,
        ),
        SpeciesReferenceRange(
          species: 'قطط',
          minValue: 5.5,
          maxValue: 19.5,
          unit: '10^9/L',
          criticalLow: 2.0,
          criticalHigh: 30.0,
        ),
        SpeciesReferenceRange(
          species: 'خيول',
          minValue: 5.5,
          maxValue: 12.5,
          unit: '10^9/L',
          criticalLow: 2.0,
          criticalHigh: 30.0,
        ),
      ],
      preparationAr: 'لا يتطلب صيام، عينة EDTA',
      preparationEn: 'No fasting, EDTA sample',
      turnaroundTimeHours: 1,
      isActive: true,
      isPanel: true,
      panelTestIds: ['WBC', 'RBC', 'HGB', 'HCT', 'MCV', 'MCH', 'MCHC', 'PLT'],
      loincCode: '58410-2',
      snomedCode: '26604007',
      materialConsumptions: const [
        {'kind': 'reagent', 'code': 'CBC-DILUENT', 'name': 'CBC Diluent (مخفف CBC)', 'usesPerTest': 1},
        {'kind': 'reagent', 'code': 'CBC-LYSE', 'name': 'CBC Lyse (محلل CBC)', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'TUBE-EDTA-3ML', 'name': 'أنابيب EDTA 3 مل', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'PIPETTE-TIPS-1000', 'name': 'رؤوس ماصات ميكروية (Tips)', 'usesPerTest': 2},
      ],
    ),
    LabTestDefinition(
      id: 'TEST-006',
      code: 'LIPID',
      nameAr: 'ملف الدهون وكيمياء الدم',
      nameEn: 'Lipid & Chemistry Panel',
      category: TestCategory.biochemistry,
      specimenType: SpecimenType.serum,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-CHEM-02'],
      basePrice: 220,
      speciesPricing: {'كلاب': 220, 'قطط': 220, 'خيول': 270},
      referenceRanges: [
        SpeciesReferenceRange(
          species: 'كلاب',
          minValue: 50,
          maxValue: 200,
          unit: 'mg/dL',
        ),
        SpeciesReferenceRange(
          species: 'قطط',
          minValue: 50,
          maxValue: 250,
          unit: 'mg/dL',
        ),
      ],
      preparationAr: 'يتطلب صيام 12 ساعة',
      preparationEn: '12 hour fasting required',
      turnaroundTimeHours: 3,
      isActive: true,
      isPanel: true,
      panelTestIds: ['ALT', 'AST', 'UREA', 'CREA', 'GLU', 'TP'],
      loincCode: '24331-1',
      snomedCode: '166835007',
      materialConsumptions: const [
        {'kind': 'reagent', 'code': 'ALT-REAG', 'name': 'ALT Reagent (كاشف إنزيم ALT)', 'usesPerTest': 1},
        {'kind': 'reagent', 'code': 'AST-REAG', 'name': 'AST Reagent (كاشف إنزيم AST)', 'usesPerTest': 1},
        {'kind': 'reagent', 'code': 'CREA-REAG', 'name': 'Creatinine Reagent (كاشف الكرياتينين)', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'CUVETTE-VETSCAN', 'name': 'أكواب VetScan (Rotor)', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'TUBE-GEL-5ML', 'name': 'أنابيب جيل فاصل 5 مل', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'PIPETTE-TIPS-1000', 'name': 'رؤوس ماصات ميكروية (Tips)', 'usesPerTest': 2},
      ],
    ),
    LabTestDefinition(
      id: 'TEST-007',
      code: 'URINE',
      nameAr: 'تحليل البول الشامل',
      nameEn: 'Complete Urinalysis',
      category: TestCategory.urinalysis,
      specimenType: SpecimenType.urine,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-URINE-03'],
      basePrice: 80,
      speciesPricing: {'كلاب': 80, 'قطط': 80, 'خيول': 100},
      referenceRanges: [
        SpeciesReferenceRange(
          species: 'كلاب',
          minValue: 5.5,
          maxValue: 8.0,
          unit: 'pH',
        ),
      ],
      preparationAr: 'عينة بول صباحية معقمة',
      preparationEn: 'Clean catch urine sample',
      turnaroundTimeHours: 1,
      isActive: true,
      isPanel: true,
      panelTestIds: ['pH', 'PRO', 'GLU', 'LEU'],
      loincCode: '24356-8',
      materialConsumptions: const [
        {'kind': 'reagent', 'code': 'URINE-STRIP', 'name': 'شرائط تحليل البول', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'PIPETTE-TIPS-1000', 'name': 'رؤوس ماصات ميكروية (Tips)', 'usesPerTest': 1},
        {'kind': 'consumable', 'code': 'GLOVES-NITRILE-M', 'name': 'قفازات نيتريل متوسطة', 'usesPerTest': 1},
      ],
    ),
    LabTestDefinition(
      id: 'TEST-008',
      code: 'CULTURE',
      nameAr: 'التزريع البكتيري والحساسية (Culture & Sensitivity)',
      nameEn: 'Bacterial Culture & Sensitivity',
      category: TestCategory.microbiology,
      specimenType: SpecimenType.swab,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-MIC-07'],
      basePrice: 180,
      speciesPricing: {'الإبل': 200, 'الأغنام والماعز': 160, 'خيول': 200},
      referenceRanges: [],
      preparationAr: 'مسحة معقمة قبل استخدام المضادات الحيوية',
      preparationEn: 'Sterile swab prior to antibiotics',
      turnaroundTimeHours: 48,
      isActive: true,
      isPanel: true,
      panelTestIds: ['ORG', 'SENS', 'MOD', 'RES'],
    ),
    LabTestDefinition(
      id: 'TEST-009',
      code: 'BRUCELLA',
      nameAr: 'فحص الحمى المالطية (Brucella)',
      nameEn: 'Brucella Serology / ELISA',
      category: TestCategory.serology,
      specimenType: SpecimenType.serum,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-ELISA-05'],
      basePrice: 80,
      speciesPricing: {'الإبل': 90, 'الأغنام والماعز': 70, 'الأبقار': 85},
      referenceRanges: [
        SpeciesReferenceRange(species: 'الإبل', minValue: 0, maxValue: 0.35, unit: 'OD'),
      ],
      preparationAr: 'عينة مصل دم خالية من التحلل',
      preparationEn: 'Non-hemolyzed serum sample',
      turnaroundTimeHours: 3,
      isActive: true,
    ),
    LabTestDefinition(
      id: 'TEST-010',
      code: 'ELISA_PANEL',
      nameAr: 'لوحة ELISA (Q-Fever / Toxoplasma / Chlamydia / FMD)',
      nameEn: 'ELISA Multi-Pathogen Panel',
      category: TestCategory.immunology,
      specimenType: SpecimenType.serum,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-ELISA-05'],
      basePrice: 220,
      speciesPricing: {'الإبل': 250, 'الأغنام والماعز': 200},
      referenceRanges: [
        SpeciesReferenceRange(species: 'الأغنام والماعز', minValue: 0, maxValue: 0.35, unit: 'OD'),
      ],
      preparationAr: 'عينة مصل (HumaReader HS 450/630nm)',
      preparationEn: 'Serum sample for 96-well microplate',
      turnaroundTimeHours: 4,
      isActive: true,
      isPanel: true,
      panelTestIds: ['QFEV', 'TOXO', 'CHLAMY', 'FMD'],
    ),
    LabTestDefinition(
      id: 'TEST-011',
      code: 'SEMEN',
      nameAr: 'فحص السائل المنوي والخصوبة (Semen & CASA)',
      nameEn: 'Breeding Soundness & Semen CASA',
      category: TestCategory.pathology,
      specimenType: SpecimenType.other,
      defaultUrgency: TestUrgency.urgent,
      supportedDevices: ['DEV-CASA-06'],
      basePrice: 250,
      speciesPricing: {'الإبل': 300, 'الأغنام والماعز': 250, 'خيول': 350},
      referenceRanges: [
        SpeciesReferenceRange(species: 'الأغنام والماعز', minValue: 60, maxValue: 100, unit: '%'),
      ],
      preparationAr: 'عينة طازجة بدرجة حرارة 37°C',
      preparationEn: 'Fresh ejaculate maintained at 37C',
      turnaroundTimeHours: 1,
      isActive: true,
      isPanel: true,
      panelTestIds: ['REACT', 'LIBIDO', 'MOT', 'LIV', 'ABN', 'CONC'],
    ),
    LabTestDefinition(
      id: 'TEST-012',
      code: 'PARASITES',
      nameAr: 'فحص طفيليات الدم (Blood Parasites)',
      nameEn: 'Blood Parasites Smear',
      category: TestCategory.parasitology,
      specimenType: SpecimenType.wholeBlood,
      defaultUrgency: TestUrgency.routine,
      supportedDevices: ['DEV-CPC-01'],
      basePrice: 120,
      speciesPricing: {'الإبل': 120, 'الأغنام والماعز': 100, 'خيول': 140},
      referenceRanges: [],
      preparationAr: 'عينة دم كامل EDTA',
      preparationEn: 'EDTA whole blood smear',
      turnaroundTimeHours: 2,
      isActive: true,
      isPanel: true,
      panelTestIds: ['ANAPLASMA', 'THEILERIA', 'TRYPANOSOMA', 'BABESIA', 'PIROPLASMA'],
    ),
  ];

  // ==========================================
  // REAGENTS & CONSUMABLES
  // ==========================================

  final List<LabReagent> _reagents = [
    LabReagent(
      id: 'REAG-001',
      code: 'ALT-REAG',
      name: 'ALT Reagent (كاشف إنزيم ALT)',
      manufacturer: 'BioSystems',
      lotNumber: 'LOT-ALT-2026-001',
      expiryDate: DateTime.now().add(const Duration(days: 45)),
      quantityOnHand: 45,
      reorderLevel: 20,
      costPerTest: 12.50,
      compatibleDevices: ['VetScan VS2', 'Mindray BS-200'],
      testCodes: ['ALT'],
      storageCondition: '2-8°C',
    ),
    LabReagent(
      id: 'REAG-002',
      code: 'AST-REAG',
      name: 'AST Reagent (كاشف إنزيم AST)',
      manufacturer: 'BioSystems',
      lotNumber: 'LOT-AST-2026-002',
      expiryDate: DateTime.now().add(const Duration(days: 120)),
      quantityOnHand: 12,
      reorderLevel: 15,
      costPerTest: 12.50,
      compatibleDevices: ['VetScan VS2', 'Mindray BS-200'],
      testCodes: ['AST'],
      storageCondition: '2-8°C',
    ),
    LabReagent(
      id: 'REAG-003',
      code: 'CREA-REAG',
      name: 'Creatinine Reagent (كاشف الكرياتينين)',
      manufacturer: 'Randox',
      lotNumber: 'LOT-CREA-2026-003',
      expiryDate: DateTime.now().add(const Duration(days: 15)),
      quantityOnHand: 78,
      reorderLevel: 25,
      costPerTest: 10.00,
      compatibleDevices: ['VetScan VS2', 'Mindray BS-200', 'Vitalab Flex'],
      testCodes: ['CREA'],
      storageCondition: '2-8°C',
    ),
    LabReagent(
      id: 'REAG-004',
      code: 'CBC-DILUENT',
      name: 'CBC Diluent (مخفف CBC)',
      manufacturer: 'Mindray',
      lotNumber: 'LOT-DIL-2026-004',
      expiryDate: DateTime.now().add(const Duration(days: 60)),
      quantityOnHand: 8,
      reorderLevel: 10,
      costPerTest: 0.50,
      compatibleDevices: ['Mindray BC-5000 Vet', 'Mindray BC-5150'],
      testCodes: ['CBC', 'WBC', 'RBC', 'HGB', 'PLT'],
      storageCondition: '15-30°C',
    ),
    LabReagent(
      id: 'REAG-005',
      code: 'CBC-LYSE',
      name: 'CBC Lyse (محلل CBC)',
      manufacturer: 'Mindray',
      lotNumber: 'LOT-LYS-2026-005',
      expiryDate: DateTime.now().add(const Duration(days: 30)),
      quantityOnHand: 5,
      reorderLevel: 10,
      costPerTest: 0.75,
      compatibleDevices: ['Mindray BC-5000 Vet', 'Mindray BC-5150'],
      testCodes: ['CBC', 'WBC', 'RBC', 'HGB', 'PLT'],
      storageCondition: '15-30°C',
    ),
    LabReagent(
      id: 'REAG-006',
      code: 'TSH-REAG',
      name: 'TSH Reagent (كاشف هرمون TSH)',
      manufacturer: 'Siemens',
      lotNumber: 'LOT-TSH-2026-006',
      expiryDate: DateTime.now().add(const Duration(days: 90)),
      quantityOnHand: 22,
      reorderLevel: 10,
      costPerTest: 45.00,
      compatibleDevices: ['Immulite 2000 Vet'],
      testCodes: ['TSH'],
      storageCondition: '2-8°C',
    ),
    LabReagent(
      id: 'REAG-008',
      code: 'URINE-STRIP',
      name: 'شرائط تحليل البول',
      manufacturer: 'Siemens',
      lotNumber: 'LOT-URINE-2026-008',
      expiryDate: DateTime.now().add(const Duration(days: 365)),
      quantityOnHand: 150,
      reorderLevel: 50,
      costPerTest: 2.00,
      compatibleDevices: ['Clinitek Status+'],
      testCodes: ['URINE'],
      storageCondition: '15-30°C',
    ),
  ];

  final List<LabConsumable> _consumables = [
    LabConsumable(
      id: 'CONS-001',
      code: 'TUBE-EDTA-3ML',
      name: 'أنابيب EDTA 3 مل',
      category: 'أنابيب',
      quantityOnHand: 450,
      reorderLevel: 100,
      usesPerUnit: 1,
      unit: 'أنبوبة',
      unitCost: 0.85,
      supplierId: 'BD Vacutainer',
    ),
    LabConsumable(
      id: 'CONS-002',
      code: 'TUBE-GEL-5ML',
      name: 'أنابيب جيل فاصل 5 مل',
      category: 'أنابيب',
      quantityOnHand: 280,
      reorderLevel: 80,
      usesPerUnit: 1,
      unit: 'أنبوبة',
      unitCost: 1.20,
      supplierId: 'BD Vacutainer',
    ),
    LabConsumable(
      id: 'CONS-003',
      code: 'TUBE-PLAIN-10ML',
      name: 'أنابيب عادية 10 مل',
      category: 'أنابيب',
      quantityOnHand: 15,
      reorderLevel: 30,
      usesPerUnit: 1,
      unit: 'أنبوبة',
      unitCost: 0.65,
      supplierId: 'Greiner Bio-One',
    ),
    LabConsumable(
      id: 'CONS-004',
      code: 'CUVETTE-VETSCAN',
      name: 'أكواب VetScan (Rotor)',
      category: 'أكواب/شرائح',
      quantityOnHand: 25,
      reorderLevel: 15,
      usesPerUnit: 1,
      unit: 'كأس',
      unitCost: 18.00,
      supplierId: 'Abaxis/Zoetis',
    ),
    LabConsumable(
      id: 'CONS-009',
      code: 'GLOVES-NITRILE-M',
      name: 'قفازات نيتريل متوسطة',
      category: 'قفازات/وقاية',
      quantityOnHand: 40,
      reorderLevel: 10,
      usesPerUnit: 50,
      remainingUsesInCurrentUnit: 50,
      unit: 'علبة (100)',
      unitCost: 45.00,
      supplierId: 'Ansell',
    ),
    LabConsumable(
      id: 'CONS-010',
      code: 'PIPETTE-TIPS-1000',
      name: 'رؤوس ماصات ميكروية (Tips)',
      category: 'ماصات/معايرة',
      quantityOnHand: 8,
      reorderLevel: 10,
      usesPerUnit: 100,
      remainingUsesInCurrentUnit: 100,
      unit: 'عبوة (100 استخدام)',
      unitCost: 22.00,
      supplierId: 'Eppendorf',
    ),
  ];

  // ==========================================
  // LAB BRANCHES
  // ==========================================

  final List<LabBranch> _branches = [
    const LabBranch(
      id: 'BR-001',
      nameAr: 'المختبر الرئيسي - الرياض',
      nameEn: 'Main Lab - Riyadh',
      code: 'ML-RIY',
      address: 'طريق الملك فهد، حي العليا، الرياض 12211، السعودية',
      phone: '+966 11 456 7890',
      email: 'mainlab@veterinary-principles.com',
      managerName: 'د. أحمد محمد العلي',
      deviceIds: ['DEV-CPC-01', 'DEV-CHEM-02', 'DEV-URINE-03', 'DEV-HORM-04'],
      testCodes: ['CBC', 'ALT', 'CREA', 'TSH', 'LIPID', 'URINE'],
      isMainLab: true,
      isActive: true,
      timeZone: 'Asia/Riyadh',
    ),
    const LabBranch(
      id: 'BR-002',
      nameAr: 'فرع جدة',
      nameEn: 'Jeddah Branch',
      code: 'BR-JED',
      address: 'طريق المدينة، حي الروضة، جدة 23432، السعودية',
      phone: '+966 12 345 6789',
      email: 'jeddah@veterinary-principles.com',
      managerName: 'د. سارة عبدالله الغامدي',
      deviceIds: ['DEV-CPC-01', 'DEV-CHEM-02'],
      testCodes: ['CBC', 'ALT', 'CREA', 'URINE'],
      isMainLab: false,
      isActive: true,
      timeZone: 'Asia/Riyadh',
    ),
    const LabBranch(
      id: 'BR-003',
      nameAr: 'فرع الدمام',
      nameEn: 'Dammam Branch',
      code: 'BR-DMM',
      address: 'طريق الملك سعود، حي الفيصلية، الدمام 32241، السعودية',
      phone: '+966 13 567 8901',
      email: 'dammam@veterinary-principles.com',
      managerName: 'د. خالد حسن العمري',
      deviceIds: ['DEV-CPC-01', 'DEV-HORM-04'],
      testCodes: ['CBC', 'TSH', 'URINE'],
      isMainLab: false,
      isActive: true,
      timeZone: 'Asia/Riyadh',
    ),
  ];

  // ==========================================
  // AUDIT LOGS & GENERATED REPORTS
  // ==========================================

  final List<LabAuditLog> _auditLogs = [
    LabAuditLog(
      id: 'AL-001',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      userId: 'USR-001',
      userName: 'د. طارق الحكيم',
      action: 'APPROVE',
      entityType: 'SampleOrder',
      entityId: 'LAB-101',
      oldValues: {'status': 'pendingApproval'},
      newValues: {'status': 'approved', 'barcode': 'SMP-2026-901'},
      ipAddress: '192.168.1.100',
      deviceInfo: 'DEV-CPC-01',
    ),
    LabAuditLog(
      id: 'AL-002',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      userId: 'USR-002',
      userName: 'د. محمد حسن',
      action: 'CREATE',
      entityType: 'SampleOrder',
      entityId: 'LAB-104',
      oldValues: {},
      newValues: {'status': 'pendingDevice', 'patient': 'لوسي (قطط)'},
      ipAddress: '192.168.1.102',
      deviceInfo: 'DEV-CHEM-02',
    ),
  ];

  final List<Map<String, String>> _generatedReports = [
    {
      'name': 'تقرير CBC كامل - أبوفروة',
      'order': 'LAB-101',
      'template': 'التقرير القياسي',
      'format': 'html',
      'date': '2026/12/03 10:30',
      'size': '18 KB',
    },
    {
      'name': 'تحليل بول شامل - شعران',
      'order': 'LAB-105',
      'template': 'التفصيلي مع المراجع',
      'format': 'csv',
      'date': '2026/12/03 09:15',
      'size': '4 KB',
    },
  ];

  // ==========================================
  // GETTERS
  // ==========================================

  List<LabDevice> get devices => List.unmodifiable(_devices);
  List<String> get consoleLogs => List.unmodifiable(_consoleLogs);
  List<LabSampleOrder> get orders => List.unmodifiable(_orders);
  List<LabTestDefinition> get testDefinitions =>
      List.unmodifiable(_testDefinitions);
  List<QCMaterial> get qcMaterials => List.unmodifiable(_qcMaterials);
  List<LabReagent> get reagents => List.unmodifiable(_reagents);
  List<LabConsumable> get consumables => List.unmodifiable(_consumables);
  int availableReagentUses(String code) => _reagents
      .where((reagent) => reagent.code == code && !reagent.isExpired)
      .fold<int>(0, (total, reagent) => total + reagent.availableQuantity);

  List<LabReagent> get lowStockReagents {
    final catalogs = <String, LabReagent>{};
    for (final reagent in _reagents) {
      catalogs.putIfAbsent(reagent.code, () => reagent);
    }
    return catalogs.values.where((reagent) => availableReagentUses(reagent.code) <= reagent.reorderLevel).toList();
  }
  List<LabConsumable> get lowStockConsumables => _consumables.where((c) => c.isLowStock).toList();
  int get totalSupplyAlertCount => lowStockReagents.length + lowStockConsumables.length;
  List<LabBranch> get branches => List.unmodifiable(_branches);
  List<LabAuditLog> get auditLogs => List.unmodifiable(_auditLogs);
  List<Map<String, String>> get generatedReports =>
      List.unmodifiable(_generatedReports);

  List<QCResult> get allQCResults =>
      _deviceQC.values.expand((e) => e).toList()
        ..sort((a, b) => b.runDateTime.compareTo(a.runDateTime));

  List<LabSampleOrder> get pendingApprovalOrders =>
      _orders.where((o) => o.status == SampleStatus.pendingApproval).toList();

  List<LabSampleOrder> get approvedOrders =>
      _orders.where((o) => o.status == SampleStatus.approved).toList();

  List<LabSampleOrder> get pendingDeviceOrders =>
      _orders.where((o) => o.status == SampleStatus.pendingDevice).toList();

  List<LabSampleOrder> get rejectedOrders =>
      _orders.where((o) => o.status == SampleStatus.rejected).toList();

  /// Dynamic Invoices Linked with ALL Lab Orders
  List<LabInvoiceLink> get invoices {
    final Map<String, List<LabSampleOrder>> grouped = {};
    for (final order in _orders) {
      grouped.putIfAbsent(order.invoiceId, () => []).add(order);
    }

    return grouped.entries.map((entry) {
      final invId = entry.key;
      final invOrders = entry.value;
      final meta = _invoiceMetadata[invId];
      final firstOrder = invOrders.first;
      final latestDate = invOrders
          .map((o) => o.orderDate)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      final total = invOrders
          .where((o) => o.status != SampleStatus.rejected)
          .fold<double>(0.0, (sum, o) => sum + o.testPrice);

      return LabInvoiceLink(
        invoiceId: invId,
        customerName:
            meta?.customerName ?? 'مراجعة عيادة / مالك (${firstOrder.patientName})',
        customerPhone: meta?.customerPhone ?? 'غير مسجل',
        date: latestDate,
        totalAmount: total,
        labOrders: invOrders,
        referenceVetClinic:
            meta?.referenceVetClinic ?? 'استقبال مختبر المبادئ البيطري - حفر الباطن',
        paymentStatus: meta?.paymentStatus ?? 'قيد الدفع',
        region: meta?.region ?? firstOrder.patientInfo?.region ?? 'حفر الباطن',
        sourceMode: meta?.sourceMode ?? 'استقبال مختبر',
      );
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Enhanced orders for reporting/analytics screens
  List<LabSampleOrderEnhanced> get enhancedOrders {
    return _orders
        .map(
          (o) => LabSampleOrderEnhanced(
            id: o.id,
            accessionNumber:
                'ACCR-${o.id.length > 4 ? o.id.substring(4) : o.id}',
            barcode: o.barcode,
            invoiceId: o.invoiceId,
            patientName: o.patientName,
            species:
                o.patientInfo?.species ?? o.speciesOrType.split(' - ').first,
            breed: o.patientInfo?.breed,
            age: o.patientInfo?.age,
            gender: o.patientInfo?.gender,
            weight: o.patientInfo?.weight,
            chipNumber: o.patientInfo?.chipNumber,
            doctorName: o.doctorName,
            requestingClinic:
                _invoiceMetadata[o.invoiceId]?.referenceVetClinic ??
                    'عيادة المبادئ البيطرية - الرياض',
            testCategory: o.testCategory,
            testCodes: o.results.map((r) => r.code).toList(),
            deviceId: _getDeviceIdFromName(o.deviceName),
            orderDate: o.orderDate,
            collectedAt: o.orderDate.add(const Duration(minutes: 15)),
            receivedAt: o.orderDate.add(const Duration(minutes: 25)),
            completedAt: o.status == SampleStatus.approved ? o.approvedAt : null,
            verifiedAt: o.approvedAt,
            status: _mapStatus(o.simulatedResults ? SampleStatus.pendingApproval : o.status),
            priority: SamplePriority.routine,
            containers: [
              SampleContainer(
                id: 'CONT-${o.id.length > 4 ? o.id.substring(4) : o.id}',
                barcode: o.barcode,
                specimenType: _getSpecimenType(o.testCategory),
                additive: _getAdditive(o.testCategory),
                volumeMl: _getVolume(o.testCategory),
                location: 'Rack A1',
                collectedAt: o.orderDate.add(const Duration(minutes: 15)),
                collectedBy: 'فني المختبر',
                receivedAt: o.orderDate.add(const Duration(minutes: 25)),
                receivedBy: 'فني الاستقبال',
                status: _mapStatus(o.simulatedResults ? SampleStatus.pendingApproval : o.status),
                priority: SamplePriority.routine,
                testCodes: o.results.map((r) => r.code).toList(),
              ),
            ],
            results: o.results,
            pathologistNotes: o.pathologistNotes,
            verifiedBy: o.approvedBy,
            totalPrice: o.testPrice,
            clinicalHistory: o.patientInfo != null
                ? '${o.patientInfo!.animalName}, ${o.patientInfo!.species}, ${o.patientInfo!.breed}'
                : '',
            provisionalDiagnosis: o.pathologistNotes ?? '',
            metadata: const {},
          ),
        )
        .toList();
  }

  String? _getDeviceIdFromName(String deviceName) {
    for (final d in _devices) {
      if (deviceName.contains(d.name) || d.name.contains(deviceName)) {
        return d.id;
      }
    }
    if (deviceName.contains('Mindray')) return 'DEV-CPC-01';
    if (deviceName.contains('VetScan')) return 'DEV-CHEM-02';
    if (deviceName.contains('Clinitek')) return 'DEV-URINE-03';
    if (deviceName.contains('Immulite')) return 'DEV-HORM-04';
    return null;
  }

  SpecimenType _getSpecimenType(String category) {
    if (category.contains('دم') || category.contains('CBC')) {
      return SpecimenType.wholeBlood;
    }
    if (category.contains('بول')) return SpecimenType.urine;
    return SpecimenType.serum;
  }

  String? _getAdditive(String category) {
    if (category.contains('CBC') || category.contains('صورة دم')) return 'EDTA';
    return null;
  }

  double _getVolume(String category) {
    if (category.contains('بول')) return 15.0;
    if (category.contains('CBC') || category.contains('صورة دم')) return 6.0;
    return 5.0;
  }

  SampleCollectionStatus _mapStatus(SampleStatus status) {
    switch (status) {
      case SampleStatus.pendingDevice:
        return SampleCollectionStatus.ordered;
      case SampleStatus.pendingApproval:
        return SampleCollectionStatus.processing;
      case SampleStatus.approved:
        return SampleCollectionStatus.verified;
      case SampleStatus.rejected:
        return SampleCollectionStatus.rejected;
    }
  }

  // ==========================================
  // DEVICE ACTIONS
  // ==========================================

  void toggleDeviceStatus(String id) {
    final idx = _devices.indexWhere((d) => d.id == id);
    if (idx == -1) return;
    final dev = _devices[idx];
    final prev = dev.status.name;
    if (analyzerActive(id)) {
      unawaited(disconnectAnalyzer(id));
      return;
    }
    _appendLog('[تدريب] محاكاة الجهاز ${dev.name} متاحة دون اتصال فعلي.');
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabDevice',
      entityId: dev.id,
      oldValues: {'status': prev},
      newValues: {'status': dev.status.name},
      deviceInfo: dev.id,
    );
    notifyListeners();
  }

  void addDevice(LabDevice dev) {
    _devices.add(dev);
    _appendLog('[SYSTEM] تم إضافة جهاز جديد: ${dev.name} (${dev.address})');
    _appendAudit(
      action: 'CREATE',
      entityType: 'LabDevice',
      entityId: dev.id,
      newValues: {'name': dev.name, 'protocol': dev.protocol.name},
      deviceInfo: dev.id,
    );
    notifyListeners();
  }

  void updateDevice(LabDevice updated) {
    final idx = _devices.indexWhere((d) => d.id == updated.id);
    if (idx == -1) return;
    unawaited(disconnectAnalyzer(updated.id));
    updated.status = DeviceStatus.disconnected;
    final oldName = _devices[idx].name;
    _devices[idx] = updated;
    _appendLog('[SYSTEM] تم تحديث إعدادات الجهاز: ${updated.name}');
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabDevice',
      entityId: updated.id,
      oldValues: {'name': oldName},
      newValues: {'name': updated.name, 'address': updated.address},
      deviceInfo: updated.id,
    );
    notifyListeners();
  }

  void deleteDevice(String id) {
    final idx = _devices.indexWhere((d) => d.id == id);
    if (idx == -1) return;
    unawaited(disconnectAnalyzer(id));
    final removed = _devices.removeAt(idx);
    _appendLog('[SYSTEM] تم حذف الجهاز: ${removed.name}');
    _appendAudit(
      action: 'DELETE',
      entityType: 'LabDevice',
      entityId: removed.id,
      oldValues: {'name': removed.name},
      deviceInfo: removed.id,
    );
    notifyListeners();
  }

  /// توليد قراءات جهاز مخبرية واقعية حسب نوع الجهاز دون تعديل طلبات أخرى
  List<TestResultParameter> buildSimulatedResultsForDevice(LabDeviceType type) {
    switch (type) {
      case LabDeviceType.cpc:
        return [
          TestResultParameter(
            code: 'WBC',
            nameAr: 'كريات الدم البيضاء',
            nameEn: 'White Blood Cells',
            value: 14.8,
            unit: '10^9/L',
            minRef: 4.0,
            maxRef: 10.0,
          ),
          TestResultParameter(
            code: 'RBC',
            nameAr: 'كريات الدم الحمراء',
            nameEn: 'Red Blood Cells',
            value: 6.2,
            unit: '10^12/L',
            minRef: 5.5,
            maxRef: 10.0,
          ),
          TestResultParameter(
            code: 'HGB',
            nameAr: 'الهيموجلوبين',
            nameEn: 'Hemoglobin',
            value: 13.5,
            unit: 'g/dL',
            minRef: 11.0,
            maxRef: 17.0,
          ),
          TestResultParameter(
            code: 'PLT',
            nameAr: 'الصفائح الدموية',
            nameEn: 'Platelets',
            value: 310.0,
            unit: '10^9/L',
            minRef: 100.0,
            maxRef: 400.0,
          ),
          TestResultParameter(
            code: 'HCT',
            nameAr: 'مكداس الدم',
            nameEn: 'Hematocrit',
            value: 42.1,
            unit: '%',
            minRef: 35.0,
            maxRef: 50.0,
          ),
        ];
      case LabDeviceType.chemistry:
        return [
          TestResultParameter(
            code: 'ALT',
            nameAr: 'أنزيم الكبد ALT',
            nameEn: 'Alanine Aminotransferase',
            value: 72.0,
            unit: 'U/L',
            minRef: 10.0,
            maxRef: 55.0,
          ),
          TestResultParameter(
            code: 'AST',
            nameAr: 'أنزيم الكبد AST',
            nameEn: 'Aspartate Aminotransferase',
            value: 38.0,
            unit: 'U/L',
            minRef: 12.0,
            maxRef: 40.0,
          ),
          TestResultParameter(
            code: 'Urea',
            nameAr: 'يوريا الدم',
            nameEn: 'Blood Urea Nitrogen',
            value: 42.0,
            unit: 'mg/dL',
            minRef: 15.0,
            maxRef: 50.0,
          ),
          TestResultParameter(
            code: 'Creatinine',
            nameAr: 'الكرياتينين',
            nameEn: 'Serum Creatinine',
            value: 1.2,
            unit: 'mg/dL',
            minRef: 0.8,
            maxRef: 1.5,
          ),
        ];
      case LabDeviceType.urine:
        return [
          TestResultParameter(
            code: 'pH',
            nameAr: 'الحموضة (pH)',
            nameEn: 'pH',
            value: 6.5,
            unit: '',
            minRef: 5.5,
            maxRef: 8.0,
          ),
          TestResultParameter(
            code: 'PRO',
            nameAr: 'البروتين',
            nameEn: 'Protein',
            value: 0.0,
            unit: 'mg/dL',
            minRef: 0.0,
            maxRef: 15.0,
          ),
          TestResultParameter(
            code: 'GLU',
            nameAr: 'الجلوكوز',
            nameEn: 'Glucose',
            value: 0.0,
            unit: 'mg/dL',
            minRef: 0.0,
            maxRef: 10.0,
          ),
        ];
      case LabDeviceType.hormone:
        return [
          TestResultParameter(
            code: 'TSH',
            nameAr: 'هرمون الغدة الدرقية TSH',
            nameEn: 'Thyroid Stimulating Hormone',
            value: 0.42,
            unit: 'mIU/L',
            minRef: 0.1,
            maxRef: 0.6,
          ),
          TestResultParameter(
            code: 'T4',
            nameAr: 'هرمون الثيروكسين T4',
            nameEn: 'Total T4',
            value: 2.3,
            unit: 'µg/dL',
            minRef: 1.0,
            maxRef: 4.0,
          ),
        ];
      case LabDeviceType.elisa:
        return [
          TestResultParameter(code: 'QFEV', nameAr: 'حمى كيو (Q-Fever)', nameEn: 'Q FEV', value: 0.1619, unit: 'OD', minRef: 0.0, maxRef: 0.350, groupName: 'ELISA Serology', textResult: 'Negative (0.1619)', statusLabel: 'سليم'),
          TestResultParameter(code: 'TOXO', nameAr: 'التوكسوبلازما', nameEn: 'TOXOPLASMA', value: 0.0956, unit: 'OD', minRef: 0.0, maxRef: 0.300, groupName: 'ELISA Serology', textResult: 'Negative (0.0956)', statusLabel: 'سليم'),
          TestResultParameter(code: 'CHLAMY', nameAr: 'الكلاميديا', nameEn: 'Chlamy', value: 0.0847, unit: 'OD', minRef: 0.0, maxRef: 0.350, groupName: 'ELISA Serology', textResult: 'Negative (0.0847)', statusLabel: 'سليم'),
        ];
      case LabDeviceType.androscope:
        return [
          TestResultParameter(code: 'CONC', nameAr: 'التركيز', nameEn: 'Concentration', value: 56.52, unit: '10⁶/ml', minRef: 50.0, maxRef: 300.0, groupName: 'Semen microscopically analysis'),
          TestResultParameter(code: 'MOT', nameAr: 'نسبة الحركة الكلية', nameEn: 'Total Motility', value: 60.25, unit: '%', minRef: 60.0, maxRef: 100.0, groupName: 'Semen microscopically analysis'),
          TestResultParameter(code: 'PROG', nameAr: 'الحركة التقدمية', nameEn: 'Progressive Motility', value: 49.35, unit: '%', minRef: 40.0, maxRef: 100.0, groupName: 'Semen microscopically analysis'),
        ];
      case LabDeviceType.microbiology:
        return [
          TestResultParameter(code: 'ORG', nameAr: 'الميكروب المعزول', nameEn: 'Organism A', value: 1, unit: '', minRef: 0, maxRef: 0, groupName: 'Microbiology', textResult: 'Gram Negative bacilli', statusLabel: 'معزول'),
        ];
    }
  }

  bool simulateDeviceDataStream(String deviceId) {
    final idx = _devices.indexWhere((d) => d.id == deviceId);
    if (idx == -1) return false;
    final dev = _devices[idx];
    if (_connections.containsKey(deviceId)) {
      _appendLog('[ERROR] افصل الجهاز الفعلي قبل تشغيل المحاكاة.');
      notifyListeners();
      return false;
    }
    void logDeviceSampleFrame(String barcodeLabel) {
      switch (dev.type) {
        case LabDeviceType.cpc:
          _appendLog('[CBC-VET-Data] WBC: 14.8 10^9/L (HIGH), RBC: 6.2 10^12/L, HGB: 13.5 g/dL, PLT: 310 10^9/L');
          break;
        case LabDeviceType.chemistry:
          _appendLog('[VetScan-Chem] ALT: 72.0 U/L (HIGH), AST: 38.0 U/L, Creatinine: 1.2 mg/dL');
          break;
        case LabDeviceType.urine:
          _appendLog('[Clinitek-Urine] pH: 6.5, PRO: 0.0 mg/dL, GLU: 0.0 mg/dL');
          break;
        case LabDeviceType.hormone:
          _appendLog('[Immulite-Hormone] TSH: 0.42 mIU/L, T4: 2.3 µg/dL');
          break;
        case LabDeviceType.elisa:
          _appendLog('[HumaReader-HS] NC: 0.0250 | PC: 0.5477 | Cut-off: 0.300 | Sample OD: 0.1619 (Negative)');
          break;
        case LabDeviceType.androscope:
          _appendLog('[AndroScope] Sperm: 393 | Conc: 56.52 M/ml | Total Motility: 60.25% | Progressive: 49.35%');
          break;
        case LabDeviceType.microbiology:
          _appendLog('[Microbiology] Culture & Sensitivity Template loaded for $barcodeLabel');
          break;
      }
    }

    final pendingCandidates = _orders.where((o) =>
        o.status == SampleStatus.pendingDevice && o.readyForAnalysis &&
        o.results.isEmpty && (o.structuredData?.isEmpty ?? true)).toList();
    if (pendingCandidates.isEmpty) {
      dev.lastSync = DateTime.now();
      _appendLog('[${dev.name}] -> DIAGNOSTIC TEST STREAM (لا توجد عينات بانتظار الجهاز — لم يتم تعديل العينات المعلقة للاعتماد)');
      logDeviceSampleFrame('DIAG');
      notifyListeners();
      return false;
    }

    bool matchesDevice(LabSampleOrder o) {
      final dn = o.deviceName.toLowerCase();
      final devLower = dev.name.toLowerCase();
      return dn.contains(devLower) ||
          devLower.contains(dn) ||
          (dev.type == LabDeviceType.cpc && dn.contains('mindray')) ||
          (dev.type == LabDeviceType.chemistry && dn.contains('vetscan')) ||
          (dev.type == LabDeviceType.urine && dn.contains('clinitek')) ||
          (dev.type == LabDeviceType.hormone && dn.contains('immulite'));
    }

    final LabSampleOrder pending = pendingCandidates.firstWhere(
      matchesDevice,
      orElse: () => pendingCandidates.first,
    );

    dev.lastSync = DateTime.now();
    _appendLog('[${dev.name}] -> RECEIVE Stream for Barcode: ${pending.barcode} | Animal: ${pending.patientName}');
    logDeviceSampleFrame(pending.barcode);
    pending.results = buildSimulatedResultsForDevice(dev.type);
    pending.simulatedResults = true;

    pending.status = SampleStatus.pendingApproval;
    _appendAudit(
      action: 'UPDATE',
      entityType: 'SampleOrder',
      entityId: pending.id,
      newValues: {'barcode': pending.barcode, 'status': 'pendingApproval', 'simulatedBy': dev.id},
      deviceInfo: dev.id,
    );
    _appendLog(
        '[LIS Router] Sample ${pending.barcode} parsed successfully -> Pushed to Vet Doctor Review.');
    notifyListeners();
    return true;
  }

  // ==========================================
  // SAMPLE ORDER ACTIONS
  // ==========================================

  void addOrder(
    LabSampleOrder order, {
    String? customerName,
    String? customerPhone,
    String? referenceVetClinic,
    String? paymentStatus,
    String? region,
    String? sourceMode,
  }) {
    _orders.insert(0, order);
    if (customerName != null || customerPhone != null || referenceVetClinic != null || region != null || sourceMode != null || paymentStatus != null) {
      final prev = _invoiceMetadata[order.invoiceId];
      _invoiceMetadata[order.invoiceId] = _InvoiceMetadata(
        customerName: (customerName != null && customerName.trim().isNotEmpty)
            ? customerName.trim()
            : (prev?.customerName ?? order.patientName),
        customerPhone: (customerPhone != null && customerPhone.trim().isNotEmpty)
            ? customerPhone.trim()
            : (prev?.customerPhone ?? 'غير مسجل'),
        referenceVetClinic: (referenceVetClinic != null && referenceVetClinic.trim().isNotEmpty)
            ? referenceVetClinic.trim()
            : prev?.referenceVetClinic,
        paymentStatus: paymentStatus ?? prev?.paymentStatus ?? 'قيد الدفع',
        region: region ?? prev?.region ?? order.patientInfo?.region,
        sourceMode: sourceMode ?? prev?.sourceMode,
      );
    }
    _appendLog(
        '[NEW ORDER] تم إضافة طلب جديد: ${order.barcode} - ${order.patientName} (${order.testCategory})');
    _appendAudit(
      action: 'CREATE',
      entityType: 'SampleOrder',
      entityId: order.id,
      newValues: {
        'barcode': order.barcode,
        'patient': order.patientName,
        'invoiceId': order.invoiceId,
      },
      deviceInfo: order.deviceName,
    );
    notifyListeners();
  }

  /// إضافة دفعة عينات مترابطة لقطيع كامل تحت فاتورة واحدة مجمّعة (مع إشعار واحد للمستمعين)
  void addHerdBatchOrders(
    List<LabSampleOrder> batchOrders, {
    String? customerName,
    String? customerPhone,
    String? referenceVetClinic,
    String? paymentStatus,
    String? region,
    String? sourceMode,
  }) {
    if (batchOrders.isEmpty) return;
    _orders.insertAll(0, batchOrders);
    final first = batchOrders.first;
    final existingMeta = _invoiceMetadata[first.invoiceId];
    _invoiceMetadata[first.invoiceId] = _InvoiceMetadata(
      customerName: customerName ?? existingMeta?.customerName ?? first.patientName,
      customerPhone: customerPhone ?? existingMeta?.customerPhone ?? 'غير مسجل',
      referenceVetClinic: referenceVetClinic ?? existingMeta?.referenceVetClinic,
      paymentStatus: paymentStatus ?? existingMeta?.paymentStatus ?? 'قيد الدفع',
      region: region ?? existingMeta?.region ?? first.patientInfo?.region,
      sourceMode: sourceMode ?? existingMeta?.sourceMode,
    );
    _appendLog(
      '[HERD BATCH] تسجيل دفعة قطيع (${batchOrders.length} عينة) للفاتورة ${first.invoiceId} - $customerName',
    );
    _appendAudit(
      action: 'CREATE_BATCH',
      entityType: 'HerdSampleBatch',
      entityId: first.invoiceId,
      newValues: {
        'sampleCount': batchOrders.length,
        'invoiceId': first.invoiceId,
        'sourceMode': sourceMode ?? 'استقبال مختبر',
        'firstBarcode': first.barcode,
      },
      deviceInfo: first.deviceName,
    );
    notifyListeners();
  }

  /// إزالة الطلب المبدئي العام القادم من إثبات الحضور بالاستقبال قبل تثبيت العينات/الباركودات الفعلية بالمختبر
  int replacePlaceholderOrderForInvoice(String invoiceId) {
    final before = _orders.length;
    _orders.removeWhere((o) => o.invoiceId == invoiceId && o.isIntakePlaceholder);
    final removed = before - _orders.length;
    if (removed > 0) {
      _appendLog('[QUEUE SYNC] استبدال الطلب المبدئي من الاستقبال للفاتورة $invoiceId بعينات المختبر الفعلية');
    }
    return removed;
  }

  /// تمرير قراءات الجهاز لدفعة عينات قطيع كاملة مرتبطة بنفس الفاتورة بضغطة واحدة
  int simulateDeviceBatchForInvoice(String invoiceId) {
    int updated = 0;
    for (final order in _orders) {
      if (order.invoiceId != invoiceId) continue;
      if (order.status != SampleStatus.pendingDevice || !order.readyForAnalysis ||
          order.results.isNotEmpty || (order.structuredData?.isNotEmpty ?? false)) continue;
      LabDeviceType devType = LabDeviceType.cpc;
      final cat = order.testCategory.toLowerCase();
      final devName = order.deviceName.toLowerCase();
      if (cat.contains('elisa') || cat.contains('بروسيلا') || cat.contains('مالط') || devName.contains('humareader')) {
        devType = LabDeviceType.elisa;
      } else if (cat.contains('كيمياء') || cat.contains('chem') || devName.contains('vetscan')) {
        devType = LabDeviceType.chemistry;
      } else if (cat.contains('بول') || cat.contains('urine')) {
        devType = LabDeviceType.urine;
      } else if (cat.contains('هرمون') || cat.contains('hormone')) {
        devType = LabDeviceType.hormone;
      } else if (cat.contains('سائل') || cat.contains('semen')) {
        devType = LabDeviceType.androscope;
      } else if (cat.contains('تزريع') || cat.contains('culture') || cat.contains('بكتير')) {
        devType = LabDeviceType.microbiology;
      }
      order.results = buildSimulatedResultsForDevice(devType);
      order.simulatedResults = true;
      order.status = SampleStatus.pendingApproval;
      updated++;
    }
    if (updated > 0) {
      _appendLog('[BATCH DEVICE] تم سحب وتمرير قراءات الجهاز لـ $updated عينة في الفاتورة $invoiceId');
      notifyListeners();
    }
    return updated;
  }

  /// اعتماد دفعة عينات قطيع كاملة على نفس الفاتورة (مثل 100 رأس) مع خصم المستهلكات المجمّع
  Map<String, dynamic>? approveInvoiceBatch(
    String invoiceId,
    String pathologistName,
    String notes, {
    List<Map<String, dynamic>>? confirmedMaterials,
    bool qcOverrideAccepted = false,
    Set<String>? sampleIds,
  }) {
    final targets = _orders
        .where((o) =>
            o.invoiceId == invoiceId &&
            (sampleIds == null || sampleIds.contains(o.id)) &&
            o.status != SampleStatus.approved &&
            o.status != SampleStatus.rejected &&
            o.hasReportableResults)
        .toList();
    if (targets.isEmpty) return null;

    final doctorName = pathologistName.isNotEmpty
        ? pathologistName
        : 'د. طارق الحكيم (استشاري التحاليل البيطرية)';
    final now = DateTime.now();
    final int batchHeads = targets.fold<int>(0, (s, o) => s + (o.patientInfo?.headCount ?? 1));

    for (final order in targets) {
      final orderIdx = _orders.indexWhere((o) => o.id == order.id);
      if (orderIdx == -1) continue;
      final orderHeads = order.patientInfo?.headCount ?? 1;
      if (orderHeads > 1) {
        order.structuredData = {
          ...?order.structuredData,
          'samples': buildDefaultPerHeadSamples(order),
        };
      }
      order.status = SampleStatus.approved;
      order.approvedBy = doctorName;
      order.approvedAt = now;
      order.pathologistNotes = notes;
    }

    final List<Map<String, dynamic>> materialsToDeduct;
    if (confirmedMaterials != null) {
      materialsToDeduct = confirmedMaterials;
    } else {
      final Map<String, Map<String, dynamic>> aggregated = {};
      for (final ord in targets) {
        if (_reagentDeductedOrderIds.contains(ord.id)) continue;
        for (final m in suggestMaterialsForOrder(ord)) {
          final key = '${m['kind']}:${m['id']}';
          final uses = SafeCast.toInt(m['uses']);
          if (aggregated.containsKey(key)) {
            aggregated[key]!['uses'] = ((aggregated[key]!['uses'] as num?)?.toInt() ?? 0) + uses;
          } else {
            aggregated[key] = {...m, 'uses': uses};
          }
        }
      }
      materialsToDeduct = aggregated.values.toList();
    }

    final deducted = _deductConfirmedMaterials(materialsToDeduct);
    _reagentDeductedOrderIds.addAll(targets.map((order) => order.id));
    final List<String> consumedNames = deducted['consumedNames'] as List<String>;
    final List<String> lowStockAlerts = deducted['lowStockAlerts'] as List<String>;
    final List<String> depletedItems = deducted['depletedItems'] as List<String>;
    final double consumedCost = deducted['consumedCost'] as double;

    if (qcOverrideAccepted) {
      _appendAudit(
        action: 'QC_OVERRIDE',
        entityType: 'InvoiceHerdBatch',
        entityId: invoiceId,
        newValues: {'approvedBy': doctorName, 'reason': notes},
      );
    }
    _appendLog('[BATCH APPROVAL] اعتماد دفعة الفاتورة $invoiceId (${targets.length} عينة / $batchHeads رأس) من $doctorName');
    _appendAudit(
      action: 'APPROVE_BATCH',
      entityType: 'InvoiceHerdBatch',
      entityId: invoiceId,
      newValues: {
        'approvedSamples': targets.length,
        'totalHeads': batchHeads,
        'approvedBy': doctorName,
        if (depletedItems.isNotEmpty) 'stockAlerts': depletedItems,
        if (consumedNames.isNotEmpty) 'consumedMaterials': consumedNames.join('، '),
      },
      deviceInfo: targets.first.deviceName,
    );
    notifyListeners();
    return {
      'approvedCount': targets.length,
      'totalHeads': batchHeads,
      'reagentName': consumedNames.isNotEmpty ? consumedNames.join(' + ') : targets.first.testCategory,
      'consumedCost': double.parse(consumedCost.toStringAsFixed(2)),
      'lowStockAlerts': lowStockAlerts,
      'depletedItems': depletedItems,
    };
  }

  /// تعديل سعر التحليل من قِبل الطبيب لعينة محددة أو لقطيع
  void updateOrderTestPrice(String sampleId, double newPrice) {
    final idx = _orders.indexWhere((o) => o.id == sampleId);
    if (idx == -1 || newPrice < 0) return;
    final oldPrice = _orders[idx].testPrice;
    _orders[idx].testPrice = newPrice;
    _appendLog('[DOCTOR PRICE] تعديل سعر العينة ${_orders[idx].barcode} من $oldPrice إلى $newPrice ر.س');
    _appendAudit(
      action: 'UPDATE_PRICE',
      entityType: 'SampleOrder',
      entityId: sampleId,
      oldValues: {'testPrice': oldPrice},
      newValues: {'testPrice': newPrice},
    );
    notifyListeners();
  }

  /// تعديل السعر الإجمالي لدفعة عينات قطيع كاملة مرتبطة بنفس الفاتورة
  void updateInvoiceBatchPrice(String invoiceId, double newTotalPrice) {
    final targets = _orders.where((o) => o.invoiceId == invoiceId &&
        o.status != SampleStatus.rejected && !o.isIntakePlaceholder).toList();
    if (targets.isEmpty || !newTotalPrice.isFinite || newTotalPrice < 0) return;
    final oldTotal = targets.fold<double>(0.0, (s, o) => s + o.testPrice);
    final cents = (newTotalPrice * 100).round();
    for (int i = 0; i < targets.length; i++) {
      targets[i].testPrice = (cents ~/ targets.length + (i < cents % targets.length ? 1 : 0)) / 100;
    }
    _appendLog('[DOCTOR BATCH PRICE] تعديل السعر الإجمالي لدفعة الفاتورة $invoiceId (${targets.length} عينة) إلى $newTotalPrice ر.س');
    _appendAudit(
      action: 'UPDATE_PRICE',
      entityType: 'InvoiceHerdBatch',
      entityId: invoiceId,
      oldValues: {'totalPrice': oldTotal},
      newValues: {'totalPrice': newTotalPrice, 'samplesCount': targets.length},
    );
    notifyListeners();
  }

  List<String> get knownDoctors {
    final docs = <String>{
      'د. خالد العمري',
      'د. سارة الفهد',
      'د. طارق الحكيم',
      'د. محمد العلي',
    };
    for (final o in _orders) {
      final d = o.doctorName.trim();
      if (d.isNotEmpty && d != 'استقبال مختبر المبادئ') {
        docs.add(d);
      }
    }
    return docs.toList();
  }

  List<String> get knownExternalProviders {
    final clinics = <String>{
      'عيادة النخبة البيطرية',
      'مختبر الصحراء المركزي',
      'عيادة فرسان حفر الباطن',
      'مستشفى المزرعة البيطري',
    };
    for (final meta in _invoiceMetadata.values) {
      final c = meta.referenceVetClinic?.trim() ?? '';
      if (c.isNotEmpty &&
          !c.contains('المبادئ') &&
          (meta.sourceMode?.contains('مزود') == true)) {
        clinics.add(c);
      }
    }
    return clinics.toList();
  }

  /// Synchronizes payment status for lab orders linked to an ERP invoice.
  void updateInvoicePaymentStatus(String invoiceId, String paymentStatus) {
    final existing = _invoiceMetadata[invoiceId];
    final matchingOrders = _orders.where((o) => o.invoiceId == invoiceId).toList();
    if (existing == null && matchingOrders.isEmpty) return;
    if (existing?.paymentStatus == paymentStatus) return;

    final fallbackOrder = matchingOrders.isNotEmpty ? matchingOrders.first : null;
    _invoiceMetadata[invoiceId] = _InvoiceMetadata(
      customerName: existing?.customerName ?? fallbackOrder?.patientName ?? 'عميل',
      customerPhone: existing?.customerPhone ?? 'غير مسجل',
      referenceVetClinic: existing?.referenceVetClinic,
      paymentStatus: paymentStatus,
      region: existing?.region ?? fallbackOrder?.patientInfo?.region,
      sourceMode: existing?.sourceMode,
    );
    _appendLog('[BILLING SYNC] تحديث حالة الدفع للفاتورة $invoiceId إلى "$paymentStatus"');
    _appendAudit(
      action: 'UPDATE',
      entityType: 'InvoicePayment',
      entityId: invoiceId,
      oldValues: {'paymentStatus': existing?.paymentStatus ?? 'قيد الدفع'},
      newValues: {'paymentStatus': paymentStatus},
    );
    notifyListeners();
  }

  /// اقتراح المواد الكاشفة والمستهلكات المستخدمة لكل تحليل ليؤكدها الطبيب بعد الانتهاء
  /// وتضاعف تلقائياً بعدد رؤوس القطيع أو جميع حيوانات العميل
  List<Map<String, dynamic>> suggestMaterialsForOrder(LabSampleOrder order) {
    final List<Map<String, dynamic>> suggested = [];
    final catUpper = order.testCategory.toUpperCase();
    final orderedCodes = (order.intakeDetails['testCodes'] as List? ?? const [])
        .map((code) => code.toString().trim().toUpperCase()).toSet();
    final paramCodes = order.results.map((r) => r.code.toUpperCase()).toList();
    final int heads = (order.patientInfo?.headCount ?? 1).clamp(1, 10000);
    final Set<String> seenKeys = {};

    Map<String, dynamic> buildReagentEntry(LabReagent r, int perHeadUses) {
      seenKeys.add('reagent:${r.id}');
      return {
        'kind': 'reagent',
        'id': r.id,
        'code': r.code,
        'name': r.name,
        'uses': perHeadUses * heads,
        'perHeadUses': perHeadUses,
        'availableUses': r.availableQuantity,
        'packsOnHand': r.packsOnHand,
        'usesPerUnit': r.safeUsesPerUnit,
        'currentUnitRemainingUses': r.currentUnitRemainingUses,
        'unit': r.unit,
        'reorderLevel': r.reorderLevel,
        'costPerUse': r.costPerTest,
      };
    }

    Map<String, dynamic> buildConsumableEntry(LabConsumable c, int perHeadUses) {
      seenKeys.add('consumable:${c.id}');
      return {
        'kind': 'consumable',
        'id': c.id,
        'code': c.code,
        'name': c.name,
        'uses': perHeadUses * heads,
        'perHeadUses': perHeadUses,
        'availableUses': c.totalAvailableUses,
        'packsOnHand': c.quantityOnHand,
        'usesPerUnit': c.usesPerUnit,
        'currentUnitRemainingUses': c.currentUnitRemainingUses,
        'unit': c.unit,
        'reorderLevel': c.reorderLevel,
        'costPerUse': c.costPerUse,
      };
    }

    final reagentCodes = <String>{};
    void addReagentLots(LabReagent reagent, int perHeadUses) {
      if (!reagentCodes.add(reagent.code)) return;
      final lots = _reagents.where((lot) => lot.code == reagent.code && !lot.isExpired).toList()
        ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
      final allocated = <Map<String, dynamic>>[];
      var remaining = perHeadUses * heads;
      for (final lot in lots.where((lot) => lot.availableQuantity > 0)) {
        final use = remaining.clamp(0, lot.availableQuantity);
        if (use == 0) break;
        allocated.add({...buildReagentEntry(lot, perHeadUses), 'uses': use, 'lotNumber': lot.lotNumber});
        remaining -= use;
      }
      if (remaining > 0) {
        if (allocated.isEmpty) {
          final candidate = lots.firstOrNull ?? reagent;
          allocated.add({...buildReagentEntry(candidate, perHeadUses), 'lotNumber': candidate.lotNumber});
        } else {
          final last = allocated.last;
          last['uses'] = SafeCast.toInt(last['uses']) + remaining;
        }
      }
      suggested.addAll(allocated);
    }

    // 1) استخدام الاستهلاك المسجل في تعريف التحليل (LabTestDefinition.materialConsumptions) أولاً
    final matchedDefs = _testDefinitions.where((td) {
      if (td.materialConsumptions.isEmpty) return false;
      final codeUp = td.code.toUpperCase();
      if (orderedCodes.isNotEmpty) return orderedCodes.contains(codeUp);
      final arUp = td.nameAr.toUpperCase();
      final enUp = td.nameEn.toUpperCase();
      return catUpper.contains(codeUp) ||
          catUpper.contains(arUp) ||
          catUpper.contains(enUp) ||
          (arUp.isNotEmpty && catUpper.contains(td.nameAr.split('(').first.trim().toUpperCase()));
    }).toList();

    for (final td in matchedDefs) {
      for (final mc in td.materialConsumptions) {
        final kind = (mc['kind'] ?? 'reagent').toString();
        final code = (mc['code'] ?? '').toString().toUpperCase();
        final id = (mc['id'] ?? '').toString();
        final perHead = ((mc['usesPerTest'] as num?)?.toInt() ?? 1).clamp(1, 100);
        if (kind == 'reagent') {
          final rIdx = _reagents.indexWhere(
            (r) => (id.isNotEmpty && r.id == id) || (code.isNotEmpty && r.code.toUpperCase() == code),
          );
          if (rIdx != -1 && !seenKeys.contains('reagent:${_reagents[rIdx].id}')) {
            addReagentLots(_reagents[rIdx], perHead);
          }
        } else {
          final cIdx = _consumables.indexWhere(
            (c) => (id.isNotEmpty && c.id == id) || (code.isNotEmpty && c.code.toUpperCase() == code),
          );
          if (cIdx != -1 && !seenKeys.contains('consumable:${_consumables[cIdx].id}')) {
            suggested.add(buildConsumableEntry(_consumables[cIdx], perHead));
          }
        }
      }
    }

    // 2) مطابقة ذكية تكميلية بالكود / الجهاز إذا لم يُعرَّف التحليل مسبقاً
    if (!suggested.any((m) => m['kind'] == 'reagent')) {
      for (final r in _reagents) {
        final matches = r.testCodes.any((tc) =>
            orderedCodes.contains(tc.toUpperCase()) ||
            catUpper.contains(tc.toUpperCase()) ||
            paramCodes.any((pc) => pc.contains(tc.toUpperCase())));
        if (matches && !seenKeys.contains('reagent:${r.id}')) {
          addReagentLots(r, 1);
        }
      }
    }

    if (!suggested.any((m) => m['kind'] == 'consumable')) {
      final tubeCode = (catUpper.contains('CBC') || catUpper.contains('دم') && !catUpper.contains('كيمياء'))
          ? 'TUBE-EDTA-3ML'
          : 'TUBE-GEL-5ML';
      final tubeIdx = _consumables.indexWhere((c) => c.code == tubeCode);
      if (tubeIdx != -1) {
        suggested.add(buildConsumableEntry(_consumables[tubeIdx], 1));
      }
      if (catUpper.contains('كيمياء') || catUpper.contains('ALT') || catUpper.contains('AST') || catUpper.contains('CREA')) {
        final cuvIdx = _consumables.indexWhere((c) => c.code == 'CUVETTE-VETSCAN');
        if (cuvIdx != -1 && !seenKeys.contains('consumable:${_consumables[cuvIdx].id}')) {
          suggested.add(buildConsumableEntry(_consumables[cuvIdx], 1));
        }
      }
      final tipsIdx = _consumables.indexWhere((c) => c.code == 'PIPETTE-TIPS-1000');
      if (tipsIdx != -1 && !seenKeys.contains('consumable:${_consumables[tipsIdx].id}')) {
        suggested.add(buildConsumableEntry(_consumables[tipsIdx], 2));
      }
    }

    return suggested;
  }

  /// بناء قائمة أصناف طلب إمداد للمختبر (بالعبوات للمحاليل وبالوحدات للمستهلكات)
  List<Map<String, dynamic>> buildLabSupplyRequestItems({List<String>? targetIds}) {
    final targetSet = targetIds == null ? null : targetIds.toSet();
    final List<Map<String, dynamic>> items = [];

    final reagentTargets = targetSet == null ? lowStockReagents : _reagents.where((r) => targetSet.contains(r.id));
    final seenCodes = <String>{};
    for (final r in reagentTargets) {
      if (!seenCodes.add(r.code)) continue;
      final target = r.reorderLevel > 0 ? r.reorderLevel * 2 : r.safeUsesPerUnit;
      final deficit = (target - availableReagentUses(r.code)).clamp(r.safeUsesPerUnit, r.safeUsesPerUnit * 10);
      items.add({
        'kind': 'reagent',
        'id': r.id,
        'name': r.name,
        'sku': r.code,
        'qty': (deficit / r.safeUsesPerUnit).ceil(),
        'unit': r.unit,
        'usesPerUnit': r.safeUsesPerUnit,
        'batchNo': r.lotNumber,
      });
    }
    for (final c in _consumables) {
      final selected = targetSet == null ? c.isLowStock : targetSet.contains(c.id);
      if (!selected) continue;
      items.add({
        'kind': 'consumable',
        'id': c.id,
        'name': c.name,
        'sku': c.code,
        'qty': c.suggestedSupplyUnits,
        'unit': c.unit,
        'usesPerUnit': c.usesPerUnit,
        'batchNo': 'BATCH-LAB',
      });
    }
    return items;
  }

  // Allocate the difference in carrying value so the last use clears rounding residuals.
  static double consumptionValue(int onHand, int uses, double unitCost) {
    final before = SafeCast.roundMoney(onHand * unitCost);
    final after = SafeCast.roundMoney((onHand - uses) * unitCost);
    return SafeCast.roundMoney(before - after);
  }

  /// خصم عدد استخدامات محدد من مستهلك مخبري (يتناقص من الاستخدامات المتبقية ثم من الوحدات)
  double _deductConsumableUses(int idx, int usesCount) {
    if (idx < 0 || idx >= _consumables.length || usesCount <= 0) return 0.0;
    final c = _consumables[idx];
    if (c.totalAvailableUses <= 0) return 0.0;

    final int usesPerUnit = c.safeUsesPerUnit;
    final int actualDeducted = usesCount.clamp(0, c.totalAvailableUses);
    final int remainingTotal = c.totalAvailableUses - actualDeducted;
    final int newQtyOnHand = remainingTotal <= 0 ? 0 : ((remainingTotal - 1) ~/ usesPerUnit) + 1;
    final int newRemainingInCurrent = remainingTotal <= 0
        ? 0
        : (((remainingTotal - 1) % usesPerUnit) + 1);

    _consumables[idx] = LabConsumable(
      id: c.id,
      name: c.name,
      code: c.code,
      category: c.category,
      quantityOnHand: newQtyOnHand,
      reorderLevel: c.reorderLevel,
      usesPerUnit: c.usesPerUnit,
      remainingUsesInCurrentUnit: newRemainingInCurrent,
      unit: c.unit,
      unitCost: c.unitCost,
      supplierId: c.supplierId,
    );
    return consumptionValue(c.totalAvailableUses, actualDeducted, c.costPerUse);
  }

  /// خصم عدد استخدامات محدد من كاشف مخبري
  double _deductReagentUses(int idx, int usesCount) {
    if (idx < 0 || idx >= _reagents.length || usesCount <= 0) return 0.0;
    final r = _reagents[idx];
    if (r.availableQuantity <= 0) return 0.0;
    final int actualDeducted = usesCount.clamp(0, r.availableQuantity);
    _reagents[idx] = LabReagent(
      id: r.id,
      name: r.name,
      code: r.code,
      manufacturer: r.manufacturer,
      lotNumber: r.lotNumber,
      expiryDate: r.expiryDate,
      quantityOnHand: r.quantityOnHand - actualDeducted,
      quantityReserved: r.quantityReserved,
      reorderLevel: r.reorderLevel,
      usesPerUnit: r.usesPerUnit,
      unit: r.unit,
      costPerTest: r.costPerTest,
      compatibleDevices: r.compatibleDevices,
      testCodes: r.testCodes,
      storageCondition: r.storageCondition,
    );
    return consumptionValue(r.quantityOnHand, actualDeducted, r.costPerTest);
  }

  /// استلام طلبية إمداد من المخزن الرئيسي إلى مخزون المختبر (كواشف ومستهلكات)
  final Set<String> _receivedSupplyOrderIds = {};

  int receiveLabSupplyOrder(List<Map<String, dynamic>> items, {String? orderId}) {
    if (orderId != null && _receivedSupplyOrderIds.contains(orderId)) return 0;
    if (items.isEmpty) throw Exception('الشحنة لا تحتوي على أصناف');
    final reagents = _reagents.toList();
    final consumables = _consumables.toList();

    for (final item in items) {
      final quantity = SafeCast.toInt(item['qty']);
      final sku = (item['sku'] ?? '').toString().trim().toUpperCase();
      final name = (item['name'] ?? '').toString().trim();
      if (quantity <= 0 || name.isEmpty) throw Exception('صنف الشحنة أو كميته غير صالحين');
      final existing = reagents.where((reagent) =>
          (sku.isNotEmpty && reagent.code.toUpperCase() == sku) ||
          (sku.isEmpty && reagent.name.toLowerCase() == name.toLowerCase())).firstOrNull;
      final isReagent = item['kind'] == 'reagent' || (item['kind'] != 'consumable' && existing != null);
      if (isReagent) {
        final rawLots = (item['shipmentLots'] as List?)?.whereType<Map>().toList();
        final lots = rawLots == null || rawLots.isEmpty ? <Map>[item] : rawLots;
        if (lots.fold<int>(0, (sum, lot) => sum + SafeCast.toInt(lot['qty'])) != quantity) {
          throw Exception('كميات التشغيلات في الشحنة لا تطابق كمية $name');
        }
        for (final lot in lots) {
          final packs = SafeCast.toInt(lot['qty']);
          final lotNo = (lot['batchNo'] ?? lot['lotNumber'] ?? '').toString().trim();
          final expiration = DateTime.tryParse((lot['expiryDate'] ?? '').toString().trim());
          final code = existing?.code ?? (sku.isEmpty ? UniqueIdGenerator.next('LAB-REAGENT') : sku);
          final usesPerPack = SafeCast.toInt(item['usesPerUnit'], existing?.safeUsesPerUnit ?? 1);
          final packCost = SafeCast.toDouble(lot['costPrice'], SafeCast.toDouble(item['costPrice']));
          if (packs <= 0 || usesPerPack <= 0 || packCost < 0 ||
              ((lot['expiryDate'] ?? '').toString().trim().isNotEmpty && expiration == null)) {
            throw Exception('بيانات تشغيلة $name غير صالحة');
          }
          final lotIndex = reagents.indexWhere((reagent) => reagent.code == code &&
              reagent.lotNumber == lotNo &&
              (expiration == null || reagent.expiryDate == expiration));
          final current = lotIndex < 0 ? null : reagents[lotIndex];
          final expiry = expiration ?? current?.expiryDate;
          if (expiry == null) throw Exception('تاريخ صلاحية تشغيلة $name مطلوب للاستلام');
          final addedUses = packs * usesPerPack;
          final oldUses = current?.quantityOnHand ?? 0;
          final totalUses = oldUses + addedUses;
          final catalog = current ?? existing;
          final updated = LabReagent(
            id: current?.id ?? UniqueIdGenerator.next('LAB-LOT'),
            name: catalog?.name ?? name,
            code: code,
            manufacturer: catalog?.manufacturer ?? '',
            lotNumber: lotNo.isEmpty ? current?.lotNumber ?? '' : lotNo,
            expiryDate: expiry,
            quantityOnHand: totalUses,
            quantityReserved: current?.quantityReserved ?? 0,
            reorderLevel: catalog?.reorderLevel ?? 0,
            usesPerUnit: usesPerPack,
            unit: catalog?.unit ?? (item['unit'] ?? 'عبوة').toString(),
            costPerTest: (oldUses * (current?.costPerTest ?? 0) + packs * packCost) / totalUses,
            compatibleDevices: catalog?.compatibleDevices ?? const [],
            testCodes: catalog?.testCodes ?? const [],
            storageCondition: catalog?.storageCondition ?? '',
          );
          if (lotIndex == -1) {
            reagents.add(updated);
          } else {
            reagents[lotIndex] = updated;
          }
        }
      } else {
        final index = consumables.indexWhere((consumable) =>
            (sku.isNotEmpty && consumable.code.toUpperCase() == sku) ||
            (sku.isEmpty && consumable.name.toLowerCase() == name.toLowerCase()));
        final current = index < 0 ? null : consumables[index];
        final usesPerUnit = current?.safeUsesPerUnit ?? SafeCast.toInt(item['usesPerUnit'], 1);
        final suppliedCost = SafeCast.toDouble(item['lineCost'], quantity * SafeCast.toDouble(item['costPrice']));
        if (usesPerUnit <= 0 || suppliedCost < 0) throw Exception('تكلفة أو وحدة $name غير صالحة');
        final newAvailable = (current?.totalAvailableUses ?? 0) + quantity * usesPerUnit;
        final newUnitCost = ((current?.totalAvailableUses ?? 0) * (current?.costPerUse ?? 0) + suppliedCost)
            / newAvailable * usesPerUnit;
        final updated = LabConsumable(
          id: current?.id ?? UniqueIdGenerator.next('CONS-SUP'),
          code: current?.code ?? (sku.isEmpty ? UniqueIdGenerator.next('LAB-SUP') : sku),
          name: current?.name ?? name,
          category: current?.category ?? 'إمداد المخزن الرئيسي',
          quantityOnHand: (current?.quantityOnHand ?? 0) + quantity,
          reorderLevel: current?.reorderLevel ?? 10,
          usesPerUnit: usesPerUnit,
          remainingUsesInCurrentUnit: (current?.quantityOnHand ?? 0) > 0 ? current?.remainingUsesInCurrentUnit : null,
          unit: current?.unit ?? (item['unit'] ?? 'وحدة').toString(),
          unitCost: newUnitCost,
          supplierId: current?.supplierId,
        );
        if (index == -1) {
          consumables.add(updated);
        } else {
          consumables[index] = updated;
        }
      }
    }

    _reagents..clear()..addAll(reagents);
    _consumables..clear()..addAll(consumables);
    if (orderId != null) _receivedSupplyOrderIds.add(orderId);
    _appendAudit(action: 'RECEIVE', entityType: 'LabSupplyOrder',
      entityId: orderId ?? UniqueIdGenerator.next('LAB-RECEIPT'),
      newValues: {'items': items.length});
    notifyListeners();
    return items.length;
  }

  /// توليد أو استرجاع قائمة نتائج مبدئية لكل رأس في القطيع المجمع
  List<Map<String, dynamic>> buildDefaultPerHeadSamples(LabSampleOrder order) {
    final int heads = (order.patientInfo?.headCount ?? 1).clamp(1, 500);
    final sd = order.structuredData ?? const <String, dynamic>{};
    final existing = (sd['samples'] as List?) ?? const [];
    final padLen = heads >= 100 ? 3 : 2;
    final cleanBase = (order.patientInfo?.animalName ?? order.patientName)
        .replaceAll(RegExp(r'\s*\(.*?\)'), '')
        .trim();
    final baseLabel = cleanBase.isEmpty ? 'حيوان' : cleanBase;

    return List<Map<String, dynamic>>.generate(heads, (i) {
      final tagNo = (i + 1).toString().padLeft(padLen, '0');
      final existingMap = (i < existing.length && existing[i] is Map)
          ? Map<String, dynamic>.from(existing[i] as Map)
          : <String, dynamic>{};
      return {
        'sampleNo': (existingMap['sampleNo'] ?? '${order.barcode}-$tagNo').toString(),
        'animalId': (existingMap['animalId'] ?? '$baseLabel #$tagNo').toString(),
        'result': (existingMap['result'] ?? '').toString(),
        'incidenceRate': (existingMap['incidenceRate'] ?? '').toString(),
        'isAbnormal': existingMap['isAbnormal'] ?? false,
        if (existingMap['testResults'] != null) 'testResults': existingMap['testResults'],
      };
    });
  }

  /// خصم قائمة المواد والكواشف المؤكدة بحيث لا يتجاوز المخصوم الرصيد المتاح فعلياً
  Map<String, dynamic> _deductConfirmedMaterials(List<Map<String, dynamic>> materials) {
    final List<String> consumedNames = [];
    final List<String> lowStockAlerts = [];
    final List<String> depletedItems = [];
    final List<Map<String, dynamic>> lowStockItems = [];
    double consumedCost = 0.0;

    for (final mat in materials) {
      final kind = (mat['kind'] ?? '').toString();
      final id = (mat['id'] ?? '').toString();
      final requestedUses = (mat['uses'] as num?)?.toInt() ?? 0;
      if (requestedUses <= 0) continue;

      if (kind == 'reagent') {
        final rIdx = _reagents.indexWhere((r) => r.id == id);
        if (rIdx != -1) {
          final avail = _reagents[rIdx].isExpired ? 0 : _reagents[rIdx].availableQuantity;
          final actualUses = requestedUses.clamp(0, avail);
          if (actualUses > 0) {
            consumedCost += _deductReagentUses(rIdx, actualUses);
          }
          final updatedR = _reagents[rIdx];
          if (actualUses > 0) {
            consumedNames.add('${updatedR.name} ($actualUses استخدام)');
          }
          if ((updatedR.isOutOfStock || actualUses < requestedUses) && !depletedItems.contains(updatedR.name)) {
            depletedItems.add(updatedR.name);
          }
          if (updatedR.isLowStock || actualUses < requestedUses) {
            if (!lowStockAlerts.contains(updatedR.name)) {
              lowStockAlerts.add(updatedR.name);
              lowStockItems.add({
                'kind': 'reagent',
                'id': updatedR.id,
                'code': updatedR.code,
                'name': updatedR.name,
                'isOutOfStock': updatedR.isOutOfStock,
              });
            }
          }
        }
      } else if (kind == 'consumable') {
        final cIdx = _consumables.indexWhere((c) => c.id == id);
        if (cIdx != -1) {
          final avail = _consumables[cIdx].totalAvailableUses;
          final actualUses = requestedUses.clamp(0, avail);
          if (actualUses > 0) {
            consumedCost += _deductConsumableUses(cIdx, actualUses);
          }
          final updatedC = _consumables[cIdx];
          if (actualUses > 0) {
            consumedNames.add('${updatedC.name} ($actualUses استخدام)');
          }
          if ((updatedC.isOutOfStock || actualUses < requestedUses) && !depletedItems.contains(updatedC.name)) {
            depletedItems.add(updatedC.name);
          }
          if (updatedC.isLowStock || actualUses < requestedUses) {
            if (!lowStockAlerts.contains(updatedC.name)) {
              lowStockAlerts.add(updatedC.name);
              lowStockItems.add({
                'kind': 'consumable',
                'id': updatedC.id,
                'code': updatedC.code,
                'name': updatedC.name,
                'isOutOfStock': updatedC.isOutOfStock,
              });
            }
          }
        }
      }
    }

    return {
      'consumedNames': consumedNames,
      'lowStockAlerts': lowStockAlerts,
      'depletedItems': depletedItems,
      'lowStockItems': lowStockItems,
      'consumedCost': consumedCost,
    };
  }

  /// فحص آخر نتيجة ضبط جودة (Westgard QC) للجهاز المرتبط بالعينة (بوابة الجودة اللينة Soft Gate)
  QCResult? getLatestDeviceQCViolation(String deviceNameOrId) {
    final trimmed = deviceNameOrId.trim();
    if (trimmed.isEmpty) return null;
    String? resolvedId = _deviceQC.containsKey(trimmed) ? trimmed : _getDeviceIdFromName(trimmed);
    if (resolvedId == null) {
      final low = trimmed.toLowerCase();
      for (final d in _devices) {
        if (d.id.toLowerCase() == low ||
            d.name.toLowerCase() == low ||
            low.contains(d.name.toLowerCase()) ||
            d.name.toLowerCase().contains(low)) {
          resolvedId = d.id;
          break;
        }
      }
    }
    if (resolvedId == null) return null;
    final list = _deviceQC[resolvedId];
    if (list == null || list.isEmpty) return null;
    final sorted = List<QCResult>.from(list)
      ..sort((a, b) => b.runDateTime.compareTo(a.runDateTime));
    final latest = sorted.first;
    return (latest.hasViolation && !latest.isAccepted) ? latest : null;
  }

  /// استرجاع اسم مالك الحيوان (العميل) الحقيقي للفاتورة لترحيل القيود باسم المالك وليس اسم الحيوان
  String resolveInvoiceOwnerName(String invoiceId, String fallbackName) {
    final meta = _invoiceMetadata[invoiceId];
    if (meta != null && meta.customerName.trim().isNotEmpty) {
      return meta.customerName.trim();
    }
    return fallbackName;
  }

  /// إزالة طلبات المختبر المبدئية (بسعر 0 وقبل السحب) عند إلغاء خدمة المختبر أثناء إثبات الحضور
  int removePlaceholderOrdersForInvoice(String invoiceId) {
    final before = _orders.length;
    _orders.removeWhere((o) => o.invoiceId == invoiceId && o.isIntakePlaceholder);
    final removed = before - _orders.length;
    if (removed > 0) notifyListeners();
    return removed;
  }

  final Set<String> _reagentDeductedOrderIds = {};

  bool hasRecordedConsumption(String sampleId) => _reagentDeductedOrderIds.contains(sampleId);

  void receiveRequestedSample(String sampleId, {
    required DateTime collectedAt,
    required DateTime receivedAt,
    required String specimen,
    required String priority,
  }) {
    final order = getOrder(sampleId);
    if (!order.awaitingCollection || order.isIntakePlaceholder) {
      throw Exception('هذا الطلب ليس بانتظار سحب عينة');
    }
    if (specimen.trim().isEmpty || priority.trim().isEmpty ||
        collectedAt.isAfter(receivedAt) || receivedAt.isAfter(DateTime.now())) {
      throw Exception('راجع نوع العينة والأولوية وتوقيت السحب والاستلام');
    }
    final previous = order.intakeDetails;
    order.intakeDetails = {
      ...previous,
      'awaitingCollection': false,
      'specimen': specimen.trim(),
      'priority': priority.trim(),
      'collectedAt': collectedAt.toIso8601String(),
      'receivedAt': receivedAt.toIso8601String(),
    };
    _appendAudit(action: 'RECEIVE', entityType: 'SampleOrder', entityId: sampleId,
      oldValues: previous, newValues: order.intakeDetails);
    notifyListeners();
  }

  void saveRecordedResults(String sampleId, List<TestResultParameter> results) {
    final sample = getOrder(sampleId);
    if (!sample.readyForAnalysis) throw Exception('أكّد استلام العينة من شاشة الاستقبال أولاً');
    if (sample.status == SampleStatus.approved || sample.status == SampleStatus.rejected) {
      throw Exception('العينة ليست مفتوحة لتسجيل النتائج');
    }
    final codes = <String>{};
    if (results.isEmpty || results.any((result) =>
        result.code.trim().isEmpty || !codes.add(result.code.trim().toUpperCase()) || !result.value.isFinite)) {
      throw Exception('أدخل نتائج صالحة ببنود غير مكررة');
    }
    sample.results = results.map((result) => result.clone()).toList();
    sample.simulatedResults = false;
    sample.status = SampleStatus.pendingApproval;
    _appendAudit(action: 'UPDATE', entityType: 'SampleResults', entityId: sampleId,
      newValues: {'parameters': results.length, 'source': 'manual'});
    notifyListeners();
  }

  Map<String, dynamic>? approveSampleOrder(
      String sampleId, String pathologistName, String notes,
      {List<Map<String, dynamic>>? confirmedMaterials,
      List<Map<String, dynamic>>? perHeadSamples,
      bool qcOverrideAccepted = false}) {
    final idx = _orders.indexWhere((o) => o.id == sampleId);
    if (idx == -1) return null;
    if (!_orders[idx].readyForAnalysis) throw Exception('لم يتم استلام العينة بعد');
    if (_orders[idx].simulatedResults) {
      throw Exception('سجّل نتيجة فعلية قبل اعتماد العينة');
    }
    if (_orders[idx].status == SampleStatus.rejected) {
      throw Exception('لا يمكن اعتماد عينة مرفوضة قبل إعادة فتحها للفحص');
    }
    if (_orders[idx].status == SampleStatus.pendingDevice &&
        _orders[idx].results.isEmpty &&
        (perHeadSamples == null || perHeadSamples.isEmpty)) {
      throw Exception('لا يمكن اعتماد عينة ما زالت بانتظار نتائج الجهاز بدون أي نتائج');
    }
    final prevStatus = _orders[idx].status.name;
    final wasAlreadyApproved = _orders[idx].status == SampleStatus.approved ||
        _reagentDeductedOrderIds.contains(sampleId);
    final currentOrder = _orders[idx];
    final heads = currentOrder.patientInfo?.headCount ?? 1;
    final approvedByVal = pathologistName.isNotEmpty
        ? pathologistName
        : 'د. طارق الحكيم (استشاري التحاليل البيطرية)';
    final now = DateTime.now();

    if (heads > 1 || (perHeadSamples != null && perHeadSamples.isNotEmpty)) {
      final updatedSd = Map<String, dynamic>.from(currentOrder.structuredData ?? const {});
      updatedSd['samples'] = perHeadSamples ?? buildDefaultPerHeadSamples(currentOrder);
      currentOrder.structuredData = updatedSd;
    }
    currentOrder.status = SampleStatus.approved;
    currentOrder.approvedBy = approvedByVal;
    currentOrder.approvedAt = now;
    currentOrder.pathologistNotes = notes;

    final List<String> consumedNames = [];
    final List<String> lowStockAlerts = [];
    final List<String> depletedItems = [];
    final List<Map<String, dynamic>> lowStockItems = [];
    double consumedCost = 0.0;

    if (!wasAlreadyApproved) {
      _reagentDeductedOrderIds.add(sampleId);
      if (confirmedMaterials != null) {
        final deducted = _deductConfirmedMaterials(confirmedMaterials);
        consumedNames.addAll(deducted['consumedNames'] as List<String>);
        lowStockAlerts.addAll(deducted['lowStockAlerts'] as List<String>);
        depletedItems.addAll(deducted['depletedItems'] as List<String>);
        lowStockItems.addAll(deducted['lowStockItems'] as List<Map<String, dynamic>>);
        consumedCost += deducted['consumedCost'] as double;
      } else if (_reagents.isNotEmpty) {
        final catUpper = _orders[idx].testCategory.toUpperCase();
        final devName = _orders[idx].deviceName.trim();
        final devNameLower = devName.toLowerCase();
        final devId = _getDeviceIdFromName(devName);
        int rIdx = _reagents.indexWhere((r) =>
            !r.isExpired &&
            r.availableQuantity > 0 &&
            r.testCodes.any((code) => catUpper.contains(code.toUpperCase())));
        if (rIdx == -1) {
          rIdx = _reagents.indexWhere((r) =>
              !r.isExpired &&
              r.availableQuantity > 0 &&
              r.compatibleDevices.any((cd) {
                final cdLow = cd.trim().toLowerCase();
                return (devId != null && cdLow == devId.toLowerCase()) ||
                    (devNameLower.isNotEmpty && (cdLow == devNameLower || devNameLower.contains(cdLow) || cdLow.contains(devNameLower)));
              }));
        }
        if (rIdx != -1) {
          final usesToDeduct = heads > 1 ? heads : 1;
          consumedCost += _deductReagentUses(rIdx, usesToDeduct);
          final updatedR = _reagents[rIdx];
          consumedNames.add(updatedR.name);
          if (updatedR.isOutOfStock) {
            depletedItems.add(updatedR.name);
          }
          if (updatedR.isLowStock) {
            lowStockAlerts.add(updatedR.name);
            lowStockItems.add({
              'kind': 'reagent',
              'id': updatedR.id,
              'code': updatedR.code,
              'name': updatedR.name,
              'isOutOfStock': updatedR.isOutOfStock,
            });
          }
        }
      }
    }

    _appendLog(
        '[APPROVAL] عينة ${_orders[idx].barcode} معتمدة من ${_orders[idx].approvedBy} - المواد المستهلكة: ${consumedNames.isEmpty ? 'لا يوجد' : consumedNames.join('، ')}.');
    _appendAudit(
      action: 'APPROVE',
      entityType: 'SampleOrder',
      entityId: sampleId,
      oldValues: {'status': prevStatus},
      newValues: {
        'status': 'approved',
        'approvedBy': _orders[idx].approvedBy,
        if (depletedItems.isNotEmpty) 'stockAlerts': depletedItems,
        if (consumedNames.isNotEmpty) 'consumedMaterials': consumedNames.join('، '),
        if (qcOverrideAccepted) 'qcOverride': 'تم تجاوز تنبيه ضبط الجودة بمسؤولية الطبيب المعتمد',
      },
      deviceInfo: _orders[idx].deviceName,
    );
    if (qcOverrideAccepted) {
      _appendAudit(
        action: 'QC_OVERRIDE',
        entityType: 'SampleOrder',
        entityId: sampleId,
        newValues: {
          'approvedBy': _orders[idx].approvedBy,
          'device': _orders[idx].deviceName,
          'barcode': _orders[idx].barcode,
        },
        deviceInfo: _orders[idx].deviceName,
      );
    }
    notifyListeners();
    return {
      'reagentName': consumedNames.isNotEmpty ? consumedNames.join(' + ') : _orders[idx].testCategory,
      'consumedCost': double.parse(consumedCost.toStringAsFixed(2)),
      'lowStockAlerts': lowStockAlerts,
      'depletedItems': depletedItems,
      'lowStockItems': lowStockItems,
    };
  }

  void rejectSampleOrder(String sampleId, String reason, String reviewerName) {
    final idx = _orders.indexWhere((o) => o.id == sampleId);
    if (idx == -1) return;
    final prevStatus = _orders[idx].status.name;
    _orders[idx].status = SampleStatus.rejected;
    _orders[idx].approvedBy = reviewerName.isNotEmpty
        ? reviewerName
        : 'د. طارق الحكيم (استشاري التحاليل البيطرية)';
    _orders[idx].approvedAt = DateTime.now();
    _orders[idx].pathologistNotes =
        reason.isNotEmpty ? 'مرفوضة: $reason' : 'مرفوضة - يرجى إعادة سحب العينة';
    _appendLog(
        '[REJECT] تم رفض العينة ${_orders[idx].barcode} - السبب: ${_orders[idx].pathologistNotes}');
    _appendAudit(
      action: 'REJECT',
      entityType: 'SampleOrder',
      entityId: sampleId,
      oldValues: {'status': prevStatus},
      newValues: {'status': 'rejected', 'reason': reason},
      deviceInfo: _orders[idx].deviceName,
    );
    notifyListeners();
  }

  void reopenSampleForDevice(String sampleId) {
    final idx = _orders.indexWhere((o) => o.id == sampleId);
    if (idx == -1) return;
    final prevStatus = _orders[idx].status.name;
    _orders[idx].status = SampleStatus.pendingDevice;
    if (prevStatus == SampleStatus.rejected.name) {
      final previous = _orders[idx].intakeDetails;
      _orders[idx].intakeDetails = {
        ...previous,
        'awaitingCollection': true,
        'recollection': true,
      }..remove('collectedAt')..remove('receivedAt');
      _appendAudit(action: 'RECOLLECT', entityType: 'SampleOrder', entityId: sampleId,
          oldValues: previous, newValues: _orders[idx].intakeDetails);
      _orders[idx].results = [];
      _orders[idx].structuredData = null;
      _orders[idx].simulatedResults = false;
      _orders[idx].approvedBy = null;
      _orders[idx].approvedAt = null;
    }
    _appendLog(
        '[REOPEN] إعادة العينة ${_orders[idx].barcode} إلى قائمة انتظار الأجهزة.');
    _appendAudit(
      action: 'UPDATE',
      entityType: 'SampleOrder',
      entityId: sampleId,
      oldValues: {'status': prevStatus},
      newValues: {'status': 'pendingDevice'},
    );
    notifyListeners();
  }

  void updateParameterValue(String sampleId, String paramCode, double newValue) {
    final idx = _orders.indexWhere((o) => o.id == sampleId);
    if (idx == -1) return;
    final sample = _orders[idx];
    if (sample.status == SampleStatus.approved) {
      throw Exception('لا يمكن تعديل نتائج عينة معتمدة نهائياً — أعد فتحها أولاً');
    }
    final paramIndex = sample.results.indexWhere((p) => p.code == paramCode);
    if (paramIndex != -1) {
      final oldValue = sample.results[paramIndex].value;
      sample.results[paramIndex].value = newValue;
      _appendAudit(
        action: 'UPDATE',
        entityType: 'TestResult',
        entityId: '$sampleId:$paramCode',
        oldValues: {'value': oldValue},
        newValues: {'value': newValue},
      );
      notifyListeners();
    }
  }

  LabSampleOrder getOrder(String orderId) {
    return _orders.firstWhere((o) => o.id == orderId);
  }

  LabSampleOrderEnhanced getEnhancedOrder(String orderId) {
    return enhancedOrders.firstWhere((o) => o.id == orderId);
  }

  // ==========================================
  // LOGGING & AUDIT HELPERS
  // ==========================================

  void addLog(String log) {
    _appendLog(log);
    notifyListeners();
  }

  void clearLogs() {
    _consoleLogs.clear();
    _appendLog('[SYSTEM] تم مسح سجل رسائل البوابة.');
    notifyListeners();
  }

  void _appendLog(String log) {
    final timeStr = DateTime.now().toString().substring(11, 19);
    _consoleLogs.insert(0, '[$timeStr] $log');
    if (_consoleLogs.length > 100) _consoleLogs.removeLast();
  }

  void recordAudit({
    required String action,
    required String entityType,
    required String entityId,
    Map<String, dynamic>? oldValues,
    Map<String, dynamic>? newValues,
    String userName = 'مشغل النظام',
    String? deviceInfo,
  }) {
    _appendAudit(
      action: action,
      entityType: entityType,
      entityId: entityId,
      oldValues: oldValues ?? const {},
      newValues: newValues ?? const {},
      userName: userName,
      deviceInfo: deviceInfo,
    );
    notifyListeners();
  }

  void _appendAudit({
    required String action,
    required String entityType,
    required String entityId,
    Map<String, dynamic> oldValues = const {},
    Map<String, dynamic> newValues = const {},
    String userName = 'د. طارق الحكيم',
    String? deviceInfo,
  }) {
    _auditLogs.insert(
      0,
      LabAuditLog(
        id: UniqueIdGenerator.next('AL'),
        timestamp: DateTime.now(),
        userId: 'USR-CURRENT',
        userName: userName,
        action: action,
        entityType: entityType,
        entityId: entityId,
        oldValues: oldValues,
        newValues: newValues,
        ipAddress: '127.0.0.1',
        deviceInfo: deviceInfo ?? 'ERP-LIS',
      ),
    );
  }

  // ==========================================
  // QUALITY CONTROL ACTIONS (WESTGARD RULES)
  // ==========================================

  void addQCMaterial(QCMaterial material) {
    _qcMaterials.insert(0, material);
    _appendLog('[QC] تمت إضافة مادة ضبط جودة: ${material.name} (${material.lotNumber})');
    _appendAudit(
      action: 'CREATE',
      entityType: 'QCMaterial',
      entityId: material.id,
      newValues: {'name': material.name, 'analyte': material.analyte},
    );
    notifyListeners();
  }

  void updateQCMaterial(QCMaterial updated) {
    final idx = _qcMaterials.indexWhere((m) => m.id == updated.id);
    if (idx == -1) return;
    _qcMaterials[idx] = updated;
    _appendAudit(
      action: 'UPDATE',
      entityType: 'QCMaterial',
      entityId: updated.id,
      newValues: {'name': updated.name, 'mean': updated.targetMean, 'sd': updated.targetSD},
    );
    notifyListeners();
  }

  bool deleteQCMaterial(String id) {
    final isUsed = _deviceQC.values.expand((r) => r).any((r) => r.qcMaterialId == id);
    if (isUsed) return false;
    final idx = _qcMaterials.indexWhere((m) => m.id == id);
    if (idx == -1) return false;
    final removed = _qcMaterials.removeAt(idx);
    _appendAudit(
      action: 'DELETE',
      entityType: 'QCMaterial',
      entityId: id,
      oldValues: {'name': removed.name},
    );
    notifyListeners();
    return true;
  }

  void recordQCResult(String deviceId, QCResult result) {
    final existingSameMat = (_deviceQC[deviceId] ?? const <QCResult>[])
        .where((r) => r.qcMaterialId == result.qcMaterialId)
        .toList()
      ..sort((a, b) => b.runDateTime.compareTo(a.runDateTime));
    final material = _qcMaterials.cast<QCMaterial?>().firstWhere(
          (m) => m?.id == result.qcMaterialId,
          orElse: () => null,
        );
    if (material == null) {
      throw Exception('مادة ضبط الجودة (${result.qcMaterialId}) غير معرفة');
    }
    if (material.targetSD <= 0) {
      throw Exception('الانحراف المعياري لمادة ضبط الجودة يجب أن يكون أكبر من صفر');
    }

    final evaluatedRules = List<QCRule>.from(result.violatedRules);
    bool isAccepted = result.isAccepted;

    if (evaluatedRules.isEmpty) {
      final zScore = (result.value - material.targetMean) / material.targetSD;
      final absZ = zScore.abs();

      // 1:3s (rejection) or 1:2s (warning)
      if (absZ > 3.0) {
        evaluatedRules.add(QCRule.rule1_3s);
      } else if (absZ > 2.0) {
        evaluatedRules.add(QCRule.rule1_2s);
      }

      // 2:2s and R:4s evaluated against the immediate previous run of the SAME QC material
      if (existingSameMat.isNotEmpty) {
        final prevZ = (existingSameMat.first.value - material.targetMean) / material.targetSD;
        if ((zScore > 2.0 && prevZ > 2.0) || (zScore < -2.0 && prevZ < -2.0)) {
          evaluatedRules.add(QCRule.rule2_2s);
        }
        if (((zScore > 2.0 && prevZ < -2.0) || (zScore < -2.0 && prevZ > 2.0)) &&
            (zScore - prevZ).abs() > 4.0) {
          evaluatedRules.add(QCRule.ruleR_4s);
        }
      }

      // 4:1s (4 consecutive runs on same side exceeding 1 SD)
      if (absZ > 1.0 && existingSameMat.length >= 3) {
        final last3Z = existingSameMat
            .take(3)
            .map((r) => (r.value - material.targetMean) / material.targetSD)
            .toList();
        final allPos = zScore > 1.0 && last3Z.every((z) => z > 1.0);
        final allNeg = zScore < -1.0 && last3Z.every((z) => z < -1.0);
        if (allPos || allNeg) {
          evaluatedRules.add(QCRule.rule4_1s);
        }
      }

      // 10:x (10 consecutive runs on same side of target mean)
      if (zScore != 0 && existingSameMat.length >= 9) {
        final last9Z = existingSameMat
            .take(9)
            .map((r) => (r.value - material.targetMean) / material.targetSD)
            .toList();
        final allAbove = zScore > 0 && last9Z.every((z) => z > 0);
        final allBelow = zScore < 0 && last9Z.every((z) => z < 0);
        if (allAbove || allBelow) {
          evaluatedRules.add(QCRule.rule10x);
        }
      }

      // 1:2s alone is a Westgard warning; all other violated rules reject the run
      isAccepted = !evaluatedRules.any((r) => r != QCRule.rule1_2s);
    }

    final enrichedResult = QCResult(
      id: result.id,
      qcMaterialId: result.qcMaterialId,
      deviceId: deviceId,
      runDateTime: result.runDateTime,
      value: result.value,
      techId: result.techId,
      violatedRules: evaluatedRules,
      comment: result.comment,
      isAccepted: isAccepted,
    );

    _deviceQC.putIfAbsent(deviceId, () => []).insert(0, enrichedResult);
    _appendLog(
        '[QC] تم تسجيل نتيجة ضبط جودة للجهاز $deviceId - القيمة: ${result.value} (${isAccepted ? "مقبول" : "مرفوض"})');
    _appendAudit(
      action: 'CREATE',
      entityType: 'QCResult',
      entityId: enrichedResult.id,
      newValues: {
        'value': enrichedResult.value,
        'accepted': enrichedResult.isAccepted,
        'violations': evaluatedRules.map((e) => e.code).toList(),
      },
      deviceInfo: deviceId,
    );
    notifyListeners();
  }

  List<QCResult> getQCResults(String deviceId) {
    return List.unmodifiable(_deviceQC[deviceId] ?? const []);
  }

  void overrideQCResult(
    String deviceId,
    String resultId, {
    required bool isAccepted,
    required String comment,
  }) {
    final list = _deviceQC[deviceId];
    if (list == null) return;
    final idx = list.indexWhere((r) => r.id == resultId);
    if (idx == -1) return;
    final old = list[idx];
    list[idx] = QCResult(
      id: old.id,
      qcMaterialId: old.qcMaterialId,
      deviceId: old.deviceId,
      runDateTime: old.runDateTime,
      value: old.value,
      techId: old.techId,
      violatedRules: old.violatedRules,
      comment: comment.trim().isNotEmpty ? comment.trim() : old.comment,
      isAccepted: isAccepted,
    );
    _appendAudit(
      action: 'UPDATE',
      entityType: 'QCResult',
      entityId: resultId,
      oldValues: {'accepted': old.isAccepted},
      newValues: {'accepted': isAccepted, 'comment': comment.trim()},
      deviceInfo: deviceId,
    );
    notifyListeners();
  }

  void deleteQCResult(String deviceId, String resultId) {
    final list = _deviceQC[deviceId];
    if (list == null) return;
    final idx = list.indexWhere((r) => r.id == resultId);
    if (idx == -1) return;
    final removed = list.removeAt(idx);
    _appendAudit(
      action: 'DELETE',
      entityType: 'QCResult',
      entityId: resultId,
      oldValues: {'value': removed.value},
      deviceInfo: deviceId,
    );
    notifyListeners();
  }

  // ==========================================
  // TEST DEFINITIONS CRUD
  // ==========================================

  void addTestDefinition(LabTestDefinition test) {
    _testDefinitions.insert(0, test);
    _appendLog('[CATALOG] تمت إضافة تعريف تحليل: ${test.code} - ${test.nameAr}');
    _appendAudit(
      action: 'CREATE',
      entityType: 'LabTestDefinition',
      entityId: test.id,
      newValues: {'code': test.code, 'nameAr': test.nameAr, 'price': test.basePrice},
    );
    notifyListeners();
  }

  void updateTestDefinition(LabTestDefinition updated) {
    final idx = _testDefinitions.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    final oldPrice = _testDefinitions[idx].basePrice;
    _testDefinitions[idx] = updated;
    _appendLog('[CATALOG] تم تحديث تعريف التحليل: ${updated.code}');
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabTestDefinition',
      entityId: updated.id,
      oldValues: {'price': oldPrice},
      newValues: {'price': updated.basePrice, 'active': updated.isActive},
    );
    notifyListeners();
  }

  void deleteTestDefinition(String id) {
    final idx = _testDefinitions.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final removed = _testDefinitions.removeAt(idx);
    _appendLog('[CATALOG] تم حذف التحليل: ${removed.code}');
    _appendAudit(
      action: 'DELETE',
      entityType: 'LabTestDefinition',
      entityId: id,
      oldValues: {'code': removed.code, 'nameAr': removed.nameAr},
    );
    notifyListeners();
  }

  void syncQuickMedicalTest({
    required String oldName,
    required String newName,
    required String species,
    required double price,
  }) {
    final idx = _testDefinitions.indexWhere(
      (t) => t.nameAr == oldName || t.nameEn == oldName,
    );
    if (idx == -1) {
      addTestDefinition(
        LabTestDefinition(
          id: 'TEST-${DateTime.now().millisecondsSinceEpoch}',
          code: 'VET-${DateTime.now().millisecondsSinceEpoch % 10000}',
          nameAr: newName,
          nameEn: newName,
          category: TestCategory.biochemistry,
          specimenType: SpecimenType.wholeBlood,
          supportedDevices: const ['DEV-CPC-01', 'DEV-CHEM-02'],
          basePrice: price,
          speciesPricing: {species: price},
          referenceRanges: const [],
        ),
      );
      return;
    }
    final existing = _testDefinitions[idx];
    final updatedPricing = Map<String, double>.from(existing.speciesPricing);
    updatedPricing[species] = price;
    updateTestDefinition(
      LabTestDefinition(
        id: existing.id,
        code: existing.code,
        nameAr: newName,
        nameEn: existing.nameEn == oldName ? newName : existing.nameEn,
        category: existing.category,
        specimenType: existing.specimenType,
        defaultUrgency: existing.defaultUrgency,
        supportedDevices: existing.supportedDevices,
        basePrice: price,
        speciesPricing: updatedPricing,
        referenceRanges: existing.referenceRanges,
        preparationAr: existing.preparationAr,
        preparationEn: existing.preparationEn,
        turnaroundTimeHours: existing.turnaroundTimeHours,
        isActive: existing.isActive,
        isPanel: existing.isPanel,
        panelTestIds: existing.panelTestIds,
        loincCode: existing.loincCode,
        snomedCode: existing.snomedCode,
        materialConsumptions: existing.materialConsumptions,
      ),
    );
  }

  void deleteTestDefinitionByName(String name) {
    final clean = name.trim().toLowerCase();
    final idx = _testDefinitions.indexWhere(
      (t) => t.nameAr.trim().toLowerCase() == clean || t.nameEn.trim().toLowerCase() == clean,
    );
    if (idx != -1) {
      deleteTestDefinition(_testDefinitions[idx].id);
    }
  }

  // ==========================================
  // REAGENTS & CONSUMABLES CRUD
  // ==========================================

  void addReagent(LabReagent reagent) {
    _reagents.insert(0, reagent);
    _appendAudit(
      action: 'CREATE',
      entityType: 'LabReagent',
      entityId: reagent.id,
      newValues: {'name': reagent.name, 'qty': reagent.quantityOnHand},
    );
    notifyListeners();
  }

  void updateReagent(LabReagent updated) {
    final idx = _reagents.indexWhere((r) => r.id == updated.id);
    if (idx == -1) return;
    _reagents[idx] = updated;
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabReagent',
      entityId: updated.id,
      newValues: {'qty': updated.quantityOnHand},
    );
    notifyListeners();
  }

  void restockReagent(String id, int addedQuantity, {bool asPacks = false}) {
    final idx = _reagents.indexWhere((r) => r.id == id);
    if (idx == -1 || addedQuantity <= 0) return;
    final r = _reagents[idx];
    final addedUses = asPacks ? (addedQuantity * r.safeUsesPerUnit) : addedQuantity;
    _reagents[idx] = LabReagent(
      id: r.id,
      name: r.name,
      code: r.code,
      manufacturer: r.manufacturer,
      lotNumber: r.lotNumber,
      expiryDate: r.expiryDate,
      quantityOnHand: r.quantityOnHand + addedUses,
      quantityReserved: r.quantityReserved,
      reorderLevel: r.reorderLevel,
      usesPerUnit: r.usesPerUnit,
      unit: r.unit,
      costPerTest: r.costPerTest,
      compatibleDevices: r.compatibleDevices,
      testCodes: r.testCodes,
      storageCondition: r.storageCondition,
    );
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabReagent',
      entityId: r.id,
      oldValues: {'qty': r.quantityOnHand, 'packs': r.packsOnHand},
      newValues: {'qty': r.quantityOnHand + addedUses, 'addedUses': addedUses},
    );
    notifyListeners();
  }

  void deleteReagent(String id) {
    final idx = _reagents.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final removed = _reagents.removeAt(idx);
    _appendAudit(
      action: 'DELETE',
      entityType: 'LabReagent',
      entityId: id,
      oldValues: {'name': removed.name},
    );
    notifyListeners();
  }

  void addConsumable(LabConsumable consumable) {
    _consumables.insert(0, consumable);
    _appendAudit(
      action: 'CREATE',
      entityType: 'LabConsumable',
      entityId: consumable.id,
      newValues: {'name': consumable.name, 'qty': consumable.quantityOnHand},
    );
    notifyListeners();
  }

  void updateConsumable(LabConsumable updated) {
    final idx = _consumables.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return;
    _consumables[idx] = updated;
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabConsumable',
      entityId: updated.id,
      newValues: {'qty': updated.quantityOnHand},
    );
    notifyListeners();
  }

  void restockConsumable(String id, int addedQuantity) {
    final idx = _consumables.indexWhere((c) => c.id == id);
    if (idx == -1 || addedQuantity <= 0) return;
    final c = _consumables[idx];
    _consumables[idx] = LabConsumable(
      id: c.id,
      name: c.name,
      code: c.code,
      category: c.category,
      quantityOnHand: c.quantityOnHand + addedQuantity,
      reorderLevel: c.reorderLevel,
      usesPerUnit: c.usesPerUnit,
      remainingUsesInCurrentUnit: c.quantityOnHand <= 0 ? c.usesPerUnit : c.remainingUsesInCurrentUnit,
      unit: c.unit,
      unitCost: c.unitCost,
      supplierId: c.supplierId,
    );
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabConsumable',
      entityId: c.id,
      oldValues: {'qty': c.quantityOnHand},
      newValues: {'qty': c.quantityOnHand + addedQuantity},
    );
    notifyListeners();
  }

  void deleteConsumable(String id) {
    final idx = _consumables.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final removed = _consumables.removeAt(idx);
    _appendAudit(
      action: 'DELETE',
      entityType: 'LabConsumable',
      entityId: id,
      oldValues: {'name': removed.name},
    );
    notifyListeners();
  }

  // ==========================================
  // LAB BRANCHES CRUD
  // ==========================================

  void addBranch(LabBranch branch) {
    _branches.add(branch);
    _appendAudit(
      action: 'CREATE',
      entityType: 'LabBranch',
      entityId: branch.id,
      newValues: {'nameAr': branch.nameAr, 'code': branch.code},
    );
    notifyListeners();
  }

  void updateBranch(LabBranch updated) {
    final idx = _branches.indexWhere((b) => b.id == updated.id);
    if (idx == -1) return;
    _branches[idx] = updated;
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabBranch',
      entityId: updated.id,
      newValues: {'nameAr': updated.nameAr, 'isActive': updated.isActive},
    );
    notifyListeners();
  }

  void toggleBranchStatus(String id) {
    final idx = _branches.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    final b = _branches[idx];
    _branches[idx] = LabBranch(
      id: b.id,
      nameAr: b.nameAr,
      nameEn: b.nameEn,
      code: b.code,
      address: b.address,
      phone: b.phone,
      email: b.email,
      managerName: b.managerName,
      deviceIds: b.deviceIds,
      testCodes: b.testCodes,
      isMainLab: b.isMainLab,
      isActive: !b.isActive,
      timeZone: b.timeZone,
    );
    _appendAudit(
      action: 'UPDATE',
      entityType: 'LabBranch',
      entityId: b.id,
      oldValues: {'isActive': b.isActive},
      newValues: {'isActive': !b.isActive},
    );
    notifyListeners();
  }

  bool deleteBranch(String id) {
    final idx = _branches.indexWhere((b) => b.id == id);
    if (idx == -1) return false;
    if (_branches[idx].isMainLab) {
      _appendLog('[SYSTEM] رفض حذف فرع المختبر الرئيسي (${_branches[idx].nameAr}).');
      return false;
    }
    final removed = _branches.removeAt(idx);
    _appendAudit(
      action: 'DELETE',
      entityType: 'LabBranch',
      entityId: id,
      oldValues: {'nameAr': removed.nameAr},
    );
    notifyListeners();
    return true;
  }

  // ==========================================
  // REPORTS HISTORY
  // ==========================================

  void recordGeneratedReport({
    required String name,
    required String orderId,
    required String template,
    required String format,
    required String size,
  }) {
    final now = DateTime.now();
    final dateStr =
        '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _generatedReports.insert(0, {
      'name': name,
      'order': orderId,
      'template': template,
      'format': format,
      'date': dateStr,
      'size': size,
    });
    _appendAudit(
      action: 'PRINT',
      entityType: 'LabReport',
      entityId: orderId,
      newValues: {'format': format, 'template': template},
    );
    notifyListeners();
  }

  void deleteGeneratedReport(int index) {
    if (index < 0 || index >= _generatedReports.length) return;
    final removed = _generatedReports.removeAt(index);
    _appendAudit(
      action: 'DELETE',
      entityType: 'LabReport',
      entityId: removed['order'] ?? 'REPORT',
      oldValues: {'name': removed['name']},
    );
    notifyListeners();
  }

  // ==========================================
  // STATISTICS & KPIs
  // ==========================================

  LabKPIs get kpis {
    final active = _orders.where((o) => _invoiceMetadata[o.invoiceId]?.paymentStatus != 'ملغاة').toList();
    final totalOrders = active.length;
    final pendingOrders =
        active.where((o) => o.status == SampleStatus.pendingDevice).length;
    final completedOrders =
        active.where((o) => o.status == SampleStatus.pendingApproval).length;
    final verifiedOrders =
        active.where((o) => o.status == SampleStatus.approved && o.hasReportableResults).length;

    final verifiedWithTimes = active
        .where((o) => o.status == SampleStatus.approved && o.approvedAt != null);
    double avgTurnaroundHours = 0.0;
    if (verifiedWithTimes.isNotEmpty) {
      final totalHours = verifiedWithTimes.fold<double>(
        0,
        (sum, o) {
          final received = DateTime.tryParse(o.intakeDetails['receivedAt']?.toString() ?? '');
          final mins = o.approvedAt!.difference(received ?? o.orderDate).inMinutes;
          return sum + (mins < 0 ? 0 : mins) / 60.0;
        },
      );
      avgTurnaroundHours = totalHours / verifiedWithTimes.length;
    }

    double revenue = 0.0;
    int totalTestsPerformed = 0;
    final Map<String, int> testsByCategory = {};
    final Map<String, int> testsBySpecies = {};
    final Map<String, int> ordersByDevice = {};

    for (final o in active) {
      if (o.status != SampleStatus.rejected && !o.isIntakePlaceholder) {
        revenue += o.testPrice;
      }
      if (!o.hasReportableResults || o.status == SampleStatus.rejected) continue;
      totalTestsPerformed += o.results.length;
      testsByCategory[o.testCategory] =
          (testsByCategory[o.testCategory] ?? 0) + o.results.length;
      final species =
          o.patientInfo?.species ?? o.speciesOrType.split(' - ').first;
      testsBySpecies[species] = (testsBySpecies[species] ?? 0) + 1;
      ordersByDevice[o.deviceName] = (ordersByDevice[o.deviceName] ?? 0) + 1;
    }

    final qcViolations =
        _deviceQC.values.expand((q) => q).where((q) => q.hasViolation).length;
    final rejectedSamples =
        active.where((o) => o.status == SampleStatus.rejected).length;

    final totalDevices = _devices.length;
    final onlineDevices =
        _devices.where((d) => d.status == DeviceStatus.connected).length;
    final deviceUtilization =
        totalDevices > 0 ? (onlineDevices / totalDevices * 100) : 0.0;

    return LabKPIs(
      totalOrders: totalOrders,
      pendingOrders: pendingOrders,
      completedOrders: completedOrders,
      verifiedOrders: verifiedOrders,
      avgTurnaroundHours: avgTurnaroundHours,
      revenue: revenue,
      totalTestsPerformed: totalTestsPerformed,
      testsByCategory: testsByCategory,
      testsBySpecies: testsBySpecies,
      ordersByDevice: ordersByDevice,
      qcViolations: qcViolations,
      rejectedSamples: rejectedSamples,
      deviceUtilization: deviceUtilization,
    );
  }

  Map<String, dynamic> _toJson() => {
    'orders': _orders.map(_orderToJson).toList(),
    'consumedSampleIds': _reagentDeductedOrderIds.toList(),
    'receivedSupplyOrderIds': _receivedSupplyOrderIds.toList(),
    'reagents': _reagents
        .map((r) => {
              'id': r.id,
              'name': r.name,
              'code': r.code,
              'manufacturer': r.manufacturer,
              'lotNumber': r.lotNumber,
              'expiryDate': r.expiryDate.toIso8601String(),
              'quantityOnHand': r.quantityOnHand,
              'quantityReserved': r.quantityReserved,
              'reorderLevel': r.reorderLevel,
              'usesPerUnit': r.usesPerUnit,
              'unit': r.unit,
              'costPerTest': r.costPerTest,
              'compatibleDevices': r.compatibleDevices,
              'testCodes': r.testCodes,
              'storageCondition': r.storageCondition,
            })
        .toList(),
    'testDefConsumptions': {
      for (final td in _testDefinitions)
        if (td.materialConsumptions.isNotEmpty) td.id: td.materialConsumptions,
    },
    'consumables': _consumables
        .map((c) => {
              'id': c.id,
              'name': c.name,
              'code': c.code,
              'category': c.category,
              'quantityOnHand': c.quantityOnHand,
              'reorderLevel': c.reorderLevel,
              'usesPerUnit': c.usesPerUnit,
              'remainingUsesInCurrentUnit': c.remainingUsesInCurrentUnit,
              'unit': c.unit,
              'unitCost': c.unitCost,
              'supplierId': c.supplierId,
            })
        .toList(),
    'branches': _branches
        .map((b) => {
              'id': b.id,
              'nameAr': b.nameAr,
              'nameEn': b.nameEn,
              'code': b.code,
              'address': b.address,
              'phone': b.phone,
              'email': b.email,
              'managerName': b.managerName,
              'deviceIds': b.deviceIds,
              'testCodes': b.testCodes,
              'isMainLab': b.isMainLab,
              'isActive': b.isActive,
              'timeZone': b.timeZone,
            })
        .toList(),
    'invoiceMetadata': _invoiceMetadata.map((k, v) => MapEntry(k, {
          'customerName': v.customerName,
          'customerPhone': v.customerPhone,
          'referenceVetClinic': v.referenceVetClinic,
          'paymentStatus': v.paymentStatus,
          'region': v.region,
          'sourceMode': v.sourceMode,
        })),
    'auditLogs': _auditLogs
        .map((a) => {
              'id': a.id,
              'timestamp': a.timestamp.toIso8601String(),
              'userId': a.userId,
              'userName': a.userName,
              'action': a.action,
              'entityType': a.entityType,
              'entityId': a.entityId,
              'deviceInfo': a.deviceInfo,
              'oldValues': a.oldValues,
              'newValues': a.newValues,
            })
        .toList(),
    'devices': _devices
        .map((d) => {
              'id': d.id,
              'name': d.name,
              'type': d.type.name,
              'protocol': d.protocol.name,
              'address': d.address,
              'baudRate': d.baudRate,
              'listenOn': d.listenOn,
              'status': DeviceStatus.disconnected.name,
              'lastSync': d.lastSync?.toIso8601String(),
              'supportedParameters': d.supportedParameters,
            })
        .toList(),
    'qcMaterials': _qcMaterials
        .map((m) => {
              'id': m.id,
              'name': m.name,
              'lotNumber': m.lotNumber,
              'type': m.type.name,
              'analyte': m.analyte,
              'targetMean': m.targetMean,
              'targetSD': m.targetSD,
              'expiryDate': m.expiryDate.toIso8601String(),
              'openedDate': m.openedDate.toIso8601String(),
              'manufacturer': m.manufacturer,
              'level': m.level,
              'isActive': m.isActive,
            })
        .toList(),
    'deviceQC': _deviceQC.map((devId, list) => MapEntry(
          devId,
          list
              .map((q) => {
                    'id': q.id,
                    'qcMaterialId': q.qcMaterialId,
                    'deviceId': q.deviceId,
                    'runDateTime': q.runDateTime.toIso8601String(),
                    'value': q.value,
                    'techId': q.techId,
                    'violatedRules': q.violatedRules.map((r) => r.name).toList(),
                    'comment': q.comment,
                    'isAccepted': q.isAccepted,
                  })
              .toList(),
        )),
    'testDefinitions': _testDefinitions
        .map((td) => {
              'id': td.id,
              'code': td.code,
              'nameAr': td.nameAr,
              'nameEn': td.nameEn,
              'category': td.category.name,
              'specimenType': td.specimenType.name,
              'defaultUrgency': td.defaultUrgency.name,
              'supportedDevices': td.supportedDevices,
              'basePrice': td.basePrice,
              'speciesPricing': td.speciesPricing,
              'referenceRanges': td.referenceRanges
                  .map((rr) => {
                        'species': rr.species,
                        'minValue': rr.minValue,
                        'maxValue': rr.maxValue,
                        'unit': rr.unit,
                        'criticalLow': rr.criticalLow,
                        'criticalHigh': rr.criticalHigh,
                        'ageGroup': rr.ageGroup,
                        'gender': rr.gender,
                      })
                  .toList(),
              'preparationAr': td.preparationAr,
              'preparationEn': td.preparationEn,
              'turnaroundTimeHours': td.turnaroundTimeHours,
              'isActive': td.isActive,
              'isPanel': td.isPanel,
              'panelTestIds': td.panelTestIds,
              'loincCode': td.loincCode,
              'snomedCode': td.snomedCode,
              'materialConsumptions': td.materialConsumptions,
            })
        .toList(),
    'consoleLogs': _consoleLogs.take(200).toList(),
    'generatedReports': _generatedReports,
  };

  Map<String, dynamic> _orderToJson(LabSampleOrder o) => {
    'id': o.id,
    'barcode': o.barcode,
    'invoiceId': o.invoiceId,
    'patientName': o.patientName,
    'speciesOrType': o.speciesOrType,
    'doctorName': o.doctorName,
    'testCategory': o.testCategory,
    'deviceName': o.deviceName,
    'orderDate': o.orderDate.toIso8601String(),
    'status': o.status.name,
    'pathologistNotes': o.pathologistNotes,
    'approvedBy': o.approvedBy,
    'approvedAt': o.approvedAt?.toIso8601String(),
    'testPrice': o.testPrice,
    'reportTemplateType': o.reportTemplateType,
    'structuredData': o.structuredData,
    'intakeDetails': o.intakeDetails,
    'simulatedResults': o.simulatedResults,
    'patientInfo': o.patientInfo == null
        ? null
        : {
            'animalName': o.patientInfo!.animalName,
            'species': o.patientInfo!.species,
            'breed': o.patientInfo!.breed,
            'age': o.patientInfo!.age,
            'gender': o.patientInfo!.gender,
            'weight': o.patientInfo!.weight,
            'chipNumber': o.patientInfo!.chipNumber,
            'region': o.patientInfo!.region,
            'animalScope': o.patientInfo!.animalScope,
            'headCount': o.patientInfo!.headCount,
          },
    'results': o.results
        .map((p) => {
              'code': p.code,
              'nameAr': p.nameAr,
              'nameEn': p.nameEn,
              'value': p.value,
              'unit': p.unit,
              'minRef': p.minRef,
              'maxRef': p.maxRef,
              'notes': p.notes,
              'groupName': p.groupName,
              'textResult': p.textResult,
              'statusLabel': p.statusLabel,
            })
        .toList(),
  };

  void saveWorkspace() => AppStorageService.instance.scheduleSave(_storageKey, _toJson);
  void reloadWorkspace() {
    _restore();

    super.notifyListeners();
  }
  void _restore() {
    final saved = AppStorageService.instance.readMap(_storageKey);
    if (saved == null) return;

    final rawOrders = saved['orders'];
    if (rawOrders is List) {
      _orders
        ..clear()
        ..addAll(rawOrders.whereType<Map>().map((m) {
              final rawInfo = m['patientInfo'];
              final pInfo = rawInfo is Map
                  ? VetPatientInfo(
                      animalName: rawInfo['animalName']?.toString() ?? '',
                      species: rawInfo['species']?.toString() ?? '',
                      breed: rawInfo['breed']?.toString() ?? '',
                      age: rawInfo['age']?.toString() ?? '',
                      gender: rawInfo['gender']?.toString() ?? '',
                      weight: rawInfo['weight']?.toString() ?? '',
                      chipNumber: rawInfo['chipNumber']?.toString(),
                      region: rawInfo['region']?.toString(),
                      animalScope: rawInfo['animalScope']?.toString() ?? 'single',
                      headCount: SafeCast.toInt(rawInfo['headCount'], 1),
                    )
                  : null;
              final rawParams = m['results'] as List? ?? const [];
              final rawSd = m['structuredData'];
              return LabSampleOrder(
                id: m['id']?.toString() ?? '',
                barcode: m['barcode']?.toString() ?? '',
                invoiceId: m['invoiceId']?.toString() ?? '',
                patientName: m['patientName']?.toString() ?? '',
                speciesOrType: m['speciesOrType']?.toString() ?? '',
                doctorName: m['doctorName']?.toString() ?? '',
                testCategory: m['testCategory']?.toString() ?? '',
                deviceName: m['deviceName']?.toString() ?? '',
                orderDate: DateTime.tryParse(m['orderDate']?.toString() ?? '') ?? DateTime.now(),
                status: SampleStatus.values.firstWhere(
                  (s) => s.name == m['status'],
                  orElse: () => SampleStatus.pendingDevice,
                ),
                pathologistNotes: m['pathologistNotes']?.toString(),
                approvedBy: m['approvedBy']?.toString(),
                approvedAt: m['approvedAt'] != null ? DateTime.tryParse(m['approvedAt'].toString()) : null,
                testPrice: SafeCast.toDouble(m['testPrice']),
                reportTemplateType: m['reportTemplateType']?.toString(),
                structuredData: rawSd is Map ? Map<String, dynamic>.from(rawSd) : null,
                intakeDetails: m['intakeDetails'] is Map ? Map<String, dynamic>.from(m['intakeDetails'] as Map) : const {},
                simulatedResults: m['simulatedResults'] == true,
                patientInfo: pInfo,
                results: rawParams.whereType<Map>().map((p) => TestResultParameter(
                      code: p['code']?.toString() ?? '',
                      nameAr: p['nameAr']?.toString() ?? '',
                      nameEn: p['nameEn']?.toString() ?? '',
                      value: SafeCast.toDouble(p['value']),
                      unit: p['unit']?.toString() ?? '',
                      minRef: SafeCast.toDouble(p['minRef']),
                      maxRef: SafeCast.toDouble(p['maxRef']),
                      notes: p['notes']?.toString(),
                      groupName: p['groupName']?.toString(),
                      textResult: p['textResult']?.toString(),
                      statusLabel: p['statusLabel']?.toString(),
                    )).toList(),
              );
            }));
    }

    final rawReagents = saved['reagents'];
    final consumedIds = saved['consumedSampleIds'];
    final receivedIds = saved['receivedSupplyOrderIds'];
    if (receivedIds is List) _receivedSupplyOrderIds..clear()..addAll(receivedIds.whereType<String>());
    _reagentDeductedOrderIds
      ..clear()
      ..addAll(consumedIds is List
          ? consumedIds.whereType<String>()
          : _orders.where((order) => order.status == SampleStatus.approved).map((order) => order.id));
    if (rawReagents is List) {
      _reagents
        ..clear()
        ..addAll(rawReagents.whereType<Map>().map((m) => LabReagent(
              id: m['id']?.toString() ?? '',
              name: m['name']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              manufacturer: m['manufacturer']?.toString() ?? '',
              lotNumber: m['lotNumber']?.toString() ?? '',
              expiryDate: DateTime.tryParse(m['expiryDate']?.toString() ?? '') ?? DateTime.now(),
              quantityOnHand: SafeCast.toInt(m['quantityOnHand']),
              quantityReserved: SafeCast.toInt(m['quantityReserved']),
              reorderLevel: SafeCast.toInt(m['reorderLevel'], 5),
              usesPerUnit: SafeCast.toInt(m['usesPerUnit'], 25),
              unit: m['unit']?.toString() ?? 'عبوة',
              costPerTest: SafeCast.toDouble(m['costPerTest']),
              compatibleDevices: ((m['compatibleDevices'] as List?) ?? const []).map((e) => e.toString()).toList(),
              testCodes: ((m['testCodes'] as List?) ?? const []).map((e) => e.toString()).toList(),
              storageCondition: m['storageCondition']?.toString() ?? '',
            )));
    }

    final rawConsumptions = saved['testDefConsumptions'];
    if (rawConsumptions is Map) {
      for (int i = 0; i < _testDefinitions.length; i++) {
        final td = _testDefinitions[i];
        final list = rawConsumptions[td.id];
        if (list is List) {
          _testDefinitions[i] = LabTestDefinition(
            id: td.id,
            code: td.code,
            nameAr: td.nameAr,
            nameEn: td.nameEn,
            category: td.category,
            specimenType: td.specimenType,
            defaultUrgency: td.defaultUrgency,
            supportedDevices: td.supportedDevices,
            basePrice: td.basePrice,
            speciesPricing: td.speciesPricing,
            referenceRanges: td.referenceRanges,
            preparationAr: td.preparationAr,
            preparationEn: td.preparationEn,
            turnaroundTimeHours: td.turnaroundTimeHours,
            isActive: td.isActive,
            isPanel: td.isPanel,
            panelTestIds: td.panelTestIds,
            loincCode: td.loincCode,
            snomedCode: td.snomedCode,
            materialConsumptions: list
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList(),
          );
        }
      }
    }

    final rawCons = saved['consumables'];
    if (rawCons is List) {
      _consumables
        ..clear()
        ..addAll(rawCons.whereType<Map>().map((m) => LabConsumable(
              id: m['id']?.toString() ?? '',
              name: m['name']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              category: m['category']?.toString() ?? '',
              quantityOnHand: SafeCast.toInt(m['quantityOnHand']),
              reorderLevel: SafeCast.toInt(m['reorderLevel'], 5),
              usesPerUnit: SafeCast.toInt(m['usesPerUnit'], 1),
              remainingUsesInCurrentUnit: m['remainingUsesInCurrentUnit'] != null
                  ? SafeCast.toInt(m['remainingUsesInCurrentUnit'])
                  : null,
              unit: m['unit']?.toString() ?? 'box',
              unitCost: SafeCast.toDouble(m['unitCost']),
              supplierId: m['supplierId']?.toString(),
            )));
    }

    final rawBranches = saved['branches'];
    if (rawBranches is List) {
      _branches
        ..clear()
        ..addAll(rawBranches.whereType<Map>().map((m) => LabBranch(
              id: m['id']?.toString() ?? '',
              nameAr: m['nameAr']?.toString() ?? '',
              nameEn: m['nameEn']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              address: m['address']?.toString() ?? '',
              phone: m['phone']?.toString() ?? '',
              email: m['email']?.toString() ?? '',
              managerName: m['managerName']?.toString() ?? '',
              deviceIds: ((m['deviceIds'] as List?) ?? const []).map((e) => e.toString()).toList(),
              testCodes: ((m['testCodes'] as List?) ?? const []).map((e) => e.toString()).toList(),
              isMainLab: m['isMainLab'] == true,
              isActive: m['isActive'] != false,
              timeZone: m['timeZone']?.toString(),
            )));
    }

    final rawMeta = saved['invoiceMetadata'];
    if (rawMeta is Map) {
      _invoiceMetadata.clear();
      rawMeta.forEach((key, value) {
        if (value is Map) {
          _invoiceMetadata[key.toString()] = _InvoiceMetadata(
            customerName: value['customerName']?.toString() ?? '',
            customerPhone: value['customerPhone']?.toString() ?? '',
            referenceVetClinic: value['referenceVetClinic']?.toString(),
            paymentStatus: value['paymentStatus']?.toString() ?? 'مدفوعة',
            region: value['region']?.toString(),
            sourceMode: value['sourceMode']?.toString(),
          );
        }
      });
    }

    final rawLogs = saved['auditLogs'];
    if (rawLogs is List) {
      _auditLogs
        ..clear()
        ..addAll(rawLogs.whereType<Map>().map((m) => LabAuditLog(
              id: m['id']?.toString() ?? '',
              timestamp: DateTime.tryParse(m['timestamp']?.toString() ?? '') ?? DateTime.now(),
              userId: m['userId']?.toString() ?? '',
              userName: m['userName']?.toString() ?? '',
              action: m['action']?.toString() ?? '',
              entityType: m['entityType']?.toString() ?? '',
              entityId: m['entityId']?.toString() ?? '',
              deviceInfo: m['deviceInfo']?.toString() ?? 'ERP-LIS',
              oldValues: m['oldValues'] is Map ? Map<String, dynamic>.from(m['oldValues'] as Map) : const {},
              newValues: m['newValues'] is Map ? Map<String, dynamic>.from(m['newValues'] as Map) : const {},
            )));
    }

    final devicesBeforeRestore = {for (final d in _devices) d.id: d};
    final rawDevices = saved['devices'];
    if (rawDevices is List) {
      _devices
        ..clear()
        ..addAll(rawDevices.whereType<Map>().map((m) => LabDevice(
              id: m['id']?.toString() ?? '',
              name: m['name']?.toString() ?? '',
              type: LabDeviceType.values.firstWhere(
                (t) => t.name == m['type'],
                orElse: () => LabDeviceType.cpc,
              ),
              protocol: ConnectionProtocol.values.firstWhere(
                (p) => p.name == m['protocol'],
                orElse: () => ConnectionProtocol.tcpIp,
              ),
              address: m['address']?.toString() ?? '',
              baudRate: SafeCast.toInt(m['baudRate'], 9600),
              listenOn: m['listenOn']?.toString(),
              status: _connections.containsKey(m['id'])
                  ? devicesBeforeRestore[m['id']]?.status ?? DeviceStatus.disconnected
                  : DeviceStatus.disconnected,
              lastSync: m['lastSync'] != null ? DateTime.tryParse(m['lastSync'].toString()) : null,
              supportedParameters: ((m['supportedParameters'] as List?) ?? const []).map((e) => e.toString()).toList(),
            )));
    }

    for (final id in _connections.keys.toList()) {
      final old = devicesBeforeRestore[id];
      final current = _devices.where((d)=>d.id==id).firstOrNull;
      if (current == null || old == null || old.address!=current.address ||
          old.listenOn!=current.listenOn || old.protocol!=current.protocol) {
        unawaited(disconnectAnalyzer(id));
      }
    }
    final rawQcMats = saved['qcMaterials'];
    if (rawQcMats is List) {
      _qcMaterials
        ..clear()
        ..addAll(rawQcMats.whereType<Map>().map((m) => QCMaterial(
              id: m['id']?.toString() ?? '',
              name: m['name']?.toString() ?? '',
              lotNumber: m['lotNumber']?.toString() ?? '',
              type: QCMaterialType.values.firstWhere(
                (t) => t.name == m['type'],
                orElse: () => QCMaterialType.values.first,
              ),
              analyte: m['analyte']?.toString() ?? '',
              targetMean: SafeCast.toDouble(m['targetMean']),
              targetSD: SafeCast.toDouble(m['targetSD'], 1.0),
              expiryDate: DateTime.tryParse(m['expiryDate']?.toString() ?? '') ?? DateTime.now(),
              openedDate: DateTime.tryParse(m['openedDate']?.toString() ?? '') ?? DateTime.now(),
              manufacturer: m['manufacturer']?.toString() ?? '',
              level: m['level']?.toString() ?? 'Level 1',
              isActive: m['isActive'] != false,
            )));
    }

    final rawDevQc = saved['deviceQC'];
    if (rawDevQc is Map) {
      _deviceQC.clear();
      rawDevQc.forEach((devId, list) {
        if (list is List) {
          _deviceQC[devId.toString()] = list.whereType<Map>().map((q) {
            final rules = ((q['violatedRules'] as List?) ?? const [])
                .map((rn) => QCRule.values.where((r) => r.name == rn.toString()).firstOrNull)
                .whereType<QCRule>()
                .toList();
            return QCResult(
              id: q['id']?.toString() ?? '',
              qcMaterialId: q['qcMaterialId']?.toString() ?? '',
              deviceId: q['deviceId']?.toString() ?? devId.toString(),
              runDateTime: DateTime.tryParse(q['runDateTime']?.toString() ?? '') ?? DateTime.now(),
              value: SafeCast.toDouble(q['value']),
              techId: q['techId']?.toString(),
              violatedRules: rules,
              comment: q['comment']?.toString(),
              isAccepted: q['isAccepted'] != false,
            );
          }).toList();
        }
      });
    }

    final rawTestDefs = saved['testDefinitions'];
    if (rawTestDefs is List) {
      _testDefinitions
        ..clear()
        ..addAll(rawTestDefs.whereType<Map>().map((m) => LabTestDefinition(
              id: m['id']?.toString() ?? '',
              code: m['code']?.toString() ?? '',
              nameAr: m['nameAr']?.toString() ?? '',
              nameEn: m['nameEn']?.toString() ?? '',
              category: TestCategory.values.firstWhere(
                (c) => c.name == m['category'],
                orElse: () => TestCategory.hematology,
              ),
              specimenType: SpecimenType.values.firstWhere(
                (s) => s.name == m['specimenType'],
                orElse: () => SpecimenType.values.first,
              ),
              defaultUrgency: TestUrgency.values.firstWhere(
                (u) => u.name == m['defaultUrgency'],
                orElse: () => TestUrgency.routine,
              ),
              supportedDevices: ((m['supportedDevices'] as List?) ?? const []).map((e) => e.toString()).toList(),
              basePrice: SafeCast.toDouble(m['basePrice']),
              speciesPricing: m['speciesPricing'] is Map
                  ? (m['speciesPricing'] as Map).map((k, v) => MapEntry(k.toString(), SafeCast.toDouble(v)))
                  : const {},
              referenceRanges: ((m['referenceRanges'] as List?) ?? const [])
                  .whereType<Map>()
                  .map((rr) => SpeciesReferenceRange(
                        species: rr['species']?.toString() ?? '',
                        minValue: SafeCast.toDouble(rr['minValue']),
                        maxValue: SafeCast.toDouble(rr['maxValue']),
                        unit: rr['unit']?.toString() ?? '',
                        criticalLow: rr['criticalLow'] != null ? SafeCast.toDouble(rr['criticalLow']) : null,
                        criticalHigh: rr['criticalHigh'] != null ? SafeCast.toDouble(rr['criticalHigh']) : null,
                        ageGroup: rr['ageGroup']?.toString(),
                        gender: rr['gender']?.toString(),
                      ))
                  .toList(),
              preparationAr: m['preparationAr']?.toString(),
              preparationEn: m['preparationEn']?.toString(),
              turnaroundTimeHours: SafeCast.toInt(m['turnaroundTimeHours'], 2),
              isActive: m['isActive'] != false,
              isPanel: m['isPanel'] == true,
              panelTestIds: ((m['panelTestIds'] as List?) ?? const []).map((e) => e.toString()).toList(),
              loincCode: m['loincCode']?.toString(),
              snomedCode: m['snomedCode']?.toString(),
              materialConsumptions: ((m['materialConsumptions'] as List?) ?? const [])
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList(),
            )));
    }

    final rawConsole = saved['consoleLogs'];
    if (rawConsole is List) {
      _consoleLogs
        ..clear()
        ..addAll(rawConsole.map((e) => e.toString()));
    }

    final rawReports = saved['generatedReports'];
    if (rawReports is List) {
      _generatedReports
        ..clear()
        ..addAll(rawReports.whereType<Map>().map(
              (m) => m.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')),
            ));
    }
  }
}
