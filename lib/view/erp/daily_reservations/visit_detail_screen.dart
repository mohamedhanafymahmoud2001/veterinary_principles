import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/barcode_scanner_widgets.dart';
import '../../../compnanet/invoice_journey_tracker.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/invoice_settlement_service.dart';
import '../../../services/lab_erp_workflow.dart';
import '../erp_shared_widgets.dart';
import '../invoices/tax_invoice_receipt_dialog.dart';

// ═══════════════════════════════════════════════════════════
//  MODELS
// ═══════════════════════════════════════════════════════════

class VitalSign {
  final int id;
  final String examinationType;
  final double deviceReading;
  final String standardUnit;
  double cost;
  VitalSign({required this.id, required this.examinationType, required this.deviceReading, required this.standardUnit, required this.cost});
}

class MedicalDiagnosis {
  final int id;
  final String examinationType;
  final String medicalDiagnosis;
  double cost;
  MedicalDiagnosis({required this.id, required this.examinationType, required this.medicalDiagnosis, required this.cost});
}

class PharmacyTreatment {
  final int id;
  final String product;
  final String barcode;
  final String sku;
  final double quantity;
  final double doseAmount;
  final int doseTimes;
  final double duration;
  final String durationType;
  double cost;
  PharmacyTreatment({
    required this.id,
    required this.product,
    this.barcode = '',
    this.sku = '',
    required this.quantity,
    required this.doseAmount,
    required this.doseTimes,
    required this.duration,
    required this.durationType,
    required this.cost,
  });
}

class MixtureItem {
  final int id;
  final String product;
  final String barcode;
  final String sku;
  final String mixtureName;
  final double quantity;
  final double doseAmount;
  final double dosePerTime;
  final int doseTimes;
  final double duration;
  final String durationType;
  double cost;
  MixtureItem({
    required this.id,
    required this.product,
    this.barcode = '',
    this.sku = '',
    this.mixtureName = '',
    required this.quantity,
    required this.doseAmount,
    required this.dosePerTime,
    required this.doseTimes,
    required this.duration,
    required this.durationType,
    required this.cost,
  });
}

class MedicalOperation {
  final int id;
  final String operationType;
  final String operationDate;
  final String operationStatus;
  double cost;
  MedicalOperation({required this.id, required this.operationType, required this.operationDate, required this.operationStatus, required this.cost});
}

class LabTest {
  final int id;
  final String mainCategory;
  final String medicalTest;
  double price;
  final String? orderId;
  LabTest({required this.id, required this.mainCategory, required this.medicalTest, required this.price, this.orderId});
}

class Accessory {
  final int id;
  final String name;
  final double quantity;
  final String standardUnit;
  final int times;
  final double dosePerTime;
  double cost;
  Accessory({required this.id, required this.name, required this.quantity, required this.standardUnit, required this.times, required this.dosePerTime, required this.cost});
}

class Vaccination {
  final int id;
  final String vaccineType;
  final String vaccineStrength;
  final double quantity;
  final double dosePerTime;
  final int doseTimes;
  final String durationType;
  double cost;
  Vaccination({required this.id, required this.vaccineType, required this.vaccineStrength, required this.quantity, required this.dosePerTime, required this.doseTimes, required this.durationType, required this.cost});
}

// ═══════════════════════════════════════════════════════════
//  MAIN SCREEN
// ═══════════════════════════════════════════════════════════

class VisitDetailScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onGoToLab;
  final VoidCallback? onOpenPharmacy;
  final void Function(
    String route, {
    Map<String, dynamic>? visitData,
    Map<String, dynamic>? pharmacyOrder,
  })? onNavigateToModule;
  final Map<String, dynamic>? visitData;

  const VisitDetailScreen({
    super.key,
    this.onBack,
    this.onGoToLab,
    this.onOpenPharmacy,
    this.onNavigateToModule,
    this.visitData,
  });

  @override
  State<VisitDetailScreen> createState() => _VisitDetailScreenState();
}

class _VisitDetailScreenState extends State<VisitDetailScreen> {
  String? _activeInvoiceId;

  // ── Visit Info ──────────────────────────────────────────
  String get _visitId => widget.visitData?['id'] != null ? '1231-0981-1209-${widget.visitData!['id'].toString().padLeft(4, '0')}' : '1231-0981-1209-8709';
  String get _visitDate => widget.visitData?['date'] ?? '12 - 7 - 2026';
  final String _labName = 'مختبر المبادئ البيطري';
  final String _labNameEn = 'AL - MABADI VETERINARY LAB';

  // ── Patient / Herd Info (مستخرج ديناميكياً لمنع ظهور بيانات كلب افتراضية لقطيع خيل/إبل/أغنام) ──
  Map<String, dynamic> get _patientProfile => VeterinaryProvider.resolveVisitPatientProfile(
        widget.visitData,
        vetProv: context.read<VeterinaryProvider>(),
        fallbackDemoWhenNull: true,
      );

  String get _clientName => _patientProfile['clientName'].toString();
  String get _clientPhone => _patientProfile['clientPhone'].toString();
  String get _reservationNo => _patientProfile['reservationNo'].toString();
  int get _headCount => SafeCast.toInt(_patientProfile['headCount'], 1).clamp(1, 100000);
  String get _animalScope => _patientProfile['animalScope'].toString();
  bool get _isHerd => _patientProfile['isHerd'] == true;
  String get _scopeLabel => _patientProfile['scopeLabel'].toString();
  String get _animalName => _patientProfile['animalName'].toString();
  String get _gender => _patientProfile['gender'].toString();
  String get _species => _patientProfile['species'].toString();
  String get _breed => _patientProfile['breed'].toString();
  String get _birthDate => _patientProfile['birthDate'].toString();
  String get _age => _patientProfile['age'].toString();
  String get _weight => _patientProfile['weight'].toString();
  String get _color => _patientProfile['color'].toString();

  // ── Section Data ────────────────────────────────────────
  final List<VitalSign> _vitalSigns = [
    VitalSign(id: 1, examinationType: 'قياس نبضات القلب', deviceReading: 172, standardUnit: 'BPM', cost: 20),
  ];

  final List<MedicalDiagnosis> _diagnoses = [
    MedicalDiagnosis(
      id: 1,
      examinationType: 'الكشف الأول',
      medicalDiagnosis: 'عرج في الطرف الخلفي الأيسر منذ 5 أيام بعد القفز من مكان مرتفع\nالكلب واع وحالته العامة مستقرة\nوجود عرج متوسط إلى شديد بالطرف الخلفي الأيسر\nألم عند تحريك مفصل الركبة\nتورم بسيط حول مفصل الرباط',
      cost: 10,
    ),
  ];

  final List<PharmacyTreatment> _pharmacyTreatments = [
    PharmacyTreatment(id: 1, product: 'Amoxicillin', quantity: 250, doseAmount: 10, doseTimes: 3, duration: 1291, durationType: 'ساعة', cost: 1291),
  ];

  final List<MixtureItem> _mixtureItems = [
    MixtureItem(id: 1, product: 'Amoxicillin', quantity: 250, doseAmount: 20, dosePerTime: 20, doseTimes: 10, duration: 8, durationType: 'ساعة', cost: 20),
    MixtureItem(id: 2, product: 'Panadol', quantity: 100, doseAmount: 25, dosePerTime: 25, doseTimes: 10, duration: 8, durationType: 'ساعة', cost: 25),
  ];

  final List<MedicalOperation> _operations = [
    MedicalOperation(id: 1, operationType: 'عملية تنظيف قناة الأذن جراحياً', operationDate: '2026 - 12 - 7', operationStatus: 'عملية معلقة', cost: 1100),
  ];

  final List<LabTest> _labTests = [
    LabTest(id: 1, mainCategory: 'تحليل دم', medicalTest: 'نسبة الهيموجلوبين (Hb)', price: 56),
  ];

  final List<Accessory> _accessories = [
    Accessory(id: 1, name: 'قفازات طبية', quantity: 5, standardUnit: 'قطعة', times: 2, dosePerTime: 1, cost: 13),
  ];

  final List<Vaccination> _vaccinations = [];

  // ── Dialog: Vital Sign ──────────────────────────────────
  String? _vsSelectedType;
  final _vsReadingCtrl = TextEditingController();
  final _vsCostCtrl = TextEditingController();

  // ── Dialog: Diagnosis ──────────────────────────────────
  String? _diagSelectedType;
  final _diagDiagCtrl = TextEditingController();
  final _diagCostCtrl = TextEditingController();

  // ── Dialog: Operation ──────────────────────────────────
  String? _opSelectedType;
  String? _opStatusType = 'عملية معلقة';
  DateTime? _opDate;
  final _opCostCtrl = TextEditingController();

  // ── Dialog: Lab Test ───────────────────────────────────
  String? _labSelectedCategory;
  String? _labSelectedTest;
  final _labPriceCtrl = TextEditingController();

  // ── Dialog: Accessory ──────────────────────────────────
  final _accNameCtrl = TextEditingController();
  final _accQtyCtrl = TextEditingController();
  final _accUnitCtrl = TextEditingController();
  final _accTimesCtrl = TextEditingController();
  final _accDoseCtrl = TextEditingController();
  final _accCostCtrl = TextEditingController();

  // ── Dialog: Vaccination ────────────────────────────────
  String? _vacType;
  String? _vacStrength;
  final _vacQtyCtrl = TextEditingController();
  final _vacDoseCtrl = TextEditingController();
  final _vacTimesCtrl = TextEditingController();
  String? _vacDurationType = 'ساعة';
  final _vacCostCtrl = TextEditingController();

  // Lab tests mapping category → tests
  final Map<String, List<String>> _labTestsMap = {
    'تحليل دم': ['نسبة الهيموجلوبين (Hb)', 'تعداد الدم الكامل (CBC)', 'سكر الدم', 'وظائف الكبد'],
    'تحليل بول': ['فحص البول العام', 'زراعة بول', 'كريات دم في البول'],
    'تحليل براز': ['فحص البراز العام', 'بويضات طفيليات'],
    'أشعة سينية': ['أشعة صدر', 'أشعة عظام', 'أشعة مفاصل'],
    'تحليل هرمونات': ['هرمون الغدة الدرقية', 'هرمون التستوستيرون'],
  };

  int _localIdSeq = 100;
  int _nextLocalId() => ++_localIdSeq;

  String? _vacQtyLabel;

  String _unitForVitalSign(String type) {
    if (type.contains('حرارة') || type.contains('سخون')) return '°C';
    if (type.contains('نبض') || type.contains('قلب')) return 'BPM';
    if (type.contains('تنفس')) return 'نفس/دقيقة';
    if (type.contains('وزن')) return 'كجم';
    if (type.contains('ضغط')) return 'mmHg';
    if (type.contains('أكسجين') || type.contains('اكسجين')) return '%';
    return 'وحدة';
  }

  Map<String, dynamic> _serializeClinicalRecord() => {
        'vitals': _vitalSigns
            .map((v) => {
                  'id': v.id,
                  'examinationType': v.examinationType,
                  'deviceReading': v.deviceReading,
                  'standardUnit': v.standardUnit,
                  'cost': v.cost,
                })
            .toList(),
        'diagnoses': _diagnoses
            .map((d) => {
                  'id': d.id,
                  'examinationType': d.examinationType,
                  'medicalDiagnosis': d.medicalDiagnosis,
                  'cost': d.cost,
                })
            .toList(),
        'pharmacyTreatments': _pharmacyTreatments
            .map((p) => {
                  'id': p.id,
                  'product': p.product,
                  'barcode': p.barcode,
                  'sku': p.sku,
                  'quantity': p.quantity,
                  'doseAmount': p.doseAmount,
                  'doseTimes': p.doseTimes,
                  'duration': p.duration,
                  'durationType': p.durationType,
                  'cost': p.cost,
                })
            .toList(),
        'mixtureItems': _mixtureItems
            .map((m) => {
                  'id': m.id,
                  'product': m.product,
                  'barcode': m.barcode,
                  'sku': m.sku,
                  'mixtureName': m.mixtureName,
                  'quantity': m.quantity,
                  'doseAmount': m.doseAmount,
                  'dosePerTime': m.dosePerTime,
                  'doseTimes': m.doseTimes,
                  'duration': m.duration,
                  'durationType': m.durationType,
                  'cost': m.cost,
                })
            .toList(),
        'operations': _operations
            .map((o) => {
                  'id': o.id,
                  'operationType': o.operationType,
                  'operationDate': o.operationDate,
                  'operationStatus': o.operationStatus,
                  'cost': o.cost,
                })
            .toList(),
        'labTests': _labTests
            .map((l) => {
                  'id': l.id,
                  'mainCategory': l.mainCategory,
                  'medicalTest': l.medicalTest,
                  if (l.orderId != null) 'orderId': l.orderId,
                  'price': l.price,
                })
            .toList(),
        'accessories': _accessories
            .map((a) => {
                  'id': a.id,
                  'name': a.name,
                  'quantity': a.quantity,
                  'standardUnit': a.standardUnit,
                  'times': a.times,
                  'dosePerTime': a.dosePerTime,
                  'cost': a.cost,
                })
            .toList(),
        'vaccinations': _vaccinations
            .map((v) => {
                  'id': v.id,
                  'vaccineType': v.vaccineType,
                  'vaccineStrength': v.vaccineStrength,
                  'quantity': v.quantity,
                  'dosePerTime': v.dosePerTime,
                  'doseTimes': v.doseTimes,
                  'durationType': v.durationType,
                  'cost': v.cost,
                })
            .toList(),
      };

  void _hydrateClinicalRecord(Map<String, dynamic> rec) {
    int maxId = _localIdSeq;
    int pickId(dynamic raw) {
      final v = SafeCast.toInt(raw, _nextLocalId());
      if (v > maxId) maxId = v;
      return v;
    }

    if (rec['vitals'] is List) {
      for (final m in (rec['vitals'] as List).whereType<Map>()) {
        _vitalSigns.add(VitalSign(
          id: pickId(m['id']),
          examinationType: (m['examinationType'] ?? '').toString(),
          deviceReading: SafeCast.toDouble(m['deviceReading']),
          standardUnit: (m['standardUnit'] ?? 'وحدة').toString(),
          cost: SafeCast.toDouble(m['cost']),
        ));
      }
    }
    if (rec['diagnoses'] is List) {
      for (final m in (rec['diagnoses'] as List).whereType<Map>()) {
        _diagnoses.add(MedicalDiagnosis(
          id: pickId(m['id']),
          examinationType: (m['examinationType'] ?? '').toString(),
          medicalDiagnosis: (m['medicalDiagnosis'] ?? '').toString(),
          cost: SafeCast.toDouble(m['cost']),
        ));
      }
    }
    if (rec['pharmacyTreatments'] is List) {
      for (final m in (rec['pharmacyTreatments'] as List).whereType<Map>()) {
        _pharmacyTreatments.add(PharmacyTreatment(
          id: pickId(m['id']),
          product: (m['product'] ?? '').toString(),
          barcode: (m['barcode'] ?? '').toString(),
          sku: (m['sku'] ?? '').toString(),
          quantity: SafeCast.toDouble(m['quantity'], 1),
          doseAmount: SafeCast.toDouble(m['doseAmount']),
          doseTimes: SafeCast.toInt(m['doseTimes'], 1),
          duration: SafeCast.toDouble(m['duration'], 1),
          durationType: (m['durationType'] ?? 'يوم').toString(),
          cost: SafeCast.toDouble(m['cost']),
        ));
      }
    }
    if (rec['mixtureItems'] is List) {
      for (final m in (rec['mixtureItems'] as List).whereType<Map>()) {
        _mixtureItems.add(MixtureItem(
          id: pickId(m['id']),
          product: (m['product'] ?? '').toString(),
          barcode: (m['barcode'] ?? '').toString(),
          sku: (m['sku'] ?? '').toString(),
          mixtureName: (m['mixtureName'] ?? '').toString(),
          quantity: SafeCast.toDouble(m['quantity'], 1),
          doseAmount: SafeCast.toDouble(m['doseAmount']),
          dosePerTime: SafeCast.toDouble(m['dosePerTime']),
          doseTimes: SafeCast.toInt(m['doseTimes'], 1),
          duration: SafeCast.toDouble(m['duration'], 1),
          durationType: (m['durationType'] ?? 'يوم').toString(),
          cost: SafeCast.toDouble(m['cost']),
        ));
      }
    }
    if (rec['operations'] is List) {
      for (final m in (rec['operations'] as List).whereType<Map>()) {
        _operations.add(MedicalOperation(
          id: pickId(m['id']),
          operationType: (m['operationType'] ?? '').toString(),
          operationDate: (m['operationDate'] ?? '').toString(),
          operationStatus: (m['operationStatus'] ?? '').toString(),
          cost: SafeCast.toDouble(m['cost']),
        ));
      }
    }
    if (rec['labTests'] is List) {
      for (final m in (rec['labTests'] as List).whereType<Map>()) {
        _labTests.add(LabTest(
          id: pickId(m['id']),
          mainCategory: (m['mainCategory'] ?? '').toString(),
          medicalTest: (m['medicalTest'] ?? '').toString(),
          orderId: m['orderId']?.toString(),
          price: SafeCast.toDouble(m['price']),
        ));
      }
    }
    if (rec['accessories'] is List) {
      for (final m in (rec['accessories'] as List).whereType<Map>()) {
        _accessories.add(Accessory(
          id: pickId(m['id']),
          name: (m['name'] ?? '').toString(),
          quantity: SafeCast.toDouble(m['quantity'], 1),
          standardUnit: (m['standardUnit'] ?? 'وحدة').toString(),
          times: SafeCast.toInt(m['times']),
          dosePerTime: SafeCast.toDouble(m['dosePerTime']),
          cost: SafeCast.toDouble(m['cost']),
        ));
      }
    }
    if (rec['vaccinations'] is List) {
      for (final m in (rec['vaccinations'] as List).whereType<Map>()) {
        _vaccinations.add(Vaccination(
          id: pickId(m['id']),
          vaccineType: (m['vaccineType'] ?? '').toString(),
          vaccineStrength: (m['vaccineStrength'] ?? '').toString(),
          quantity: SafeCast.toDouble(m['quantity'], 1),
          dosePerTime: SafeCast.toDouble(m['dosePerTime']),
          doseTimes: SafeCast.toInt(m['doseTimes'], 1),
          durationType: (m['durationType'] ?? 'يوم').toString(),
          cost: SafeCast.toDouble(m['cost']),
        ));
      }
    }
    _localIdSeq = maxId;
  }

  void _syncClinicalStateAfterDelete({
    String? removeInvoiceItemMatch,
    bool syncPharmacyOrder = false,
  }) {
    final vetProv = context.read<VeterinaryProvider>();
    if (removeInvoiceItemMatch != null &&
        removeInvoiceItemMatch.isNotEmpty &&
        _activeInvoiceId != null &&
        _activeInvoiceId!.isNotEmpty) {
      final remRes = vetProv.removeInvoiceItemByMatchWithDelta(
        _activeInvoiceId!,
        itemName: removeInvoiceItemMatch,
      );
      if (syncPharmacyOrder) {
        vetProv.removeMedicineFromPendingPharmacyOrderByInvoice(
          _activeInvoiceId!,
          removeInvoiceItemMatch,
        );
      } else if (remRes['removed'] == true) {
        final netDelta = SafeCast.toDouble(remRes['netDelta']);
        final vatDelta = SafeCast.toDouble(remRes['vatDelta']);
        if (netDelta < -0.01) {
          try {
            final accProv = context.read<AccountingProvider>();
            if (!accProv.isPeriodClosed(DateTime.now())) {
              accProv.recordInvoiceCreditNoteEntry(
                invoiceId: _activeInvoiceId!,
                clientName: _clientName,
                serviceType: (remRes['removedName'] ?? removeInvoiceItemMatch).toString(),
                netReduction: netDelta.abs(),
                vatReduction: vatDelta.abs(),
                createdBy: 'طبيب العيادة',
              );
            }
          } catch (_) {}
        }
      }
    }
    vetProv.recordVisitClinicalUpdate(
      visitId: widget.visitData?['id'] ?? _reservationNo,
      linkedInvoiceId: _activeInvoiceId,
      vitalsCount: _vitalSigns.length,
      diagnosesCount: _diagnoses.length,
      operationsCount: _operations.length,
      labTestsCount: _labTests.length,
      pharmacyCount: _pharmacyTreatments.length + _mixtureItems.length,
      latestDiagnosis: _diagnoses.isNotEmpty ? _diagnoses.last.medicalDiagnosis : null,
      clinicalRecord: _serializeClinicalRecord(),
    );
  }

  @override
  void initState() {
    super.initState();
    final rawInv = widget.visitData?['linkedInvoiceId']?.toString();
    if (rawInv != null && rawInv.isNotEmpty) {
      _activeInvoiceId = rawInv;
    }
    if (widget.visitData != null) {
      // استرجاع السجل السريري المحفوظ للزيارة إن وُجد، وإلا البدء بسجل نظيف
      _vitalSigns.clear();
      _diagnoses.clear();
      _pharmacyTreatments.clear();
      _mixtureItems.clear();
      _operations.clear();
      _labTests.clear();
      _accessories.clear();
      _vaccinations.clear();
      final savedRec = context.read<VeterinaryProvider>().getVisitClinicalRecord(
            widget.visitData?['id'],
            linkedInvoiceId: _activeInvoiceId,
          );
      if (savedRec.isNotEmpty) {
        _hydrateClinicalRecord(savedRec);
      }
    }
  }

  String _ensureVisitInvoiceAndAppend(
    List<Map<String, dynamic>> newItems, {
    String? note,
    String? diagnosisNote,
  }) {
    final vetProv = context.read<VeterinaryProvider>();
    final accProv = context.read<AccountingProvider>();
    String? glWarning;

    void safePostGl({
      required String invoiceId,
      required String serviceType,
      required double netSubtotal,
      required double vatAmount,
    }) {
      if (netSubtotal <= 0) return;
      if (accProv.isPeriodClosed(DateTime.now())) {
        glWarning = 'تنبيه: تم التحديث سريرياً لكن الفترة المحاسبية الحالية مقفلة';
        return;
      }
      try {
        accProv.recordInvoiceCreationEntry(
          invoiceId: invoiceId,
          clientName: _clientName,
          serviceType: serviceType,
          netSubtotal: netSubtotal,
          vatAmount: vatAmount,
          createdBy: 'طبيب العيادة',
        );
      } catch (e) {
        glWarning = 'تنبيه محاسبي: $e';
      }
    }

    if (_activeInvoiceId == null ||
        _activeInvoiceId!.isEmpty ||
        vetProv.findInvoiceById(_activeInvoiceId!) == null) {
      final double sub = newItems.fold<double>(
        0.0,
        (s, it) => s + ((it['total'] as num?)?.toDouble() ?? 0.0),
      );
      final createdId = vetProv.createDirectInvoice(
        clientName: _clientName,
        phone: _clientPhone,
        animalName: _animalName,
        species: _species,
        serviceType: 'زيارة عيادة بيطرية',
        items: newItems,
        notes: note ?? 'فاتورة زيارة العيادة لحجز #$_reservationNo',
        animalScope: _animalScope,
        headCount: _headCount,
      );
      safePostGl(
        invoiceId: createdId,
        serviceType: 'خدمات العيادة البيطرية',
        netSubtotal: SafeCast.roundMoney(sub),
        vatAmount: SafeCast.roundMoney(sub * 0.15),
      );
      _activeInvoiceId = createdId;
    } else if (newItems.isNotEmpty) {
      final added = vetProv.appendInvoiceItems(
        _activeInvoiceId!,
        newItems,
        note: note,
      );
      final double addedSub = added['addedSubtotal'] ?? 0.0;
      safePostGl(
        invoiceId: _activeInvoiceId!,
        serviceType: note ?? 'تحديث فاتورة العيادة',
        netSubtotal: SafeCast.roundMoney(addedSub),
        vatAmount: SafeCast.roundMoney(added['addedVat'] ?? (addedSub * 0.15)),
      );
    }

    vetProv.recordVisitClinicalUpdate(
      visitId: widget.visitData?['id'] ?? _reservationNo,
      linkedInvoiceId: _activeInvoiceId,
      vitalsCount: _vitalSigns.length,
      diagnosesCount: _diagnoses.length,
      operationsCount: _operations.length,
      labTestsCount: _labTests.length,
      pharmacyCount: _pharmacyTreatments.length + _mixtureItems.length,
      latestDiagnosis: diagnosisNote,
      clinicalRecord: _serializeClinicalRecord(),
    );
    if (glWarning != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(glWarning!), backgroundColor: Colors.orange.shade800),
      );
    }
    return _activeInvoiceId!;
  }

  @override
  void dispose() {
    _vsReadingCtrl.dispose();
    _vsCostCtrl.dispose();
    _diagDiagCtrl.dispose();
    _diagCostCtrl.dispose();
    _opCostCtrl.dispose();
    _labPriceCtrl.dispose();
    _accNameCtrl.dispose();
    _accQtyCtrl.dispose();
    _accUnitCtrl.dispose();
    _accTimesCtrl.dispose();
    _accDoseCtrl.dispose();
    _accCostCtrl.dispose();
    _vacQtyCtrl.dispose();
    _vacDoseCtrl.dispose();
    _vacTimesCtrl.dispose();
    _vacCostCtrl.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: LayoutBuilder(builder: (ctx, constraints) {
                final isMobile = constraints.maxWidth < 750;
                if (isMobile) {
                  return SingleChildScrollView(
                    child: Column(children: [
                      _buildMainContent(),
                      _buildPatientPanel(isMobile: true),
                    ]),
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildMainContent()),
                    _buildPatientPanel(isMobile: false),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  TOP ACTION BAR
  // ═══════════════════════════════════════════════════════

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: LayoutBuilder(builder: (ctx, constraints) {
        final isNarrow = constraints.maxWidth < 750;
        if (isNarrow) {
          return Column(
            children: [
              Row(children: [
                _breadcrumb(),
                const Spacer(),
              ]),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: _actionButtons()),
              ),
            ],
          );
        }
        return Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: _actionButtons()),
              ),
            ),
            const SizedBox(width: 8),
            _breadcrumb(),
          ],
        );
      }),
    );
  }

  Widget _breadcrumb() {
    return Row(
      children: [
        if (widget.onBack != null)
          GestureDetector(
            onTap: widget.onBack,
            child: const Icon(Icons.arrow_forward_ios, size: 13, color: AppColors.textGray),
          ),
        const SizedBox(width: 4),
        const Text('العيادة البيطرية', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
        const Icon(Icons.chevron_left, size: 13, color: AppColors.textGray),
        const Text('الزيارات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
      ],
    );
  }

  List<Widget> _actionButtons() {
    return [
      _topPillBtn(
        label: 'إلغاء الفاتورة',
        color: const Color(0xFFD32F2F),
        icon: Icons.close,
        onTap: () async {
          final linkedInv = _activeInvoiceId ?? widget.visitData?['linkedInvoiceId']?.toString();
          final confirm = await showDialog<bool>(
            context: context,
            builder: (dlgCtx) => Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: const Text('تأكيد إلغاء الفاتورة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
                content: Text(
                  linkedInv != null && linkedInv.isNotEmpty
                      ? 'هل تريد إلغاء الفاتورة $linkedInv وعكس قيودها ومخزونها؟'
                      : 'هل تريد إلغاء مسودة الزيارة والعودة؟',
                  style: const TextStyle(fontFamily: 'TajawalR'),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(dlgCtx, false), child: const Text('تراجع')),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), foregroundColor: Colors.white),
                    onPressed: () => Navigator.pop(dlgCtx, true),
                    child: const Text('تأكيد الإلغاء'),
                  ),
                ],
              ),
            ),
          );
          if (confirm != true || !mounted) return;
          if (linkedInv != null && linkedInv.isNotEmpty) {
            try {
              InvoiceSettlementService(
                auth: context.read<AuthProvider>(),
                veterinary: context.read<VeterinaryProvider>(),
                accounting: context.read<AccountingProvider>(),
                financial: context.read<FinancialProvider>(),
                lab: context.read<LabProvider>(),
              ).cancel(linkedInv);
            } on Exception catch (error) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(error.toString().replaceFirst('Exception: ', '')),
                backgroundColor: Colors.red,
              ));
              return;
            }
          }
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(linkedInv != null ? 'تم إلغاء الفاتورة $linkedInv وعكس قيودها' : 'تم إلغاء مسودة فاتورة الزيارة'),
              backgroundColor: const Color(0xFFD32F2F),
            ),
          );
          widget.onBack?.call();
        },
      ),
      _topPillBtn(
        label: 'طباعة الفاتورة',
        color: const Color(0xFF0F6224),
        icon: Icons.print_outlined,
        onTap: () {
          final existingInv = _activeInvoiceId != null
              ? context.read<VeterinaryProvider>().findInvoiceById(_activeInvoiceId!)
              : null;
          final Map<String, dynamic> invoicePayload;
          if (existingInv != null) {
            invoicePayload = existingInv;
          } else {
            final invoiceItems = <Map<String, dynamic>>[
              for (final v in _vitalSigns)
                {'name': v.examinationType, 'qty': 1, 'unitPrice': v.cost, 'total': v.cost},
              for (final d in _diagnoses)
                {'name': d.examinationType, 'qty': 1, 'unitPrice': d.cost, 'total': d.cost},
              for (final t in _pharmacyTreatments)
                {
                  'name': 'علاج: ${t.product}',
                  'qty': t.quantity.round().clamp(1, 100000),
                  'unitPrice': SafeCast.roundMoney(t.cost / t.quantity.round().clamp(1, 100000)),
                  'total': SafeCast.roundMoney(t.cost),
                },
              for (final m in _mixtureItems)
                {'name': 'تركيبة: ${m.product}', 'qty': 1, 'unitPrice': SafeCast.roundMoney(m.cost), 'total': SafeCast.roundMoney(m.cost)},
              for (final o in _operations)
                {'name': 'إجراء: ${o.operationType}', 'qty': 1, 'unitPrice': SafeCast.roundMoney(o.cost), 'total': SafeCast.roundMoney(o.cost)},
              for (final l in _labTests)
                {'name': 'تحليل: ${l.medicalTest}', 'qty': 1, 'unitPrice': SafeCast.roundMoney(l.price), 'total': SafeCast.roundMoney(l.price)},
              for (final a in _accessories)
                {
                  'name': a.name,
                  'qty': a.quantity,
                  'unitPrice': a.quantity > 0 ? SafeCast.roundMoney(a.cost / a.quantity) : SafeCast.roundMoney(a.cost),
                  'total': SafeCast.roundMoney(a.cost),
                },
              for (final vac in _vaccinations)
                {
                  'name': 'لقاح: ${vac.vaccineType}',
                  'qty': vac.quantity,
                  'unitPrice': vac.quantity > 0 ? SafeCast.roundMoney(vac.cost / vac.quantity) : SafeCast.roundMoney(vac.cost),
                  'total': SafeCast.roundMoney(vac.cost),
                },
            ];
            final subTotal = SafeCast.roundMoney(invoiceItems.fold<double>(
              0.0,
              (sum, it) => sum + ((it['total'] as num?)?.toDouble() ?? 0.0),
            ));
            final vat = SafeCast.roundMoney(subTotal * 0.15);
            final total = SafeCast.roundMoney(subTotal + vat);
            invoicePayload = {
              'id': _activeInvoiceId ?? _visitId,
              'date': _visitDate,
              'clientName': _clientName,
              'phone': _clientPhone,
              'animalName': _animalName,
              'species': _species,
              'region': 'حفر الباطن',
              'barcode': _reservationNo,
              'animalScope': _animalScope,
              'headCount': _headCount,
              'scopeLabel': _scopeLabel,
              'serviceType': 'كشف وخدمات بيطرية متكاملة ($_labName)',
              'subtotal': subTotal,
              'discount': 0.0,
              'taxAmount': vat,
              'grandTotal': total,
              'paidAmount': 0.0,
              'remainingAmount': total,
              'paymentStatus': 'غير مدفوعة',
              'items': invoiceItems,
            };
          }
          showDialog(
            context: context,
            builder: (_) => TaxInvoiceReceiptDialog(
              invoice: invoicePayload,
              onNavigateToModule: widget.onNavigateToModule,
            ),
          );
        },
      ),
      _topPillBtn(
        label: 'توجه للصيدلية',
        color: const Color(0xFF7A0C0C),
        icon: Icons.local_pharmacy_outlined,
        onTap: widget.onOpenPharmacy ?? _showAddPharmacyDialog,
      ),
      _topPillBtn(
        label: 'توجه للمعمل',
        color: const Color(0xFF7A0C0C),
        icon: Icons.biotech_outlined,
        onTap: widget.onGoToLab,
      ),
      if (_activeInvoiceId != null && _activeInvoiceId!.isNotEmpty)
        _topPillBtn(
          label: 'تتبع الفاتورة #$_activeInvoiceId',
          color: const Color(0xFF1E3A8A),
          icon: Icons.route_outlined,
          onTap: () {
            final inv = context.read<VeterinaryProvider>().findInvoiceById(_activeInvoiceId!);
            if (inv != null) {
              showInvoiceJourneyDialog(
                context,
                invoice: inv,
                onNavigate: widget.onNavigateToModule,
              );
            }
          },
        ),
      _topPillBtn(
        label: 'زيارة نشطة',
        color: const Color(0xFF0F6224),
        icon: Icons.add,
        isFilled: true,
      ),
    ];
  }

  Widget _topPillBtn({
    required String label,
    required Color color,
    required IconData icon,
    bool isFilled = false,
    VoidCallback? onTap,
  }) {
    return Container(
      height: 32,
      margin: const EdgeInsets.only(left: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () {},
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: isFilled ? color : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: color,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 13,
                  color: isFilled ? Colors.white : color,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isFilled ? Colors.white : color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  PATIENT PANEL (Right fixed panel)
  // ═══════════════════════════════════════════════════════

  Widget _buildPatientPanel({bool isMobile = false}) {
    return Container(
      width: isMobile ? double.infinity : 240,
      decoration: BoxDecoration(
        color: Colors.white,
        border: isMobile
            ? const Border(top: BorderSide(color: Color(0xFFEEEEEE)))
            : const Border(right: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'بيانات الزيارة الحالية :',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 14,
                color: Color(0xFF5C0606),
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_activeInvoiceId != null && _activeInvoiceId!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Builder(
                builder: (ctx) {
                  final linkedInv = ctx.watch<VeterinaryProvider>().findInvoiceById(_activeInvoiceId!);
                  if (linkedInv == null) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'فاتورة #$_activeInvoiceId',
                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF1E3A8A)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${(((linkedInv['grandTotal'] ?? linkedInv['total']) as num?) ?? 0).toStringAsFixed(0)} ر.س',
                              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF0F6224)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        InvoicePipelineChips(
                          invoice: linkedInv,
                          onTap: () => showInvoiceJourneyDialog(
                            context,
                            invoice: linkedInv,
                            onNavigate: widget.onNavigateToModule,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ServicePendingAlertsBanner(
                          invoice: linkedInv,
                          highlightStageKey: 'clinic',
                          onNavigate: widget.onNavigateToModule == null
                              ? null
                              : (route) => widget.onNavigateToModule!(route),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 16),

            // العميل
            const Text(
              'العميل :',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 12,
                color: Color(0xFF7A0C0C),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFF7EBEB),
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 22,
                    color: Color(0xFF7A0C0C),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _clientName,
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _clientPhone,
                        style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 11,
                          color: Color(0xFF8E8E93),
                        ),
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: 'رقم الحجز : ',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7A0C0C),
                    ),
                  ),
                  TextSpan(
                    text: _reservationNo,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 24, color: Color(0xFFF0F0F0)),

            // الحيوان / القطيع
            const Text(
              'الحيوان / القطيع :',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 12,
                color: Color(0xFF7A0C0C),
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_headCount > 1 || _animalScope != 'single') ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Text(
                  'نطاق الخدمة: $_scopeLabel — $_animalName',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: Colors.brown.shade900),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE8F5E9),
                  ),
                  child: Icon(
                    _isHerd ? Icons.groups_rounded : Icons.pets,
                    size: 20,
                    color: const Color(0xFF0F6224),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _animalName,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: _isHerd ? const Color(0xFFFEF3C7) : const Color(0xFFF7EBEB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _isHerd ? _scopeLabel : _gender,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 11,
                  color: _isHerd ? Colors.brown.shade900 : const Color(0xFF7A0C0C),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const Divider(height: 24, color: Color(0xFFF0F0F0)),

            // Details List (عرض متناسب مع الحيوان الفردي أو القطيع دون أي بيانات كلب ثابتة)
            _detailRow('الفصيلة', _species),
            if (_breed.isNotEmpty && _breed != 'غير محدد') ...[
              const SizedBox(height: 8),
              _detailRow('السلالة', _breed),
            ],
            if (_isHerd) ...[
              const SizedBox(height: 8),
              _detailRow('عدد الرؤوس', '$_headCount رأس'),
              const SizedBox(height: 8),
              _detailRow('التكوين', _gender),
            ],
            if (!_isHerd || _birthDate.isNotEmpty) ...[
              const SizedBox(height: 8),
              _detailRow('تاريخ الولادة', _birthDate.isNotEmpty ? _birthDate : 'غير محدد'),
            ],
            if (!_isHerd && _age.isNotEmpty && _age != 'غير محدد') ...[
              const SizedBox(height: 8),
              _detailRow('العمر', _age),
            ],
            if (!_isHerd || _weight.isNotEmpty) ...[
              const SizedBox(height: 8),
              _detailRow('الوزن', _weight.isNotEmpty ? _weight : 'غير محدد'),
            ],
            if (!_isHerd || _color.isNotEmpty) ...[
              const SizedBox(height: 8),
              _detailRow('اللون', _color.isNotEmpty ? _color : 'غير محدد'),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$label : ',
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF7A0C0C),
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  MAIN SCROLLABLE CONTENT
  // ═══════════════════════════════════════════════════════

  Widget _buildMainContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildVisitHeader(),
          const SizedBox(height: 12),
          _buildTabsRow(),
          const SizedBox(height: 14),
          _buildVitalSignsSection(),
          const SizedBox(height: 12),
          _buildDiagnosisSection(),
          const SizedBox(height: 12),
          _buildPharmacySection(),
          const SizedBox(height: 12),
          _buildMixtureSection(),
          const SizedBox(height: 12),
          _buildOperationsSection(),
          const SizedBox(height: 12),
          _buildLabTestsSection(),
          const SizedBox(height: 12),
          _buildAccessoriesSection(),
          const SizedBox(height: 12),
          _buildVaccinationSection(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // Visit Header Card
  Widget _buildVisitHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(children: [
        Flexible(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ID : $_visitId', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text('Date : $_visitDate', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(_labName, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(_labNameEn, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const SizedBox(width: 8),
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5)),
          child: ClipOval(child: Image.asset('assets/images/logo.png', fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.local_hospital, size: 16, color: AppColors.primary))),
        ),
      ]),
    );
  }

  // Tabs Row
  Widget _buildTabsRow() {
    final tabs = [
      ('تجهيزات', Icons.settings_outlined, () => _showAddAccessoryDialog()),
      ('تحاليل معمل', Icons.biotech_outlined, () => _showAddLabTestDialog()),
      ('العمليات والولادة', Icons.healing_outlined, () => _showAddOperationDialog()),
      ('خلطة علاجية', Icons.blender_outlined, () => _showAddMixtureItemDialog()),
      ('علاج صيدلية', Icons.local_pharmacy_outlined, () => _showAddPharmacyDialog()),
      ('تشخيص طبي', Icons.medical_information_outlined, () => _showAddDiagnosisDialog()),
      ('علامات حيوية', Icons.monitor_heart_outlined, () => _showAddVitalSignDialog()),
      ('تطعيم', Icons.vaccines_outlined, () => _showAddVaccinationDialog()),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          return Container(
            margin: const EdgeInsets.only(left: 6),
            child: InkWell(
              onTap: tab.$3,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFF0F6224), borderRadius: BorderRadius.circular(8)),
                child: Row(children: [
                  Icon(tab.$2, size: 12, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(tab.$1, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: Colors.white)),
                  const SizedBox(width: 4),
                  Container(
                    width: 16, height: 16,
                    decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                    child: const Center(child: Icon(Icons.add, size: 11, color: Colors.white)),
                  ),
                ]),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  SECTION CARD BUILDER
  // ═══════════════════════════════════════════════════════

  Widget _sectionCard({required String title, required double totalCost, required Widget child, required VoidCallback onAdd}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFEEEEEE))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Row(children: [
              // Cost badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
                child: Row(children: [
                  Text(totalCost.toStringAsFixed(0), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 3),
                  const Text('ر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary)),
                ]),
              ),
              const SizedBox(width: 8),
              // Add button
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 22, height: 22,
                  decoration: const BoxDecoration(color: Color(0xFF0F6224), shape: BoxShape.circle),
                  child: const Icon(Icons.add, size: 14, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$title :',
                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ),
          child,
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  TABLE BUILDER
  // ═══════════════════════════════════════════════════════

  Widget _table({required List<String> headers, required List<List<Widget>> rows}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double minTableWidth = headers.length * 90.0;
        final bool needsScroll = constraints.maxWidth < minTableWidth && headers.length >= 5;
        final tableBody = Column(children: [
          Container(
            color: const Color(0xFFF9F9F9),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(children: headers.map((h) => Expanded(child: Text(h, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: AppColors.primary, fontWeight: FontWeight.bold), textAlign: TextAlign.center))).toList()),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          ...rows.map((row) => Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Row(children: row.map((cell) => Expanded(child: Center(child: cell))).toList()),
            ),
            const Divider(height: 1, color: Color(0xFFF5F5F5)),
          ])),
        ]);
        if (needsScroll) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: minTableWidth, child: tableBody),
          );
        }
        return tableBody;
      },
    );
  }

  Widget _cell(String text) => Text(text, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark));

  Widget _delBtn(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Colors.red[700], shape: BoxShape.circle),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 11),
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color c; Color bg;
    switch (status) {
      case 'عملية معلقة': c = Colors.orange[800]!; bg = Colors.orange[50]!; break;
      case 'تمت العملية': c = const Color(0xFF0F6224); bg = const Color(0xFFE8F5E9); break;
      case 'ملغاة': c = Colors.red[800]!; bg = Colors.red[50]!; break;
      default: c = AppColors.textGray; bg = const Color(0xFFF4F6F8);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(status, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: c)),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  1. VITAL SIGNS
  // ═══════════════════════════════════════════════════════

  Widget _buildVitalSignsSection() {
    return _sectionCard(
      title: 'علامات حيوية أولية',
      totalCost: _vitalSigns.fold(0, (s, v) => s + v.cost),
      onAdd: _showAddVitalSignDialog,
      child: _table(
        headers: ['الرقم', 'الكشف الأول', 'قراءة الجهاز', 'الوحدة القياسية', 'إجراء'],
        rows: _vitalSigns.map((v) => [
          _cell('${v.id}'), _cell(v.examinationType), _cell('${v.deviceReading}'),
          _cell(v.standardUnit), _delBtn(() {
            setState(() => _vitalSigns.removeWhere((e) => e.id == v.id));
            _syncClinicalStateAfterDelete(removeInvoiceItemMatch: 'علامة حيوية: ${v.examinationType}');
          }),
        ]).toList(),
      ),
    );
  }

  void _showAddVitalSignDialog() {
    _vsSelectedType = null; _vsReadingCtrl.clear();
    final unitCtrl = TextEditingController(text: '20');
    final herdCtrl = TextEditingController(text: '${_headCount > 1 ? _headCount : 5}');
    bool applyToHerd = _headCount > 1;
    _vsCostCtrl.text = (20 * (applyToHerd ? _headCount : 1)).toStringAsFixed(0);
    String? validationError;

    showDialog(context: context, builder: (ctx) => ErpManagedControllers(
      controllers: [unitCtrl, herdCtrl],
      child: _dialog(
        title: 'إضافة كشف علامة حيوية :',
        child: StatefulBuilder(builder: (_, ss) => Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _dlgLabel('نوع الكشف :'), const SizedBox(height: 6),
            _drop(hint: 'نوع الكشف الأول', value: _vsSelectedType,
              items: ['قياس نبضات القلب', 'درجة الحرارة', 'ضغط الدم', 'معدل التنفس', 'تشبع الأكسجين'],
              onChange: (v) => ss(() { _vsSelectedType = v; validationError = null; })),
            const SizedBox(height: 12),
            _dlgLabel('قراءة الجهاز :'), const SizedBox(height: 6),
            _field(_vsReadingCtrl, 'قراءة الجهاز', type: TextInputType.number),
            const SizedBox(height: 12),
            _buildHerdDoctorPricingBox(
              applyToHerd: applyToHerd,
              unitPriceCtrl: unitCtrl,
              herdCountCtrl: herdCtrl,
              totalCostCtrl: _vsCostCtrl,
              onToggleHerd: (v) => applyToHerd = v,
              ss: ss,
            ),
            _dlgLabel('التكلفة الإجمالية (تعديل الطبيب) :'), const SizedBox(height: 6),
            _costField(_vsCostCtrl),
            if (validationError != null) ...[
              const SizedBox(height: 10),
              Text(validationError!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
            ],
            const SizedBox(height: 20),
            _submitBtn(() {
              final rawType = _vsSelectedType?.trim() ?? '';
              final parsedReading = double.tryParse(normalizeAsciiDigits(_vsReadingCtrl.text));
              if (rawType.isEmpty || _vsReadingCtrl.text.trim().isEmpty || parsedReading == null || !parsedReading.isFinite) {
                ss(() => validationError = 'يرجى اختيار نوع العلامة الحيوية وإدخال قراءة رقمية صحيحة قبل الحفظ');
                return;
              }
              final effectiveHeads = applyToHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
              final cost = (double.tryParse(normalizeAsciiDigits(_vsCostCtrl.text)) ?? 0).clamp(0.0, double.infinity);
              final unitPrice = effectiveHeads > 0 ? cost / effectiveHeads : cost;
              setState(() => _vitalSigns.add(VitalSign(
                id: _nextLocalId(),
                examinationType: effectiveHeads > 1 ? '$rawType ($effectiveHeads رأس)' : rawType,
                deviceReading: parsedReading,
                standardUnit: _unitForVitalSign(rawType), cost: cost,
              )));
              _ensureVisitInvoiceAndAppend(
                [
                  {
                    'name': 'علامة حيوية: $rawType${effectiveHeads > 1 ? " ($effectiveHeads رأس)" : ""}',
                    'qty': effectiveHeads,
                    'unitPrice': unitPrice,
                    'total': cost,
                  },
                ],
                note: 'كشف علامة حيوية بالعيادة',
              );
              Navigator.pop(ctx);
            }),
          ],
        )),
      ),
    ));
  }

  // ═══════════════════════════════════════════════════════
  //  2. DIAGNOSIS
  // ═══════════════════════════════════════════════════════

  Widget _buildDiagnosisSection() {
    return _sectionCard(
      title: 'التشخيص الطبي',
      totalCost: _diagnoses.fold(0, (s, d) => s + d.cost),
      onAdd: _showAddDiagnosisDialog,
      child: Column(children: _diagnoses.map((d) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(children: [
              _delBtn(() {
                setState(() => _diagnoses.removeWhere((e) => e.id == d.id));
                _syncClinicalStateAfterDelete(removeInvoiceItemMatch: 'كشف وتشخيص: ${d.examinationType}');
              }),
              const SizedBox(width: 8),
              Text('${d.id}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                    child: Text(d.examinationType, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: AppColors.primary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFF9F9F9), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFEEEEEE))),
              child: Text(d.medicalDiagnosis, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark, height: 1.7), textAlign: TextAlign.right),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF5F5F5)),
        ],
      )).toList()),
    );
  }

  void _showAddDiagnosisDialog() {
    _diagSelectedType = null; _diagDiagCtrl.clear();
    final unitCtrl = TextEditingController(text: '100');
    final herdCtrl = TextEditingController(text: '${_headCount > 1 ? _headCount : 5}');
    bool applyToHerd = _headCount > 1;
    _diagCostCtrl.text = (100 * (applyToHerd ? _headCount : 1)).toStringAsFixed(0);
    String? validationError;

    showDialog(context: context, builder: (ctx) => ErpManagedControllers(
      controllers: [unitCtrl, herdCtrl],
      child: _dialog(
        title: 'إضافة كشف وتشخيص طبي :',
        child: StatefulBuilder(builder: (_, ss) => Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _dlgLabel('نوع الكشف (لحيوان أو قطيع) :'), const SizedBox(height: 6),
            _drop(
              hint: 'نوع الكشف',
              value: _diagSelectedType,
              items: _diagnosisBasePrices.keys.toList(),
              onChange: (v) => ss(() {
                validationError = null;
                _diagSelectedType = v;
                if (v != null && _diagnosisBasePrices.containsKey(v)) {
                  final base = _diagnosisBasePrices[v]!;
                  unitCtrl.text = base.toStringAsFixed(0);
                  final effectiveHeads = applyToHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
                  _diagCostCtrl.text = (base * effectiveHeads).toStringAsFixed(0);
                }
              }),
            ),
            const SizedBox(height: 12),
            _dlgLabel('التشخيص الطبي :'), const SizedBox(height: 6),
            _textArea(_diagDiagCtrl, 'التشخيص الطبي وملاحظات الكشف'),
            const SizedBox(height: 12),
            _buildHerdDoctorPricingBox(
              applyToHerd: applyToHerd,
              unitPriceCtrl: unitCtrl,
              herdCountCtrl: herdCtrl,
              totalCostCtrl: _diagCostCtrl,
              onToggleHerd: (v) => applyToHerd = v,
              ss: ss,
              rateLabel: 'سعر الكشف للرأس (تعديل الطبيب) :',
            ),
            _dlgLabel('إجمالي تكلفة الكشف :'), const SizedBox(height: 6),
            _costField(_diagCostCtrl),
            if (validationError != null) ...[
              const SizedBox(height: 10),
              Text(validationError!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
            ],
            const SizedBox(height: 20),
            _submitBtn(() {
              final type = _diagSelectedType?.trim() ?? '';
              final diagText = _diagDiagCtrl.text.trim();
              if (type.isEmpty || diagText.isEmpty) {
                ss(() => validationError = 'يرجى اختيار نوع الكشف وإدخال بيانات التشخيص الطبي قبل الحفظ');
                return;
              }
              final effectiveHeads = applyToHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
              final cost = (double.tryParse(normalizeAsciiDigits(_diagCostCtrl.text)) ?? 0).clamp(0.0, double.infinity);
              final unitPrice = effectiveHeads > 0 ? cost / effectiveHeads : cost;
              setState(() => _diagnoses.add(MedicalDiagnosis(
                id: _nextLocalId(),
                examinationType: effectiveHeads > 1 ? '$type ($effectiveHeads رأس)' : type,
                medicalDiagnosis: diagText,
                cost: cost,
              )));
              _ensureVisitInvoiceAndAppend(
                [
                  {
                    'name': 'كشف وتشخيص: $type${effectiveHeads > 1 ? " ($effectiveHeads رأس)" : ""}',
                    'qty': effectiveHeads,
                    'unitPrice': unitPrice,
                    'total': cost,
                  },
                ],
                note: 'كشف وتشخيص طبي بالعيادة',
                diagnosisNote: diagText,
              );
              Navigator.pop(ctx);
            }),
          ],
        )),
      ),
    ));
  }

  // ═══════════════════════════════════════════════════════
  //  3 & 4. PHARMACY TREATMENT & THERAPEUTIC MIXTURES
  // ═══════════════════════════════════════════════════════

  Widget _buildPharmacySection() {
    return _sectionCard(
      title: 'علاج الصيدلية (وصفة طبية متعددة الأدوية)',
      totalCost: _pharmacyTreatments.fold(0, (s, p) => s + p.cost),
      onAdd: _showAddPharmacyDialog,
      child: _table(
        headers: ['الرقم', 'الدواء / الباركود', 'الكمية', 'الجرعة', 'المرات', 'المدة', 'التكلفة', 'إجراء'],
        rows: _pharmacyTreatments.map((p) => [
          _cell('${p.id}'),
          _cell(p.barcode.isNotEmpty ? '${p.product}\n[${p.barcode}]' : p.product),
          _cell('${p.quantity.toStringAsFixed(0)}'),
          _cell('${p.doseAmount.toStringAsFixed(0)}'),
          _cell('${p.doseTimes}'),
          _cell('${p.duration.toStringAsFixed(0)} ${p.durationType}'),
          _cell('${p.cost.toStringAsFixed(0)}'),
          _delBtn(() {
            setState(() => _pharmacyTreatments.removeWhere((e) => e.id == p.id));
            _syncClinicalStateAfterDelete(
              removeInvoiceItemMatch: p.product,
              syncPharmacyOrder: true,
            );
          }),
        ]).toList(),
      ),
    );
  }

  void _showAddPharmacyDialog() => _showMedicineBundleComposerDialog(isMixture: false);

  Widget _buildMixtureSection() {
    final total = _mixtureItems.fold(0.0, (s, m) => s + m.cost);
    return _sectionCard(
      title: 'خلطة علاجية (مركب من عدة أدوية)',
      totalCost: total,
      onAdd: _showAddMixtureItemDialog,
      child: _table(
        headers: ['الرقم', 'مكونات الخلطة / الباركود', 'الكمية', 'الجرعة/مرة', 'المرات', 'فاصل', 'التكلفة', 'إجراء'],
        rows: _mixtureItems.map((m) => [
          _cell('${m.id}'),
          _cell('${m.mixtureName.isNotEmpty ? "${m.mixtureName}: " : ""}${m.product}${m.barcode.isNotEmpty ? "\n[${m.barcode}]" : ""}'),
          _cell('${m.quantity.toStringAsFixed(0)}'),
          _cell('${m.dosePerTime.toStringAsFixed(0)}'),
          _cell('${m.doseTimes}'),
          _cell('${m.duration.toStringAsFixed(0)} ${m.durationType}'),
          _cell('${m.cost.toStringAsFixed(0)}'),
          _delBtn(() {
            setState(() => _mixtureItems.removeWhere((e) => e.id == m.id));
            _syncClinicalStateAfterDelete(
              removeInvoiceItemMatch: m.product,
              syncPharmacyOrder: true,
            );
          }),
        ]).toList(),
      ),
    );
  }

  void _showAddMixtureItemDialog() => _showMedicineBundleComposerDialog(isMixture: true);

  /// نافذة موحدة لتكوين وصفة طبية أو خلطة علاجية تضم مجموعة من الأدوية بكمياتها وربطها مباشرة بمخزون وطلبات الصيدلية
  void _showMedicineBundleComposerDialog({required bool isMixture}) {
    final vetProv = context.read<VeterinaryProvider>();

    // تجميع كافة الأدوية المسجلة بالمخزون والدليل مع الباركود والرصيد والأسعار
    final List<Map<String, dynamic>> medCatalog = [];
    final Set<String> seenNames = {};
    void addCatalogEntry(Map<String, dynamic> src, {required bool fromInv}) {
      final nm = (src['name'] ?? '').toString().trim();
      if (nm.isEmpty) return;
      final lower = nm.toLowerCase();
      if (seenNames.contains(lower)) return;
      seenNames.add(lower);
      final barcode = (src['barcode'] ?? '').toString().trim();
      final sku = (src['sku'] ?? '').toString().trim();
      final avail = fromInv
          ? SafeCast.toInt(src['availableQty'])
          : vetProv.getPharmacyAvailableQty(nm, barcode: barcode, sku: sku);
      final sellPrice = vetProv.getProductSellingPrice(nm, barcode: barcode, sku: sku, fallback: 50.0);
      medCatalog.add({
        'name': nm,
        'barcode': barcode,
        'sku': sku,
        'availQty': avail,
        'sellingPrice': sellPrice,
      });
    }

    for (final inv in vetProv.pharmacyInventoryList) {
      addCatalogEntry(inv, fromInv: true);
    }
    for (final pr in vetProv.pharmacyProductsList) {
      addCatalogEntry(pr, fromInv: false);
    }
    if (medCatalog.isEmpty) {
      for (final nm in const ['بانادول', 'اموكسيسيلين', 'ايبروفين', 'بنسلين']) {
        medCatalog.add({'name': nm, 'barcode': '', 'sku': '', 'availQty': 0, 'sellingPrice': 50.0});
      }
    }

    String? selectedMedName;
    String selectedBarcode = '';
    String selectedSku = '';
    String durationType = 'ساعة';
    bool applyForWholeHerd = _headCount > 1;
    final mixtureNameCtrl = TextEditingController(text: isMixture ? 'خلطة علاجية مركبة' : '');
    final qtyCtrl = TextEditingController(text: '1');
    final doseCtrl = TextEditingController(text: '25');
    final dosePerTimeCtrl = TextEditingController(text: '10');
    final timesCtrl = TextEditingController(text: '2');
    final durationCtrl = TextEditingController(text: '8');
    final unitPriceCtrl = TextEditingController(text: '50');
    final List<Map<String, dynamic>> stagedMedicines = [];
    String? inlineFeedback;
    bool isErrorFeedback = false;

    Map<String, dynamic>? findCatalogByName(String? name) {
      if (name == null) return null;
      final idx = medCatalog.indexWhere((e) => e['name'] == name);
      return idx != -1 ? medCatalog[idx] : null;
    }

    Map<String, dynamic>? buildDraftRow() {
      if (selectedMedName == null || selectedMedName!.trim().isEmpty) return null;
      final nm = selectedMedName!.trim();
      final qtyPerHead = (double.tryParse(normalizeAsciiDigits(qtyCtrl.text)) ?? 1).clamp(1.0, 100000.0);
      final heads = applyForWholeHerd ? _headCount : 1;
      final totalQty = (qtyPerHead * heads).round().clamp(1, 100000);
      final uPrice = (double.tryParse(normalizeAsciiDigits(unitPriceCtrl.text)) ??
              vetProv.getProductSellingPrice(nm, barcode: selectedBarcode, sku: selectedSku, fallback: 50.0))
          .clamp(0.0, double.infinity);
      final lineTotal = SafeCast.roundMoney(uPrice * totalQty);
      final avail = vetProv.getPharmacyAvailableQty(nm, barcode: selectedBarcode, sku: selectedSku);
      final doseVal = double.tryParse(normalizeAsciiDigits(doseCtrl.text)) ?? 0.0;
      final dosePerTimeVal = double.tryParse(normalizeAsciiDigits(dosePerTimeCtrl.text)) ?? doseVal;
      final timesVal = int.tryParse(normalizeAsciiDigits(timesCtrl.text)) ?? 1;
      final durationVal = double.tryParse(normalizeAsciiDigits(durationCtrl.text)) ?? 0.0;
      final mixTitle = mixtureNameCtrl.text.trim().isNotEmpty ? mixtureNameCtrl.text.trim() : 'خلطة علاجية';

      return {
        'name': nm,
        'barcode': selectedBarcode,
        'sku': selectedSku,
        'perHeadQty': qtyPerHead.round(),
        'qty': totalQty,
        'unitPrice': uPrice,
        'total': lineTotal,
        'availQty': avail,
        'doseAmount': doseVal,
        'dosePerTime': dosePerTimeVal,
        'doseTimes': timesVal,
        'duration': durationVal,
        'durationType': durationType,
        'isMixture': isMixture,
        'mixtureName': isMixture ? mixTitle : '',
        'dosageInstructions': isMixture
            ? '$mixTitle — جرعة $dosePerTimeVal × $timesVal كل ${durationVal.toStringAsFixed(0)} $durationType'
            : 'جرعة $doseVal × $timesVal كل ${durationVal.toStringAsFixed(0)} $durationType',
      };
    }

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(
        controllers: [
          mixtureNameCtrl,
          qtyCtrl,
          doseCtrl,
          dosePerTimeCtrl,
          timesCtrl,
          durationCtrl,
          unitPriceCtrl,
        ],
        child: StatefulBuilder(
        builder: (dCtx, ss) {
          void applyMedSelection(Map<String, dynamic> catItem) {
            selectedMedName = catItem['name'].toString();
            selectedBarcode = (catItem['barcode'] ?? '').toString();
            selectedSku = (catItem['sku'] ?? '').toString();
            unitPriceCtrl.text = SafeCast.toDouble(catItem['sellingPrice'], 50.0).toStringAsFixed(0);
            inlineFeedback = null;
          }

          void addCurrentToBundle() {
            final row = buildDraftRow();
            if (row == null) {
              ss(() {
                inlineFeedback = 'يرجى اختيار دواء أولاً أو مسحه بالباركود.';
                isErrorFeedback = true;
              });
              return;
            }
            ss(() {
              stagedMedicines.add(row);
              selectedMedName = null;
              selectedBarcode = '';
              selectedSku = '';
              qtyCtrl.text = '1';
              inlineFeedback = 'تمت إضافة "${row['name']}" (×${row['qty']}) إلى القائمة. يمكنك إضافة دواء آخر أو الحفظ.';
              isErrorFeedback = false;
            });
          }

          void handleBarcodeScanned(String code) {
            final found = vetProv.findMedicineByBarcode(code);
            if (found != null) {
              final existsInCat = medCatalog.any((c) => c['name'] == found['name']);
              if (!existsInCat) {
                medCatalog.insert(0, {
                  'name': found['name'],
                  'barcode': found['barcode'],
                  'sku': found['sku'],
                  'availQty': found['pharmacyQty'],
                  'sellingPrice': found['sellingPrice'],
                });
              }
              ss(() {
                applyMedSelection({
                  'name': found['name'],
                  'barcode': found['barcode'],
                  'sku': found['sku'],
                  'sellingPrice': found['sellingPrice'],
                });
                final row = buildDraftRow();
                if (row != null) {
                  stagedMedicines.add(row);
                  selectedMedName = null;
                  selectedBarcode = '';
                  selectedSku = '';
                  inlineFeedback = 'تمت قراءة الباركود ($code) وإضافة "${row['name']}" (×${row['qty']}) للقائمة.';
                  isErrorFeedback = false;
                }
              });
            } else {
              ss(() {
                inlineFeedback = 'لم يتم العثور على علاج بالباركود ($code) في مخزون أو دليل الصيدلية.';
                isErrorFeedback = true;
              });
            }
          }

          final double previewGrandTotal = stagedMedicines.fold<double>(0.0, (s, e) => s + SafeCast.toDouble(e['total'])) +
              (selectedMedName != null ? SafeCast.toDouble(buildDraftRow()?['total']) : 0.0);

          return Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 540,
                  maxHeight: MediaQuery.of(dCtx).size.height * 0.88,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE)))),
                      child: Row(
                        children: [
                          Icon(
                            isMixture ? Icons.medication_liquid_outlined : Icons.local_pharmacy_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isMixture
                                  ? 'إضافة خلطة علاجية (مجموعة أدوية بكميات) :'
                                  : 'إضافة وصفة طبية صيدلانية (متعددة الأدوية) :',
                              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13.5, color: AppColors.textDark),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close, size: 19, color: AppColors.textGray),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_headCount > 1)
                              CheckboxListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  'احتساب كميات الأدوية لكامل القطيع ($_headCount رأس)',
                                  style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF7A0C0C)),
                                ),
                                value: applyForWholeHerd,
                                activeColor: const Color(0xFF7A0C0C),
                                onChanged: (v) => ss(() {
                                  applyForWholeHerd = v ?? true;
                                  final heads = applyForWholeHerd ? _headCount : 1;
                                  for (final item in stagedMedicines) {
                                    final perHead = SafeCast.toInt(item['perHeadQty'], 1);
                                    final newQty = (perHead * heads).clamp(1, 100000);
                                    item['qty'] = newQty;
                                    item['total'] = SafeCast.roundMoney(SafeCast.toDouble(item['unitPrice']) * newQty);
                                  }
                                }),
                              ),

                            if (isMixture) ...[
                              _dlgLabel('اسم / تصنيف الخلطة العلاجية :'),
                              const SizedBox(height: 6),
                              _field(mixtureNameCtrl, 'مثال: خلطة مضاد التهاب ومخفض حرارة'),
                              const SizedBox(height: 10),
                            ],

                            BarcodeScanBar(
                              department: 'pharmacy',
                              hintText: 'امسح باركود الدواء لإضافته فوراً للقائمة...',
                              onScanned: handleBarcodeScanned,
                            ),
                            const SizedBox(height: 12),

                            _dlgLabel('اختيار الدواء / الصنف من الصيدلية :'),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F6F8),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE0E0E0)),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedMedName,
                                  isExpanded: true,
                                  hint: const Text('اختر الدواء (الرصيد المتاح - الباركود)', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                  items: medCatalog.map((item) {
                                    final nm = item['name'].toString();
                                    final avail = item['availQty'];
                                    final bc = (item['barcode'] ?? '').toString();
                                    return DropdownMenuItem<String>(
                                      value: nm,
                                      child: Text(
                                        '$nm (متاح: $avail${bc.isNotEmpty ? " - $bc" : ""})',
                                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (v) {
                                    final cat = findCatalogByName(v);
                                    if (cat != null) ss(() => applyMedSelection(cat));
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),

                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _dlgLabel(applyForWholeHerd && _headCount > 1 ? 'الكمية للرأس (×$_headCount) :' : 'الكمية المطلوبة :'),
                                      const SizedBox(height: 4),
                                      _field(qtyCtrl, '1', type: TextInputType.number, onChanged: (_) => ss(() {})),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _dlgLabel('سعر الوحدة (ر.س) :'),
                                      const SizedBox(height: 4),
                                      _field(unitPriceCtrl, '50', type: TextInputType.number, onChanged: (_) => ss(() {})),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _dlgLabel(isMixture ? 'جرعة الخلطة :' : 'كمية الجرعة :'),
                                      const SizedBox(height: 4),
                                      _field(isMixture ? dosePerTimeCtrl : doseCtrl, '25', type: TextInputType.number),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _dlgLabel('عدد المرات :'),
                                      const SizedBox(height: 4),
                                      _field(timesCtrl, '2', type: TextInputType.number),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _dlgLabel('فاصل المدة :'),
                                      const SizedBox(height: 4),
                                      _field(durationCtrl, '8', type: TextInputType.number),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _dlgLabel('نوع المدة :'),
                                      const SizedBox(height: 4),
                                      _drop(
                                        hint: 'ساعة',
                                        value: durationType,
                                        items: const ['ساعة', 'يوم', 'أسبوع'],
                                        onChange: (v) => ss(() => durationType = v ?? 'ساعة'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: addCurrentToBundle,
                                icon: const Icon(Icons.playlist_add_rounded, size: 18),
                                label: const Text(
                                  'إضافة هذا الدواء للقائمة (لدمج أكثر من دواء معاً)',
                                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 12),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(color: AppColors.primary),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),

                            if (inlineFeedback != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isErrorFeedback ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  inlineFeedback!,
                                  style: TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 11,
                                    color: isErrorFeedback ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 12),
                            const Divider(height: 12),
                            Text(
                              'الأدوية المدرجة بالوصفة/الخلطة (${stagedMedicines.length}) :',
                              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: AppColors.textDark),
                            ),
                            const SizedBox(height: 8),
                            if (stagedMedicines.isEmpty)
                              const Text(
                                'لم تُضف أدوية للقائمة بعد — يمكنك إضافة عدة أدوية معاً ثم الحفظ والإرسال للصيدلية.',
                                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                              )
                            else
                              ...stagedMedicines.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final m = entry.value;
                                final int reqQ = SafeCast.toInt(m['qty']);
                                final int availQ = SafeCast.toInt(m['availQty']);
                                final bool shortStock = availQ < reqQ;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: shortStock ? const Color(0xFFFFFBEB) : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: shortStock ? Colors.amber.shade400 : Colors.grey.shade300),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              crossAxisAlignment: WrapCrossAlignment.center,
                                              children: [
                                                Text(
                                                  '${idx + 1}. ${m['name']}',
                                                  style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5),
                                                ),
                                                if ((m['barcode'] ?? '').toString().isNotEmpty)
                                                  BarcodeBadgeWidget(barcode: m['barcode'].toString(), compact: true),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'الكمية: $reqQ وحدة  |  متاح بالصيدلية: $availQ  |  الإجمالي: ${SafeCast.toDouble(m['total']).toStringAsFixed(0)} ر.س',
                                              style: TextStyle(
                                                fontFamily: 'TajawalM',
                                                fontSize: 11,
                                                color: shortStock ? Colors.orange.shade900 : AppColors.textGray,
                                              ),
                                            ),
                                            if (shortStock)
                                              Text(
                                                'تنبيه: الكمية المطلوبة ($reqQ) أكبر من الرصيد الحالي بالصيدلية ($availQ)',
                                                style: TextStyle(fontFamily: 'TajawalB', fontSize: 10, color: Colors.red.shade700),
                                              ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => ss(() => stagedMedicines.removeAt(idx)),
                                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF86EFAC)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('إجمالي التكلفة للوصفة :', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                Text('${previewGrandTotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: Color(0xFF0F6224))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                final finalBundle = stagedMedicines.map((e) => Map<String, dynamic>.from(e)).toList();
                                final pendingDraft = buildDraftRow();
                                if (pendingDraft != null) {
                                  finalBundle.add(pendingDraft);
                                }
                                if (finalBundle.isEmpty) {
                                  ss(() {
                                    inlineFeedback = 'يرجى اختيار دواء واحد على الأقل قبل الحفظ.';
                                    isErrorFeedback = true;
                                  });
                                  return;
                                }

                                final int effectiveHeads = applyForWholeHerd ? _headCount : 1;
                                setState(() {
                                  for (final m in finalBundle) {
                                    final prodLabel = effectiveHeads > 1
                                        ? '${m['name']} (قطيع $effectiveHeads رأس)'
                                        : m['name'].toString();
                                    if (isMixture) {
                                      _mixtureItems.add(MixtureItem(
                                        id: _mixtureItems.length + 1,
                                        product: prodLabel,
                                        barcode: (m['barcode'] ?? '').toString(),
                                        sku: (m['sku'] ?? '').toString(),
                                        mixtureName: (m['mixtureName'] ?? '').toString(),
                                        quantity: SafeCast.toDouble(m['qty']),
                                        doseAmount: SafeCast.toDouble(m['doseAmount']),
                                        dosePerTime: SafeCast.toDouble(m['dosePerTime']),
                                        doseTimes: SafeCast.toInt(m['doseTimes'], 1),
                                        duration: SafeCast.toDouble(m['duration']),
                                        durationType: (m['durationType'] ?? 'ساعة').toString(),
                                        cost: SafeCast.toDouble(m['total']),
                                      ));
                                    } else {
                                      _pharmacyTreatments.add(PharmacyTreatment(
                                        id: _pharmacyTreatments.length + 1,
                                        product: prodLabel,
                                        barcode: (m['barcode'] ?? '').toString(),
                                        sku: (m['sku'] ?? '').toString(),
                                        quantity: SafeCast.toDouble(m['qty']),
                                        doseAmount: SafeCast.toDouble(m['doseAmount']),
                                        doseTimes: SafeCast.toInt(m['doseTimes'], 1),
                                        duration: SafeCast.toDouble(m['duration']),
                                        durationType: (m['durationType'] ?? 'ساعة').toString(),
                                        cost: SafeCast.toDouble(m['total']),
                                      ));
                                    }
                                  }
                                });

                                final invId = _ensureVisitInvoiceAndAppend(
                                  [],
                                  note: isMixture ? 'خلطة علاجية متعددة الأدوية' : 'وصفة طبية متعددة الأدوية',
                                );

                                final orderId = vetProv.addPharmacyOrderFromVisit(
                                  bookingNo: _reservationNo,
                                  clientName: _clientName,
                                  phone: _clientPhone,
                                  animalName: _animalName,
                                  species: _species,
                                  breed: _breed,
                                  diagnosis: _diagnoses.isNotEmpty
                                      ? _diagnoses.first.medicalDiagnosis
                                      : (isMixture ? (finalBundle.first['mixtureName'] ?? 'خلطة علاجية').toString() : ''),
                                  existingInvoiceId: invId,
                                  mergeWithPendingOrder: true,
                                  animalScope: applyForWholeHerd ? _animalScope : 'single',
                                  headCount: effectiveHeads,
                                  medicines: finalBundle
                                      .asMap()
                                      .entries
                                      .map((entry) => {
                                            'id': entry.key + 1,
                                            'name': entry.value['name'],
                                            if ((entry.value['barcode'] ?? '').toString().isNotEmpty)
                                              'barcode': entry.value['barcode'],
                                            if ((entry.value['sku'] ?? '').toString().isNotEmpty)
                                              'sku': entry.value['sku'],
                                            'perHeadQty': entry.value['perHeadQty'],
                                            'qty': entry.value['qty'],
                                            'unitPrice': entry.value['unitPrice'],
                                            'total': entry.value['total'],
                                            'isMixture': isMixture,
                                            if (isMixture) 'mixtureName': entry.value['mixtureName'],
                                            'dosageInstructions': entry.value['dosageInstructions'],
                                          })
                                      .toList(),
                                );

                                final totalUnits = finalBundle.fold<int>(0, (s, e) => s + SafeCast.toInt(e['qty']));
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'تم إرسال ${finalBundle.length} أدوية (إجمالي $totalUnits وحدة) إلى طلب الصيدلية $orderId والفاتورة $invId',
                                    ),
                                    backgroundColor: const Color(0xFF0F6224),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.send_rounded, size: 18),
                              label: Text(
                                'حفظ وإرسال إلى الصيدلية (${stagedMedicines.length + (selectedMedName != null ? 1 : 0)} دواء)',
                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  5. OPERATIONS
  // ═══════════════════════════════════════════════════════

  Widget _buildOperationsSection() {
    return _sectionCard(
      title: 'العمليات الجراحية والولادة',
      totalCost: _operations.fold(0, (s, o) => s + o.cost),
      onAdd: _showAddOperationDialog,
      child: _table(
        headers: ['الرقم', 'نوع العملية', 'تاريخ العملية', 'التكلفة', 'حالة العملية', 'إجراء'],
        rows: _operations.map((op) => [
          _cell('${op.id}'), _cell(op.operationType), _cell(op.operationDate),
          _cell('${op.cost.toStringAsFixed(0)} ر'),
          _statusBadge(op.operationStatus),
          _delBtn(() {
            setState(() => _operations.removeWhere((e) => e.id == op.id));
            _syncClinicalStateAfterDelete(removeInvoiceItemMatch: op.operationType);
          }),
        ]).toList(),
      ),
    );
  }

  void _showAddOperationDialog() {
    _opSelectedType = null;
    _opStatusType = 'تمت العملية';
    _opDate = null;
    final customOpCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: '350');
    final herdCtrl = TextEditingController(text: '${_headCount > 1 ? _headCount : 5}');
    bool applyToHerd = _headCount > 1;
    bool deferPaymentToOtherDays = false;
    DateTime? dueDate;
    _opCostCtrl.text = (350 * (applyToHerd ? _headCount : 1)).toStringAsFixed(0);
    String? validationError;

    showDialog(context: context, builder: (ctx) => ErpManagedControllers(
      controllers: [customOpCtrl, unitCtrl, herdCtrl],
      child: _dialog(
        title: 'إضافة عملية جراحية / ولادة :',
        child: StatefulBuilder(builder: (_, ss) => Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _dlgLabel('العملية / التوليد البيطري :'), const SizedBox(height: 6),
          _drop(
            hint: 'اختر العملية (ولادة، قيصرية، جراحة...)',
            value: _opSelectedType,
            items: _operationBasePrices.keys.toList(),
            onChange: (v) => ss(() {
              _opSelectedType = v;
              if (v != null && _operationBasePrices.containsKey(v)) {
                final base = _operationBasePrices[v]!;
                unitCtrl.text = base.toStringAsFixed(0);
                final effectiveHeads = applyToHerd ? (int.tryParse(herdCtrl.text.trim()) ?? _headCount).clamp(1, 100000) : 1;
                _opCostCtrl.text = (base * effectiveHeads).toStringAsFixed(0);
              }
            }),
          ),
          if (_opSelectedType == 'عملية أخرى (تحديد يدوي)') ...[
            const SizedBox(height: 10),
            _field(customOpCtrl, 'أدخل اسم العملية أو الإجراء يدوياً'),
          ],
          const SizedBox(height: 12),
          _dlgLabel('حالة العملية :'), const SizedBox(height: 6),
          _drop(hint: 'حالة العملية', value: _opStatusType,
            items: ['تمت العملية', 'عملية معلقة', 'جارية / متابعة', 'ملغاة'],
            onChange: (v) => ss(() => _opStatusType = v)),
          const SizedBox(height: 12),
          _dlgLabel('موعد التنفيذ :'), const SizedBox(height: 6),
          // Date picker field
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: ctx,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
              );
              if (picked != null) ss(() => _opDate = picked);
            },
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(color: const Color(0xFF0F6224).withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.calendar_month_outlined, size: 16, color: Color(0xFF0F6224)),
                ),
                const SizedBox(width: 8),
                Text(
                  _opDate != null ? '${_opDate!.year}-${_opDate!.month.toString().padLeft(2, '0')}-${_opDate!.day.toString().padLeft(2, '0')}' : 'حدد موعد العملية',
                  style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: _opDate != null ? AppColors.textDark : AppColors.textGray),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          _buildHerdDoctorPricingBox(
            applyToHerd: applyToHerd,
            unitPriceCtrl: unitCtrl,
            herdCountCtrl: herdCtrl,
            totalCostCtrl: _opCostCtrl,
            onToggleHerd: (v) => applyToHerd = v,
            ss: ss,
            rateLabel: 'تسعير العملية للرأس (تعديل الطبيب) :',
          ),
          _dlgLabel('إجمالي تكلفة العملية (رأس أو قطيع كامل) :'), const SizedBox(height: 6),
          _costField(
            _opCostCtrl,
            onChanged: (v) {
              final total = double.tryParse(v.trim()) ?? 0.0;
              final effectiveHeads = applyToHerd ? (int.tryParse(herdCtrl.text.trim()) ?? _headCount).clamp(1, 100000) : 1;
              if (effectiveHeads > 0) {
                unitCtrl.text = (total / effectiveHeads).toStringAsFixed(0);
              }
            },
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Column(
              children: [
                Material(
                  color: Colors.transparent,
                  child: CheckboxListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: const Text(
                      'العمل على نفس الفاتورة والسداد في أيام أخرى (مثل الولادة)',
                      style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: Color(0xFF1E3A8A)),
                    ),
                    value: deferPaymentToOtherDays,
                    activeColor: const Color(0xFF1E3A8A),
                    onChanged: (v) => ss(() => deferPaymentToOtherDays = v ?? false),
                  ),
                ),
                if (deferPaymentToOtherDays)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: DateTime.now().add(const Duration(days: 7)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                          builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
                        );
                        if (picked != null) ss(() => dueDate = picked);
                      },
                      icon: const Icon(Icons.event_available_rounded, size: 15),
                      label: Text(
                        dueDate != null
                            ? 'تاريخ السداد المحدد: ${dueDate!.year}-${dueDate!.month.toString().padLeft(2, '0')}-${dueDate!.day.toString().padLeft(2, '0')}'
                            : 'تحديد تاريخ الدفع في يوم آخر (اختياري)',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (validationError != null) ...[
            Text(validationError!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
            const SizedBox(height: 10),
          ],
          _submitBtn(() {
            if (_opSelectedType == null ||
                (_opSelectedType == 'عملية أخرى (تحديد يدوي)' && customOpCtrl.text.trim().isEmpty)) {
              ss(() => validationError = 'يرجى اختيار نوع العملية أو كتابتها قبل الحفظ');
              return;
            }
            final opType = _opSelectedType == 'عملية أخرى (تحديد يدوي)'
                ? customOpCtrl.text.trim()
                : _opSelectedType!;
            final effectiveHeads = applyToHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
            final cost = (double.tryParse(normalizeAsciiDigits(_opCostCtrl.text)) ?? 0).clamp(0.0, double.infinity);
            final unitPrice = effectiveHeads > 0 ? cost / effectiveHeads : cost;
            final opStatus = _opStatusType ?? 'تمت العملية';
            final dueDateStr = dueDate != null
                ? '${dueDate!.year}-${dueDate!.month.toString().padLeft(2, '0')}-${dueDate!.day.toString().padLeft(2, '0')}'
                : null;
            setState(() => _operations.add(MedicalOperation(
              id: _nextLocalId(),
              operationType: effectiveHeads > 1 ? '$opType ($effectiveHeads رأس)' : opType,
              operationDate: _opDate != null ? '${_opDate!.year}-${_opDate!.month}-${_opDate!.day}' : 'اليوم',
              operationStatus: opStatus,
              cost: cost,
            )));
            final vetProv = context.read<VeterinaryProvider>();
            final usedInvId = vetProv.recordClinicOperation(
              existingInvoiceId: _activeInvoiceId,
              visitId: widget.visitData?['id'] ?? _reservationNo,
              clientName: _clientName,
              phone: _clientPhone,
              animalName: _animalName,
              species: _species,
              operationName: opType,
              status: opStatus,
              headCount: effectiveHeads,
              unitPrice: unitPrice,
              totalPrice: cost,
              animalScope: applyToHerd ? (_animalScope == 'single' ? 'herd' : _animalScope) : 'single',
              deferPaymentToOtherDays: deferPaymentToOtherDays,
              paymentDueDate: dueDateStr,
            );
            _activeInvoiceId = usedInvId;
            vetProv.recordVisitClinicalUpdate(
              visitId: widget.visitData?['id'] ?? _reservationNo,
              linkedInvoiceId: usedInvId,
              operationsCount: _operations.length,
              clinicalRecord: _serializeClinicalRecord(),
            );
            String? glWarn;
            if (cost > 0) {
              final accProv = context.read<AccountingProvider>();
              if (accProv.isPeriodClosed(DateTime.now())) {
                glWarn = 'تنبيه: تم تسجيل العملية لكن الفترة المحاسبية مقفلة';
              } else {
                try {
                  accProv.recordInvoiceCreationEntry(
                    invoiceId: usedInvId,
                    clientName: _clientName,
                    serviceType: 'عملية / ولادة: $opType',
                    netSubtotal: SafeCast.roundMoney(cost),
                    vatAmount: SafeCast.roundMoney(cost * 0.15),
                    createdBy: 'طبيب العيادة',
                  );
                } catch (e) {
                  glWarn = 'تنبيه محاسبي: $e';
                }
              }
            }
            Navigator.pop(ctx);
            if (glWarn != null && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(glWarn), backgroundColor: Colors.orange.shade800),
              );
            }
          }),
        ],
      )),
      ),
    ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  6. LAB TESTS
  // ═══════════════════════════════════════════════════════

  Widget _buildLabTestsSection() {
    final orders = {
      for (final order in context.watch<LabProvider>().orders)
        if (order.invoiceId == _activeInvoiceId && !order.isIntakePlaceholder) order.id: order,
    };
    final legacy = _labTests.where((test) => test.orderId == null && !orders.values.any(
      (order) => order.testCategory.contains(test.medicalTest.split(' (').first),
    ));
    return _sectionCard(
      title: 'تحاليل معمل',
      totalCost: orders.values.where((o) => o.status != SampleStatus.rejected)
          .fold<double>(0, (sum, o) => sum + o.testPrice) +
          legacy.fold<double>(0, (s, l) => s + l.price),
      onAdd: _showAddLabTestDialog,
      child: _table(
        headers: ['الباركود', 'التحليل الطبي', 'الحيوان', 'السعر', 'الحالة'],
        rows: [
          for (final order in orders.values)
            [
              _cell(order.barcode), _cell(order.testCategory), _cell(order.patientName),
              _cell((order.status == SampleStatus.rejected ? 0.0 : order.testPrice).toStringAsFixed(2)),
              _cell(order.awaitingCollection ? 'بانتظار السحب' :
                  order.status == SampleStatus.rejected ? 'مرفوضة' :
                  order.status == SampleStatus.approved ? 'معتمدة' :
                  order.status == SampleStatus.pendingApproval ? 'للمراجعة' : 'قيد التحليل'),
            ],
          for (final l in legacy) [
            _cell('${l.id}'), _cell(l.mainCategory), _cell(l.medicalTest),
            _cell(l.price.toStringAsFixed(2)),
            _delBtn(() {
              setState(() => _labTests.removeWhere((e) => e.id == l.id));
              _syncClinicalStateAfterDelete(removeInvoiceItemMatch: l.medicalTest);
            }),
          ],
        ],
      ),
    );
  }

  void _showAddLabTestDialog() {
    final labProv = context.read<LabProvider>();
    final Map<String, List<String>> dynamicMap = {
      for (final entry in _labTestsMap.entries) entry.key: List.from(entry.value),
    };
    for (final def in labProv.testDefinitions.where((t) => t.isActive)) {
      final cat = def.category.nameAr;
      dynamicMap.putIfAbsent(cat, () => []);
      if (!dynamicMap[cat]!.contains(def.nameAr)) {
        dynamicMap[cat]!.add(def.nameAr);
      }
    }

    _labSelectedCategory = null;
    _labSelectedTest = null;
    final unitCtrl = TextEditingController(text: '100');
    final herdCtrl = TextEditingController(text: '${_headCount > 1 ? _headCount : 5}');
    bool applyLabToWholeHerd = _headCount > 1;
    _labPriceCtrl.text = (100 * (applyLabToWholeHerd ? _headCount : 1)).toStringAsFixed(0);

    String? validationError;

    showDialog(context: context, builder: (ctx) => ErpManagedControllers(
      controllers: [unitCtrl, herdCtrl],
      child: _dialog(
        title: 'إضافة تحاليل معمل :',
        child: StatefulBuilder(builder: (_, ss) => Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _dlgLabel('فئة التحليل الأساسية :'), const SizedBox(height: 6),
            _drop(
              hint: 'فئة التحليل',
              value: _labSelectedCategory,
              items: dynamicMap.keys.toList(),
              onChange: (v) => ss(() { _labSelectedCategory = v; _labSelectedTest = null; validationError = null; }),
            ),
            const SizedBox(height: 12),
            _dlgLabel('التحليل الطبي :'), const SizedBox(height: 6),
            _drop(
              hint: 'التحليل الطبي',
              value: _labSelectedTest,
              items: _labSelectedCategory != null ? (dynamicMap[_labSelectedCategory] ?? []) : [],
              onChange: (v) {
                ss(() {
                  validationError = null;
                  _labSelectedTest = v;
                  final matched = labProv.testDefinitions.where((t) => t.nameAr == v).toList();
                  final base = matched.isNotEmpty ? matched.first.getPriceForSpecies(_species) : 100.0;
                  unitCtrl.text = base.toStringAsFixed(2);
                  final effectiveHeads = applyLabToWholeHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
                  _labPriceCtrl.text = (base * effectiveHeads).toStringAsFixed(2);
                });
              },
            ),
            const SizedBox(height: 12),
            _buildHerdDoctorPricingBox(
              applyToHerd: applyLabToWholeHerd,
              unitPriceCtrl: unitCtrl,
              herdCountCtrl: herdCtrl,
              totalCostCtrl: _labPriceCtrl,
              onToggleHerd: (v) => applyLabToWholeHerd = v,
              ss: ss,
              rateLabel: 'سعر التحليل للرأس (مرن - تعديل الطبيب) :',
            ),
            _dlgLabel('إجمالي سعر التحاليل :'), const SizedBox(height: 6),
            _costField(_labPriceCtrl),
            if (validationError != null) ...[
              const SizedBox(height: 10),
              Text(validationError!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
            ],
            const SizedBox(height: 20),
            _submitBtn(() {
              final category = _labSelectedCategory?.trim() ?? '';
              final testName = _labSelectedTest?.trim() ?? '';
              if (category.isEmpty || testName.isEmpty) {
                ss(() => validationError = 'يرجى اختيار فئة التحليل والتحليل الطبي المطلوب قبل الحفظ');
                return;
              }
              final raw = double.tryParse(normalizeAsciiDigits(_labPriceCtrl.text));
              if (raw == null || !raw.isFinite || raw < 0) {
                ss(() => validationError = 'أدخل سعراً صالحاً للتحليل');
                return;
              }
              final price = SafeCast.roundMoney(raw);
              final effectiveHeads = applyLabToWholeHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
              final now = DateTime.now();
              final newLabOrderId = UniqueIdGenerator.next('LAB');
              final definition = labProv.testDefinitions.where((t) => t.nameAr == testName && t.isActive).firstOrNull;
              final workflow = LabErpWorkflow(lab: labProv, veterinary: context.read<VeterinaryProvider>(),
                  accounting: context.read<AccountingProvider>());
              try {
                final existing = workflow.veterinary.findInvoiceById(_activeInvoiceId ?? '');
                if (existing == null) {
                  workflow.validateIntake('', net: price, vat: SafeCast.roundMoney(price * 0.15));
                  _ensureVisitInvoiceAndAppend(const [], note: 'طلب تحليل مختبر من العيادة');
                } else {
                  workflow.validateOwner(_activeInvoiceId!, _clientName, _clientPhone);
                }
                workflow.registerOrders([
                  LabSampleOrder(
                    id: newLabOrderId,
                    barcode: UniqueIdGenerator.next('SMP-${now.year}'),
                    invoiceId: _activeInvoiceId!,
                    patientName: _animalName,
                    speciesOrType: '$_species - $_breed',
                    doctorName: 'طبيب الزيارة',
                    testCategory: '$category - $testName',
                    deviceName: 'يدوي / حسب توجيه المختبر',
                    orderDate: now,
                    results: [],
                    testPrice: price,
                    intakeDetails: {
                      'awaitingCollection': true,
                      if (definition != null) 'testCodes': [definition.code],
                      if (definition != null) 'specimen': definition.specimenType.nameAr,
                    },
                    patientInfo: VetPatientInfo(
                      animalName: _animalName, species: _species, breed: _breed,
                      age: effectiveHeads > 1 ? '$effectiveHeads رأس' : _age,
                      gender: effectiveHeads > 1 ? 'مختلط / قطيع' : _gender,
                      weight: _weight, animalScope: applyLabToWholeHerd ? _animalScope : 'single',
                      headCount: effectiveHeads,
                    ),
                  ),
                ], owner: _clientName, phone: _clientPhone, source: 'زيارة عيادة بيطرية');
              } on Exception catch (error) {
                ss(() => validationError = error.toString().replaceFirst('Exception: ', ''));
                return;
              }
              setState(() => _labTests.add(LabTest(
                id: _nextLocalId(), orderId: newLabOrderId, mainCategory: category,
                medicalTest: effectiveHeads > 1 ? '$testName ($effectiveHeads رأس)' : testName,
                price: price,
              )));
              _ensureVisitInvoiceAndAppend(const []);
            Navigator.pop(ctx);
          }),
        ],
      )),
      ),
    ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  7. ACCESSORIES
  // ═══════════════════════════════════════════════════════

  Widget _buildAccessoriesSection() {
    return _sectionCard(
      title: 'تجهيزات',
      totalCost: _accessories.fold(0, (s, a) => s + a.cost),
      onAdd: _showAddAccessoryDialog,
      child: _table(
        headers: ['الرقم', 'المادة', 'الكمية', 'الوحدة القياسية', 'عدد المرات', 'الجرعة لكل مرة', 'سعر الكمية', 'إجراء'],
        rows: _accessories.map((a) => [
          _cell('${a.id}'), _cell(a.name), _cell('${a.quantity.toStringAsFixed(0)}'),
          _cell(a.standardUnit), _cell('${a.times}'), _cell('${a.dosePerTime.toStringAsFixed(0)}'),
          _cell('${a.cost.toStringAsFixed(0)}'),
          _delBtn(() {
            setState(() => _accessories.removeWhere((e) => e.id == a.id));
            _syncClinicalStateAfterDelete(removeInvoiceItemMatch: a.name);
          }),
        ]).toList(),
      ),
    );
  }

  void _showAddAccessoryDialog() {
    _accNameCtrl.clear(); _accQtyCtrl.text = '1'; _accUnitCtrl.clear();
    _accTimesCtrl.clear(); _accDoseCtrl.clear();
    final unitCtrl = TextEditingController(text: '15');
    final herdCtrl = TextEditingController(text: '${_headCount > 1 ? _headCount : 5}');
    bool applyToHerd = _headCount > 1;
    _accCostCtrl.text = (15 * (applyToHerd ? _headCount : 1)).toStringAsFixed(0);
    String? validationError;

    showDialog(context: context, builder: (ctx) => ErpManagedControllers(
      controllers: [unitCtrl, herdCtrl],
      child: _dialog(
        title: 'إضافة تجهيز :',
        child: StatefulBuilder(builder: (_, ss) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          _dlgLabel('اسم المادة :'), const SizedBox(height: 6),
          _field(_accNameCtrl, 'اسم المادة'),
          const SizedBox(height: 12),
          _dlgLabel('الكمية للرأس :'), const SizedBox(height: 6),
          _field(_accQtyCtrl, 'الكمية', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('الوحدة القياسية :'), const SizedBox(height: 6),
          _field(_accUnitCtrl, 'الوحدة القياسية'),
          const SizedBox(height: 12),
          _dlgLabel('عدد المرات :'), const SizedBox(height: 6),
          _field(_accTimesCtrl, 'عدد المرات', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('الجرعة لكل مرة :'), const SizedBox(height: 6),
          _field(_accDoseCtrl, 'الجرعة', type: TextInputType.number),
          const SizedBox(height: 12),
          _buildHerdDoctorPricingBox(
            applyToHerd: applyToHerd,
            unitPriceCtrl: unitCtrl,
            herdCountCtrl: herdCtrl,
            totalCostCtrl: _accCostCtrl,
            onToggleHerd: (v) => applyToHerd = v,
            ss: ss,
          ),
          _dlgLabel('التكلفة الإجمالية :'), const SizedBox(height: 6),
          _costField(_accCostCtrl),
          if (validationError != null) ...[
            const SizedBox(height: 10),
            Text(validationError!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
          ],
          const SizedBox(height: 20),
          _submitBtn(() {
            final matName = _accNameCtrl.text.trim();
            if (matName.isEmpty) {
              ss(() => validationError = 'يرجى إدخال اسم المادة / التجهيز قبل الحفظ');
              return;
            }
            final effectiveHeads = applyToHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
            final totalQty = (double.tryParse(normalizeAsciiDigits(_accQtyCtrl.text)) ?? 1) * effectiveHeads;
            final cost = double.tryParse(normalizeAsciiDigits(_accCostCtrl.text)) ?? 0;
            final unitPrice = effectiveHeads > 0 ? cost / effectiveHeads : cost;
            setState(() => _accessories.add(Accessory(
              id: _accessories.length + 1,
              name: effectiveHeads > 1 ? '$matName ($effectiveHeads رأس)' : matName,
              quantity: totalQty,
              standardUnit: _accUnitCtrl.text.trim().isNotEmpty ? _accUnitCtrl.text.trim() : 'وحدة',
              times: int.tryParse(normalizeAsciiDigits(_accTimesCtrl.text)) ?? 0,
              dosePerTime: double.tryParse(normalizeAsciiDigits(_accDoseCtrl.text)) ?? 0,
              cost: cost,
            )));
            _ensureVisitInvoiceAndAppend(
              [
                {
                  'name': 'تجهيز: $matName${effectiveHeads > 1 ? " ($effectiveHeads رأس)" : ""}',
                  'qty': effectiveHeads,
                  'unitPrice': unitPrice,
                  'total': cost,
                },
              ],
              note: 'تجهيزات ومستهلكات عيادة',
            );
            Navigator.pop(ctx);
          }),
        ])),
      ),
    ));
  }

  // ═══════════════════════════════════════════════════════
  //  8. VACCINATION
  // ═══════════════════════════════════════════════════════

  Widget _buildVaccinationSection() {
    return _sectionCard(
      title: 'تطعيم',
      totalCost: _vaccinations.fold(0, (s, v) => s + v.cost),
      onAdd: _showAddVaccinationDialog,
      child: _vaccinations.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: Text('لا توجد تطعيمات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray))),
            )
          : _table(
              headers: ['الرقم', 'نوع التطعيم', 'العيار', 'الكمية', 'الجرعة/مرة', 'عدد المرات', 'إجراء'],
              rows: _vaccinations.map((v) => [
                _cell('${v.id}'), _cell(v.vaccineType), _cell(v.vaccineStrength),
                _cell('${v.quantity.toStringAsFixed(0)}'), _cell('${v.dosePerTime.toStringAsFixed(0)}'),
                _cell('${v.doseTimes}'),
                _delBtn(() {
                  setState(() => _vaccinations.removeWhere((e) => e.id == v.id));
                  _syncClinicalStateAfterDelete(removeInvoiceItemMatch: 'تطعيم: ${v.vaccineType}');
                }),
              ]).toList(),
            ),
    );
  }

  void _showAddVaccinationDialog() {
    _vacType = null; _vacStrength = null; _vacQtyCtrl.text = '1';
    _vacDoseCtrl.clear(); _vacTimesCtrl.clear(); _vacDurationType = 'ساعة';
    final unitCtrl = TextEditingController(text: '30');
    final herdCtrl = TextEditingController(text: '${_headCount > 1 ? _headCount : 5}');
    bool applyToHerd = _headCount > 1;
    _vacCostCtrl.text = (30 * (applyToHerd ? _headCount : 1)).toStringAsFixed(0);
    String? validationError;

    showDialog(context: context, builder: (ctx) => ErpManagedControllers(
      controllers: [unitCtrl, herdCtrl],
      child: _dialog(
        title: 'إضافة تطعيم (حيوان / قطيع) :',
        child: StatefulBuilder(builder: (_, ss) => Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _dlgLabel('نوع التطعيم :'), const SizedBox(height: 6),
            _drop(
              hint: 'التطعيم',
              value: _vacType,
              items: _vaccineBasePrices.keys.toList(),
              onChange: (v) => ss(() {
                validationError = null;
                _vacType = v;
                if (v != null && _vaccineBasePrices.containsKey(v)) {
                  final base = _vaccineBasePrices[v]!;
                  unitCtrl.text = base.toStringAsFixed(0);
                  final effectiveHeads = applyToHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
                  _vacCostCtrl.text = (base * effectiveHeads).toStringAsFixed(0);
                }
              }),
            ),
            const SizedBox(height: 12),
            _dlgLabel('عيار التطعيم :'), const SizedBox(height: 6),
            _drop(hint: 'حدد العيار', value: _vacStrength,
              items: ['0.5 مل', '1 مل', '2 مل', '5 مل'],
              onChange: (v) => ss(() => _vacStrength = v)),
            const SizedBox(height: 12),
            _dlgLabel('كمية التطعيم للرأس :'), const SizedBox(height: 6),
            _drop(hint: 'حدد الكمية', value: _vacQtyLabel,
              items: ['1 جرعة', '2 جرعة', '3 جرعات'],
              onChange: (v) => ss(() {
                _vacQtyLabel = v;
                _vacQtyCtrl.text = v?.split(' ').first ?? '1';
              })),
            const SizedBox(height: 12),
            _dlgLabel('الجرعة كل مرة :'), const SizedBox(height: 6),
            _field(_vacDoseCtrl, 'حدد الجرعة', type: TextInputType.number),
            const SizedBox(height: 12),
            _dlgLabel('عدد مرات التطعيم :'), const SizedBox(height: 6),
            _field(_vacTimesCtrl, 'حدد عدد المرات', type: TextInputType.number),
            const SizedBox(height: 12),
            _dlgLabel('نوع المدة الفاصلة :'), const SizedBox(height: 6),
            _drop(hint: 'ساعة', value: _vacDurationType,
              items: ['ساعة', 'يوم', 'أسبوع', 'شهر'],
              onChange: (v) => ss(() => _vacDurationType = v)),
            const SizedBox(height: 12),
            _buildHerdDoctorPricingBox(
              applyToHerd: applyToHerd,
              unitPriceCtrl: unitCtrl,
              herdCountCtrl: herdCtrl,
              totalCostCtrl: _vacCostCtrl,
              onToggleHerd: (v) => applyToHerd = v,
              ss: ss,
              rateLabel: 'سعر الجرعة للرأس (تعديل الطبيب) :',
            ),
            _dlgLabel('التكلفة الإجمالية للتطعيم :'), const SizedBox(height: 6),
            _costField(_vacCostCtrl),
            if (validationError != null) ...[
              const SizedBox(height: 10),
              Text(validationError!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
            ],
            const SizedBox(height: 20),
            _submitBtn(() {
              final vacName = _vacType?.trim() ?? '';
              if (vacName.isEmpty) {
                ss(() => validationError = 'يرجى اختيار نوع التطعيم قبل الحفظ');
                return;
              }
              final effectiveHeads = applyToHerd ? (int.tryParse(normalizeAsciiDigits(herdCtrl.text)) ?? _headCount).clamp(1, 100000) : 1;
              final perHeadQty = double.tryParse(normalizeAsciiDigits(_vacQtyCtrl.text)) ?? 1;
              final cost = double.tryParse(normalizeAsciiDigits(_vacCostCtrl.text)) ?? 0;
              final unitPrice = effectiveHeads > 0 ? cost / effectiveHeads : cost;
              setState(() => _vaccinations.add(Vaccination(
                id: _nextLocalId(),
                vaccineType: effectiveHeads > 1 ? '$vacName ($effectiveHeads رأس)' : vacName,
                vaccineStrength: _vacStrength ?? '1 مل',
                quantity: perHeadQty * effectiveHeads,
                dosePerTime: double.tryParse(normalizeAsciiDigits(_vacDoseCtrl.text)) ?? 0,
                doseTimes: int.tryParse(normalizeAsciiDigits(_vacTimesCtrl.text)) ?? 1,
                durationType: _vacDurationType ?? 'يوم',
                cost: cost,
              )));
              _ensureVisitInvoiceAndAppend(
                [
                  {
                    'name': 'تطعيم: $vacName${effectiveHeads > 1 ? " ($effectiveHeads رأس)" : ""}',
                    'qty': effectiveHeads,
                    'unitPrice': unitPrice,
                    'total': cost,
                  },
                ],
                note: 'تطعيم وتحصين بالعيادة',
              );
              Navigator.pop(ctx);
            }),
          ],
        )),
      ),
    ));
  }

  // ═══════════════════════════════════════════════════════
  //  DIALOG & FIELD HELPERS
  // ═══════════════════════════════════════════════════════

  Widget _dialog({required String title, required Widget child}) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430, maxHeight: 640),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // Title bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE)))),
              child: Row(children: [
                Builder(
                  builder: (dCtx) => GestureDetector(
                    onTap: () => Navigator.pop(dCtx),
                    child: const Icon(Icons.close, size: 18, color: AppColors.textGray),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.bold),
                  ),
                ),
              ]),
            ),
            Flexible(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child)),
          ]),
        ),
      ),
    );
  }

  Widget _dlgLabel(String text) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Text(text, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
  );

  Widget _field(TextEditingController ctrl, String hint, {TextInputType type = TextInputType.text, ValueChanged<String>? onChanged}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextField(
        controller: ctrl, textDirection: TextDirection.rtl, keyboardType: type,
        onChanged: onChanged,
        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
        decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray), border: InputBorder.none),
      ),
    );
  }

  Widget _textArea(TextEditingController ctrl, String hint) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextField(
        controller: ctrl, textDirection: TextDirection.rtl, maxLines: 4,
        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
        decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray), border: InputBorder.none),
      ),
    );
  }

  static const Map<String, double> _diagnosisBasePrices = {
    'الكشف الأول': 100.0,
    'الكشف الثاني': 50.0,
    'كشف متابعة': 50.0,
    'كشف طارئ': 150.0,
    'فحص تناسلي وسونار حمل': 120.0,
    'فحص قطيع شامل بالعيادة': 60.0,
  };

  static const Map<String, double> _operationBasePrices = {
    'ولادة طبيعية ومتابعة ما بعد الولادة': 350.0,
    'عملية ولادة قيصرية (Cesarean Section)': 1500.0,
    'علاج عسر ولادة وتعديل وضع الجنين (Dystocia)': 600.0,
    'إزالة مشيمة محتجزة وتنظيف رحمي': 300.0,
    'إرجاع وخياطة انقلاب رحمي / مهبلي': 750.0,
    'عملية تنظيف قناة الأذن جراحياً': 450.0,
    'جراحة كرش / استخراج أجسام غريبة': 1200.0,
    'خصي / إخصاء': 350.0,
    'خياطة جرح وتضميد': 250.0,
    'فتح وتنظيف خراج': 200.0,
    'استئصال كتلة / ورم': 800.0,
    'تنظير / سونار تشخيصي': 300.0,
    'عملية أخرى (تحديد يدوي)': 300.0,
  };

  static const Map<String, double> _vaccineBasePrices = {
    'تطعيم معوي للقطيع (Enterotoxemia)': 25.0,
    'تطعيم دموي (Pasteurella)': 25.0,
    'تطعيم الحمى القلاعية (FMD)': 35.0,
    'تطعيم البروسيلا (Brucella)': 30.0,
    'تطعيم جدري الأغنام / الإبل': 25.0,
    'تطعيم الكلب الثلاثي': 120.0,
    'تطعيم السعار': 100.0,
    'تطعيم برفو': 110.0,
    'تطعيم القطة الخماسي': 130.0,
  };

  Widget _buildHerdDoctorPricingBox({
    required bool applyToHerd,
    required TextEditingController unitPriceCtrl,
    required TextEditingController herdCountCtrl,
    required TextEditingController totalCostCtrl,
    required ValueChanged<bool> onToggleHerd,
    required void Function(void Function()) ss,
    String rateLabel = 'سعر الوحدة / الرأس (تعديل الطبيب) :',
  }) {
    int currentHeads() => applyToHerd
        ? (int.tryParse(normalizeAsciiDigits(herdCountCtrl.text.trim())) ?? _headCount).clamp(1, 100000)
        : 1;
    final int effectiveHeads = currentHeads();

    void recalcTotal() {
      final unit = double.tryParse(normalizeAsciiDigits(unitPriceCtrl.text.trim())) ?? 0.0;
      totalCostCtrl.text = (unit * currentHeads()).toStringAsFixed(0);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Material(
            color: Colors.transparent,
            child: CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(
                _headCount > 1
                    ? 'تطبيق التسعير على القطيع ($effectiveHeads رأس)'
                    : 'تطبيق لقطيع / مجموعة رؤوس (بدل حيوان واحد)',
                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF7A0C0C)),
              ),
              value: applyToHerd,
              activeColor: const Color(0xFF7A0C0C),
              onChanged: (v) => ss(() {
                final next = v ?? false;
                onToggleHerd(next);
                final nextHeads = next ? (int.tryParse(herdCountCtrl.text.trim()) ?? _headCount).clamp(1, 100000) : 1;
                final unit = double.tryParse(unitPriceCtrl.text.trim()) ?? 0.0;
                totalCostCtrl.text = (unit * nextHeads).toStringAsFixed(0);
              }),
            ),
          ),
          if (applyToHerd) ...[
            _dlgLabel('عدد الرؤوس في هذا الإجراء :'),
            const SizedBox(height: 4),
            _field(
              herdCountCtrl,
              'عدد الرؤوس',
              type: TextInputType.number,
              onChanged: (_) => ss(recalcTotal),
            ),
            const SizedBox(height: 8),
          ],
          _dlgLabel(rateLabel),
          const SizedBox(height: 4),
          _costField(
            unitPriceCtrl,
            hint: 'سعر الرأس',
            onChanged: (_) => ss(recalcTotal),
          ),
        ],
      ),
    );
  }

  Widget _costField(TextEditingController ctrl, {String hint = 'التكلفة', ValueChanged<String>? onChanged}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        Container(
          width: 26, height: 26,
          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: const Center(child: Text('ر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary))),
        ),
        const SizedBox(width: 8),
        Expanded(child: TextField(
          controller: ctrl, textDirection: TextDirection.rtl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: onChanged,
          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
          decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray), border: InputBorder.none),
        )),
      ]),
    );
  }

  Widget _drop({required String hint, required String? value, required List<String> items, required void Function(String?) onChange}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(hint, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textGray, size: 18),
          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark),
          dropdownColor: Colors.white,
          items: items.map((s) => DropdownMenuItem<String>(value: s, child: Text(s))).toList(),
          onChanged: items.isEmpty ? null : onChange,
        ),
      ),
    );
  }

  Widget _submitBtn(VoidCallback onPressed) {
    return Center(child: SizedBox(
      width: 160, height: 42,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
        child: const Text('إضافة للفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
      ),
    ));
  }
}
