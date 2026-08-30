import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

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
  final double quantity;
  final double doseAmount;
  final int doseTimes;
  final double duration;
  final String durationType;
  double cost;
  PharmacyTreatment({required this.id, required this.product, required this.quantity, required this.doseAmount, required this.doseTimes, required this.duration, required this.durationType, required this.cost});
}

class MixtureItem {
  final int id;
  final String product;
  final double quantity;
  final double doseAmount;
  final double dosePerTime;
  final int doseTimes;
  final double duration;
  final String durationType;
  double cost;
  MixtureItem({required this.id, required this.product, required this.quantity, required this.doseAmount, required this.dosePerTime, required this.doseTimes, required this.duration, required this.durationType, required this.cost});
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
  LabTest({required this.id, required this.mainCategory, required this.medicalTest, required this.price});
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
  final Map<String, dynamic>? visitData;

  const VisitDetailScreen({super.key, this.onBack, this.visitData});

  @override
  State<VisitDetailScreen> createState() => _VisitDetailScreenState();
}

class _VisitDetailScreenState extends State<VisitDetailScreen> {
  // ── Visit Info ──────────────────────────────────────────
  String get _visitId => widget.visitData?['id'] != null ? '1231-0981-1209-${widget.visitData!['id'].toString().padLeft(4, '0')}' : '1231-0981-1209-8709';
  String get _visitDate => widget.visitData?['date'] ?? '12 - 7 - 2026';
  final String _labName = 'مختبر المبادئ البيطري';
  final String _labNameEn = 'AL - MABADI VETERINARY LAP';

  // ── Patient Info ────────────────────────────────────────
  String get _clientName => widget.visitData?['customerName'] ?? 'محمد خالد ابن سلمان';
  String get _clientPhone => widget.visitData?['phone'] ?? '+20 182763542';
  String get _reservationNo => widget.visitData?['id']?.toString() ?? '16';
  String get _animalName => 'الكلب ${widget.visitData?['animalName'] ?? 'دوغلاس'}';
  final String _gender = 'ذكر';
  final String _species = 'كلب';
  final String _breed = 'كلب بولدوغ';
  final String _birthDate = '2022 / 5 / 1';
  final String _age = '4 سنوات';
  final String _weight = '23 كيلوجرام';
  final String _color = 'بني مخطر';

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

  // ── Dialog: Pharmacy ───────────────────────────────────
  String? _pharmSelectedProduct;
  final _pharmQtyCtrl = TextEditingController();
  final _pharmDoseCtrl = TextEditingController();
  final _pharmTimesCtrl = TextEditingController();
  final _pharmDurationCtrl = TextEditingController();
  String? _pharmDurationType = 'ساعة';
  final _pharmCostCtrl = TextEditingController();

  // ── Dialog: Mixture Item ────────────────────────────────
  String? _mixSelectedProduct;
  final _mixQtyCtrl = TextEditingController();
  final _mixDoseCtrl = TextEditingController();
  final _mixDosePerTimeCtrl = TextEditingController();
  final _mixTimesCtrl = TextEditingController();
  final _mixDurationCtrl = TextEditingController();
  String? _mixDurationType = 'ساعة';
  final _mixCostCtrl = TextEditingController();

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

  @override
  void dispose() {
    _vsReadingCtrl.dispose();
    _vsCostCtrl.dispose();
    _diagDiagCtrl.dispose();
    _diagCostCtrl.dispose();
    _pharmQtyCtrl.dispose();
    _pharmDoseCtrl.dispose();
    _pharmTimesCtrl.dispose();
    _pharmDurationCtrl.dispose();
    _pharmCostCtrl.dispose();
    _mixQtyCtrl.dispose();
    _mixDoseCtrl.dispose();
    _mixDosePerTimeCtrl.dispose();
    _mixTimesCtrl.dispose();
    _mixDurationCtrl.dispose();
    _mixCostCtrl.dispose();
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
                      _buildPatientPanel(),
                    ]),
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildMainContent()),
                    _buildPatientPanel(),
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
            ..._actionButtons(),
            const Spacer(),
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
      ),
      _topPillBtn(
        label: 'طباعة الفاتورة',
        color: const Color(0xFF0F6224),
        icon: Icons.print_outlined,
      ),
      _topPillBtn(
        label: 'توجه للصيدلية',
        color: const Color(0xFF7A0C0C),
        icon: Icons.local_pharmacy_outlined,
      ),
      _topPillBtn(
        label: 'توجه للمعمل',
        color: const Color(0xFF7A0C0C),
        icon: Icons.biotech_outlined,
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

  Widget _buildPatientPanel() {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFEEEEEE))),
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

            // الحيوان
            const Text(
              'الحيوان :',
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
                    color: Color(0xFFE8F5E9),
                  ),
                  child: const Icon(
                    Icons.pets,
                    size: 20,
                    color: Color(0xFF0F6224),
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
                color: const Color(0xFFF7EBEB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _gender,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 11,
                  color: Color(0xFF7A0C0C),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const Divider(height: 24, color: Color(0xFFF0F0F0)),

            // Details List
            _detailRow('الفصيلة', _species),
            const SizedBox(height: 8),
            _detailRow('السلالة', _breed),
            const SizedBox(height: 8),
            _detailRow('تاريخ الولادة', _birthDate),
            const SizedBox(height: 8),
            _detailRow('العمر', _age),
            const SizedBox(height: 8),
            _detailRow('الوزن', _weight),
            const SizedBox(height: 8),
            _detailRow('اللون', _color),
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
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ID : $_visitId', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark)),
          const SizedBox(height: 2),
          Text('Date : $_visitDate', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
        ]),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(_labName, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark)),
          Text(_labNameEn, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
        ]),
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
      ('عملية طبية', Icons.healing_outlined, () => _showAddOperationDialog()),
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
              const Spacer(),
              Text('$title :', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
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
    return Column(children: [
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
          _cell(v.standardUnit), _delBtn(() => setState(() => _vitalSigns.removeWhere((e) => e.id == v.id))),
        ]).toList(),
      ),
    );
  }

  void _showAddVitalSignDialog() {
    _vsSelectedType = null; _vsReadingCtrl.clear(); _vsCostCtrl.clear();
    showDialog(context: context, builder: (ctx) => _dialog(
      title: 'إضافة كشف علامة حيوية :',
      child: StatefulBuilder(builder: (_, ss) => Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _dlgLabel('نوع الكشف :'), const SizedBox(height: 6),
          _drop(hint: 'نوع الكشف الأول', value: _vsSelectedType,
            items: ['قياس نبضات القلب', 'درجة الحرارة', 'ضغط الدم', 'معدل التنفس', 'تشبع الأكسجين'],
            onChange: (v) => ss(() => _vsSelectedType = v)),
          const SizedBox(height: 12),
          _dlgLabel('قراءة الجهاز :'), const SizedBox(height: 6),
          _field(_vsReadingCtrl, 'قراءة الجهاز', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('التكلفة :'), const SizedBox(height: 6),
          _costField(_vsCostCtrl),
          const SizedBox(height: 20),
          _submitBtn(() {
            setState(() => _vitalSigns.add(VitalSign(
              id: _vitalSigns.length + 1,
              examinationType: _vsSelectedType ?? 'كشف',
              deviceReading: double.tryParse(_vsReadingCtrl.text) ?? 0,
              standardUnit: 'BPM', cost: double.tryParse(_vsCostCtrl.text) ?? 0,
            )));
            Navigator.pop(ctx);
          }),
        ],
      )),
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
              _delBtn(() => setState(() => _diagnoses.removeWhere((e) => e.id == d.id))),
              const SizedBox(width: 8),
              Text('${d.id}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                child: Text(d.examinationType, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: AppColors.primary)),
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
    _diagSelectedType = null; _diagDiagCtrl.clear(); _diagCostCtrl.clear();
    showDialog(context: context, builder: (ctx) => _dialog(
      title: 'إضافة تشخيص طبي :',
      child: StatefulBuilder(builder: (_, ss) => Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _dlgLabel('نوع الكشف :'), const SizedBox(height: 6),
          _drop(hint: 'نوع الكشف', value: _diagSelectedType,
            items: ['الكشف الأول', 'الكشف الثاني', 'كشف متابعة', 'كشف طارئ'],
            onChange: (v) => ss(() => _diagSelectedType = v)),
          const SizedBox(height: 12),
          _dlgLabel('التشخيص الطبي :'), const SizedBox(height: 6),
          _textArea(_diagDiagCtrl, 'التشخيص الطبي'),
          const SizedBox(height: 12),
          _dlgLabel('التكلفة :'), const SizedBox(height: 6),
          _costField(_diagCostCtrl),
          const SizedBox(height: 20),
          _submitBtn(() {
            setState(() => _diagnoses.add(MedicalDiagnosis(
              id: _diagnoses.length + 1,
              examinationType: _diagSelectedType ?? 'كشف',
              medicalDiagnosis: _diagDiagCtrl.text,
              cost: double.tryParse(_diagCostCtrl.text) ?? 0,
            )));
            Navigator.pop(ctx);
          }),
        ],
      )),
    ));
  }

  // ═══════════════════════════════════════════════════════
  //  3. PHARMACY TREATMENT
  // ═══════════════════════════════════════════════════════

  Widget _buildPharmacySection() {
    return _sectionCard(
      title: 'علاج الصيدلية',
      totalCost: _pharmacyTreatments.fold(0, (s, p) => s + p.cost),
      onAdd: _showAddPharmacyDialog,
      child: _table(
        headers: ['الرقم', 'المنتج', 'الكمية', 'كمية الجرعة', 'عدد المرات', 'الوحدة القياسية', 'إجراء'],
        rows: _pharmacyTreatments.map((p) => [
          _cell('${p.id}'), _cell(p.product), _cell('${p.quantity.toStringAsFixed(0)}'),
          _cell('${p.doseAmount.toStringAsFixed(0)}'), _cell('${p.doseTimes}'),
          _cell(p.durationType),
          _delBtn(() => setState(() => _pharmacyTreatments.removeWhere((e) => e.id == p.id))),
        ]).toList(),
      ),
    );
  }

  void _showAddPharmacyDialog() {
    _pharmSelectedProduct = null; _pharmQtyCtrl.clear(); _pharmDoseCtrl.clear();
    _pharmTimesCtrl.clear(); _pharmDurationCtrl.clear(); _pharmDurationType = 'ساعة'; _pharmCostCtrl.clear();
    showDialog(context: context, builder: (ctx) => _dialog(
      title: 'إضافة علاج صيدلية :',
      child: StatefulBuilder(builder: (_, ss) => Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _dlgLabel('المنتج :'), const SizedBox(height: 6),
          _drop(hint: 'اختر المنتج', value: _pharmSelectedProduct,
            items: ['Amoxicillin', 'Panadol', 'Ibuprofen', 'Penicillin', 'Metronidazole'],
            onChange: (v) => ss(() => _pharmSelectedProduct = v)),
          const SizedBox(height: 12),
          _dlgLabel('الكمية :'), const SizedBox(height: 6),
          _field(_pharmQtyCtrl, 'حدد الكمية', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('كمية الجرعة :'), const SizedBox(height: 6),
          _field(_pharmDoseCtrl, 'حدد الجرعة', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('عدد مرات الجرعة :'), const SizedBox(height: 6),
          _field(_pharmTimesCtrl, 'حدد عدد المرات', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('فاصل المدة :'), const SizedBox(height: 6),
          _field(_pharmDurationCtrl, 'تفاصيل المدة', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('نوع المدة الفاصلة :'), const SizedBox(height: 6),
          _drop(hint: 'ساعة', value: _pharmDurationType,
            items: ['ساعة', 'يوم', 'أسبوع'],
            onChange: (v) => ss(() => _pharmDurationType = v)),
          const SizedBox(height: 12),
          _dlgLabel('التكلفة :'), const SizedBox(height: 6),
          _costField(_pharmCostCtrl),
          const SizedBox(height: 20),
          _submitBtn(() {
            setState(() => _pharmacyTreatments.add(PharmacyTreatment(
              id: _pharmacyTreatments.length + 1,
              product: _pharmSelectedProduct ?? 'دواء',
              quantity: double.tryParse(_pharmQtyCtrl.text) ?? 0,
              doseAmount: double.tryParse(_pharmDoseCtrl.text) ?? 0,
              doseTimes: int.tryParse(_pharmTimesCtrl.text) ?? 0,
              duration: double.tryParse(_pharmDurationCtrl.text) ?? 0,
              durationType: _pharmDurationType ?? 'ساعة',
              cost: double.tryParse(_pharmCostCtrl.text) ?? 0,
            )));
            Navigator.pop(ctx);
          }),
        ],
      )),
    ));
  }

  // ═══════════════════════════════════════════════════════
  //  4. MIXTURE ITEMS
  // ═══════════════════════════════════════════════════════

  Widget _buildMixtureSection() {
    final total = _mixtureItems.fold(0.0, (s, m) => s + m.cost);
    return _sectionCard(
      title: 'خلطة علاجية',
      totalCost: total,
      onAdd: _showAddMixtureItemDialog,
      child: _table(
        headers: ['الرقم', 'المنتج', 'الكمية', 'كمية الجرعة', 'الجرعة/مرة', 'عدد المرات', 'فاصل', 'إجراء'],
        rows: _mixtureItems.map((m) => [
          _cell('${m.id}'), _cell(m.product), _cell('${m.quantity.toStringAsFixed(0)}'),
          _cell('${m.doseAmount.toStringAsFixed(0)}'), _cell('${m.dosePerTime.toStringAsFixed(0)}'),
          _cell('${m.doseTimes}'), _cell('${m.duration.toStringAsFixed(0)} ${m.durationType}'),
          _delBtn(() => setState(() => _mixtureItems.removeWhere((e) => e.id == m.id))),
        ]).toList(),
      ),
    );
  }

  void _showAddMixtureItemDialog() {
    _mixSelectedProduct = null; _mixQtyCtrl.clear(); _mixDoseCtrl.clear();
    _mixDosePerTimeCtrl.clear(); _mixTimesCtrl.clear(); _mixDurationCtrl.clear();
    _mixDurationType = 'ساعة'; _mixCostCtrl.clear();
    showDialog(context: context, builder: (ctx) => _dialog(
      title: 'إضافة خلطة علاجية :',
      child: StatefulBuilder(builder: (_, ss) => Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _dlgLabel('المنتج :'), const SizedBox(height: 6),
          _drop(hint: 'اختر المنتج', value: _mixSelectedProduct,
            items: ['Amoxicillin', 'Panadol', 'Ibuprofen', 'Saline', 'Glucose'],
            onChange: (v) => ss(() => _mixSelectedProduct = v)),
          const SizedBox(height: 12),
          _dlgLabel('الكمية :'), const SizedBox(height: 6),
          _drop(hint: 'حدد الكمية', value: null,
            items: ['50 مل', '100 مل', '250 مل', '500 مل'],
            onChange: (v) => _mixQtyCtrl.text = v?.split(' ').first ?? ''),
          const SizedBox(height: 12),
          _dlgLabel('كمية الجرعة :'), const SizedBox(height: 6),
          _field(_mixDoseCtrl, 'حدد الجرعة', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('جرعة الخلطة :'), const SizedBox(height: 6),
          _field(_mixDosePerTimeCtrl, 'حدد جرعة الخلطة', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('عدد مرات جرعة الخلطة :'), const SizedBox(height: 6),
          _field(_mixTimesCtrl, 'حدد عدد المرات', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('فاصل المدة :'), const SizedBox(height: 6),
          _field(_mixDurationCtrl, 'فاصل المدة', type: TextInputType.number),
          const SizedBox(height: 12),
          _dlgLabel('نوع المدة الفاصلة :'), const SizedBox(height: 6),
          _drop(hint: 'ساعة', value: _mixDurationType,
            items: ['ساعة', 'يوم', 'أسبوع'],
            onChange: (v) => ss(() => _mixDurationType = v)),
          const SizedBox(height: 12),
          _dlgLabel('التكلفة :'), const SizedBox(height: 6),
          _costField(_mixCostCtrl),
          const SizedBox(height: 20),
          _submitBtn(() {
            setState(() => _mixtureItems.add(MixtureItem(
              id: _mixtureItems.length + 1,
              product: _mixSelectedProduct ?? 'مادة',
              quantity: double.tryParse(_mixQtyCtrl.text) ?? 0,
              doseAmount: double.tryParse(_mixDoseCtrl.text) ?? 0,
              dosePerTime: double.tryParse(_mixDosePerTimeCtrl.text) ?? 0,
              doseTimes: int.tryParse(_mixTimesCtrl.text) ?? 0,
              duration: double.tryParse(_mixDurationCtrl.text) ?? 0,
              durationType: _mixDurationType ?? 'ساعة',
              cost: double.tryParse(_mixCostCtrl.text) ?? 0,
            )));
            Navigator.pop(ctx);
          }),
        ],
      )),
    ));
  }

  // ═══════════════════════════════════════════════════════
  //  5. OPERATIONS
  // ═══════════════════════════════════════════════════════

  Widget _buildOperationsSection() {
    return _sectionCard(
      title: 'عملية طبية',
      totalCost: _operations.fold(0, (s, o) => s + o.cost),
      onAdd: _showAddOperationDialog,
      child: _table(
        headers: ['الرقم', 'نوع العملية', 'تاريخ العملية', 'التكلفة', 'حالة العملية', 'إجراء'],
        rows: _operations.map((op) => [
          _cell('${op.id}'), _cell(op.operationType), _cell(op.operationDate),
          _cell('${op.cost.toStringAsFixed(0)} ر'),
          _statusBadge(op.operationStatus),
          _delBtn(() => setState(() => _operations.removeWhere((e) => e.id == op.id))),
        ]).toList(),
      ),
    );
  }

  void _showAddOperationDialog() {
    _opSelectedType = null; _opStatusType = 'عملية معلقة'; _opDate = null; _opCostCtrl.clear();
    showDialog(context: context, builder: (ctx) => _dialog(
      title: 'إضافة عملية طبية :',
      child: StatefulBuilder(builder: (_, ss) => Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _dlgLabel('العملية :'), const SizedBox(height: 6),
          _drop(hint: 'اختر العملية', value: _opSelectedType,
            items: ['عملية تنظيف قناة الأذن جراحياً', 'خياطة جرح', 'استئصال كتلة', 'بتر طرف', 'تنظير معدة'],
            onChange: (v) => ss(() => _opSelectedType = v)),
          const SizedBox(height: 12),
          _dlgLabel('نوع العملية :'), const SizedBox(height: 6),
          _drop(hint: 'نوع العملية', value: _opStatusType,
            items: ['عملية معلقة', 'تمت العملية', 'ملغاة'],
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
                  _opDate != null ? '${_opDate!.year} - ${_opDate!.month} - ${_opDate!.day}' : 'حدد موعد العملية',
                  style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: _opDate != null ? AppColors.textDark : AppColors.textGray),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          _dlgLabel('التكلفة :'), const SizedBox(height: 6),
          _costField(_opCostCtrl),
          const SizedBox(height: 20),
          _submitBtn(() {
            setState(() => _operations.add(MedicalOperation(
              id: _operations.length + 1,
              operationType: _opSelectedType ?? 'عملية',
              operationDate: _opDate != null ? '${_opDate!.year} - ${_opDate!.month} - ${_opDate!.day}' : '---',
              operationStatus: _opStatusType ?? 'عملية معلقة',
              cost: double.tryParse(_opCostCtrl.text) ?? 0,
            )));
            Navigator.pop(ctx);
          }),
        ],
      )),
    ));
  }

  // ═══════════════════════════════════════════════════════
  //  6. LAB TESTS
  // ═══════════════════════════════════════════════════════

  Widget _buildLabTestsSection() {
    return _sectionCard(
      title: 'تحاليل معمل',
      totalCost: _labTests.fold(0, (s, l) => s + l.price),
      onAdd: _showAddLabTestDialog,
      child: _table(
        headers: ['الرقم', 'فئة التحاليل الأساسية', 'التحليل الطبي', 'سعر التحليل', 'إجراء'],
        rows: _labTests.map((l) => [
          _cell('${l.id}'), _cell(l.mainCategory), _cell(l.medicalTest),
          _cell('${l.price.toStringAsFixed(0)}'),
          _delBtn(() => setState(() => _labTests.removeWhere((e) => e.id == l.id))),
        ]).toList(),
      ),
    );
  }

  void _showAddLabTestDialog() {
    _labSelectedCategory = null; _labSelectedTest = null; _labPriceCtrl.clear();
    showDialog(context: context, builder: (ctx) => _dialog(
      title: 'إضافة تحاليل معمل :',
      child: StatefulBuilder(builder: (_, ss) => Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _dlgLabel('فئة التحليل الأساسية :'), const SizedBox(height: 6),
          _drop(
            hint: 'فئة التحليل',
            value: _labSelectedCategory,
            items: _labTestsMap.keys.toList(),
            onChange: (v) => ss(() { _labSelectedCategory = v; _labSelectedTest = null; }),
          ),
          const SizedBox(height: 12),
          _dlgLabel('التحليل الطبي :'), const SizedBox(height: 6),
          _drop(
            hint: 'التحليل الطبي',
            value: _labSelectedTest,
            items: _labSelectedCategory != null ? (_labTestsMap[_labSelectedCategory] ?? []) : [],
            onChange: (v) => ss(() => _labSelectedTest = v),
          ),
          const SizedBox(height: 12),
          _dlgLabel('التكلفة :'), const SizedBox(height: 6),
          _costField(_labPriceCtrl),
          const SizedBox(height: 20),
          _submitBtn(() {
            setState(() => _labTests.add(LabTest(
              id: _labTests.length + 1,
              mainCategory: _labSelectedCategory ?? 'تحليل',
              medicalTest: _labSelectedTest ?? 'تحليل',
              price: double.tryParse(_labPriceCtrl.text) ?? 0,
            )));
            Navigator.pop(ctx);
          }),
        ],
      )),
    ));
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
          _delBtn(() => setState(() => _accessories.removeWhere((e) => e.id == a.id))),
        ]).toList(),
      ),
    );
  }

  void _showAddAccessoryDialog() {
    _accNameCtrl.clear(); _accQtyCtrl.clear(); _accUnitCtrl.clear();
    _accTimesCtrl.clear(); _accDoseCtrl.clear(); _accCostCtrl.clear();
    showDialog(context: context, builder: (ctx) => _dialog(
      title: 'إضافة تجهيز :',
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        _dlgLabel('اسم المادة :'), const SizedBox(height: 6),
        _field(_accNameCtrl, 'اسم المادة'),
        const SizedBox(height: 12),
        _dlgLabel('الكمية :'), const SizedBox(height: 6),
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
        _dlgLabel('التكلفة :'), const SizedBox(height: 6),
        _costField(_accCostCtrl),
        const SizedBox(height: 20),
        _submitBtn(() {
          setState(() => _accessories.add(Accessory(
            id: _accessories.length + 1,
            name: _accNameCtrl.text.isNotEmpty ? _accNameCtrl.text : 'تجهيز',
            quantity: double.tryParse(_accQtyCtrl.text) ?? 0,
            standardUnit: _accUnitCtrl.text.isNotEmpty ? _accUnitCtrl.text : 'وحدة',
            times: int.tryParse(_accTimesCtrl.text) ?? 0,
            dosePerTime: double.tryParse(_accDoseCtrl.text) ?? 0,
            cost: double.tryParse(_accCostCtrl.text) ?? 0,
          )));
          Navigator.pop(ctx);
        }),
      ]),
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
                _delBtn(() => setState(() => _vaccinations.removeWhere((e) => e.id == v.id))),
              ]).toList(),
            ),
    );
  }

  void _showAddVaccinationDialog() {
    _vacType = null; _vacStrength = null; _vacQtyCtrl.clear();
    _vacDoseCtrl.clear(); _vacTimesCtrl.clear(); _vacDurationType = 'ساعة'; _vacCostCtrl.clear();
    showDialog(context: context, builder: (ctx) => _dialog(
      title: 'إضافة تطعيم :',
      child: StatefulBuilder(builder: (_, ss) => Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _dlgLabel('نوع التطعيم :'), const SizedBox(height: 6),
          _drop(hint: 'التطعيم', value: _vacType,
            items: ['تطعيم الكلب الثلاثي', 'تطعيم السعار', 'تطعيم برفو', 'تطعيم القطة الخماسي'],
            onChange: (v) => ss(() => _vacType = v)),
          const SizedBox(height: 12),
          _dlgLabel('عيار التطعيم :'), const SizedBox(height: 6),
          _drop(hint: 'حدد العقار', value: _vacStrength,
            items: ['0.5 مل', '1 مل', '2 مل', '5 مل'],
            onChange: (v) => ss(() => _vacStrength = v)),
          const SizedBox(height: 12),
          _dlgLabel('كمية الطاعم :'), const SizedBox(height: 6),
          _drop(hint: 'حدد الكمية', value: null,
            items: ['1 جرعة', '2 جرعة', '3 جرعات'],
            onChange: (v) => _vacQtyCtrl.text = v?.split(' ').first ?? ''),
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
          _dlgLabel('التكلفة :'), const SizedBox(height: 6),
          _costField(_vacCostCtrl),
          const SizedBox(height: 20),
          _submitBtn(() {
            setState(() => _vaccinations.add(Vaccination(
              id: _vaccinations.length + 1,
              vaccineType: _vacType ?? 'تطعيم',
              vaccineStrength: _vacStrength ?? '1 مل',
              quantity: double.tryParse(_vacQtyCtrl.text) ?? 1,
              dosePerTime: double.tryParse(_vacDoseCtrl.text) ?? 0,
              doseTimes: int.tryParse(_vacTimesCtrl.text) ?? 1,
              durationType: _vacDurationType ?? 'يوم',
              cost: double.tryParse(_vacCostCtrl.text) ?? 0,
            )));
            Navigator.pop(ctx);
          }),
        ],
      )),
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
          constraints: const BoxConstraints(maxWidth: 380, maxHeight: 620),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // Title bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE)))),
              child: Row(children: [
                GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, size: 18, color: AppColors.textGray)),
                const Spacer(),
                Text(title, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.bold)),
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

  Widget _field(TextEditingController ctrl, String hint, {TextInputType type = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextField(
        controller: ctrl, textDirection: TextDirection.rtl, keyboardType: type,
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

  Widget _costField(TextEditingController ctrl) {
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
          controller: ctrl, textDirection: TextDirection.rtl, keyboardType: TextInputType.number,
          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
          decoration: const InputDecoration(hintText: 'التكلفة', hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray), border: InputBorder.none),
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
