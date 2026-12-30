import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/invoice_journey_tracker.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_erp_workflow.dart';
import '../../../services/lab_sample_plan.dart';
import '../erp_shared_widgets.dart';
import 'lab_measured_result_dialog.dart';

part 'lab_collection_queue.dart';

/// شاشة استقبال المختبر وإدخال البيانات - Lab Reception & Data Entry
/// تدعم ثلاثة أوضاع:
/// 1. استقبال مختبر (Lab Reception) - تسجيل العينات الواردة
/// 2. طلب أطباء (Doctor Requests) - طلبات التحاليل من الأطباء
/// 3. طلب مزودي خدمة خارجيين (External Service Provider Requests) - طلبات من مختبرات/عيادات خارجية

class LabReceptionDataEntryScreen extends StatefulWidget {
  final ValueChanged<String>? onNavigate;
  const LabReceptionDataEntryScreen({super.key, this.onNavigate});

  @override
  State<LabReceptionDataEntryScreen> createState() => _LabReceptionDataEntryScreenState();
}

class _LabReceptionDataEntryScreenState extends State<LabReceptionDataEntryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  // Form Controllers
  final TextEditingController _barcodeCtrl = TextEditingController();
  final TextEditingController _patientNameCtrl = TextEditingController();
  final TextEditingController _ownerNameCtrl = TextEditingController();
  final TextEditingController _ownerPhoneCtrl = TextEditingController();
  final TextEditingController _doctorNameCtrl = TextEditingController();
  final TextEditingController _clinicNameCtrl = TextEditingController();
  final TextEditingController _speciesCtrl = TextEditingController();
  final TextEditingController _breedCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _genderCtrl = TextEditingController();
  final TextEditingController _chipNumberCtrl = TextEditingController();
  final TextEditingController _regionCtrl = TextEditingController(text: 'حفر الباطن');
  final TextEditingController _headCountCtrl = TextEditingController(text: '1');
  final TextEditingController _clinicalHistoryCtrl = TextEditingController();
  final TextEditingController _provisionalDiagnosisCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  final TextEditingController _invoiceIdCtrl = TextEditingController();
  final TextEditingController _externalRefCtrl = TextEditingController();
  final TextEditingController _unitTestPriceCtrl = TextEditingController(text: '0');
  final TextEditingController _totalTestPriceCtrl = TextEditingController(text: '0');
  bool _hasManualUnitPrice = false;
  bool _hasManualTotalPrice = false;
  String _selectedClientId = 'MANUAL';
  String? _selectedLinkedInvoiceId;
  int? _selectedClientAnimalIndex;
  String _animalScope = 'single'; // 'single', 'herd', 'all'
  String _herdProcessingMode = 'pooled'; // 'pooled' | 'perHead'
  String _externalBillingType = 'فوري بالاستقبال'; // 'فوري بالاستقبال' | 'آجل على حساب المزود'
  dynamic _activeQueueReservationId;
  String _queueQuery = '';
  int _intakeSequence = 1;
  int _receivedTodaySession = 0;

  // Structured Descriptive Template Controllers (Culture / ELISA / Urine / Semen)
  final TextEditingController _cultureSampleCtrl = TextEditingController();
  final TextEditingController _cultureOrganismCtrl = TextEditingController();
  final TextEditingController _cultureColonyCtrl = TextEditingController();
  final TextEditingController _cultureSensitiveCtrl = TextEditingController();
  final TextEditingController _cultureModerateCtrl = TextEditingController();
  final TextEditingController _cultureResistantCtrl = TextEditingController();
  final TextEditingController _elisaAnimalIdCtrl = TextEditingController();
  final TextEditingController _elisaOdCtrl = TextEditingController();
  final TextEditingController _elisaNcCtrl = TextEditingController();
  final TextEditingController _elisaPcCtrl = TextEditingController();
  final TextEditingController _elisaCutoffCtrl = TextEditingController();
  final TextEditingController _semenVolumeCtrl = TextEditingController();
  final TextEditingController _semenMotilityCtrl = TextEditingController();
  final TextEditingController _semenExamNotesCtrl = TextEditingController();
  String _elisaAssayName = 'Q FEV';
  String? _elisaResultText;
  String? _urineStatusText;
  String? _urineResultSummary;
  String? _semenSoundness;

  // State Variables
  int _currentStep = 0; // 0: العميل والحيوان/القطيع | 1: التحاليل والأجهزة | 2: الأجهزة والنتائج | 3: المراجعة والتسجيل
  final Map<String, String> _perTestDeviceOverrides = {};
  ReceptionMode _currentMode = ReceptionMode.labReception;
  SpecimenType _selectedSpecimenType = SpecimenType.wholeBlood;
  SamplePriority _selectedPriority = SamplePriority.routine;
  List<String> _selectedTestCodes = [];
  bool _showAllTests = true;
  String _reportTemplateType = 'general';
  String _entryWorkflowType = 'hybrid'; // auto, hybrid (read+edit), descriptive (template)
  String? _assignedDeviceId;
  DateTime _collectedAt = DateTime.now();
  DateTime _receivedAt = DateTime.now();
  LabDevice? _selectedDeviceForAutoRead;
  List<TestResultParameter> _autoReadResults = [];
  TestResultParameter? _measured;
  Record? _measuredFor;

  Record get _sampleKey => (
    _barcodeCtrl.text.trim(), _ownerNameCtrl.text.trim(), _patientNameCtrl.text.trim(),
    _chipNumberCtrl.text.trim(), _animalScope, _effectiveHeadCount, _selectedClientId,
    _selectedClientAnimalIndex, _reportTemplateType, _entryWorkflowType,
    _oneSample ? _selectedTestCodes.single : null,
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      final nextMode = ReceptionMode.values[_tabController.index];
      if (nextMode == _currentMode) return;
      setState(() {
        _currentMode = nextMode;
        if (nextMode == ReceptionMode.doctorRequest && _clinicNameCtrl.text.trim().isEmpty) {
          _clinicNameCtrl.text = 'عيادة المبادئ البيطرية';
        } else if (nextMode != ReceptionMode.doctorRequest &&
            _clinicNameCtrl.text.trim() == 'عيادة المبادئ البيطرية') {
          _clinicNameCtrl.clear();
        }
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _barcodeCtrl.dispose();
    _patientNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _ownerPhoneCtrl.dispose();
    _doctorNameCtrl.dispose();
    _clinicNameCtrl.dispose();
    _speciesCtrl.dispose();
    _breedCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _genderCtrl.dispose();
    _chipNumberCtrl.dispose();
    _regionCtrl.dispose();
    _headCountCtrl.dispose();
    _clinicalHistoryCtrl.dispose();
    _provisionalDiagnosisCtrl.dispose();
    _notesCtrl.dispose();
    _invoiceIdCtrl.dispose();
    _externalRefCtrl.dispose();
    _unitTestPriceCtrl.dispose();
    _totalTestPriceCtrl.dispose();
    _cultureSampleCtrl.dispose();
    _cultureOrganismCtrl.dispose();
    _cultureColonyCtrl.dispose();
    _cultureSensitiveCtrl.dispose();
    _cultureModerateCtrl.dispose();
    _cultureResistantCtrl.dispose();
    _elisaAnimalIdCtrl.dispose();
    _elisaOdCtrl.dispose();
    _elisaNcCtrl.dispose();
    _elisaPcCtrl.dispose();
    _elisaCutoffCtrl.dispose();
    _semenVolumeCtrl.dispose();
    _semenMotilityCtrl.dispose();
    _semenExamNotesCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _generateSequentialBarcode(LabProvider labProv) {
    final year = DateTime.now().year;
    final existingCodes = labProv.orders.map((o) => o.barcode).toSet();
    int seq = labProv.orders.length + _intakeSequence;
    String candidate = 'SMP-$year-${seq.toString().padLeft(4, '0')}';
    while (existingCodes.contains(candidate)) {
      seq++;
      candidate = 'SMP-$year-${seq.toString().padLeft(4, '0')}';
    }
    return candidate;
  }

  void _clearForm({bool incrementSequence = false}) {
    _formKey.currentState?.reset();
    _currentStep = 0;
    _perTestDeviceOverrides.clear();
    _barcodeCtrl.clear();
    _patientNameCtrl.clear();
    _ownerNameCtrl.clear();
    _ownerPhoneCtrl.clear();
    _doctorNameCtrl.clear();
    _clinicNameCtrl.clear();
    _speciesCtrl.clear();
    _breedCtrl.clear();
    _ageCtrl.clear();
    _weightCtrl.clear();
    _genderCtrl.clear();
    _chipNumberCtrl.clear();
    _regionCtrl.text = 'حفر الباطن';
    _headCountCtrl.text = '1';
    _selectedClientId = 'MANUAL';
    _selectedClientAnimalIndex = null;
    _selectedLinkedInvoiceId = null;
    _activeQueueReservationId = null;
    _animalScope = 'single';
    _herdProcessingMode = 'pooled';
    _externalRefCtrl.clear();
    _externalBillingType = 'فوري بالاستقبال';
    _clinicalHistoryCtrl.clear();
    _provisionalDiagnosisCtrl.clear();
    _notesCtrl.clear();
    _invoiceIdCtrl.clear();
    if (_currentMode == ReceptionMode.doctorRequest) {
      _clinicNameCtrl.text = 'عيادة المبادئ البيطرية';
    }
    _selectedSpecimenType = SpecimenType.wholeBlood;
    _selectedPriority = SamplePriority.routine;
    _selectedTestCodes = [];
    _unitTestPriceCtrl.text = '0';
    _totalTestPriceCtrl.text = '0';
    _hasManualUnitPrice = false;
    _hasManualTotalPrice = false;
    _reportTemplateType = 'general';
    _assignedDeviceId = null;
    _collectedAt = DateTime.now();
    _receivedAt = DateTime.now();
    _selectedDeviceForAutoRead = null;
    _autoReadResults = [];
    _measured = null;
    _measuredFor = null;
    _cultureSampleCtrl.clear();
    _cultureOrganismCtrl.clear();
    _cultureColonyCtrl.clear();
    _cultureSensitiveCtrl.clear();
    _cultureModerateCtrl.clear();
    _cultureResistantCtrl.clear();
    _elisaAnimalIdCtrl.clear();
    _elisaOdCtrl.clear();
    _elisaNcCtrl.clear();
    _elisaPcCtrl.clear();
    _elisaCutoffCtrl.clear();
    _elisaResultText = null;
    _urineResultSummary = null;
    _urineStatusText = null;
    _semenSoundness = null;
    _semenVolumeCtrl.clear();
    _semenMotilityCtrl.clear();
    _semenExamNotesCtrl.clear();
    if (incrementSequence) {
      _intakeSequence++;
    }
    setState(() {});
  }

  void _syncTemplateFromSelectedTests() {
    _reportTemplateType = _templateFor(_selectedTestCodes);
  }

  String _templateFor(List<String> codes) {
    if (codes.contains('CULTURE')) return 'culture';
    if (codes.contains('BRUCELLA') || codes.contains('ELISA_PANEL')) return 'brucella_elisa';
    if (codes.contains('URINE')) return 'urine';
    if (codes.contains('SEMEN')) return 'semen';
    return 'general';
  }

  void _recomputeLabPricing(LabProvider labProv) {
    final heads = _effectiveHeadCount;
    final double unit = _hasManualUnitPrice
        ? (double.tryParse(normalizeAsciiDigits(_unitTestPriceCtrl.text.trim())) ?? 0.0)
        : _calculateTotalPrice(labProv, _selectedTestCodes);
    if (!_hasManualUnitPrice) {
      _unitTestPriceCtrl.text = unit.toStringAsFixed(2);
    }
    if (!_hasManualTotalPrice) {
      _totalTestPriceCtrl.text = (unit * heads).toStringAsFixed(2);
    }
  }

  void _loadClientFromReservation(Map<String, dynamic> res, LabProvider labProv) {
    _clearForm();
    final linkedInvId = (res['linkedInvoiceId'] ?? '').toString();
    final heads = SafeCast.toInt(res['animalCount'] ?? res['headCount'], 1).clamp(1, 100000);
    final rawScope = (res['selectionMode'] ?? res['animalScope'] ?? (heads > 1 ? 'herd' : 'single')).toString();
    final normalizedScope = rawScope == 'quantity' ? 'herd' : rawScope;

    setState(() {
      _activeQueueReservationId = res['id'];
      _selectedClientId = 'MANUAL';
      _selectedClientAnimalIndex = null;
      _ownerNameCtrl.text = (res['customerName'] ?? res['clientName'] ?? res['client'] ?? '').toString();
      final services = (res['services'] as List? ?? const []).map((v) => v.toString().trim()).toSet();
      _selectedTestCodes = labProv.testDefinitions.where((t) => t.isActive &&
          (services.contains(t.nameAr) || services.contains(t.code) || res['service'] == t.nameAr))
          .map((t) => t.code).toSet().toList();
      _syncTemplateFromSelectedTests();
      _notesCtrl.text = res['notes']?.toString() ?? '';
      _ownerPhoneCtrl.text = res['phone']?.toString() ?? '';
      _patientNameCtrl.text = res['animalName']?.toString() ?? res['animal']?.toString() ?? '';
      _speciesCtrl.text = res['species']?.toString() ??
          (_patientNameCtrl.text.contains('إبل')
              ? 'الإبل'
              : (_patientNameCtrl.text.contains('أغنام') || _patientNameCtrl.text.contains('خراف')
                  ? 'الأغنام والماعز'
                  : ''));
      _animalScope = (normalizedScope == 'all' || normalizedScope == 'herd' || normalizedScope == 'single')
          ? normalizedScope
          : (heads > 1 ? 'herd' : 'single');
      _headCountCtrl.text = '$heads';
      _herdProcessingMode = 'pooled';
      _invoiceIdCtrl.text = linkedInvId;
      _selectedLinkedInvoiceId = linkedInvId.isNotEmpty ? linkedInvId : null;
      if (_barcodeCtrl.text.trim().isEmpty) {
        _barcodeCtrl.text = _generateSequentialBarcode(labProv);
      }
      if (_currentMode == ReceptionMode.doctorRequest) {
        _doctorNameCtrl.text = res['doctorName']?.toString() ?? '';
        if (_clinicNameCtrl.text.trim().isEmpty) {
          _clinicNameCtrl.text = 'عيادة المبادئ البيطرية';
        }
      }
      if ((res['latestDiagnosis'] ?? '').toString().isNotEmpty) {
        _provisionalDiagnosisCtrl.text = res['latestDiagnosis'].toString();
      }
      if (_speciesCtrl.text.trim().isEmpty) {
        _speciesCtrl.text = 'عام';
      }
      if (_patientNameCtrl.text.trim().isEmpty) {
        _patientNameCtrl.text = 'حالة ${res['customerName'] ?? ''}'.trim();
      }
      _recomputeLabPricing(labProv);
    });
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final devices = labProv.devices.where((d) => labProv.analyzerActive(d.id)).toList();
    final testDefinitions = labProv.testDefinitions;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;
            final isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
            final isMobile = constraints.maxWidth < 600;
            final horizontalPadding = isMobile ? 16.0 : (isTablet ? 24.0 : 32.0);
            final cardPadding = isMobile ? 16.0 : 20.0;
            final headerFontSize = isMobile ? 20.0 : (isTablet ? 22.0 : 24.0);

            return SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.all(horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(headerFontSize, isMobile),
                  SizedBox(height: isMobile ? 16 : 24),

                  // Mode Tabs
                  _buildModeTabs(isMobile),
                  const SizedBox(height: 14),

                  // Incoming Client-by-Client Queue & Mode Summary
                  if (_currentMode != ReceptionMode.externalProvider)
                    _LabCollectionQueue(onNavigate: widget.onNavigate),
                  _buildIncomingQueueOrganizer(labProv, isMobile),
                  SizedBox(height: isMobile ? 16 : 20),

                  // Main Content
                  if (isDesktop)
                    _buildDesktopLayout(labProv, devices, testDefinitions, cardPadding)
                  else
                    _buildMobileTabletLayout(labProv, devices, testDefinitions, cardPadding),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(double headerFontSize, bool isMobile) {
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: isMobile ? 24 : 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'استقبال المختبر وإدخال البيانات',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: headerFontSize,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'نظام متكامل: قراءة تلقائية من الأجهزة | تجهيز النماذج | استقبال عينات | طلبات أطباء | طلبات خارجية',
          style: TextStyle(
            fontFamily: 'TajawalR',
            fontSize: isMobile ? 12 : 13,
            color: AppColors.textGray,
          ),
        ),
      ],
    );

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: _clearForm,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('مسح النموذج', style: TextStyle(fontFamily: 'TajawalM')),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        ElevatedButton.icon(
          onPressed: widget.onNavigate!=null ? ()=>widget.onNavigate!('lab_devices') :
              (kDebugMode ? _showDeviceAutoReadDialog : null),
          icon: const Icon(Icons.router_rounded, size: 18, color: Colors.white),
          label: const Text('بوابة ربط الأجهزة', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade700,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          const SizedBox(height: 12),
          actions,
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 16),
        actions,
      ],
    );
  }

  Widget _buildModeTabs(bool isMobile) {
    final tabLabels = [
      {'icon': Icons.local_hospital_rounded, 'label': 'استقبال مختبر', 'mode': ReceptionMode.labReception},
      {'icon': Icons.medical_services_rounded, 'label': 'طلب أطباء', 'mode': ReceptionMode.doctorRequest},
      {'icon': Icons.business_rounded, 'label': 'مزودي خدمة خارجيين', 'mode': ReceptionMode.externalProvider},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textGray,
        labelStyle: TextStyle(
          fontFamily: 'TajawalM',
          fontSize: isMobile ? 12 : 13,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: 'TajawalM',
          fontSize: isMobile ? 12 : 13,
        ),
        tabs: tabLabels.map((tab) => Tab(
          icon: Icon(tab['icon'] as IconData, size: 18),
          text: tab['label'] as String,
        )).toList(),
      ),
    );
  }

  List<Map<String, dynamic>> _getQueueItemsForMode(
    VeterinaryProvider? vetProv,
    LabProvider labProv,
  ) {
    if (vetProv == null) return const [];
    final requests = labProv.orders.where((o) => o.awaitingCollection).map((o) => o.invoiceId).toSet();
    final all = vetProv.reservationsVisitsList.where((r) {
      final id = r['linkedInvoiceId']?.toString() ?? '';
      return r['status'] != 'ملغي' && r['status'] != 'ملغاة' && !requests.contains(id) &&
          vetProv.findInvoiceById(id)?['paymentStatus'] != 'ملغاة';
    }).toList();
    if (_currentMode == ReceptionMode.doctorRequest) {
      return all.where((r) {
        final s = (r['services'] as List? ?? const []).join(' ');
        return r['status'] == 'تم الحضور' || s.contains('عيادة') || s.contains('مختبر');
      }).toList();
    }
    if (_currentMode == ReceptionMode.labReception) {
      return all.where((r) {
        final s = (r['services'] as List? ?? const []).join(' ');
        final service = "$s ${r['service'] ?? ''}";
        return service.contains('مختبر') || service.contains('تحليل') || service.contains('تحاليل') ||
            service.contains('شامل') || (r['status'] == 'تم الحضور' && service.contains('عيادة'));
      }).toList();
    }
    return const [];
  }

  Widget _buildIncomingQueueOrganizer(LabProvider labProv, bool isMobile) {
    VeterinaryProvider? vetProv;
    try {
      vetProv = Provider.of<VeterinaryProvider>(context);
    } catch (_) {}

    final queue = _getQueueItemsForMode(vetProv, labProv);
    final queueItems = queue.where((r) => [r['customerName'], r['phone'], r['id'], r['linkedInvoiceId'], r['animalName'], r['service']]
        .any((field) => normalizeAsciiDigits((field ?? '').toString()).toLowerCase().contains(_queueQuery))).toList();
    final registeredInvoices = labProv.orders.where((o) => !o.isIntakePlaceholder).map((o) => o.invoiceId).toSet();

    final String modeTitle;
    final String modeSubtitle;
    final Color accentColor;
    switch (_currentMode) {
      case ReceptionMode.labReception:
        modeTitle = 'استقبال المختبر المباشر — عميل عميل';
        modeSubtitle = 'اختر عميلاً من قائمة الانتظار أو أدخل حالة جديدة (فردي / قطيع كامل)';
        accentColor = AppColors.primary;
        break;
      case ReceptionMode.doctorRequest:
        modeTitle = 'إحالات أطباء العيادة البيطرية — عميل عميل';
        modeSubtitle = 'استلام طلبات التحاليل المحولة من أطباء العيادة وربطها بنفس فاتورة الزيارة';
        accentColor = const Color(0xFF1E3A8A);
        break;
      case ReceptionMode.externalProvider:
        modeTitle = 'إرساليات مزودي الخدمة الخارجيين (B2B)';
        modeSubtitle = 'استقبال عينات الأفراد والقطعان المحالة من المختبرات والعيادات الشريكة';
        accentColor = const Color(0xFF0F6224);
        break;
    }

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    modeTitle,
                    style: TextStyle(
                      fontFamily: 'TajawalB',
                      fontSize: isMobile ? 13.5 : 14.5,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    modeSubtitle,
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'تذكرة العميل #$_intakeSequence | تم استقبال: $_receivedTodaySession',
                      style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: accentColor),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      _clearForm();
                      setState(() {
                        _barcodeCtrl.text = _generateSequentialBarcode(labProv);
                      });
                    },
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                    label: const Text('عميل جديد مباشر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentColor,
                      side: BorderSide(color: accentColor.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (_currentMode != ReceptionMode.externalProvider && queue.isNotEmpty) ...[
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: 'بحث في الحجوزات بالعميل أو الجوال أو رقم الطلب',
                prefixIcon: const Icon(Icons.search), isDense: true,
                suffixText: '${queueItems.length} / ${queue.length}',
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _queueQuery = normalizeAsciiDigits(v.trim()).toLowerCase()),
            ),
            if (queueItems.isEmpty) const Text('لا توجد حجوزات مطابقة'),
          ],
          if (_currentMode != ReceptionMode.externalProvider && queueItems.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: queueItems.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (ctx, idx) {
                  final res = queueItems[idx];
                  final invId = (res['linkedInvoiceId'] ?? '').toString();
                  final alreadyRegistered = invId.isNotEmpty && registeredInvoices.contains(invId);
                  final isSelected = _activeQueueReservationId == res['id'];
                  final heads = SafeCast.toInt(res['animalCount'] ?? res['headCount'], 1);
                  final clientName = res['customerName']?.toString() ?? 'عميل';
                  final animalName = res['animalName']?.toString() ?? res['animal']?.toString() ?? '';

                  return InkWell(
                    onTap: () => _loadClientFromReservation(res, labProv),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 240,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? accentColor.withValues(alpha: 0.08)
                            : (alreadyRegistered ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB)),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? accentColor
                              : (alreadyRegistered ? Colors.green.shade300 : Colors.amber.shade300),
                          width: isSelected ? 1.8 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 10,
                                backgroundColor: accentColor,
                                child: Text('${idx + 1}', style: const TextStyle(color: Colors.white, fontSize: 10, fontFamily: 'TajawalB')),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  clientName,
                                  style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: AppColors.textDark),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '$animalName${heads > 1 ? " ($heads رأس)" : ""}',
                            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  invId.isNotEmpty ? invId : 'حجز #${res['id']}',
                                  style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: AppColors.textDark),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: alreadyRegistered ? Colors.green.shade100 : Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  alreadyRegistered ? 'مسجلة' : 'بانتظار العينة',
                                  style: TextStyle(
                                    fontFamily: 'TajawalB',
                                    fontSize: 9.5,
                                    color: alreadyRegistered ? Colors.green.shade900 : Colors.orange.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else if (_currentMode == ReceptionMode.externalProvider) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: labProv.knownExternalProviders.map((partner) {
                final selected = _clinicNameCtrl.text.trim() == partner;
                return ChoiceChip(
                  label: Text(partner, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: selected ? Colors.white : AppColors.textDark)),
                  selected: selected,
                  selectedColor: accentColor,
                  onSelected: (_) => setState(() {
                    _clinicNameCtrl.text = partner;
                    if (_barcodeCtrl.text.trim().isEmpty) {
                      _barcodeCtrl.text = _generateSequentialBarcode(labProv);
                    }
                  }),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(
    LabProvider labProv,
    List<LabDevice> devices,
    List<LabTestDefinition> testDefinitions,
    double cardPadding,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Panel - Form
        Expanded(
          flex: 3,
          child: _buildFormPanel(labProv, devices, testDefinitions, cardPadding),
        ),
        const SizedBox(width: 24),
        // Right Panel - Device Auto-Read & Recent Orders
        Expanded(
          flex: 2,
          child: Column(
            children: [
              _buildDeviceAutoReadPanel(devices, cardPadding),
              const SizedBox(height: 16),
              _buildRecentOrdersPanel(labProv, cardPadding),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileTabletLayout(
    LabProvider labProv,
    List<LabDevice> devices,
    List<LabTestDefinition> testDefinitions,
    double cardPadding,
  ) {
    return Column(
      children: [
        _buildFormPanel(labProv, devices, testDefinitions, cardPadding),
        const SizedBox(height: 16),
        _buildDeviceAutoReadPanel(devices, cardPadding),
        const SizedBox(height: 16),
        _buildRecentOrdersPanel(labProv, cardPadding),
      ],
    );
  }

  /// تحديد الجهاز المختص تلقائياً لكل تحليل بناءً على نوعه وكوده
  LabDevice? _recommendDeviceForTest(String code, List<LabDevice> devices) {
    final upper = code.trim().toUpperCase();
    final overrideId = _perTestDeviceOverrides[code];
    if (overrideId != null && overrideId.isNotEmpty) {
      if (overrideId == '__MANUAL__') return null;
      final explicit = devices.where((d) => d.id == overrideId).firstOrNull;
      if (explicit != null) return explicit;
    }
    LabDevice? findMatching(bool Function(LabDevice) test) => devices.where(test).firstOrNull;
    // أولاً: مطابقة مباشرة مع معاملات الجهاز المدعومة
    final byParam = findMatching((d) => d.supportedParameters.any((p) => p.trim().toUpperCase() == upper));
    if (byParam != null) return byParam;
    if (upper.contains('CBC') || upper.contains('WBC') || upper.contains('RBC') || upper.contains('HGB') || upper.contains('HEMA')) {
      return findMatching((d) => d.name.toLowerCase().contains('bc-') || d.name.toLowerCase().contains('cbc') || d.name.contains('دم') || d.type.name.toLowerCase().contains('hema'));
    }
    if (upper.contains('ALT') || upper.contains('AST') || upper.contains('CREA') || upper.contains('LIPID') || upper.contains('BUN') || upper.contains('GLU') || upper.contains('BIO')) {
      return findMatching((d) => d.name.toLowerCase().contains('vetscan') || d.name.toLowerCase().contains('biochem') || d.name.contains('كيمياء') || d.type.name.toLowerCase().contains('chem'));
    }
    if (upper.contains('ELISA') || upper.contains('TSH') || upper.contains('HORM')) {
      return findMatching((d) => d.name.toLowerCase().contains('elisa') || d.name.toLowerCase().contains('vidas') || d.name.contains('هرمون') || d.type.name.toLowerCase().contains('immuno'));
    }
    if (upper.contains('SEMEN') || upper.contains('CASA')) {
      return findMatching((d) => d.name.toLowerCase().contains('casa') || d.name.toLowerCase().contains('andro') || d.name.contains('منوي'));
    }
    // التحاليل المجهرية / اليدوية (مالطية، بول، تزريع، طفيليات) لا تتطلب جهاز آلي إلا إذا عيّن الفني جهازاً
    if (upper.contains('URINE') || upper.contains('CULTURE') || upper.contains('PARASIT') || upper.contains('BRUCELLA')) {
      return null;
    }
    return null;
  }

  String _resolveDeviceLabelForTest(String code, List<LabDevice> devices) {
    final overrideId = _perTestDeviceOverrides[code];
    if (overrideId == '__MANUAL__') return 'فحص مجهري / إدخال يدوي';
    final dev = _recommendDeviceForTest(code, devices);
    if (dev != null) return dev.name;
    final upper = code.trim().toUpperCase();
    if (upper.contains('SEMEN')) return 'AndroScope CASA / مجهر خصوبة';
    if (upper.contains('ELISA')) return 'قارئ شرائح ELISA 96-Well';
    if (upper.contains('CULTURE')) return 'حاضنة التزريع البكتيري / يدوي';
    if (upper.contains('BRUCELLA')) return 'اختبار المالطية (Rose Bengal / ELISA)';
    if (upper.contains('URINE') || upper.contains('PARASIT')) return 'فحص مجهري / شرائط تحليل';
    return 'يدوي / نموذج موحد';
  }

  Widget _buildWizardStepper() {
    const steps = [
      (0, 'العميل والقطيع', Icons.pets_rounded),
      (1, 'التحاليل والأجهزة', Icons.science_rounded),
      (2, 'القراءة والنتائج', Icons.router_rounded),
      (3, 'المراجعة والتسجيل', Icons.fact_check_rounded),
    ];
    final heads = _effectiveHeadCount;
    final scopeSummary = _animalScope == 'single'
        ? 'رأس واحد'
        : (_herdProcessingMode == 'perHead' ? 'قطيع ($heads رأس • عينة/رأس)' : 'قطيع ($heads رأس • مجمّع)');

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'مسار تسجيل العينة (4 خطوات منظمة):',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.textDark),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$scopeSummary | ${_selectedTestCodes.length} تحليل',
                  style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: steps.map((s) {
              final idx = s.$1;
              final title = s.$2;
              final icon = s.$3;
              final isActive = _currentStep == idx;
              final isDone = idx < _currentStep ||
                  (idx == 0 && _patientNameCtrl.text.trim().isNotEmpty && _ownerNameCtrl.text.trim().isNotEmpty) ||
                  (idx == 1 && _selectedTestCodes.isNotEmpty);
              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _currentStep = idx),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary
                        : (isDone ? const Color(0xFFDCFCE7) : Colors.white),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isActive
                          ? AppColors.primary
                          : (isDone ? const Color(0xFF86EFAC) : const Color(0xFFCBD5E1)),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: isActive
                            ? Colors.white.withValues(alpha: 0.25)
                            : (isDone ? const Color(0xFF15803D) : const Color(0xFFE2E8F0)),
                        child: isDone && !isActive
                            ? const Icon(Icons.check, size: 12, color: Colors.white)
                            : Text(
                                '${idx + 1}',
                                style: TextStyle(
                                  fontFamily: 'TajawalB',
                                  fontSize: 10.5,
                                  color: isActive ? Colors.white : AppColors.textDark,
                                ),
                              ),
                      ),
                      const SizedBox(width: 6),
                      Icon(icon, size: 14, color: isActive ? Colors.white : (isDone ? const Color(0xFF15803D) : AppColors.textGray)),
                      const SizedBox(width: 5),
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'TajawalB',
                          fontSize: 11.5,
                          color: isActive ? Colors.white : (isDone ? const Color(0xFF15803D) : AppColors.textDark),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// خريطة ربط ذكية تعرض لكل تحليل مختار الجهاز المخصص له ومنطقية عدد الرؤوس
  Widget _buildTestDeviceMappingCard(List<LabTestDefinition> testDefinitions, List<LabDevice> devices) {
    if (_selectedTestCodes.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: const Row(
          children: [
            Icon(Icons.touch_app_rounded, size: 18, color: Color(0xFFB45309)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'اختر تحليلاً واحداً على الأقل من الأعلى ليظهر لك تلقائياً الجهاز المختص بكل تحليل وحساب عدد الرؤوس.',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF92400E)),
              ),
            ),
          ],
        ),
      );
    }

    final heads = _effectiveHeadCount;
    final perHeadOrdersCount = _animalScope == 'single'
        ? 1
        : (_herdProcessingMode == 'perHead' ? heads.clamp(1, 500) : 1);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF93C5FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.hub_rounded, size: 18, color: Color(0xFF1D4ED8)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'ربط كل تحليل بجهازه المختص (${_selectedTestCodes.length} تحليل • ${_animalScope == "single" ? "رأس واحد" : "$heads رأس"})',
                  style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: Color(0xFF1E3A8A)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._selectedTestCodes.map((code) {
            final def = testDefinitions.where((t) => t.code == code).firstOrNull;
            final title = def != null ? '${def.nameAr} ($code)' : code;
            final unitP = def?.getPriceForSpecies(_speciesCtrl.text) ?? 0.0;
            final lineTotal = SafeCast.roundMoney(unitP * heads);
            final recDev = _recommendDeviceForTest(code, devices);
            final currentVal = _perTestDeviceOverrides[code] ?? (recDev?.id ?? '__MANUAL__');
            final isConnected = recDev != null && recDev.status == DeviceStatus.connected;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFDBEAFE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.textDark),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${unitP.toStringAsFixed(2)} × $heads = ${lineTotal.toStringAsFixed(2)} ر.س',
                        style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF0F6224)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        recDev != null ? Icons.router_rounded : Icons.biotech_rounded,
                        size: 15,
                        color: isConnected ? const Color(0xFF15803D) : const Color(0xFF475569),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: devices.any((d) => d.id == currentVal) || currentVal == '__MANUAL__'
                                ? currentVal
                                : '__MANUAL__',
                            isDense: true,
                            isExpanded: true,
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark),
                            items: [
                              const DropdownMenuItem<String>(
                                value: '__MANUAL__',
                                child: Text('فحص مجهري / إدخال يدوي (بدون جهاز آلي)', overflow: TextOverflow.ellipsis),
                              ),
                              ...devices.map((d) => DropdownMenuItem<String>(
                                    value: d.id,
                                    child: Text(
                                      '${d.name} (${d.status == DeviceStatus.connected ? "متصل" : "غير متصل"})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )),
                            ],
                            onChanged: (val) {
                              if (val == null) return;
                              setState(() {
                                _perTestDeviceOverrides[code] = val;
                                if (val != '__MANUAL__') {
                                  _assignedDeviceId = val;
                                }
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _animalScope == 'single'
                              ? '1 عينة'
                              : (_herdProcessingMode == 'perHead' ? '$perHeadOrdersCount عينة مستقلة' : 'دفعة ($heads رأس)'),
                          style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10, color: Color(0xFF334155)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /// الخطوة 4: ملخص المراجعة النهائية والباركودات والفاتورة قبل التسجيل
  Widget _buildFinalReviewStep(LabProvider labProv, List<LabDevice> devices, List<LabTestDefinition> testDefinitions) {
    final heads = _effectiveHeadCount;
    final baseBarcode = _barcodeCtrl.text.trim().isEmpty ? _generateSequentialBarcode(labProv) : _barcodeCtrl.text.trim();
    final batchLimit = heads.clamp(1, 500);
    final padLen = heads >= 100 ? 3 : 2;
    final defaultPerHead = _calculateTotalPrice(labProv, _selectedTestCodes);
    final netTotal = SafeCast.roundMoney(
      _hasManualTotalPrice || _hasManualUnitPrice
          ? double.tryParse(normalizeAsciiDigits(_totalTestPriceCtrl.text)) ?? 0
          : defaultPerHead * heads,
    );
    final invoice = context.watch<VeterinaryProvider>().findInvoiceById(_invoiceIdCtrl.text.trim());
    final rate = SafeCast.toDouble(invoice?['taxRate'], 0.15);
    final vatAmt = SafeCast.roundMoney(netTotal * rate);
    final tests = _selectedTestCodes.length;
    final individuals = _herdProcessingMode == 'perHead' && heads > 1 ? batchLimit : 1;
    final firstLabel = individuals == 1 ? baseBarcode : '$baseBarcode-${'1'.padLeft(padLen, '0')}';
    final lastLabel = individuals == 1 ? baseBarcode : '$baseBarcode-${individuals.toString().padLeft(padLen, '0')}';
    final grandTotal = SafeCast.roundMoney(netTotal + vatAmt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('المراجعة النهائية قبل إرسال العينات للأجهزة والاعتماد', Icons.fact_check_rounded),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('المالك / العميل', _ownerNameCtrl.text.trim().isEmpty ? 'غير مدخل' : _ownerNameCtrl.text.trim()),
              _buildDetailRow('الحيوان / القطيع', _patientNameCtrl.text.trim().isEmpty ? 'غير مدخل' : '${_patientNameCtrl.text.trim()} (${_speciesCtrl.text.trim()})'),
              _buildDetailRow(
                'عدد طلبات التحليل',
                '$heads رأس • $tests تحليل • ${individuals * tests} باركود',
              ),
              _buildDetailRow(
                'معاينة الباركودات',
                tests > 1 ? '$firstLabel-T1  ←  $lastLabel-T$tests'
                    : (individuals == 1 ? baseBarcode : '$firstLabel  ←  $lastLabel'),
              ),
              const Divider(height: 16),
              const Text('توزيع التحاليل على الأجهزة:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.primary)),
              const SizedBox(height: 6),
              if (_selectedTestCodes.isEmpty)
                const Text('لم يتم اختيار أي تحليل بعد (عُد للخطوة 2)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.red))
              else
                ..._selectedTestCodes.map((code) {
                  final def = testDefinitions.where((t) => t.code == code).firstOrNull;
                  final devLabel = _resolveDeviceLabelForTest(code, devices);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF0F6224)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${def?.nameAr ?? code} ($code)  ←  $devLabel',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('الصافي قبل الضريبة:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                  Text('${netTotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('ضريبة القيمة المضافة (${(rate * 100).toStringAsFixed(2)}%)', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                  Text('${vatAmt.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('الإجمالي الشامل (يُحصّل بالاستقبال):', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.primary)),
                  Text('${grandTotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: Color(0xFF0F6224))),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWizardNavigationRow() {
    const nextLabels = [
      'التالي: اختيار التحاليل والأجهزة',
      'التالي: القراءة والنتائج',
      'التالي: المراجعة النهائية',
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (_currentStep > 0)
              OutlinedButton.icon(
                onPressed: () => setState(() => _currentStep--),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('الخطوة السابقة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
              )
            else
              const SizedBox.shrink(),
            if (_currentStep < 3)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => setState(() => _currentStep++),
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: Text(nextLabels[_currentStep], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormPanel(
    LabProvider labProv,
    List<LabDevice> devices,
    List<LabTestDefinition> testDefinitions,
    double cardPadding,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DepartmentPendingAlertsSummary(
                stageKey: 'lab',
                stageLabel: 'المختبر البيطري',
                onNavigate: widget.onNavigate,
              ),
              if (_invoiceIdCtrl.text.trim().isNotEmpty) ...[
                ServicePendingAlertsBanner(
                  invoiceId: _invoiceIdCtrl.text.trim(),
                  highlightStageKey: 'lab',
                  onNavigate: widget.onNavigate,
                ),
                const SizedBox(height: 12),
              ],
              _buildWizardStepper(),

              // Step 0: العميل والمصدر والحيوان / القطيع
              if (_currentStep == 0) ...[
                _buildSectionTitle(
                  _currentMode == ReceptionMode.doctorRequest
                      ? '1. بيانات الطبيب المحيل والعينة'
                      : (_currentMode == ReceptionMode.externalProvider
                          ? '1. بيانات المزود الخارجي والعينة'
                          : '1. معلومات العينة والربط الأساسية'),
                  Icons.info_outline_rounded,
                ),
                const SizedBox(height: 14),
                _buildSourceContextFields(labProv),
                const SizedBox(height: 14),
                _buildBasicInfoFields(labProv),
                const SizedBox(height: 20),
                _buildSectionTitle('بيانات العميل والحيوان / القطيع الكامل', Icons.pets_rounded),
                const SizedBox(height: 14),
                _buildResponsiveFields([
                  ErpTextField(
                    controller: _ownerNameCtrl,
                    label: 'اسم المالك *',
                    hint: 'مثال: أحمد الحربي / مزرعة الأمل',
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'اسم المالك مطلوب' : null,
                  ),
                  ErpTextField(
                    controller: _ownerPhoneCtrl,
                    label: 'هاتف المالك',
                    hint: '0501234567',
                    prefixIcon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                  ),
                ]),
                const SizedBox(height: 14),
                _buildPatientInfoFields(labProv),
                const SizedBox(height: 20),
              ],

              // Step 1: اختيار التحاليل وربط كل تحليل بجهازه المختص
              if (_currentStep == 1) ...[
                _buildSectionTitle('2. اختيار التحاليل وربط الأجهزة والتسعير', Icons.science_rounded),
                const SizedBox(height: 14),
                _buildTestSelectionAndDevice(testDefinitions, devices),
                const SizedBox(height: 16),
                _buildTestDeviceMappingCard(testDefinitions, devices),
                const SizedBox(height: 20),
              ],

              // Step 2: القراءة من الأجهزة والنتائج والمعلومات السريرية
              if (_currentStep == 2) ...[
                _buildSectionTitle('3. النتائج والملاحظات السريرية', Icons.science_outlined),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text('يمكن تسجيل العينة الآن وإدخال قياساتها لاحقاً في محطة النتائج والاعتماد.'),
                ),
                const SizedBox(height: 14),
                if (_measured != null)
                  _measurementSummary()
                else if (_oneSample && _reportTemplateType == 'general' && _entryWorkflowType == 'hybrid')
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit_note_rounded),
                    label: Text('إدخال قياس فعلي • ${_selectedTestCodes.single}'),
                    onPressed: () async {
                      final test = testDefinitions.firstWhere((t) => t.code == _selectedTestCodes.single);
                      if (_barcodeCtrl.text.trim().isEmpty) {
                        _barcodeCtrl.text = _generateSequentialBarcode(labProv);
                      }
                      final key = _sampleKey;
                      final result = await showMeasuredResultDialog(
                        context, code: test.code, nameAr: test.nameAr, nameEn: test.nameEn,
                      );
                      if (result == null || !mounted) return;
                      setState(() {
                        _measured = result;
                        _measuredFor = key;
                      });
                    },
                  ),
                if (!_oneSample) ...[
                  const Text('لكل باركود نتيجة مستقلة. أدخل القياسات لكل عينة في محطة الاعتماد بعد التسجيل.'),
                  const SizedBox(height: 12),
                ] else if (_entryWorkflowType == 'descriptive' || _reportTemplateType != 'general') ...[
                  _buildStructuredTemplateCard(),
                  const SizedBox(height: 18),
                ],
                if (_measured == null && _autoReadResults.isNotEmpty) ...[
                  _buildSectionTitle('معاينة محاكاة للتدريب فقط', Icons.auto_awesome_rounded),
                  const SizedBox(height: 12),
                  _buildAutoReadResultsPreview(),
                  const SizedBox(height: 18),
                ] else if (_measured == null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F9FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBAE6FD)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.sensors_rounded, size: 18, color: Color(0xFF0369A1)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'سجّل العينة أولاً، ثم استقبل قراءة الجهاز بنفس الباركود أو أدخل النتيجة الفعلية في محطة الاعتماد.',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF0C4A6E)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                _buildClinicalInfoFields(),
                const SizedBox(height: 20),
              ],

              // Step 3: المراجعة النهائية والباركودات والفاتورة
              if (_currentStep == 3) ...[
                if (_measured != null) _measurementSummary(),
                _buildFinalReviewStep(labProv, devices, testDefinitions),
                const SizedBox(height: 20),
              ],

              // التنقل بين الخطوات + أزرار التسجيل السريع
              _buildWizardNavigationRow(),
              _buildSubmitButton(labProv),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResponsiveFields(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 540) {
          return Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                children[i],
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 16),
              Expanded(child: children[i]),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSourceContextFields(LabProvider labProv) {
    if (_currentMode == ReceptionMode.doctorRequest) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'اختيار الطبيب المعالج المحيل للحالة:',
              style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF1E3A8A)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: labProv.knownDoctors.map((doc) {
                final selected = _doctorNameCtrl.text.trim() == doc;
                return ChoiceChip(
                  label: Text(doc, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: selected ? Colors.white : AppColors.textDark)),
                  selected: selected,
                  selectedColor: const Color(0xFF1E3A8A),
                  onSelected: (_) => setState(() {
                    _doctorNameCtrl.text = doc;
                    if (_clinicNameCtrl.text.trim().isEmpty) {
                      _clinicNameCtrl.text = 'عيادة المبادئ البيطرية';
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            _buildResponsiveFields([
              ErpTextField(
                controller: _doctorNameCtrl,
                label: 'اسم الطبيب الطالب *',
                hint: 'مثال: د. خالد العمري',
                prefixIcon: Icons.person_rounded,
                validator: (v) => v?.trim().isEmpty == true ? 'مطلوب لطلب الأطباء' : null,
              ),
              ErpTextField(
                controller: _clinicNameCtrl,
                label: 'القسم / العيادة الداخلية',
                hint: 'عيادة المبادئ البيطرية',
                prefixIcon: Icons.local_hospital_rounded,
              ),
            ]),
          ],
        ),
      );
    }

    if (_currentMode == ReceptionMode.externalProvider) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'بيانات الجهة المحيلة والفوترة لمزود الخدمة:',
              style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF0F6224)),
            ),
            const SizedBox(height: 10),
            _buildResponsiveFields([
              ErpTextField(
                controller: _clinicNameCtrl,
                label: 'اسم المزود / العيادة الخارجية *',
                hint: 'مثال: مختبر التحاليل المركزي',
                prefixIcon: Icons.business_rounded,
                validator: (v) => v?.trim().isEmpty == true ? 'مطلوب للمزودين الخارجيين' : null,
              ),
              ErpTextField(
                controller: _externalRefCtrl,
                label: 'رقم إرسالية / مرجع المزود',
                hint: 'مثال: EXT-2026-88',
                prefixIcon: Icons.confirmation_number_outlined,
              ),
            ]),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('نظام المحاسبة:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark)),
                for (final opt in ['فوري بالاستقبال', 'آجل على حساب المزود'])
                  ChoiceChip(
                    label: Text(opt, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: _externalBillingType == opt ? Colors.white : AppColors.textDark)),
                    selected: _externalBillingType == opt,
                    selectedColor: const Color(0xFF0F6224),
                    onSelected: (_) => setState(() => _externalBillingType = opt),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return _buildResponsiveFields([
      ErpTextField(
        controller: _doctorNameCtrl,
        label: 'اسم الطبيب (اختياري للاستقبال المباشر)',
        hint: 'استقبال مختبر المبادئ',
        prefixIcon: Icons.person_outline_rounded,
      ),
      ErpTextField(
        controller: _clinicNameCtrl,
        label: 'الجهة / القسم (اختياري)',
        hint: 'استقبال مباشر / قسم العيادة',
        prefixIcon: Icons.local_hospital_outlined,
      ),
    ]);
  }

  Widget _buildBasicInfoFields(LabProvider labProv) {
    final openInvoices = context
        .watch<VeterinaryProvider>()
        .invoicesList
        .where((inv) => inv['paymentStatus'] != 'ملغاة')
        .toList();

    return Column(
      children: [
        if (openInvoices.isNotEmpty) ...[
          DropdownButtonFormField<String?>(
            value: openInvoices.any((i) => i['id']?.toString() == _selectedLinkedInvoiceId)
                ? _selectedLinkedInvoiceId
                : null,
            isExpanded: true,
            decoration: _inputDecoration('ربط بفاتورة مفتوحة من الاستقبال / العيادة (اختياري)', Icons.link_rounded),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('إدخال يدوي (إصدار فاتورة جديدة تلقائياً)', style: TextStyle(fontFamily: 'TajawalR')),
              ),
              ...openInvoices.map((inv) {
                final id = inv['id']?.toString() ?? '';
                final client = inv['clientName']?.toString() ?? '';
                final animal = inv['animalName']?.toString() ?? '';
                final heads = ((inv['headCount'] as num?) ?? 1).toInt();
                return DropdownMenuItem<String?>(
                  value: id,
                  child: Text(
                    '$id — $client | $animal${heads > 1 ? " ($heads رأس)" : ""}',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }),
            ],
            onChanged: (val) {
              setState(() {
                _selectedLinkedInvoiceId = val;
                if (val == null) {
                  _invoiceIdCtrl.clear();
                  return;
                }
                final matched = openInvoices.where((i) => i['id']?.toString() == val).toList();
                if (matched.isEmpty) return;
                final inv = matched.first;
                _invoiceIdCtrl.text = val;
                _ownerNameCtrl.text = inv['clientName']?.toString() ?? _ownerNameCtrl.text;
                _ownerPhoneCtrl.text = inv['phone']?.toString() ?? _ownerPhoneCtrl.text;
                _patientNameCtrl.text = inv['animalName']?.toString() ?? _patientNameCtrl.text;
                _speciesCtrl.text = inv['species']?.toString() ?? _speciesCtrl.text;
                final heads = ((inv['headCount'] as num?) ?? 1).toInt().clamp(1, 100000);
                _headCountCtrl.text = '$heads';
                final scope = (inv['animalScope'] ?? (heads > 1 ? 'herd' : 'single')).toString();
                _animalScope = (scope == 'all' || scope == 'herd' || scope == 'single') ? scope : (heads > 1 ? 'herd' : 'single');
                if (_barcodeCtrl.text.trim().isEmpty) {
                  _barcodeCtrl.text = _generateSequentialBarcode(labProv);
                }
              });
            },
          ),
          const SizedBox(height: 14),
        ],
        _buildResponsiveFields([
          ErpTextField(
            controller: _barcodeCtrl,
            label: 'الباركود / رقم العينة *',
            hint: 'مثال: SMP-2026-001',
            prefixIcon: Icons.qr_code_rounded,
            suffixIcon: IconButton(
              tooltip: 'توليد باركود متسلسل تلقائي',
              icon: const Icon(Icons.auto_fix_high_rounded, size: 19, color: AppColors.primary),
              onPressed: () => setState(() {
                _barcodeCtrl.text = _generateSequentialBarcode(labProv);
              }),
            ),
            validator: (v) => v?.trim().isEmpty == true ? 'مطلوب' : null,
          ),
          ErpTextField(
            controller: _invoiceIdCtrl,
            label: 'رقم الفاتورة المرتبط',
            hint: 'اتركه فارغاً لإنشاء فاتورة تلقائية',
            prefixIcon: Icons.receipt_rounded,
            onChanged: (_) => setState(() {}),
          ),
        ]),
        if (_invoiceIdCtrl.text.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.link_rounded, color: AppColors.primary),
              title: Text('الفاتورة المرتبطة ${_invoiceIdCtrl.text.trim()}'),
              subtitle: const Text('تُحدّث رسوم التحاليل على الفاتورة نفسها عند التسجيل.'),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _buildResponsiveFields([
          DropdownButtonFormField<SpecimenType>(
            value: _selectedSpecimenType,
            isExpanded: true,
            decoration: _inputDecoration('نوع العينة', Icons.biotech_rounded),
            items: SpecimenType.values.map((type) => DropdownMenuItem(
              value: type,
              child: Text(
                '${type.nameAr} (${type.code})',
                style: const TextStyle(fontFamily: 'TajawalR'),
                overflow: TextOverflow.ellipsis,
              ),
            )).toList(),
            onChanged: (v) => setState(() => _selectedSpecimenType = v!),
          ),
          DropdownButtonFormField<SamplePriority>(
            value: _selectedPriority,
            isExpanded: true,
            decoration: _inputDecoration('الأولوية', Icons.priority_high_rounded),
            items: SamplePriority.values.map((p) => DropdownMenuItem(
              value: p,
              child: Text(
                p.nameAr,
                style: const TextStyle(fontFamily: 'TajawalR'),
                overflow: TextOverflow.ellipsis,
              ),
            )).toList(),
            onChanged: (v) => setState(() => _selectedPriority = v!),
          ),
        ]),
        const SizedBox(height: 16),
        _buildResponsiveFields([
          ErpDateField(
            label: 'تاريخ ووقت السحب',
            initialDate: _collectedAt,
            pickTime: true,
            onChanged: (d) => setState(() {
              _collectedAt = d;
              if (_receivedAt.isBefore(_collectedAt) || _receivedAt.isAfter(DateTime.now())) {
                _receivedAt = _collectedAt;
              }
            }),
          ),
          ErpDateField(
            label: 'تاريخ ووقت الاستلام',
            initialDate: _receivedAt,
            pickTime: true,
            onChanged: (d) => setState(() {
              if (d.isBefore(_collectedAt)) {
                _receivedAt = _collectedAt;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('وقت الاستلام لا يمكن أن يسبق وقت السحب — تم التعديل تلقائياً'),
                    backgroundColor: Colors.orange,
                  ),
                );
              } else {
                _receivedAt = d;
              }
            }),
          ),
        ]),
      ],
    );
  }

  int get _effectiveHeadCount {
    if (_animalScope == 'single') return 1;
    final parsed = int.tryParse(normalizeAsciiDigits(_headCountCtrl.text.trim())) ?? 1;
    return parsed < 1 ? 1 : parsed;
  }

  Widget _buildPatientInfoFields(LabProvider labProv) {
    VeterinaryProvider? vetProv;
    try {
      vetProv = Provider.of<VeterinaryProvider>(context, listen: false);
    } catch (_) {}
    final clients = vetProv?.clientsList ?? const <Map<String, dynamic>>[];
    final selectedClient = _selectedClientId == 'MANUAL'
        ? null
        : clients.cast<Map<String, dynamic>?>().firstWhere(
              (c) => c?['id']?.toString() == _selectedClientId,
              orElse: () => null,
            );
    final clientAnimals = (selectedClient?['animals'] as List?) ?? const [];
    final heads = _effectiveHeadCount;
    final perHeadPrice = _calculateTotalPrice(labProv, _selectedTestCodes);
    final batchPreviewLimit = heads > 500 ? 500 : heads;
    final padLen = heads >= 100 ? 3 : 2;
    final baseBarcode = _barcodeCtrl.text.trim().isEmpty
        ? _generateSequentialBarcode(labProv)
        : _barcodeCtrl.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (clients.isNotEmpty) ...[
          DropdownButtonFormField<String>(
            initialValue: _selectedClientId,
            isExpanded: true,
            decoration: _inputDecoration('اختيار عميل مسجل (أو إدخال يدوي)', Icons.person_search_rounded),
            items: [
              const DropdownMenuItem(value: 'MANUAL', child: Text('عميل جديد / إدخال يدوي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
              ...clients.map((c) {
                final totalHeads = vetProv!.totalAnimalsCountForClient(c);
                return DropdownMenuItem(
                  value: c['id'].toString(),
                  child: Text('${c['name']} (${c['phone']}) — $totalHeads رأس', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis),
                );
              }),
            ],
            onChanged: (val) {
              if (val == null || vetProv == null) return;
              setState(() {
                _selectedClientId = val;
                _selectedClientAnimalIndex = null;
                if (val == 'MANUAL') return;
                final matched = clients.where((c) => c['id'] == val).toList();
                if (matched.isEmpty) return;
                final client = matched.first;
                _ownerNameCtrl.text = client['name']?.toString() ?? '';
                _ownerPhoneCtrl.text = client['phone']?.toString() ?? '';
                if ((client['region'] ?? '').toString().isNotEmpty) {
                  _regionCtrl.text = client['region'].toString();
                }
                if (_barcodeCtrl.text.trim().isEmpty) {
                  _barcodeCtrl.text = _generateSequentialBarcode(labProv);
                }
                final animals = (client['animals'] as List?) ?? const [];
                if (_animalScope == 'all') {
                  final total = vetProv!.totalAnimalsCountForClient(client);
                  _headCountCtrl.text = (total > 0 ? total : 1).toString();
                  _patientNameCtrl.text = 'جميع حيوانات العميل';
                } else if (animals.isNotEmpty && animals.first is Map) {
                  _selectedClientAnimalIndex = 0;
                  final firstAnim = animals.first as Map;
                  final hc = (firstAnim['headCount'] as num?)?.toInt() ?? 1;
                  final isHerd = firstAnim['isHerd'] == true || hc > 1;
                  _animalScope = isHerd ? 'herd' : 'single';
                  _headCountCtrl.text = hc.toString();
                  _patientNameCtrl.text = firstAnim['name']?.toString() ?? '';
                  _speciesCtrl.text = firstAnim['type']?.toString() ?? '';
                  _breedCtrl.text = firstAnim['breed']?.toString() ?? '';
                }
              });
            },
          ),
          const SizedBox(height: 12),
        ],
        if (selectedClient != null && clientAnimals.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'حيوانات وقطعان العميل المسجلة (اختر حالة أو كامل القطيع):',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF0F6224)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (int idx = 0; idx < clientAnimals.length; idx++)
                      if (clientAnimals[idx] is Map) ...[
                        () {
                          final a = clientAnimals[idx] as Map;
                          final hc = (a['headCount'] as num?)?.toInt() ?? 1;
                          final isHerd = a['isHerd'] == true || hc > 1;
                          final isSelected = _selectedClientAnimalIndex == idx && _animalScope != 'all';
                          return ChoiceChip(
                            label: Text(
                              '${a['name']} (${a['type']}${isHerd ? " • $hc رأس" : ""})',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 11,
                                color: isSelected ? Colors.white : AppColors.textDark,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            onSelected: (_) => setState(() {
                              _selectedClientAnimalIndex = idx;
                              _animalScope = isHerd ? 'herd' : 'single';
                              _headCountCtrl.text = '$hc';
                              _patientNameCtrl.text = a['name']?.toString() ?? '';
                              _speciesCtrl.text = a['type']?.toString() ?? '';
                              _breedCtrl.text = a['breed']?.toString() ?? '';
                            }),
                          );
                        }(),
                      ],
                    ChoiceChip(
                      label: Text(
                        'تحليل القطيع الكامل (${vetProv!.totalAnimalsCountForClient(selectedClient)} رأس)',
                        style: TextStyle(
                          fontFamily: 'TajawalB',
                          fontSize: 11,
                          color: _animalScope == 'all' ? Colors.white : const Color(0xFF0F6224),
                        ),
                      ),
                      selected: _animalScope == 'all',
                      selectedColor: const Color(0xFF0F6224),
                      onSelected: (_) => setState(() {
                        _selectedClientAnimalIndex = null;
                        _animalScope = 'all';
                        final total = vetProv!.totalAnimalsCountForClient(selectedClient);
                        _headCountCtrl.text = (total > 0 ? total : 1).toString();
                        _patientNameCtrl.text = 'جميع حيوانات العميل (${total > 0 ? total : 1} رأس)';
                        final firstType = clientAnimals.firstWhere((e) => e is Map, orElse: () => null);
                        if (firstType is Map && _speciesCtrl.text.trim().isEmpty) {
                          _speciesCtrl.text = firstType['type']?.toString() ?? 'قطيع مختلط';
                        }
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.amber.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('نطاق العينة (حيوان فردي / قطيع / جميع حيوانات العميل):', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Colors.brown)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    label: const Text('حيوان واحد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                    selected: _animalScope == 'single',
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: _animalScope == 'single' ? Colors.white : AppColors.textDark),
                    onSelected: (_) => setState(() {
                      _animalScope = 'single';
                      _headCountCtrl.text = '1';
                    }),
                  ),
                  ChoiceChip(
                    label: const Text('قطيع من عدد حيوانات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                    selected: _animalScope == 'herd',
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: _animalScope == 'herd' ? Colors.white : AppColors.textDark),
                    onSelected: (_) => setState(() {
                      _animalScope = 'herd';
                      if ((int.tryParse(_headCountCtrl.text) ?? 1) <= 1) _headCountCtrl.text = '10';
                      if (_patientNameCtrl.text.trim().isEmpty) _patientNameCtrl.text = 'قطيع حيوانات';
                    }),
                  ),
                  ChoiceChip(
                    label: const Text('جميع حيوانات العميل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                    selected: _animalScope == 'all',
                    selectedColor: const Color(0xFF0F6224),
                    labelStyle: TextStyle(color: _animalScope == 'all' ? Colors.white : AppColors.textDark),
                    onSelected: (_) => setState(() {
                      _animalScope = 'all';
                      _selectedClientAnimalIndex = null;
                      if (_selectedClientId != 'MANUAL' && vetProv != null) {
                        final matched = clients.where((c) => c['id'] == _selectedClientId).toList();
                        if (matched.isNotEmpty) {
                          final total = vetProv.totalAnimalsCountForClient(matched.first);
                          _headCountCtrl.text = (total > 0 ? total : 1).toString();
                        }
                      } else if ((int.tryParse(_headCountCtrl.text) ?? 1) <= 1) {
                        _headCountCtrl.text = '5';
                      }
                      _patientNameCtrl.text = 'جميع حيوانات العميل';
                    }),
                  ),
                ],
              ),
              if (_animalScope != 'single') ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 155,
                      child: ErpTextField(
                        controller: _headCountCtrl,
                        label: 'عدد الرؤوس *',
                        hint: 'مثال: 100',
                        prefixIcon: Icons.groups_rounded,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (_animalScope == 'single') return null;
                          final parsed = int.tryParse((v ?? '').trim());
                          if (parsed == null || parsed < 1) return 'أدخل عدداً صحيحاً (1 فأكثر)';
                          return null;
                        },
                        onChanged: (_) => setState(() {
                          _hasManualTotalPrice = false;
                          _recomputeLabPricing(labProv);
                        }),
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [10, 25, 50, 100].map((preset) {
                        final isSel = heads == preset;
                        return ActionChip(
                          label: Text('$preset رأس', style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: isSel ? Colors.white : Colors.brown.shade900)),
                          backgroundColor: isSel ? AppColors.primary : Colors.white,
                          side: BorderSide(color: isSel ? AppColors.primary : Colors.amber.shade400),
                          onPressed: () => setState(() {
                            _headCountCtrl.text = '$preset';
                            _hasManualTotalPrice = false;
                            _recomputeLabPricing(labProv);
                          }),
                        );
                      }).toList(),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('أسلوب تسجيل عينات القطيع:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Colors.brown)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ChoiceChip(
                              label: const Text('دفعة قطيع مجمّعة (طلب واحد)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                              selected: _herdProcessingMode == 'pooled',
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(color: _herdProcessingMode == 'pooled' ? Colors.white : AppColors.textDark),
                              onSelected: (_) => setState(() => _herdProcessingMode = 'pooled'),
                            ),
                            ChoiceChip(
                              label: Text('تفصيل عينة لكل رأس ($batchPreviewLimit عينة / فاتورة واحدة)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                              selected: _herdProcessingMode == 'perHead',
                              selectedColor: const Color(0xFF1E3A8A),
                              labelStyle: TextStyle(color: _herdProcessingMode == 'perHead' ? Colors.white : AppColors.textDark),
                              onSelected: (_) => setState(() => _herdProcessingMode = 'perHead'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Text(
                    _herdProcessingMode == 'perHead'
                        ? 'لكل رأس باركود مستقل لكل تحليل، والرموز الأساسية ($baseBarcode-${1.toString().padLeft(padLen, '0')} إلى $baseBarcode-${batchPreviewLimit.toString().padLeft(padLen, '0')}) مربوطة بفاتورة واحدة${_selectedTestCodes.isNotEmpty ? " | الإجمالي قبل الضريبة: ${(perHeadPrice * heads).toStringAsFixed(2)} ر.س" : ""}.'
                        : 'طلب قطيع مجمّع ($heads رأس): سيتم احتساب الفاتورة وخصم الكواشف والمستهلكات عند الاعتماد لكامل العدد${_selectedTestCodes.isNotEmpty ? " | الإجمالي قبل الضريبة: ${(perHeadPrice * heads).toStringAsFixed(2)} ر.س" : ""}.',
                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.brown.shade900),
                  ),
                ),
              ],
            ],
          ),
        ),
        _buildResponsiveFields([
          ErpTextField(
            controller: _patientNameCtrl,
            label: _animalScope == 'single' ? 'اسم الحيوان *' : 'وصف القطيع / المجموعة *',
            hint: 'مثال: أبوفروة / قطيع أغنام حري',
            prefixIcon: Icons.pets_rounded,
            validator: (v) => v?.trim().isEmpty == true ? 'مطلوب' : null,
          ),
          ErpTextField(
            controller: _speciesCtrl,
            label: 'النوع *',
            hint: 'خيول، كلاب، قطط، إبل، أغنام...',
            prefixIcon: Icons.category_rounded,
            validator: (v) => v?.trim().isEmpty == true ? 'مطلوب' : null,
          ),
        ]),
        const SizedBox(height: 16),
        _buildResponsiveFields([
          ErpTextField(
            controller: _breedCtrl,
            label: 'السلالة',
            hint: 'عربية أصيل، جيرمان شيبرد، شيرازي...',
            prefixIcon: Icons.biotech_rounded,
          ),
          ErpTextField(
            controller: _ageCtrl,
            label: 'العمر',
            hint: '4 سنوات، 6 أشهر...',
            prefixIcon: Icons.timer_rounded,
          ),
        ]),
        const SizedBox(height: 16),
        _buildResponsiveFields([
          ErpTextField(
            controller: _weightCtrl,
            label: 'الوزن (كغ)',
            hint: 'مثال: 420',
            prefixIcon: Icons.monitor_weight_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final s = (v ?? '').trim();
              if (s.isEmpty) return null;
              final w = double.tryParse(s);
              if (w == null || w <= 0) return 'الوزن يجب أن يكون رقماً موجباً';
              return null;
            },
          ),
          DropdownButtonFormField<String>(
            value: _genderCtrl.text.isEmpty ? null : _genderCtrl.text,
            isExpanded: true,
            decoration: _inputDecoration('الجنس', Icons.wc_rounded),
            items: ['ذكر', 'أنثى'].map((g) => DropdownMenuItem(
              value: g,
              child: Text(g, style: const TextStyle(fontFamily: 'TajawalR')),
            )).toList(),
            onChanged: (v) => setState(() => _genderCtrl.text = v ?? ''),
          ),
        ]),
        const SizedBox(height: 16),
        _buildResponsiveFields([
          ErpTextField(
            controller: _chipNumberCtrl,
            label: 'رقم الشريحة / التعريف (Animal ID)',
            hint: 'EQN-966-2022-0412 / 064',
            prefixIcon: Icons.nfc_rounded,
          ),
          ErpTextField(
            controller: _regionCtrl,
            label: 'المنطقة (Region)',
            hint: 'حفر الباطن / الرياض / القصيم...',
            prefixIcon: Icons.location_on_outlined,
          ),
        ]),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: ['الإبل', 'الأغنام والماعز', 'الخيول', 'الأبقار', 'القطط', 'الكلاب'].map((sp) {
            final selected = _speciesCtrl.text.trim() == sp;
            return ChoiceChip(
              label: Text(sp, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: selected ? Colors.white : AppColors.textDark)),
              selected: selected,
              selectedColor: AppColors.primary,
              onSelected: (_) => setState(() => _speciesCtrl.text = sp),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTestSelectionAndDevice(
    List<LabTestDefinition> testDefinitions,
    List<LabDevice> devices,
  ) {
    final labProv = context.read<LabProvider>();
    final heads = _effectiveHeadCount;
    final activeTests = testDefinitions.where((t) => t.isActive).toList();
    final filteredTests = _showAllTests
        ? activeTests
        : activeTests.where((t) =>
            t.specimenType == _selectedSpecimenType ||
            (t.specimenType == SpecimenType.serum && _selectedSpecimenType == SpecimenType.wholeBlood)
          ).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3 Data Entry Workflows from details.txt + Template Picker
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'نظام إدخال القراءات والتقارير:',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('قراءات مباشرة من الجهاز (بدون تدخل)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                    selected: _entryWorkflowType == 'auto',
                    selectedColor: Colors.blue.shade700,
                    labelStyle: TextStyle(color: _entryWorkflowType == 'auto' ? Colors.white : AppColors.textDark),
                    onSelected: (_) => setState(() => _entryWorkflowType = 'auto'),
                  ),
                  ChoiceChip(
                    label: const Text('يقرأ ويتصل ويتيح التعديل (Read & Edit)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                    selected: _entryWorkflowType == 'hybrid',
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: _entryWorkflowType == 'hybrid' ? Colors.white : AppColors.textDark),
                    onSelected: (_) => setState(() => _entryWorkflowType = 'hybrid'),
                  ),
                  ChoiceChip(
                    label: const Text('كتابة وصفية بقالب جاهز', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                    selected: _entryWorkflowType == 'descriptive',
                    selectedColor: const Color(0xFF0F6224),
                    labelStyle: TextStyle(color: _entryWorkflowType == 'descriptive' ? Colors.white : AppColors.textDark),
                    onSelected: (_) => setState(() => _entryWorkflowType = 'descriptive'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final templateDrop = DropdownButtonFormField<String>(
                    value: _reportTemplateType,
                    isExpanded: true,
                    decoration: _inputDecoration('قالب التقرير النهائي', Icons.article_outlined),
                    items: const [
                      DropdownMenuItem(value: 'general', child: Text('التقرير العام (دم + كيمياء حيوية + طفيليات)', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'culture', child: Text('تقرير التزريع البكتيري والحساسية', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'urine', child: Text('تقرير فحص البول (Physical/Chemical/Micro)', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'semen', child: Text('تقرير السائل المنوي والخصوبة (CASA)', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis)),
                      DropdownMenuItem(value: 'brucella_elisa', child: Text('تقرير المالطية / شريحة ELISA 96-Well', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) => setState(() => _reportTemplateType = v ?? 'general'),
                  );
                  final showAllChip = FilterChip(
                    label: const Text('عرض كل الفحوصات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                    selected: _showAllTests,
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    onSelected: (v) => setState(() => _showAllTests = v),
                  );
                  if (constraints.maxWidth < 500) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        templateDrop,
                        const SizedBox(height: 8),
                        showAllChip,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: templateDrop),
                      const SizedBox(width: 12),
                      showAllChip,
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        // Test Selection Quick Herd Controls
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              'التحاليل المختارة (${_selectedTestCodes.length}):',
              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: AppColors.textDark),
            ),
            Wrap(
              spacing: 6,
              children: [
                TextButton.icon(
                  onPressed: () => setState(() {
                    _selectedTestCodes = filteredTests.map((t) => t.code).toList();
                    _syncTemplateFromSelectedTests();
                    _recomputeLabPricing(labProv);
                  }),
                  icon: const Icon(Icons.select_all_rounded, size: 15),
                  label: const Text('تحديد الكل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                ),
                if (_selectedTestCodes.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _selectedTestCodes.clear();
                      _hasManualUnitPrice = false;
                      _hasManualTotalPrice = false;
                      _reportTemplateType = 'general';
                      _recomputeLabPricing(labProv);
                    }),
                    icon: const Icon(Icons.clear_all_rounded, size: 15, color: Colors.red),
                    label: const Text('مسح', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.red)),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Test Selection
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: filteredTests.map((test) {
            final isSelected = _selectedTestCodes.contains(test.code);
            return FilterChip(
              label: Text(
                '${test.nameAr} (${test.code}) — ${test.getPriceForSpecies(_speciesCtrl.text).toStringAsFixed(2)} ر.س',
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 11.5,
                  color: isSelected ? Colors.white : AppColors.textDark,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    if (!_selectedTestCodes.contains(test.code)) {
                      _selectedTestCodes.add(test.code);
                    }
                  } else {
                    _selectedTestCodes.remove(test.code);
                  }
                  _syncTemplateFromSelectedTests();
                  _recomputeLabPricing(labProv);
                });
              },
              selectedColor: AppColors.primary,
              checkmarkColor: Colors.white,
              backgroundColor: Colors.grey.shade100,
              side: BorderSide(color: isSelected ? AppColors.primary : Colors.grey.shade300),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        // Editable Doctor / Technician Test Pricing Box (Multiplied by Herd Head Count)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.green.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.price_change_outlined, size: 18, color: Color(0xFF0F6224)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'تسعير التحاليل ($heads رأس) — مرن وقابل للتعديل من الطبيب:',
                      style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF0F6224)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildResponsiveFields([
                ErpTextField(
                  controller: _unitTestPriceCtrl,
                  label: 'سعر التحاليل للرأس الواحد (ر.س)',
                  hint: 'مثال: 120',
                  prefixIcon: Icons.payments_outlined,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    final s = (v ?? '').trim();
                    if (s.isEmpty) return null;
                    final parsed = double.tryParse(normalizeAsciiDigits(s));
                    if (parsed == null || parsed < 0 || !parsed.isFinite) {
                      return 'سعر غير صالح';
                    }
                    return null;
                  },
                  onChanged: (v) {
                    setState(() {
                      _hasManualUnitPrice = true;
                      _hasManualTotalPrice = false;
                      final unit = double.tryParse(normalizeAsciiDigits(v.trim())) ?? 0.0;
                      _totalTestPriceCtrl.text = (unit * heads).toStringAsFixed(2);
                    });
                  },
                ),
                ErpTextField(
                  controller: _totalTestPriceCtrl,
                  label: 'إجمالي سعر الفحوصات ($heads رأس)',
                  hint: 'تلقائي = سعر الرأس × العدد',
                  prefixIcon: Icons.calculate_outlined,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    final s = (v ?? '').trim();
                    if (s.isEmpty) return null;
                    final parsed = double.tryParse(normalizeAsciiDigits(s));
                    if (parsed == null || parsed < 0 || !parsed.isFinite) {
                      return 'مبلغ غير صالح';
                    }
                    return null;
                  },
                  onChanged: (_) => setState(() => _hasManualTotalPrice = true),
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Device Assignment
        if (devices.isNotEmpty) ...[
          DropdownButtonFormField<String>(
            value: devices.any((d) => d.id == _assignedDeviceId) ? _assignedDeviceId : null,
            isExpanded: true,
            decoration: _inputDecoration('تعيين جهاز للتحليل التلقائي (اختياري)', Icons.router_rounded),
            hint: const Text('اختر جهاز متصل', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray), overflow: TextOverflow.ellipsis),
            items: devices.map((d) => DropdownMenuItem(
              value: d.id,
              child: Text(
                '${d.name} (${d.address})',
                style: const TextStyle(fontFamily: 'TajawalR'),
                overflow: TextOverflow.ellipsis,
              ),
            )).toList(),
            onChanged: (v) => setState(() => _assignedDeviceId = v),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.amber.shade700, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'لا توجد أجهزة متصلة حالياً. يرجى ربط جهاز من "بوابة ربط الأجهزة" أولاً.',
                    style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 13,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildClinicalInfoFields() {
    return Column(
      children: [
        ErpTextField(
          controller: _clinicalHistoryCtrl,
          label: 'السيرة المرضية / التاريخ السريري',
          hint: 'أعراض، أدوية سابقة، تطعيمات...',
          prefixIcon: Icons.history_rounded,
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        ErpTextField(
          controller: _provisionalDiagnosisCtrl,
          label: 'التشخيص المبدئي / سبب الطلب',
          hint: 'مثال: اشتباه التهاب الكبد، مسح بروسيلا للقطيع...',
          prefixIcon: Icons.medical_information_rounded,
          maxLines: 2,
        ),
        const SizedBox(height: 16),
        ErpTextField(
          controller: _notesCtrl,
          label: 'ملاحظات إضافية',
          hint: 'أي ملاحظات خاصة بالعينة أو القطيع...',
          prefixIcon: Icons.note_alt_rounded,
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildStructuredTemplateCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F6224).withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF0F6224).withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_reportTemplateType == 'culture') ...[
            const Text('نموذج التزريع البكتيري والحساسية (Culture & Sensitivity)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF800020))),
            const SizedBox(height: 10),
            _buildResponsiveFields([
              ErpTextField(controller: _cultureSampleCtrl, label: 'نوع العينة (Sample)', hint: 'Swab / Semen / Milk', prefixIcon: Icons.science_outlined),
              ErpTextField(controller: _cultureOrganismCtrl, label: 'الميكروب المعزول (Organism A)', hint: 'Gram Negative bacilli', prefixIcon: Icons.coronavirus_outlined),
            ]),
            const SizedBox(height: 10),
            ErpTextField(controller: _cultureColonyCtrl, label: 'التعداد البكتيري (Colony Count)', hint: 'More than 10,000 Bacterial/mL', prefixIcon: Icons.numbers),
            const SizedBox(height: 10),
            ErpTextField(controller: _cultureSensitiveCtrl, label: 'المضادات الحساسة (Sensitive - مفصولة بفاصلة)', hint: 'Gentamicin, Enrofloxacin', prefixIcon: Icons.check_circle_outline),
            const SizedBox(height: 10),
            _buildResponsiveFields([
              ErpTextField(controller: _cultureModerateCtrl, label: 'متوسط الحساسية (Moderate)', hint: 'Doxycycline', prefixIcon: Icons.remove_circle_outline),
              ErpTextField(controller: _cultureResistantCtrl, label: 'المقاوم (Resistant)', hint: 'Amoxicillin', prefixIcon: Icons.cancel_outlined),
            ]),
          ] else if (_reportTemplateType == 'brucella_elisa') ...[
            const Text('نموذج المالطية / قراءة شريحة ELISA 96-Well (HumaReader HS)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF800020))),
            const SizedBox(height: 10),
            _buildResponsiveFields([
              DropdownButtonFormField<String>(
                value: _elisaAssayName,
                isExpanded: true,
                decoration: _inputDecoration('نوع الفحص (Assay)', Icons.grid_on_rounded),
                items: const [
                  DropdownMenuItem(value: 'Q FEV', child: Text('Q FEV (كيو فيفر)', style: TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'TOXOPLASMA', child: Text('TOXOPLASMA (التوكسوبلازما)', style: TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'Chlamy', child: Text('Chlamy (الكلاميديا)', style: TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'IDEXX FMD', child: Text('IDEXX FMD (الحمى القلاعية)', style: TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'Brucella', child: Text('Brucella (الحمى المالطية)', style: TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _elisaAssayName = v ?? 'Q FEV'),
              ),
              ErpTextField(controller: _elisaAnimalIdCtrl, label: 'رقم العينة / الحيوان (Well ID)', hint: '064 / 638 / 120', prefixIcon: Icons.tag),
            ]),
            const SizedBox(height: 10),
            _buildResponsiveFields([
              ErpTextField(controller: _elisaOdCtrl, label: 'قراءة الامتصاص OD (450/630 nm)', hint: '0.165', prefixIcon: Icons.analytics_outlined, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
              ErpTextField(controller: _elisaNcCtrl, label: 'الكنترول السالب NCx', hint: '0.120', prefixIcon: Icons.tune, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
              ErpTextField(controller: _elisaPcCtrl, label: 'الكنترول الموجب PCx', hint: '0.980', prefixIcon: Icons.tune, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
              ErpTextField(controller: _elisaCutoffCtrl, label: 'حد الفاصل Cut-off %', hint: '35', prefixIcon: Icons.rule, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
            ]),
            const SizedBox(height: 8),
            Builder(
              builder: (_) {
                final cutoff = _readNumber(_elisaCutoffCtrl);
                final sp = _enteredElisaRatio;
                final isPos = sp != null && cutoff != null && sp >= cutoff;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isPos ? Colors.red.shade50 : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isPos ? Colors.red.shade300 : Colors.green.shade300),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Text(sp == null ? 'أدخل قراءة العينة وقراءتي الضبط لعرض النسبة' : 'نسبة S/P المحسوبة ${sp.toStringAsFixed(2)}%', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                      DropdownButton<String>(
                        value: _elisaResultText,
                        underline: const SizedBox.shrink(),
                        items: [
                          DropdownMenuItem(value: 'سليم (Negative)', child: Text('سلبي (Negative)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF0F6224)))),
                          DropdownMenuItem(value: 'مصاب (Positive)', child: Text('إيجابي (Positive)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.red))),
                        ],
                        onChanged: (v) => setState(() => _elisaResultText = v),
                      ),
                    ],
                  ),
                );
              },
            ),
          ] else if (_reportTemplateType == 'urine') ...[
            const Text('نموذج فحص البول الوصفي (Urine Physical / Chemical / Microscopic)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF800020))),
            const SizedBox(height: 10),
            _buildResponsiveFields([
              DropdownButtonFormField<String>(
                value: _urineResultSummary,
                isExpanded: true,
                decoration: _inputDecoration('الوصف الفيزيائي (Color / Appearance)', Icons.opacity),
                items: const [
                  DropdownMenuItem(value: 'Clear / Yellow', child: Text('أصفر رائق (Clear / Yellow)', overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'Slightly Turbid / Dark Yellow', child: Text('أصفر داكن معكر قليلاً', overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'Turbid / Reddish', child: Text('عكر / محمر', overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _urineResultSummary = v),
              ),
              DropdownButtonFormField<String>(
                value: _urineStatusText,
                isExpanded: true,
                decoration: _inputDecoration('التقييم النهائي للعينة', Icons.verified_outlined),
                items: const [
                  DropdownMenuItem(value: 'سليمة', child: Text('سليمة')),
                  DropdownMenuItem(value: 'مصابة', child: Text('مصابة')),
                ],
                onChanged: (v) => setState(() => _urineStatusText = v),
              ),
            ]),
          ] else if (_reportTemplateType == 'semen') ...[
            const Text('نموذج تقييم السائل المنوي والخصوبة (Semen Analysis & CASA)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF800020))),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _semenSoundness,
              isExpanded: true,
              decoration: _inputDecoration('نتيجة تقييم الخصوبة (Breeding Soundness)', Icons.pets),
              items: const [
                DropdownMenuItem(value: 'مقبول للتلقيح (Satisfactory)', child: Text('مقبول للتلقيح (Satisfactory)', overflow: TextOverflow.ellipsis)),
                DropdownMenuItem(value: 'يحتاج إعادة فحص (Deferred)', child: Text('يحتاج إعادة فحص (Deferred)', overflow: TextOverflow.ellipsis)),
                DropdownMenuItem(value: 'ضعيف (Unsatisfactory)', child: Text('ضعيف / غير صالح للتلقيح (Unsatisfactory)', overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _semenSoundness = v),
            ),
            const SizedBox(height: 10),
            _buildResponsiveFields([
              ErpTextField(controller: _semenVolumeCtrl, label: 'الحجم (Volume - ml)', hint: 'مثال: 1.5 ml', prefixIcon: Icons.water_drop_outlined),
              ErpTextField(controller: _semenMotilityCtrl, label: 'الحركة التقدمية (Motility %)', hint: 'مثال: 75%', prefixIcon: Icons.speed_rounded),
            ]),
            const SizedBox(height: 10),
            ErpTextField(controller: _semenExamNotesCtrl, label: 'نتائج الفحص المجهري / التناسلي', hint: 'فحص الخصيتين واللون والحركة الجماعية...', prefixIcon: Icons.notes_rounded),
          ] else ...[
            const Text('سيتم إنشاء نموذج القالب العام (صورة الدم + الكيمياء الحيوية حسب الأعضاء + طفيليات الدم).', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
          ],
        ],
      ),
    );
  }

  double? _readNumber(TextEditingController controller) {
    final value = double.tryParse(normalizeAsciiDigits(controller.text.trim()));
    return value != null && value.isFinite ? value : null;
  }

  double? get _enteredElisaRatio {
    final reading = _readNumber(_elisaOdCtrl);
    final negative = _readNumber(_elisaNcCtrl);
    final positive = _readNumber(_elisaPcCtrl);
    if (reading == null || negative == null || positive == null || positive == negative) return null;
    final ratio = (reading - negative) / (positive - negative) * 100;
    return ratio.isFinite ? ratio : null;
  }

  Map<String, dynamic>? _buildStructuredDataMap() {
    if (_reportTemplateType == 'culture') {
      if (_cultureOrganismCtrl.text.trim().isEmpty && _cultureColonyCtrl.text.trim().isEmpty) return null;
      return {
        'sample': _cultureSampleCtrl.text.trim(),
        'resultType': 'Aerobic',
        'colonyCount': _cultureColonyCtrl.text.trim(),
        'organismA': _cultureOrganismCtrl.text.trim(),
        'sensitive': _cultureSensitiveCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'moderate': _cultureModerateCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'resistant': _cultureResistantCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      };
    }
    if (_reportTemplateType == 'brucella_elisa') {
      final od = _readNumber(_elisaOdCtrl);
      final sp = _enteredElisaRatio;
      if (od == null || sp == null || _elisaResultText == null) return null;
      final rawIds = _elisaAnimalIdCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final ids = rawIds.isNotEmpty
          ? rawIds
          : [_chipNumberCtrl.text.trim().isEmpty ? '1' : _chipNumberCtrl.text.trim()];
      final baseBc = _barcodeCtrl.text.trim().isEmpty ? '1' : _barcodeCtrl.text.trim();
      return {
        'assayTitle': 'تقرير فحص $_elisaAssayName / ELISA 96-Well (HumaReader HS)',
        'samples': ids.asMap().entries.map((e) {
          final sampleCode = ids.length > 1 ? '$baseBc-${e.key + 1}' : baseBc;
          return {
            'sampleNo': sampleCode,
            'animalId': e.value,
            'result': _elisaResultText,
            'incidenceRate': '${sp.toStringAsFixed(1)}% (OD: ${od.toStringAsFixed(3)})',
          };
        }).toList(),
      };
    }
    if (_reportTemplateType == 'semen') {
      final vol = _semenVolumeCtrl.text.trim();
      final mot = _semenMotilityCtrl.text.trim();
      final exam = _semenExamNotesCtrl.text.trim();
      if (_semenSoundness == null && vol.isEmpty && mot.isEmpty && exam.isEmpty) return null;
      return {
        'breedingSoundness': {
          if (_semenSoundness != null) 'Breeding Evaluation': _semenSoundness,
          'Species': _speciesCtrl.text.trim().isEmpty ? 'الأغنام والماعز' : _speciesCtrl.text.trim(),
        },
        if (exam.isNotEmpty) 'genitalSystem': {'Examination Notes': exam},
        if (vol.isNotEmpty) 'macroscopic': {'Volume': vol},
        if (mot.isNotEmpty) 'microscopic': {'Progressive Motility': mot},
      };
    }
    return null;
  }

  List<TestResultParameter> _buildTemplateResults() {
    if (_reportTemplateType == 'urine' && _urineResultSummary != null) {
      return [TestResultParameter(
        code: 'U_COL',
        nameAr: 'اللون والمظهر',
        nameEn: 'Color & Appearance',
        value: 0,
        unit: '',
        minRef: 0,
        maxRef: 0,
        textResult: _urineResultSummary,
        statusLabel: _urineStatusText,
      )];
    }
    if (_reportTemplateType == 'brucella_elisa') {
      final reading = _readNumber(_elisaOdCtrl);
      final ratio = _enteredElisaRatio;
      if (reading == null || ratio == null || _elisaResultText == null) return const [];
      return [
        TestResultParameter(code: 'ELISA_OD', nameAr: 'قراءة الامتصاص', nameEn: 'OD',
          value: reading, unit: 'ABS', minRef: 0, maxRef: 0),
        TestResultParameter(code: 'ELISA_SP', nameAr: 'نسبة S/P', nameEn: 'S/P Ratio',
          value: ratio, unit: '%', minRef: 0, maxRef: 0),
      ];
    }
    return const [];
  }

  Widget _measurementSummary() {
    final result = _measured!;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('القياس الفعلي • ${result.code} • ${result.textResult ?? result.value} ${result.unit}'),
      subtitle: Text(_measuredFor == _sampleKey
          ? 'سيظهر في محطة الاعتماد عند تسجيل العينة'
          : 'تغيّرت العينة. احذف القياس السابق وأعد إدخاله للعينة الصحيحة.'),
      trailing: IconButton(
        tooltip: 'حذف القياس',
        icon: const Icon(Icons.delete_outline),
        onPressed: () => setState(() {
          _measured = null;
          _measuredFor = null;
        }),
      ),
    );
  }

  bool get _oneSample => _selectedTestCodes.length == 1 &&
      (_effectiveHeadCount == 1 || _herdProcessingMode != 'perHead');

  // A preview belongs only to the requested parameter on a single barcode.
  // Never distribute one simulated measurement across individual animals.
  TestResultParameter? get _trainingPreview {
    if (!_oneSample || _autoReadResults.isEmpty) return null;
    final code = _selectedTestCodes.single.toUpperCase();
    return _autoReadResults.where((r) => r.code.toUpperCase() == code).firstOrNull;
  }

  Widget _buildAutoReadResultsPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _trainingPreview == null
                      ? 'معاينة فقط • لن تُنقل المحاكاة لأكثر من باركود أو لتحليل مختلف.'
                      : 'ستظهر قراءة ${_trainingPreview!.code} من ${_selectedDeviceForAutoRead?.name ?? ''} كتدريب فقط عند غياب نتيجة فعلية.',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() {
                  _autoReadResults = [];
                  _selectedDeviceForAutoRead = null;
                }),
                icon: const Icon(Icons.clear_rounded, size: 16),
                label: const Text('مسح النتائج', style: TextStyle(fontFamily: 'TajawalM')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.blue.shade100),
              columns: const [
                DataColumn(label: Text('الكود', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                DataColumn(label: Text('التحليل (عربي)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                DataColumn(label: Text('القيمة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                DataColumn(label: Text('الوحدة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                DataColumn(label: Text('المرجع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
              ],
              rows: _autoReadResults.map((r) {
                String status = 'طبيعي';
                Color statusColor = Colors.green;
                if (r.status == ParameterStatus.critical) {
                  status = 'حرج 🚨';
                  statusColor = Colors.red.shade900;
                } else if (r.status == ParameterStatus.low) {
                  status = 'منخفض ↓';
                  statusColor = Colors.blue;
                } else if (r.status == ParameterStatus.high) {
                  status = 'مرتفع ↑';
                  statusColor = Colors.red;
                }
                return DataRow(cells: [
                  DataCell(Text(r.code, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  DataCell(Text(r.nameAr, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  DataCell(Text(r.textResult ?? r.value.toString(),
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                  DataCell(Text(r.unit, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  DataCell(Text(
                    '${r.minRef} - ${r.maxRef} ${r.unit}',
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                  )),
                  DataCell(Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(status, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: statusColor)),
                  )),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(LabProvider labProv) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final primaryBtn = ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
          ),
          onPressed: () => _submitForm(labProv, advanceToNext: false),
          icon: const Icon(Icons.save_rounded, color: Colors.white, size: 20),
          label: Text(
            _getSubmitButtonText(),
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 14.5,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

        final nextClientBtn = OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF0F6224),
            side: const BorderSide(color: Color(0xFF0F6224), width: 1.4),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => _submitForm(labProv, advanceToNext: true),
          icon: const Icon(Icons.skip_next_rounded, size: 20),
          label: const Text(
            'حفظ واستقبال العميل التالي',
            style: TextStyle(fontFamily: 'TajawalB', fontSize: 13.5),
          ),
        );

        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              primaryBtn,
              const SizedBox(height: 10),
              nextClientBtn,
            ],
          );
        }
        return Row(
          children: [
            Expanded(flex: 3, child: primaryBtn),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: nextClientBtn),
          ],
        );
      },
    );
  }

  String _getSubmitButtonText() {
    switch (_currentMode) {
      case ReceptionMode.labReception:
        return _animalScope != 'single' && _herdProcessingMode == 'perHead'
            ? 'تسجيل دفعة القطيع (${_effectiveHeadCount * _selectedTestCodes.length} باركود)'
            : 'تسجيل العينة في استقبال المختبر';
      case ReceptionMode.doctorRequest:
        return 'إنشاء طلب تحليل من الطبيب';
      case ReceptionMode.externalProvider:
        return 'تسجيل طلب من مزود خدمة خارجي';
    }
  }

  Map<String, dynamic>? _cloneStructuredData(Map<String, dynamic>? source) {
    if (source == null) return null;
    return Map<String, dynamic>.from(jsonDecode(jsonEncode(source)) as Map);
  }

  void _submitForm(LabProvider labProv, {bool advanceToNext = false}) {
    final formValid = _formKey.currentState?.validate() ?? true;
    final missingBasic = _patientNameCtrl.text.trim().isEmpty ||
        _speciesCtrl.text.trim().isEmpty ||
        _ownerNameCtrl.text.trim().isEmpty;
    if (!formValid || missingBasic) {
      if (missingBasic && _currentStep != 0) {
        setState(() => _currentStep = 0);
      }
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال البيانات المطلوبة أولاً (اسم الحيوان، الفصيلة، واسم المالك)', style: TextStyle(fontFamily: 'TajawalM')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final referral = _clinicNameCtrl.text.trim();
    if ((_currentMode == ReceptionMode.doctorRequest && _doctorNameCtrl.text.trim().isEmpty) ||
        (_currentMode == ReceptionMode.externalProvider && referral.isEmpty)) {
      setState(() => _currentStep = 0);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('أكمل بيانات الطبيب أو الجهة المحيلة قبل تسجيل العينة'),
        backgroundColor: Colors.red,
      ));
      return;
    }
    if (_receivedAt.isBefore(_collectedAt) || _receivedAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('راجع التوقيت، الاستلام بعد السحب ولا يتجاوز الوقت الحالي', style: TextStyle(fontFamily: 'TajawalM')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_selectedTestCodes.isEmpty) {
      if (_currentStep != 1) {
        setState(() => _currentStep = 1);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار تحليل واحد على الأقل', style: TextStyle(fontFamily: 'TajawalM')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_barcodeCtrl.text.trim().isEmpty) {
      _barcodeCtrl.text = _generateSequentialBarcode(labProv);
    }
    final baseBarcode = _barcodeCtrl.text.trim();
    final barcodeKey = baseBarcode.toUpperCase();
    if (labProv.orders.any((order) {
      final existing = order.barcode.trim().toUpperCase();
      return existing == barcodeKey || existing.startsWith('$barcodeKey-');
    })) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('الباركود مستخدم لعينة مسجّلة. اختر باركوداً جديداً.'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    final regionValue = _regionCtrl.text.trim().isEmpty ? 'حفر الباطن' : _regionCtrl.text.trim();
    final heads = _effectiveHeadCount;
    final typedHeads = int.tryParse(normalizeAsciiDigits(_headCountCtrl.text.trim()));
    if (_animalScope != 'single' && (typedHeads == null || typedHeads < 1 || typedHeads > 100000)) {
      setState(() => _currentStep = 0);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل عدد رؤوس صالحاً')));
      return;
    }
    final oneSample = _oneSample;
    if (_herdProcessingMode == 'perHead' && heads > 500) {
      setState(() => _currentStep = 0);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('قسّم تسجيل العينات الفردية إلى دفعات لا تزيد كل منها على 500 عينة'),
        backgroundColor: Colors.red,
      ));
      return;
    }
    if (_measured != null && _measuredFor != _sampleKey) {
      setState(() => _currentStep = 2);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('تغيّرت بيانات العينة. راجع القياس الفعلي قبل التسجيل.'),
      ));
      return;
    }
    final measured = _measured != null ? [_measured!] :
        oneSample ? _buildTemplateResults() : <TestResultParameter>[];
    final structuredData = oneSample ? _buildStructuredDataMap() : null;
    final preview = measured.isEmpty && structuredData == null ? _trainingPreview : null;
    final resultsList = preview == null ? measured : [preview];
    final hasEnteredData = resultsList.isNotEmpty || structuredData != null;
    final intakeDetails = <String, dynamic>{
      'collectedAt': _collectedAt.toIso8601String(),
      'receivedAt': _receivedAt.toIso8601String(),
      'specimen': _selectedSpecimenType.nameAr,
      'priority': _selectedPriority.nameAr,
      'testCodes': _selectedTestCodes.toList(),
      if (_externalRefCtrl.text.trim().isNotEmpty) 'externalReference': _externalRefCtrl.text.trim(),
    };
    final defaultPerHead = _calculateTotalPrice(labProv, _selectedTestCodes);
    final typedTotal = double.tryParse(normalizeAsciiDigits(_totalTestPriceCtrl.text));
    final typedUnit = double.tryParse(normalizeAsciiDigits(_unitTestPriceCtrl.text));
    if ((_hasManualTotalPrice && (typedTotal == null || !typedTotal.isFinite || typedTotal < 0)) ||
        (_hasManualUnitPrice && (typedUnit == null || !typedUnit.isFinite || typedUnit < 0))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('أدخل سعراً صالحاً للتحاليل'),
        backgroundColor: Colors.red,
      ));
      return;
    }
    final totalTestPrice = SafeCast.roundMoney(_hasManualTotalPrice ? typedTotal! :
        (_hasManualUnitPrice ? typedUnit! : defaultPerHead) * heads);
    final individual = _animalScope != 'single' && _herdProcessingMode == 'perHead' && heads > 1;
    final defs = {for (final t in labProv.testDefinitions.where((t) => t.isActive)) t.code: t};
    final rawOwner = _ownerNameCtrl.text.trim();
    final rawPhone = _ownerPhoneCtrl.text.trim();
    final source = _currentMode == ReceptionMode.labReception ? 'استقبال مختبر'
        : (_currentMode == ReceptionMode.doctorRequest ? 'طلب أطباء' : 'مزود خدمة خارجي');
    final credit = _currentMode == ReceptionMode.externalProvider && _externalBillingType == 'آجل على حساب المزود';
    final vetProv = context.read<VeterinaryProvider>();
    final workflow = LabErpWorkflow(lab: labProv, veterinary: vetProv, accounting: context.read<AccountingProvider>());
    String invoiceId = _invoiceIdCtrl.text.trim();
    final existing = vetProv.findInvoiceById(invoiceId);
    final reservation = _activeQueueReservationId == null ? null :
        vetProv.reservationsVisitsList.where((r) => r['id'] == _activeQueueReservationId).firstOrNull;
    try {
      if (_activeQueueReservationId != null && (reservation == null || reservation['status'] == 'ملغي' ||
          (reservation['linkedInvoiceId'] ?? '').toString() != invoiceId)) {
        throw Exception('تغيرت بيانات الحجز. أعد اختيار الطلب من قائمة الانتظار');
      }
      workflow.validateOwner(invoiceId, credit ? referral : rawOwner, credit ? '' : rawPhone);
      if (labProv.orders.any((o) => o.invoiceId == invoiceId && o.awaitingCollection)) {
        throw Exception('يوجد طلب بانتظار السحب على الفاتورة. أكّد استلامه من القائمة أولاً');
      }
      if (_selectedTestCodes.any((code) => !defs.containsKey(code))) {
        throw Exception('راجع التحاليل المختارة، يوجد تحليل غير متاح');
      }
      final plan = LabSamplePlan.build(
        barcode: baseBarcode, individuals: individual ? heads : 1, total: totalTestPrice,
        testPrices: {for (final code in _selectedTestCodes) code: defs[code]!.getPriceForSpecies(_speciesCtrl.text)},
      );
      final animalName = _patientNameCtrl.text.trim();
      final species = _speciesCtrl.text.trim();
      final displayAnimal = VeterinaryProvider.formatAnimalScopeDisplay(
          animalScope: _animalScope, headCount: heads, baseName: animalName, species: species);
      final external = _currentMode == ReceptionMode.externalProvider;
      final notes = [
        if (_provisionalDiagnosisCtrl.text.trim().isNotEmpty) 'تشخيص مبدئي: ${_provisionalDiagnosisCtrl.text.trim()}',
        if (_notesCtrl.text.trim().isNotEmpty) _notesCtrl.text.trim(),
        if (external) 'الجهة المحيلة: $referral • $_externalBillingType',
        if (external && _externalRefCtrl.text.trim().isNotEmpty) 'إرسالية #${_externalRefCtrl.text.trim()}',
      ].join(' — ');
      if (existing == null) {
        workflow.validateIntake(invoiceId, net: totalTestPrice, vat: SafeCast.roundMoney(totalTestPrice * 0.15));
        final reference = invoiceId.isEmpty ? '' : ' (مرجع يدوي: $invoiceId)';
        invoiceId = vetProv.createDirectInvoice(
          clientName: credit ? referral : rawOwner, phone: credit ? '' : rawPhone,
          animalName: animalName, species: species,
          serviceType: 'تحاليل وفحوصات مخبرية ($source)${credit ? " [حساب مزود خدمة خارجي B2B - آجل]" : ""}',
          items: const [], notes: 'فاتورة من $source - باركود $baseBarcode$reference',
          paymentMethod: credit ? 'آجل' : 'كاش', animalScope: _animalScope, headCount: heads,
        );
        if (credit) vetProv.setInvoiceDeferredPayment(invoiceId, deferred: true);
      }
      final matchedDevice = labProv.devices.where((d) => d.id == _assignedDeviceId).firstOrNull;
      final doctor = _doctorNameCtrl.text.trim();
      final orders = <LabSampleOrder>[];
      for (final row in plan) {
        final def = defs[row.code]!;
        final head = row.head.toString().padLeft(heads >= 100 ? 3 : 2, '0');
        final animal = individual ? '$animalName #$head' : displayAnimal;
        final chip = _chipNumberCtrl.text.trim();
        final breed = _breedCtrl.text.trim();
        final pooled = !individual && heads > 1;
        orders.add(LabSampleOrder(
          id: UniqueIdGenerator.next('LAB'),
          barcode: row.barcode, invoiceId: invoiceId, patientName: animal,
          speciesOrType: '$species${breed.isEmpty ? "" : " - $breed"}',
          doctorName: doctor.isNotEmpty ? doctor : (external ? referral : source),
          testCategory: '${def.nameAr} (${row.code})',
          deviceName: (_selectedTestCodes.length == 1 ? matchedDevice?.name : null) ??
              _resolveDeviceLabelForTest(row.code, labProv.devices.where((d)=>labProv.analyzerActive(d.id)).toList()),
          orderDate: DateTime.now(),
          status: hasEnteredData ? SampleStatus.pendingApproval : SampleStatus.pendingDevice,
          simulatedResults: preview != null,
          results: resultsList.map((r) => r.clone()).toList(),
          pathologistNotes: notes.isEmpty ? null : notes,
          testPrice: row.price, reportTemplateType: oneSample ? _reportTemplateType : _templateFor([row.code]),
          structuredData: _cloneStructuredData(structuredData),
          intakeDetails: {...intakeDetails, 'testCodes': [row.code],
            if (_clinicalHistoryCtrl.text.trim().isNotEmpty) 'clinicalHistory': _clinicalHistoryCtrl.text.trim()},
          patientInfo: VetPatientInfo(
            animalName: animal, species: species, breed: breed.isEmpty ? 'غير محدد' : breed,
            age: pooled ? '$heads رأس' : _ageCtrl.text.trim(),
            gender: pooled ? 'مختلط / قطيع' : _genderCtrl.text.trim(), weight: _weightCtrl.text.trim(),
            chipNumber: individual ? (chip.isEmpty ? head : '$chip-$head') : (chip.isEmpty ? null : chip),
            region: regionValue, animalScope: individual ? 'single' : _animalScope, headCount: individual ? 1 : heads,
          ),
        ));
      }
      workflow.registerOrders(orders, owner: rawOwner, phone: rawPhone, source: source,
          clinic: referral.isEmpty ? null : referral, region: regionValue);
      if (reservation != null) {
        final services = {...(reservation['services'] as List? ?? []).map((v) => v.toString())};
        if (!services.any((s) => s.contains('مختبر'))) services.add('خدمة المختبر');
        vetProv.updateReservationCheckIn(reservationId: reservation['id'],
            services: services.toList(), linkedInvoiceId: invoiceId);
      }
    } on Exception catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
      return;
    }

    final currentQueueId = _activeQueueReservationId;
    setState(() {
      _receivedTodaySession++;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          [
            '${_getSuccessMessage()} | فاتورة: $invoiceId ($heads رأس)',
              if (preview != null) 'القراءة تدريبية وتحتاج قياساً فعلياً للاعتماد',
              if (_autoReadResults.isNotEmpty && !hasEnteredData) 'لم تُنقل المحاكاة. أدخل نتيجة كل باركود على حدة',

          ].join(' | '),
          style: const TextStyle(fontFamily: 'TajawalM'),
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        action: widget.onNavigate != null
            ? SnackBarAction(
                label: 'محطة النتائج والاعتماد',
                textColor: Colors.white,
                onPressed: () => widget.onNavigate!(
                  'lab_verification',
                ),
              )
            : null,
      ),
    );

    _clearForm(incrementSequence: advanceToNext);
    if (advanceToNext) {
      final queue = _getQueueItemsForMode(vetProv, labProv);
      final registeredInvoices = labProv.orders.where((o) => !o.isIntakePlaceholder).map((o) => o.invoiceId).toSet();
      final nextWaiting = queue.where((r) {
        final inv = (r['linkedInvoiceId'] ?? '').toString();
        return r['id'] != currentQueueId && (inv.isEmpty || !registeredInvoices.contains(inv));
      }).toList();
      if (nextWaiting.isNotEmpty) {
        _loadClientFromReservation(nextWaiting.first, labProv);
      } else {
        setState(() {
          _barcodeCtrl.text = _generateSequentialBarcode(labProv);
        });
      }
    }
  }

  String _getSuccessMessage() {
    switch (_currentMode) {
      case ReceptionMode.labReception:
        return 'تم تسجيل العينة بنجاح في استقبال المختبر';
      case ReceptionMode.doctorRequest:
        return 'تم إنشاء طلب التحليل من الطبيب بنجاح';
      case ReceptionMode.externalProvider:
        return 'تم تسجيل طلب المزود الخارجي بنجاح';
    }
  }

  double _calculateTotalPrice(LabProvider labProv, List<String> testCodes) {
    double total = 0;
    for (final code in testCodes) {
      final testDef = labProv.testDefinitions.where((t) => t.code == code).firstOrNull;
      total += testDef?.getPriceForSpecies(_speciesCtrl.text) ?? 0.0;
    }
    return total;
  }

  Widget _buildDeviceAutoReadPanel(List<LabDevice> devices, double cardPadding) {
    final demo=kDebugMode && devices.isEmpty;
    if(demo)devices=context.read<LabProvider>().devices.take(1).toList();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: Colors.blue.shade700, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    demo ? 'محاكاة تدريبية • لا توجد أجهزة متصلة' : 'الاستقبال بالباركود من الأجهزة',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              children: [
                if (devices.isEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.router_outlined, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          'لا توجد أجهزة متصلة',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'يرجى ربط جهاز من "بوابة ربط الأجهزة"',
                          style: TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  ...devices.map((dev) => _buildDeviceCard(dev, cardPadding)).toList(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(LabDevice dev, double cardPadding) {
    final isConnected = dev.status == DeviceStatus.connected;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green.shade50 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isConnected ? Colors.green.shade300 : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isConnected ? Colors.green.shade100 : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  dev.type == LabDeviceType.cpc ? Icons.science_rounded : Icons.biotech_rounded,
                  color: isConnected ? Colors.green.shade700 : AppColors.textGray,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dev.name,
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      '${dev.address} • ${dev.protocol.name.toUpperCase()}',
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 11,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isConnected ? Colors.green.shade100 : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isConnected ? 'متصل' : 'غير متصل',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 11,
                    color: isConnected ? Colors.green.shade800 : Colors.red.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (kDebugMode && !context.read<LabProvider>().analyzerActive(dev.id)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _simulateAutoRead(dev),
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: const Text('سحب قراءة للعينة الجديدة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue.shade700,
                      side: BorderSide(color: Colors.blue.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final labProv = Provider.of<LabProvider>(context, listen: false);
                      final ok = labProv.simulateDeviceDataStream(dev.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'تم تمرير قراءة محاكاة للتدريب فقط'
                                : 'لا توجد عينات معلقة للجهاز ${dev.name} أو الجهاز غير متصل حالياً',
                          ),
                          backgroundColor: ok ? Colors.blue.shade700 : Colors.orange.shade800,
                        ),
                      );
                    },
                    icon: const Icon(Icons.send_to_mobile_rounded, size: 16, color: Colors.white),
                    label: const Text('تمرير لعينة منتظرة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _simulateAutoRead(LabDevice dev) {
    final labProv = Provider.of<LabProvider>(context, listen: false);
    if (!kDebugMode || labProv.analyzerActive(dev.id)) return;
    final results = labProv.buildSimulatedResultsForDevice(dev.type);
    setState(() {
      _selectedDeviceForAutoRead = dev;
      _assignedDeviceId = null;
      _autoReadResults = results;
      if (_selectedTestCodes.isEmpty) {
        final devParamCodes = results.map((r) => r.code.toUpperCase()).toSet();
        final supportedParams = dev.supportedParameters.map((p) => p.toUpperCase()).toSet();
        final matchingDefs = labProv.testDefinitions.where((t) =>
            t.supportedDevices.contains(dev.id) ||
            devParamCodes.contains(t.code.toUpperCase()) ||
            supportedParams.contains(t.code.toUpperCase()));
        if (matchingDefs.isNotEmpty) {
          _selectedTestCodes = [matchingDefs.first.code];
        } else if (labProv.testDefinitions.isNotEmpty) {
          _selectedTestCodes = [labProv.testDefinitions.first.code];
        }
        _syncTemplateFromSelectedTests();
        _recomputeLabPricing(labProv);
      }
      if (_barcodeCtrl.text.trim().isEmpty) {
        _barcodeCtrl.text = _generateSequentialBarcode(labProv);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم سحب ${results.length} قراءة محاكاة للتدريب فقط ولن تُحفظ كنتيجة رسمية',
          style: const TextStyle(fontFamily: 'TajawalM'),
        ),
        backgroundColor: Colors.blue.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showDeviceAutoReadDialog({LabDevice? device}) {
    final labProv = Provider.of<LabProvider>(context, listen: false);
    final devices = device != null ? [device] : labProv.devices.where((d) => !labProv.analyzerActive(d.id)).toList();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome_rounded, color: Colors.blue.shade700, size: 24),
                        const SizedBox(width: 10),
                        const Text(
                          'محاكاة تدريبية',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Icons.close, size: 22, color: AppColors.textGray),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'اختر نموذج الجهاز لمعاينة قراءة تدريبية فقط',
                  style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                ),
                const SizedBox(height: 16),
                if (devices.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.amber.shade700),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'لا توجد أجهزة متصلة. يرجى ربط جهاز أولاً.',
                            style: TextStyle(fontFamily: 'TajawalR', color: Colors.amber.shade900),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: devices.map((dev) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          dev.type == LabDeviceType.cpc ? Icons.science_rounded : Icons.biotech_rounded,
                          color: Colors.blue.shade700,
                        ),
                      ),
                      title: Text(dev.name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                      subtitle: Text('${dev.address} • ${dev.protocol.name.toUpperCase()}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                      trailing: ElevatedButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _simulateAutoRead(dev);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Text('قراءة', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 12)),
                      ),
                    )).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentOrdersPanel(LabProvider labProv, double cardPadding) {
    final orders = labProv.orders;
    final recentOrders = orders.take(10).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.history_rounded, color: AppColors.primary, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'أحدث العينات المسجلة',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (recentOrders.isEmpty)
            Padding(
              padding: EdgeInsets.all(cardPadding),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.inbox_rounded, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      'لا توجد عينات مسجلة بعد',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            )
          else
            Material(
              type: MaterialType.transparency,
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentOrders.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
              itemBuilder: (context, index) {
                final order = recentOrders[index];
                Color statusColor;
                String statusText;
                switch (order.status) {
                  case SampleStatus.pendingDevice:
                    statusColor = Colors.orange;
                    statusText = 'بانتظار الجهاز';
                    break;
                  case SampleStatus.pendingApproval:
                    statusColor = Colors.blue;
                    statusText = 'بانتظار الاعتماد';
                    break;
                  case SampleStatus.approved:
                    statusColor = Colors.green;
                    statusText = 'معتمدة';
                    break;
                  case SampleStatus.rejected:
                    statusColor = Colors.red;
                    statusText = 'مرفوضة';
                    break;
                }
                return ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: cardPadding, vertical: 8),
                  leading: CircleAvatar(
                    radius: 20,
                    backgroundColor: statusColor.withValues(alpha: 0.1),
                    child: Text(
                      order.barcode.length >= 3
                          ? order.barcode.substring(0, 3)
                          : order.barcode,
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: statusColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    order.patientName,
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.barcode} • ${order.testCategory}',
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                      ),
                      Text(
                        '${order.speciesOrType} • ${order.doctorName}',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: statusColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                  onTap: () => _showOrderDetails(order),
                );
              },
            ),
            ),
        ],
      ),
    );
  }

  void _showOrderDetails(LabSampleOrder order) {
    final heads = (order.patientInfo?.headCount ?? 1).clamp(1, 100000);
    final netPrice = SafeCast.roundMoney(order.testPrice);
    final linked = context.read<VeterinaryProvider>().findInvoiceById(order.invoiceId);
    final vatPrice = SafeCast.roundMoney(netPrice * SafeCast.toDouble(linked?['taxRate'], 0.15));
    final grossPrice = SafeCast.roundMoney(netPrice + vatPrice);

    final Color statusColor;
    final IconData statusIcon;
    switch (order.status) {
      case SampleStatus.approved:
        statusColor = const Color(0xFF15803D);
        statusIcon = Icons.verified_rounded;
        break;
      case SampleStatus.pendingApproval:
        statusColor = const Color(0xFFD97706);
        statusIcon = Icons.fact_check_rounded;
        break;
      case SampleStatus.rejected:
        statusColor = const Color(0xFFDC2626);
        statusIcon = Icons.report_problem_rounded;
        break;
      default:
        statusColor = const Color(0xFF1D4ED8);
        statusIcon = Icons.memory_rounded;
    }

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 740,
              maxHeight: MediaQuery.of(ctx).size.height * 0.88,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Branded Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                    border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.biotech_rounded, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'تفاصيل العينة المخبرية',
                              style: TextStyle(
                                fontFamily: 'TajawalB',
                                fontSize: 16,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Text(
                                    order.barcode,
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                      fontFamily: 'TajawalB',
                                      fontSize: 11,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                if (order.invoiceId.trim().isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFFBFDBFE)),
                                    ),
                                    child: Text(
                                      'فاتورة #${order.invoiceId}',
                                      style: const TextStyle(
                                        fontFamily: 'TajawalM',
                                        fontSize: 10.5,
                                        color: Color(0xFF1D4ED8),
                                      ),
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(statusIcon, size: 12, color: statusColor),
                                      const SizedBox(width: 4),
                                      Text(
                                        _getStatusText(order.status),
                                        style: TextStyle(
                                          fontFamily: 'TajawalB',
                                          fontSize: 10.5,
                                          color: statusColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close, size: 22, color: AppColors.textGray),
                        tooltip: 'إغلاق',
                      ),
                    ],
                  ),
                ),

                // Scrollable Body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Info Summary Cards (Responsive 2 columns)
                        LayoutBuilder(
                          builder: (_, box) {
                            final isWide = box.maxWidth >= 520;
                            final patientCard = Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.pets_rounded, size: 16, color: AppColors.primary),
                                      SizedBox(width: 6),
                                      Text('بيانات المريض / القطيع', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: AppColors.primary)),
                                    ],
                                  ),
                                  const Divider(height: 14),
                                  _buildDetailRow('الحيوان', order.patientName),
                                  _buildDetailRow('النوع/السلالة', order.speciesOrType),
                                  _buildDetailRow('النطاق', heads > 1 ? 'قطيع ($heads رأس)' : 'حيوان فردي (1 رأس)'),
                                  _buildDetailRow('الطبيب', order.doctorName),
                                ],
                              ),
                            );
                            final testCard = Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.science_rounded, size: 16, color: Color(0xFF1E3A8A)),
                                      SizedBox(width: 6),
                                      Text('بيانات التحليل والجهاز', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: Color(0xFF1E3A8A))),
                                    ],
                                  ),
                                  const Divider(height: 14),
                                  _buildDetailRow('التحليل', order.testCategory),
                                  _buildDetailRow('الجهاز', order.deviceName),
                                  _buildDetailRow('تاريخ الطلب', _formatDate(order.orderDate)),
                                  _buildDetailRow(
                                    'السعر',
                                    '${netPrice.toStringAsFixed(2)} ر.س (شامل الضريبة: ${grossPrice.toStringAsFixed(2)} ر.س)',
                                  ),
                                ],
                              ),
                            );
                            if (isWide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: patientCard),
                                  const SizedBox(width: 12),
                                  Expanded(child: testCard),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                patientCard,
                                const SizedBox(height: 12),
                                testCard,
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 18),

                        // Results Table Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.analytics_outlined, size: 18, color: AppColors.primary),
                                SizedBox(width: 6),
                                Text(
                                  'النتائج المخبرية والمدى الطبيعي',
                                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 13.5, color: AppColors.textDark),
                                ),
                              ],
                            ),
                            if (order.results.isNotEmpty)
                              Text(
                                '${order.results.length} معامل',
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textGray),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (order.results.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.amber.shade300),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.hourglass_empty_rounded, size: 18, color: Color(0xFFB45309)),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'لم تُسجّل قراءات لهذه العينة بعد — العينة بانتظار القراءة من الجهاز أو الإدخال اليدوي.',
                                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF92400E)),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Table(
                              columnWidths: const {
                                0: FlexColumnWidth(3.2),
                                1: FlexColumnWidth(2.0),
                                2: FlexColumnWidth(1.8),
                                3: FlexColumnWidth(1.4),
                              },
                              border: TableBorder.symmetric(
                                inside: BorderSide(color: Colors.grey.shade200),
                              ),
                              children: [
                                const TableRow(
                                  decoration: BoxDecoration(color: Color(0xFFF1F5F9)),
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                      child: Text('الفحص / المعامل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF334155))),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                      child: Text('القيمة', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF334155))),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                      child: Text('المدى الطبيعي', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF334155))),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                      child: Text('التقييم', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF334155))),
                                    ),
                                  ],
                                ),
                                ...order.results.map((r) {
                                  final bool hasRef = !r.isQualitative && (r.minRef > 0 || r.maxRef > 0);
                                  final bool isHigh = hasRef && r.value > r.maxRef;
                                  final bool isLow = hasRef && r.value < r.minRef;
                                  final bool isAbnQual = r.isQualitative && r.isAbnormalQualitative;

                                  final String flagText;
                                  final Color flagColor;
                                  final Color flagBg;
                                  if (isHigh) {
                                    flagText = 'مرتفع ↑';
                                    flagColor = const Color(0xFFDC2626);
                                    flagBg = const Color(0xFFFEF2F2);
                                  } else if (isLow) {
                                    flagText = 'منخفض ↓';
                                    flagColor = const Color(0xFFD97706);
                                    flagBg = const Color(0xFFFFFBEB);
                                  } else if (isAbnQual) {
                                    flagText = 'غير طبيعي';
                                    flagColor = const Color(0xFFDC2626);
                                    flagBg = const Color(0xFFFEF2F2);
                                  } else {
                                    flagText = 'طبيعي';
                                    flagColor = const Color(0xFF15803D);
                                    flagBg = const Color(0xFFF0FDF4);
                                  }

                                  return TableRow(
                                    decoration: BoxDecoration(
                                      color: (isHigh || isLow || isAbnQual) ? flagBg.withValues(alpha: 0.45) : Colors.white,
                                    ),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                        child: Text(
                                          '${r.nameAr} (${r.code})',
                                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                                        child: Text(
                                          r.isQualitative ? (r.textResult ?? '-') : '${r.value} ${r.unit}',
                                          textDirection: r.isQualitative ? TextDirection.rtl : TextDirection.ltr,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: 'TajawalB',
                                            fontSize: 11.5,
                                            color: (isHigh || isLow || isAbnQual) ? flagColor : AppColors.textDark,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                                        child: Text(
                                          hasRef ? '${r.minRef} - ${r.maxRef}' : '-',
                                          textDirection: TextDirection.ltr,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                                        child: Center(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: flagBg,
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: flagColor.withValues(alpha: 0.35)),
                                            ),
                                            child: Text(
                                              flagText,
                                              style: TextStyle(fontFamily: 'TajawalB', fontSize: 10, color: flagColor),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),

                        // Pathologist Notes & Approval Card
                        if ((order.pathologistNotes ?? '').trim().isNotEmpty || (order.approvedBy ?? '').trim().isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.medical_information_outlined, size: 16, color: AppColors.primary),
                                    SizedBox(width: 6),
                                    Text(
                                      'ملاحظات الطبيب الباثولوجي والاعتماد:',
                                      style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: AppColors.textDark),
                                    ),
                                  ],
                                ),
                                if ((order.pathologistNotes ?? '').trim().isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    order.pathologistNotes!,
                                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark, height: 1.5),
                                  ),
                                ],
                                if ((order.approvedBy ?? '').trim().isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'معتمد بواسطة: ${order.approvedBy}${order.approvedAt != null ? " (${_formatDate(order.approvedAt!)})" : ""}',
                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Color(0xFF15803D)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Footer Actions
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                    border: Border(top: BorderSide(color: Colors.grey.shade200)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (widget.onNavigate != null)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            final target = order.status == SampleStatus.approved
                                ? 'lab_results'
                                : (order.status == SampleStatus.pendingApproval ? 'lab_verification' : 'lab_devices');
                            widget.onNavigate!(target);
                          },
                          icon: Icon(
                            order.status == SampleStatus.approved
                                ? Icons.description_outlined
                                : (order.status == SampleStatus.pendingApproval ? Icons.fact_check_outlined : Icons.memory_rounded),
                            size: 16,
                          ),
                          label: Text(
                            order.status == SampleStatus.approved
                                ? 'فتح التقرير والنتائج'
                                : (order.status == SampleStatus.pendingApproval ? 'فتح محطة الاعتماد' : 'فتح بوابة الأجهزة'),
                            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getStatusText(SampleStatus status) {
    switch (status) {
      case SampleStatus.pendingDevice:
        return 'بانتظار الجهاز';
      case SampleStatus.pendingApproval:
        return 'بانتظار الاعتماد';
      case SampleStatus.approved:
        return 'معتمدة';
      case SampleStatus.rejected:
        return 'مرفوضة';
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      labelStyle: const TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray),
      floatingLabelStyle: const TextStyle(fontFamily: 'TajawalM', color: AppColors.primary),
    );
  }
}

/// أوضاع الاستقبال
enum ReceptionMode {
  labReception,
  doctorRequest,
  externalProvider,
}

/// Custom TextField widget for ERP forms
class ErpTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final TextDirection? textDirection;

  const ErpTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    final bool preferLtr = textDirection != null
        ? textDirection == TextDirection.ltr
        : (keyboardType == TextInputType.phone ||
            keyboardType == TextInputType.number ||
            keyboardType == const TextInputType.numberWithOptions(decimal: true) ||
            prefixIcon == Icons.qr_code_scanner_rounded ||
            prefixIcon == Icons.receipt_long_rounded ||
            prefixIcon == Icons.nfc_rounded);
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      onChanged: onChanged,
      textDirection: textDirection ?? (preferLtr ? TextDirection.ltr : TextDirection.rtl),
      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppColors.primary, size: 20)
            : null,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        labelStyle: const TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray),
        floatingLabelStyle: const TextStyle(fontFamily: 'TajawalM', color: AppColors.primary),
        filled: true,
        fillColor: enabled ? Colors.white : Colors.grey.shade100,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.red.shade300),
        ),
      ),
    );
  }
}

/// Custom DateField widget for ERP forms
class ErpDateField extends StatelessWidget {
  final String label;
  final DateTime initialDate;
  final ValueChanged<DateTime> onChanged;
  final IconData? prefixIcon;
  final bool pickTime;

  const ErpDateField({
    super.key,
    required this.label,
    required this.initialDate,
    required this.onChanged,
    this.prefixIcon,
    this.pickTime = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(primary: AppColors.primary),
            ),
            child: child!,
          ),
        );
        if (picked == null || !context.mounted) return;
        if (pickTime) {
          final pickedTime = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(initialDate),
          );
          if (!context.mounted) return;
          final t = pickedTime ?? TimeOfDay.fromDateTime(initialDate);
          onChanged(DateTime(picked.year, picked.month, picked.day, t.hour, t.minute));
        } else {
          onChanged(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            if (prefixIcon != null) ...[
              Icon(prefixIcon, color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              pickTime
                  ? '${initialDate.day.toString().padLeft(2, '0')}/${initialDate.month.toString().padLeft(2, '0')}/${initialDate.year} ${initialDate.hour.toString().padLeft(2, '0')}:${initialDate.minute.toString().padLeft(2, '0')}'
                  : '${initialDate.day.toString().padLeft(2, '0')}/${initialDate.month.toString().padLeft(2, '0')}/${initialDate.year}',
              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark),
            ),
            const SizedBox(width: 6),
            Icon(Icons.calendar_today_rounded, color: AppColors.textGray, size: 16),
          ],
        ),
      ),
    );
  }
}
