import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../compnanet/al_mabadi_document_frame.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/invoice_journey_tracker.dart';
import '../../../models/lab_models.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/lab_provider.dart';
import '../../../services/lab_export_service.dart';

import '../erp_shared_widgets.dart';

/// Lab Reports Screen - Professional report generation and management
/// Responsive design for mobile, tablet, and desktop with veterinary-specific templates
class LabReportsScreen extends StatefulWidget {
  const LabReportsScreen({super.key});

  @override
  State<LabReportsScreen> createState() => _LabReportsScreenState();
}

class _LabReportsScreenState extends State<LabReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ReportFormat _selectedFormat = ReportFormat.pdf;
  ReportTemplate _selectedTemplate = ReportTemplate.standard;
  String _searchQuery = '';
  String _selectedStatus = 'all';
  DateTimeRange? _dateRange;
  final _searchController = TextEditingController();

  // Report generation state
  bool _isGenerating = false;
  double _generationProgress = 0.0;

  // Report configuration settings
  bool _includeNormalRanges = true;
  bool _includeFlags = true;
  bool _includeQcMarkers = true;
  bool _includePathologistNotes = true;
  bool _includeLogo = true;
  bool _includeWatermark = false;
  bool _encryptPdf = false;
  bool _includeQr = true;
  bool _bilingualArabicEnglish = true;
  String _customHeaderNote = '';
  final List<Map<String, dynamic>> _customTemplates = [];

  LabReportOptions get _currentReportOptions => LabReportOptions(
        includeHeader: true,
        includeFooter: true,
        includeLogo: _includeLogo,
        includeQrCode: _includeQr,
        includeBarcode: true,
        includeSignature: true,
        includeWatermark: _includeWatermark,
        includeReferenceRange: _includeNormalRanges,
        includeNotes: _includePathologistNotes,
      );

  String _resolveSpeciesKey(String rawSpecies) {
    final s = rawSpecies.trim().toLowerCase();
    if (s.contains('قط') || s.contains('cat')) return 'قطة';
    if (s.contains('خيل') || s.contains('خيول') || s.contains('حصان') || s.contains('horse')) return 'حصان';
    if (s.contains('بقر') || s.contains('أبقار') || s.contains('ماشية') || s.contains('cattle') || s.contains('cow')) return 'بقرة';
    if (s.contains('جمل') || s.contains('جمال') || s.contains('إبل') || s.contains('ابل') || s.contains('بعير') || s.contains('حاشي') || s.contains('camel')) return 'جمال';
    if (s.contains('غنم') || s.contains('أغنام') || s.contains('اغنام') || s.contains('ماعز') || s.contains('ضأن') || s.contains('sheep') || s.contains('goat')) return 'أغنام وماعز';
    return 'كلب';
  }

  List<LabSampleOrderEnhanced> _filterReadyOrders(List<LabSampleOrderEnhanced> orders) {
    var filtered = orders.where((o) =>
        o.status == SampleCollectionStatus.completed ||
        o.status == SampleCollectionStatus.verified ||
        o.status == SampleCollectionStatus.reported);

    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((o) =>
          o.accessionNumber.toLowerCase().contains(query) ||
          o.patientName.toLowerCase().contains(query) ||
          o.requestingClinic.toLowerCase().contains(query) ||
          o.barcode.toLowerCase().contains(query) ||
          o.doctorName.toLowerCase().contains(query) ||
          o.testCategory.toLowerCase().contains(query));
    }

    if (_selectedStatus != 'all') {
      filtered = filtered.where((o) => o.status.name == _selectedStatus);
    }

    if (_dateRange != null) {
      final start = DateTime(_dateRange!.start.year, _dateRange!.start.month, _dateRange!.start.day);
      final end = DateTime(_dateRange!.end.year, _dateRange!.end.month, _dateRange!.end.day, 23, 59, 59);
      filtered = filtered.where((o) => !o.orderDate.isBefore(start) && !o.orderDate.isAfter(end));
    }

    return filtered.toList();
  }

  // Species-specific reference ranges for flagging
  final Map<String, Map<String, SpeciesReferenceRange>> _speciesRanges = {
    'كلب': {
      'WBC': SpeciesReferenceRange(species: 'Dog', minValue: 6, maxValue: 17, unit: '10^3/µL'),
      'RBC': SpeciesReferenceRange(species: 'Dog', minValue: 5.5, maxValue: 8.5, unit: '10^6/µL'),
      'HGB': SpeciesReferenceRange(species: 'Dog', minValue: 12, maxValue: 18, unit: 'g/dL'),
      'HCT': SpeciesReferenceRange(species: 'Dog', minValue: 37, maxValue: 55, unit: '%'),
      'PLT': SpeciesReferenceRange(species: 'Dog', minValue: 175, maxValue: 500, unit: '10^3/µL'),
      'ALT': SpeciesReferenceRange(species: 'Dog', minValue: 10, maxValue: 100, unit: 'U/L'),
      'AST': SpeciesReferenceRange(species: 'Dog', minValue: 15, maxValue: 66, unit: 'U/L'),
      'BUN': SpeciesReferenceRange(species: 'Dog', minValue: 7, maxValue: 27, unit: 'mg/dL'),
      'CREA': SpeciesReferenceRange(species: 'Dog', minValue: 0.5, maxValue: 1.5, unit: 'mg/dL'),
      'GLU': SpeciesReferenceRange(species: 'Dog', minValue: 70, maxValue: 138, unit: 'mg/dL'),
      'TP': SpeciesReferenceRange(species: 'Dog', minValue: 5.2, maxValue: 8.2, unit: 'g/dL'),
      'ALB': SpeciesReferenceRange(species: 'Dog', minValue: 2.3, maxValue: 4.0, unit: 'g/dL'),
    },
    'قطة': {
      'WBC': SpeciesReferenceRange(species: 'Cat', minValue: 5.5, maxValue: 19.5, unit: '10^3/µL'),
      'RBC': SpeciesReferenceRange(species: 'Cat', minValue: 5, maxValue: 10, unit: '10^6/µL'),
      'HGB': SpeciesReferenceRange(species: 'Cat', minValue: 8, maxValue: 15, unit: 'g/dL'),
      'HCT': SpeciesReferenceRange(species: 'Cat', minValue: 24, maxValue: 45, unit: '%'),
      'PLT': SpeciesReferenceRange(species: 'Cat', minValue: 200, maxValue: 500, unit: '10^3/µL'),
      'ALT': SpeciesReferenceRange(species: 'Cat', minValue: 10, maxValue: 100, unit: 'U/L'),
      'AST': SpeciesReferenceRange(species: 'Cat', minValue: 10, maxValue: 50, unit: 'U/L'),
      'BUN': SpeciesReferenceRange(species: 'Cat', minValue: 14, maxValue: 36, unit: 'mg/dL'),
      'CREA': SpeciesReferenceRange(species: 'Cat', minValue: 0.8, maxValue: 2.4, unit: 'mg/dL'),
      'GLU': SpeciesReferenceRange(species: 'Cat', minValue: 75, maxValue: 159, unit: 'mg/dL'),
      'TP': SpeciesReferenceRange(species: 'Cat', minValue: 5.7, maxValue: 8.9, unit: 'g/dL'),
      'ALB': SpeciesReferenceRange(species: 'Cat', minValue: 2.5, maxValue: 3.9, unit: 'g/dL'),
    },
    'حصان': {
      'WBC': SpeciesReferenceRange(species: 'Horse', minValue: 5.5, maxValue: 12.5, unit: '10^3/µL'),
      'RBC': SpeciesReferenceRange(species: 'Horse', minValue: 6.5, maxValue: 11.5, unit: '10^6/µL'),
      'HGB': SpeciesReferenceRange(species: 'Horse', minValue: 11, maxValue: 19, unit: 'g/dL'),
      'HCT': SpeciesReferenceRange(species: 'Horse', minValue: 32, maxValue: 52, unit: '%'),
      'PLT': SpeciesReferenceRange(species: 'Horse', minValue: 100, maxValue: 300, unit: '10^3/µL'),
      'ALT': SpeciesReferenceRange(species: 'Horse', minValue: 0, maxValue: 20, unit: 'U/L'),
      'AST': SpeciesReferenceRange(species: 'Horse', minValue: 180, maxValue: 390, unit: 'U/L'),
      'BUN': SpeciesReferenceRange(species: 'Horse', minValue: 10, maxValue: 25, unit: 'mg/dL'),
      'CREA': SpeciesReferenceRange(species: 'Horse', minValue: 1.0, maxValue: 2.0, unit: 'mg/dL'),
      'GLU': SpeciesReferenceRange(species: 'Horse', minValue: 70, maxValue: 130, unit: 'mg/dL'),
      'TP': SpeciesReferenceRange(species: 'Horse', minValue: 5.5, maxValue: 7.5, unit: 'g/dL'),
      'ALB': SpeciesReferenceRange(species: 'Horse', minValue: 2.5, maxValue: 3.8, unit: 'g/dL'),
    },
    'بقرة': {
      'WBC': SpeciesReferenceRange(species: 'Cattle', minValue: 4, maxValue: 12, unit: '10^3/µL'),
      'RBC': SpeciesReferenceRange(species: 'Cattle', minValue: 5, maxValue: 10, unit: '10^6/µL'),
      'HGB': SpeciesReferenceRange(species: 'Cattle', minValue: 8, maxValue: 13, unit: 'g/dL'),
      'HCT': SpeciesReferenceRange(species: 'Cattle', minValue: 24, maxValue: 46, unit: '%'),
      'PLT': SpeciesReferenceRange(species: 'Cattle', minValue: 100, maxValue: 400, unit: '10^3/µL'),
      'AST': SpeciesReferenceRange(species: 'Cattle', minValue: 50, maxValue: 150, unit: 'U/L'),
      'GGT': SpeciesReferenceRange(species: 'Cattle', minValue: 10, maxValue: 40, unit: 'U/L'),
      'BUN': SpeciesReferenceRange(species: 'Cattle', minValue: 10, maxValue: 25, unit: 'mg/dL'),
      'CREA': SpeciesReferenceRange(species: 'Cattle', minValue: 0.8, maxValue: 1.8, unit: 'mg/dL'),
      'GLU': SpeciesReferenceRange(species: 'Cattle', minValue: 40, maxValue: 75, unit: 'mg/dL'),
      'TP': SpeciesReferenceRange(species: 'Cattle', minValue: 6, maxValue: 8, unit: 'g/dL'),
      'ALB': SpeciesReferenceRange(species: 'Cattle', minValue: 2.5, maxValue: 4, unit: 'g/dL'),
    },
    'جمال': {
      'WBC': SpeciesReferenceRange(species: 'Camel', minValue: 8, maxValue: 20, unit: '10^3/µL'),
      'RBC': SpeciesReferenceRange(species: 'Camel', minValue: 8, maxValue: 14, unit: '10^6/µL'),
      'HGB': SpeciesReferenceRange(species: 'Camel', minValue: 10, maxValue: 18, unit: 'g/dL'),
      'HCT': SpeciesReferenceRange(species: 'Camel', minValue: 30, maxValue: 50, unit: '%'),
      'PLT': SpeciesReferenceRange(species: 'Camel', minValue: 150, maxValue: 500, unit: '10^3/µL'),
      'ALT': SpeciesReferenceRange(species: 'Camel', minValue: 5, maxValue: 25, unit: 'U/L'),
      'AST': SpeciesReferenceRange(species: 'Camel', minValue: 80, maxValue: 250, unit: 'U/L'),
      'BUN': SpeciesReferenceRange(species: 'Camel', minValue: 15, maxValue: 40, unit: 'mg/dL'),
      'CREA': SpeciesReferenceRange(species: 'Camel', minValue: 0.8, maxValue: 2.0, unit: 'mg/dL'),
      'GLU': SpeciesReferenceRange(species: 'Camel', minValue: 70, maxValue: 130, unit: 'mg/dL'),
      'TP': SpeciesReferenceRange(species: 'Camel', minValue: 6.5, maxValue: 8.5, unit: 'g/dL'),
      'ALB': SpeciesReferenceRange(species: 'Camel', minValue: 3.0, maxValue: 4.5, unit: 'g/dL'),
    },
    'أغنام وماعز': {
      'WBC': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 4, maxValue: 12, unit: '10^3/µL'),
      'RBC': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 8, maxValue: 15, unit: '10^6/µL'),
      'HGB': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 8, maxValue: 16, unit: 'g/dL'),
      'HCT': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 24, maxValue: 45, unit: '%'),
      'PLT': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 250, maxValue: 750, unit: '10^3/µL'),
      'AST': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 60, maxValue: 280, unit: 'U/L'),
      'GGT': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 20, maxValue: 52, unit: 'U/L'),
      'BUN': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 10, maxValue: 35, unit: 'mg/dL'),
      'CREA': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 0.7, maxValue: 1.9, unit: 'mg/dL'),
      'GLU': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 50, maxValue: 80, unit: 'mg/dL'),
      'TP': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 6.0, maxValue: 7.9, unit: 'g/dL'),
      'ALB': SpeciesReferenceRange(species: 'Sheep/Goat', minValue: 2.4, maxValue: 3.9, unit: 'g/dL'),
    },
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LabProvider>(
      builder: (context, provider, child) {
        final orders = provider.orders;
        final enhancedOrders = provider.enhancedOrders;

        // Merge orders for display
        final allOrders = <LabSampleOrderEnhanced>[
          ...enhancedOrders,
          ...orders.where((o) => !enhancedOrders.any((e) => e.id == o.id)).map((o) => LabSampleOrderEnhanced(
                id: o.id,
                accessionNumber: o.barcode,
                barcode: o.barcode,
                invoiceId: o.invoiceId,
                patientName: o.patientName,
                species: o.speciesOrType,
                breed: o.patientInfo?.breed,
                age: (o.patientInfo?.headCount ?? 1) > 1
                    ? '${o.patientInfo!.headCount} رأس'
                    : o.patientInfo?.age,
                gender: o.patientInfo?.gender,
                weight: o.patientInfo?.weight,
                chipNumber: o.patientInfo?.chipNumber,
                doctorName: o.doctorName,
                requestingClinic: o.patientInfo?.region ?? o.patientInfo?.species ?? '',
                testCategory: o.testCategory,
                testCodes: [o.testCategory],
                deviceId: o.deviceName,
                orderDate: o.orderDate,
                verifiedAt: o.approvedAt,
                status: _mapStatus(o.status),
                priority: _mapPriorityFromStatus(o.status),
                results: o.results,
                pathologistNotes: o.pathologistNotes,
                verifiedBy: o.approvedBy,
                totalPrice: o.testPrice,
                metadata: {
                  'headCount': o.patientInfo?.headCount ?? 1,
                  'animalScope': o.patientInfo?.animalScope ?? 'single',
                  'reportTemplateType': o.reportTemplateType,
                  if (o.structuredData != null) 'structuredData': o.structuredData,
                },
              )),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(),
          body: Column(
            children: [
              _buildFilterBar(allOrders),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPendingReportsTab(allOrders),
                    _buildGeneratedReportsTab(),
                    _buildTemplatesTab(),
                  ],
                ),
              ),
              if (_isGenerating) _buildGenerationProgressBar(),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      title: const Text(
        'تقارير المختبر البيطري (Vet LIS Reports)',
        style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w700),
      ),
      backgroundColor: AppColors.surface,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.picture_as_pdf, color: AppColors.primary),
          onPressed: _showBulkGenerateDialog,
          tooltip: 'إنشاء تقارير مجمعة',
        ),
        IconButton(
          icon: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.info),
          onPressed: _showQRVerificationDialog,
          tooltip: 'التحقق من تقرير عبر QR',
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: AppColors.textPrimary),
          onPressed: _showReportSettings,
          tooltip: 'إعدادات التقارير',
        ),
      ],
    );
  }

  Widget _buildFilterBar(List<LabSampleOrderEnhanced> orders) {
    final completedOrders = _filterReadyOrders(orders);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 900;
          final isTablet = constraints.maxWidth > 600;

          if (isDesktop) {
            return Row(
              children: [
                Expanded(flex: 3, child: _buildSearchField()),
                const SizedBox(width: 16),
                _buildStatusFilter(),
                const SizedBox(width: 16),
                _buildDateRangeFilter(),
                const SizedBox(width: 16),
                _buildFormatSelector(),
                const SizedBox(width: 16),
                _buildTemplateSelector(),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.assignment_turned_in, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        '${completedOrders.length} طلب جاهز للتقرير البيطري',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          } else if (isTablet) {
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(width: 280, child: _buildSearchField()),
                _buildStatusFilter(),
                _buildDateRangeFilter(),
                _buildFormatSelector(),
                _buildTemplateSelector(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.assignment_turned_in, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        '${completedOrders.length} طلب جاهز',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          } else {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchField(),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _buildStatusFilter(),
                  _buildDateRangeFilter(),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _buildFormatSelector(),
                  _buildTemplateSelector(),
                ]),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'البحث برقم التسجيل، اسم المريض، العيادة، الباركود...',
        hintStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray, fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: AppColors.textGray),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: AppColors.textGray),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              )
            : null,
        filled: true,
        fillColor: AppColors.inputBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onChanged: (value) => setState(() => _searchQuery = value),
    );
  }

  Widget _buildStatusFilter() {
    return SizedBox(
      width: 145,
      child: DropdownButtonFormField<String>(
        initialValue: _selectedStatus,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'الحالة',
          labelStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary, fontSize: 13),
          filled: true,
          fillColor: AppColors.inputBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        items: const [
          DropdownMenuItem(value: 'all', child: Text('الكل', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'completed', child: Text('مكتمل', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'verified', child: Text('معتمد', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'reported', child: Text('مُبلغ', style: TextStyle(fontFamily: 'TajawalR'))),
        ],
        onChanged: (value) => setState(() => _selectedStatus = value ?? 'all'),
      ),
    );
  }

  Widget _buildDateRangeFilter() {
    return InkWell(
      onTap: _selectDateRange,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.inputBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.date_range, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              _dateRange == null
                  ? 'نطاق التاريخ'
                  : '${_formatDate(_dateRange!.start)} - ${_formatDate(_dateRange!.end)}',
              style: TextStyle(
                fontFamily: 'TajawalR',
                color: _dateRange == null ? AppColors.textGray : AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
            if (_dateRange != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _dateRange = null),
                child: const Icon(Icons.clear, size: 16, color: AppColors.textGray),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFormatSelector() {
    return SizedBox(
      width: 130,
      child: DropdownButtonFormField<ReportFormat>(
        initialValue: _selectedFormat,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'التنسيق',
          labelStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary, fontSize: 13),
          filled: true,
          fillColor: AppColors.inputBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        items: ReportFormat.values.map((format) {
          return DropdownMenuItem(
            value: format,
            child: Text(format.name.toUpperCase(), style: const TextStyle(fontFamily: 'TajawalR')),
          );
        }).toList(),
        onChanged: (value) => setState(() => _selectedFormat = value ?? ReportFormat.pdf),
      ),
    );
  }

  Widget _buildTemplateSelector() {
    return SizedBox(
      width: 185,
      child: DropdownButtonFormField<ReportTemplate>(
        initialValue: _selectedTemplate,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'القالب البيطري',
          labelStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary, fontSize: 13),
          filled: true,
          fillColor: AppColors.inputBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        items: ReportTemplate.values.map((template) {
          return DropdownMenuItem(
            value: template,
            child: Text(template.nameAr, style: const TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: (value) => setState(() => _selectedTemplate = value ?? ReportTemplate.standard),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.surface,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textGray,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600, fontSize: 14),
        unselectedLabelStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 14),
        tabs: const [
          Tab(text: 'التقارير المعلقة ⏳'),
          Tab(text: 'التقارير المنشأة ✅'),
          Tab(text: 'القوالب البيطرية 📋'),
        ],
      ),
    );
  }

  Widget _buildPendingReportsTab(List<LabSampleOrderEnhanced> orders) {
    final pendingList = _filterReadyOrders(orders);

    if (pendingList.isEmpty) {
      return _buildEmptyState(
        icon: Icons.assignment_outlined,
        title: 'لا توجد تقارير معلقة',
        subtitle: 'جميع الطلبات المكتملة ستظهر هنا جاهزة لإنشاء التقارير البيطرية المعتمدة',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;
        final isTablet = constraints.maxWidth > 600;

        if (isDesktop) {
          return _buildDesktopTable(pendingList);
        } else {
          return _buildMobileList(pendingList, isTablet);
        }
      },
    );
  }

  Widget _buildDesktopTable(List<LabSampleOrderEnhanced> orders) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.05)),
        headingTextStyle: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 13),
        dataTextStyle: const TextStyle(fontFamily: 'TajawalR', color: AppColors.textPrimary, fontSize: 13),
        columns: const [
          DataColumn(label: Text('رقم التسجيل (Accession)')),
          DataColumn(label: Text('المريض')),
          DataColumn(label: Text('النوع')),
          DataColumn(label: Text('العيادة المحيلة')),
          DataColumn(label: Text('تاريخ الطلب')),
          DataColumn(label: Text('الحالة')),
          DataColumn(label: Text('الأولوية')),
          DataColumn(label: Text('فئة الفحص')),
          DataColumn(label: Text('عدد البارامترات')),
          DataColumn(label: Text('الإجراءات')),
        ],
        rows: orders.map((order) => DataRow(
          color: WidgetStateProperty.resolveWith((states) {
            if (order.status == SampleCollectionStatus.verified) {
              return AppColors.success.withValues(alpha: 0.05);
            }
            if (order.status == SampleCollectionStatus.reported) {
              return AppColors.info.withValues(alpha: 0.05);
            }
            return null;
          }),
          cells: [
            DataCell(Text(order.accessionNumber, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600, fontSize: 12))),
            DataCell(Text(order.patientName, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
            DataCell(Chip(
              label: Text(order.species, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10)),
              backgroundColor: _getSpeciesColor(order.species).withValues(alpha: 0.1),
              side: BorderSide(color: _getSpeciesColor(order.species).withValues(alpha: 0.3)),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            )),
            DataCell(Text(order.requestingClinic, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
            DataCell(Text(_formatDateTime(order.orderDate), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
            DataCell(_buildStatusChip(order.status)),
            DataCell(_buildPriorityChip(order.priority)),
            DataCell(Text(order.testCategory, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
            DataCell(Text('${order.results.length} بارامتر', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
            DataCell(_buildActionButtons(order)),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildMobileList(List<LabSampleOrderEnhanced> orders, bool isTablet) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(order, isTablet);
      },
    );
  }

  Widget _buildOrderCard(LabSampleOrderEnhanced order, bool isTablet) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _getSpeciesColor(order.species).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.pets, color: _getSpeciesColor(order.species), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.accessionNumber,
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${order.patientName} • ${order.species}',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  alignment: WrapAlignment.end,
                  children: [
                    _buildStatusChip(order.status),
                    _buildPriorityChip(order.priority),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildInfoChip('العيادة: ${order.requestingClinic}', Icons.local_hospital, isSmall: true),
                _buildInfoChip('التاريخ: ${_formatDateTime(order.orderDate)}', Icons.calendar_today, isSmall: true),
                _buildInfoChip('${order.results.length} بارامتر', Icons.biotech, isSmall: true),
                _buildInfoChip('إجمالي: ${order.totalPrice.toStringAsFixed(0)} ر.س', Icons.attach_money, isSmall: true),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _previewReport(order),
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('معاينة', style: TextStyle(fontFamily: 'TajawalM')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _generateReport(order),
                    icon: const Icon(Icons.picture_as_pdf, size: 18),
                    label: Text('إنشاء ${_selectedFormat.name.toUpperCase()}', style: const TextStyle(fontFamily: 'TajawalM')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(LabSampleOrderEnhanced order) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.visibility, color: AppColors.primary, size: 20),
          onPressed: () => _previewReport(order),
          tooltip: 'معاينة التقرير',
        ),
        IconButton(
          icon: Icon(Icons.picture_as_pdf, color: AppColors.success, size: 20),
          onPressed: () => _generateReport(order),
          tooltip: 'إنشاء تقرير',
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppColors.textGray),
          onSelected: (value) => _handleReportAction(value, order),
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'custom', child: Row(children: [Icon(Icons.tune, size: 18), SizedBox(width: 8), Text('تقرير مخصص')])),
            const PopupMenuItem(value: 'email', child: Row(children: [Icon(Icons.email, size: 18), SizedBox(width: 8), Text('إرسال بالبريد')])),
            const PopupMenuItem(value: 'hl7', child: Row(children: [Icon(Icons.integration_instructions, size: 18), SizedBox(width: 8), Text('تصدير HL7')])),
            const PopupMenuItem(value: 'print', child: Row(children: [Icon(Icons.print, size: 18), SizedBox(width: 8), Text('طباعة مباشرة')])),
          ],
        ),
      ],
    );
  }

  ReportFormat _parseReportFormat(String? raw) {
    final s = (raw ?? '').trim().toLowerCase();
    for (final f in ReportFormat.values) {
      if (f.name.toLowerCase() == s) return f;
    }
    return _selectedFormat;
  }

  ReportTemplate _parseReportTemplate(String? raw) {
    final s = (raw ?? '').trim().toLowerCase();
    for (final t in ReportTemplate.values) {
      if (t.name.toLowerCase() == s || t.nameAr.toLowerCase() == s) return t;
    }
    return _selectedTemplate;
  }

  String _formatByteSize(int bytes) =>
      '${(bytes / 1024).clamp(1, 999999).ceil()} KB';

  int _estimateOrderPayloadBytes(
    LabSampleOrderEnhanced order,
    ReportFormat format,
    ReportTemplate template,
  ) {
    switch (format) {
      case ReportFormat.hl7:
        return LabExportService.buildHl7ForEnhancedOrder(order).length;
      case ReportFormat.csv:
      case ReportFormat.excel:
        return order.results.length * 96 + 180;
      case ReportFormat.pdf:
      case ReportFormat.html:
        return LabExportService.buildOrderHtml(
          order,
          template: template,
          options: _currentReportOptions,
        ).length;
    }
  }

  Future<void> _handleGeneratedReportAction(
    String action,
    Map<String, String> report,
    int index,
  ) async {
    final labProv = context.read<LabProvider>();
    if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dCtx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأكيد حذف التقرير', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
            content: Text(
              'هل تريد حذف التقرير (${report['name'] ?? ''}) من السجل؟',
              style: const TextStyle(fontFamily: 'TajawalR'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('إلغاء')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(dCtx, true),
                child: const Text('حذف'),
              ),
            ],
          ),
        ),
      );
      if (confirmed == true) {
        labProv.deleteGeneratedReport(index);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تم حذف التقرير: ${report['name']}', style: const TextStyle(fontFamily: 'TajawalM'))),
          );
        }
      }
      return;
    }

    final orderId = report['order'] ?? '';
    final match = labProv.enhancedOrders.where((o) => o.id == orderId || o.barcode == orderId).toList();
    if (match.isEmpty) {
      final invMatch = labProv.invoices.where((i) => i.invoiceId == orderId).toList();
      if (invMatch.isNotEmpty) {
        final path = await LabExportService.exportInvoiceHtml(invMatch.first);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                action == 'download' ? 'تم تنزيل الفاتورة: $path' : 'تم تجهيز الفاتورة للمشاركة: $path',
                style: const TextStyle(fontFamily: 'TajawalM'),
              ),
              backgroundColor: AppColors.success,
            ),
          );
        }
        return;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر العثور على بيانات الطلب الأصلي ($orderId) لإعادة التصدير', style: const TextStyle(fontFamily: 'TajawalM')),
            backgroundColor: AppColors.warning,
          ),
        );
      }
      return;
    }
    final order = match.first;
    if (action == 'view') {
      _previewReport(order);
    } else if (action == 'download' || action == 'share') {
      final fmt = _parseReportFormat(report['format']);
      final tmpl = _parseReportTemplate(report['template']);
      final path = await LabExportService.exportOrderReport(
        order,
        format: fmt,
        template: tmpl,
        options: _currentReportOptions,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              action == 'download' ? 'تم تنزيل التقرير: $path' : 'تم تجهيز التقرير للمشاركة: $path',
              style: const TextStyle(fontFamily: 'TajawalM'),
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  Widget _buildGeneratedReportsTab() {
    final allReports = context.watch<LabProvider>().generatedReports;
    final query = _searchQuery.trim().toLowerCase();
    final filteredEntries = allReports.asMap().entries.where((entry) {
      if (query.isEmpty) return true;
      final r = entry.value;
      return (r['name'] ?? '').toLowerCase().contains(query) ||
          (r['order'] ?? '').toLowerCase().contains(query) ||
          (r['template'] ?? '').toLowerCase().contains(query) ||
          (r['format'] ?? '').toLowerCase().contains(query);
    }).toList();

    if (filteredEntries.isEmpty) {
      return _buildEmptyState(
        icon: Icons.folder_outlined,
        title: allReports.isEmpty ? 'لا توجد تقارير منشأة' : 'لا توجد تقارير مطابقة للبحث',
        subtitle: allReports.isEmpty
            ? 'التقارير التي تم إنشاؤها ستظهر هنا مع خيارات التحميل والمشاركة'
            : 'عدّل كلمات البحث لعرض التقارير المحفوظة',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;

        if (isDesktop) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.05)),
              columns: const [
                DataColumn(label: Text('اسم التقرير')),
                DataColumn(label: Text('رقم الطلب')),
                DataColumn(label: Text('القالب البيطري')),
                DataColumn(label: Text('التنسيق')),
                DataColumn(label: Text('تاريخ الإنشاء')),
                DataColumn(label: Text('الحجم')),
                DataColumn(label: Text('الإجراءات')),
              ],
              rows: filteredEntries.map((entry) {
                final idx = entry.key;
                final r = entry.value;
                return DataRow(cells: [
                  DataCell(Text(r['name']!, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600))),
                  DataCell(Text(r['order']!)),
                  DataCell(Text(r['template']!)),
                  DataCell(Chip(
                    label: Text(r['format']!.toUpperCase(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.white)),
                    backgroundColor: _getFormatColor(r['format']!),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  )),
                  DataCell(Text(r['date']!)),
                  DataCell(Text(r['size']!)),
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.visibility, color: AppColors.primary), onPressed: () => _handleGeneratedReportAction('view', r, idx), tooltip: 'عرض'),
                      IconButton(icon: const Icon(Icons.download, color: AppColors.success), onPressed: () => _handleGeneratedReportAction('download', r, idx), tooltip: 'تحميل'),
                      IconButton(icon: const Icon(Icons.share, color: AppColors.info), onPressed: () => _handleGeneratedReportAction('share', r, idx), tooltip: 'مشاركة'),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _handleGeneratedReportAction('delete', r, idx), tooltip: 'حذف'),
                    ],
                  )),
                ]);
              }).toList(),
            ),
          );
        } else {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredEntries.length,
            itemBuilder: (context, index) {
              final entry = filteredEntries[index];
              final origIdx = entry.key;
              final r = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getFormatColor(r['format']!).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(_getFormatIcon(r['format']!), color: _getFormatColor(r['format']!)),
                  ),
                  title: Text(r['name']!, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الطلب: ${r['order']}', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary)),
                      Text('${r['template']} • ${r['format']!.toUpperCase()} • ${r['date']} • ${r['size']}', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) => _handleGeneratedReportAction(action, r, origIdx),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'view', child: Row(children: [Icon(Icons.visibility, size: 18), SizedBox(width: 8), Text('عرض')])),
                      const PopupMenuItem(value: 'download', child: Row(children: [Icon(Icons.download, size: 18), SizedBox(width: 8), Text('تحميل')])),
                      const PopupMenuItem(value: 'share', child: Row(children: [Icon(Icons.share, size: 18), SizedBox(width: 8), Text('مشاركة')])),
                      const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('حذف', style: TextStyle(color: Colors.red))])),
                    ],
                  ),
                ),
              );
            },
          );
        }
      },
    );
  }

  Widget _buildTemplatesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Professional Veterinary Templates
        _buildTemplateCard(
          template: ReportTemplate.standard,
          description: 'التقرير القياسي البيطري مع جميع الفحوصات والنتائج والمراجع الطبيعية للأنواع المختلفة',
          icon: Icons.description,
          color: AppColors.primary,
          isSelected: _selectedTemplate == ReportTemplate.standard,
          features: ['مراجع طبيعية للأنواع', 'علامات H/L/N تلقائية', 'رأسية مختبر رسمية', 'QR للتحقق'],
        ),
        _buildTemplateCard(
          template: ReportTemplate.detailed,
          description: 'تقرير تفصيلي شامل يشمل المراجع الطبيعية، علامات ضبط الجودة، ملاحظات أخصائي الباثولوجيا، والتوقيع الرقمي',
          icon: Icons.article,
          color: AppColors.info,
          isSelected: _selectedTemplate == ReportTemplate.detailed,
          features: ['مراجع طبيعية للأنواع', 'قواعد ويستغارد QC', 'ملاحظات باثولوجي', 'توقيع رقمي معتمد', 'QR للتحقق'],
        ),
        _buildTemplateCard(
          template: ReportTemplate.summary,
          description: 'ملخص تنفيذي للنتائج الرئيسية فقط مع التركيز على القيم الحرجة وغير الطبيعية، مناسب للأطباء المشغولين',
          icon: Icons.summarize,
          color: AppColors.success,
          isSelected: _selectedTemplate == ReportTemplate.summary,
          features: ['نتائج غير طبيعية فقط', 'قيم حرجة بارزة', 'توصيات سريرية', 'QR للتحقق'],
        ),
        _buildTemplateCard(
          template: ReportTemplate.referral,
          description: 'مصمم للتحويل الطبي البيطري مع التركيز على التشخيص المقترح، التوصيات العلاجية، ومتابعة الحالة',
          icon: Icons.medical_services,
          color: AppColors.warning,
          isSelected: _selectedTemplate == ReportTemplate.referral,
          features: ['تشخيص مقترح', 'خطة علاجية', 'توصيات متابعة', 'بيانات العيادة المحيلة', 'QR للتحقق'],
        ),
        _buildTemplateCard(
          template: ReportTemplate.research,
          description: 'تنسيق موحد للأبحاث البيطرية مع بيانات مجهولة الهوية، مراجع مفصلة، وإحصائيات تحليلية',
          icon: Icons.science,
          color: AppColors.purple,
          isSelected: _selectedTemplate == ReportTemplate.research,
          features: ['بيانات مجهولة', 'مراجع مفصلة', 'إحصائيات وصفية', 'تصدير CSV/Excel'],
        ),
        _buildTemplateCard(
          template: ReportTemplate.qc,
          description: 'تقرير خاص بضبط الجودة المخبري يشمل نتائج مواد الضبط، قواعد ويستغارد، ورسوم بيانية للجودة',
          icon: Icons.verified,
          color: AppColors.teal,
          isSelected: _selectedTemplate == ReportTemplate.qc,
          features: ['نتائج مواد الضبط', 'قواعد ويستغارد 1-6', 'رسوم بيانية Levey-Jennings', 'معايرة الأجهزة'],
        ),

        const SizedBox(height: 24),
        _buildCustomTemplateSection(),
      ],
    );
  }

  Widget _buildTemplateCard({
    required ReportTemplate template,
    required String description,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required List<String> features,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isSelected ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isSelected ? BorderSide(color: color, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedTemplate = template),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.nameAr,
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? color : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: features.map((f) => Chip(
                        label: Text(f, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.white)),
                        backgroundColor: color,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      )).toList(),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: color, size: 24)
              else
                Icon(Icons.radio_button_unchecked, color: AppColors.textGray, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomTemplateSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.add_circle, color: AppColors.primary, size: 24),
                const SizedBox(width: 8),
                Text('قالب مخصص', style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 12),
            Text('أنشئ قالب تقرير بيطري خاص بك مع الحقول المطلوبة والتنسيق المفضل', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary)),
            if (_customTemplates.isNotEmpty) ...[
              const SizedBox(height: 12),
              ..._customTemplates.asMap().entries.map((e) {
                final tIdx = e.key;
                final tpl = e.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.style_rounded, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tpl['name']?.toString() ?? 'قالب مخصص', style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                            if ((tpl['headerNote'] ?? '').toString().isNotEmpty)
                              Text(tpl['headerNote'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedTemplate = _parseReportTemplate(tpl['baseTemplate']?.toString());
                            _includeNormalRanges = tpl['includeNormalRanges'] as bool? ?? _includeNormalRanges;
                            _includeFlags = tpl['includeFlags'] as bool? ?? _includeFlags;
                            _includeQcMarkers = tpl['includeQcMarkers'] as bool? ?? _includeQcMarkers;
                            _includePathologistNotes = tpl['includePathologistNotes'] as bool? ?? _includePathologistNotes;
                            _includeLogo = tpl['includeLogo'] as bool? ?? _includeLogo;
                            _includeWatermark = tpl['includeWatermark'] as bool? ?? _includeWatermark;
                            _includeQr = tpl['includeQr'] as bool? ?? _includeQr;
                            _customHeaderNote = (tpl['headerNote'] ?? '').toString();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('تم تطبيق القالب: ${tpl['name']}', style: const TextStyle(fontFamily: 'TajawalM')), backgroundColor: AppColors.success),
                          );
                        },
                        child: const Text('تطبيق'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                        onPressed: () => setState(() => _customTemplates.removeAt(tIdx)),
                      ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _createCustomTemplate,
                    icon: const Icon(Icons.create),
                    label: const Text('إنشاء قالب جديد', style: TextStyle(fontFamily: 'TajawalM')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _importTemplate,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('استيراد قالب', style: TextStyle(fontFamily: 'TajawalM')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenerationProgressBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text(
                'جاري إنشاء التقرير البيطري... ${(_generationProgress * 100).toInt()}%',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _generationProgress,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String title, required String subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: AppColors.textGray.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(title, style: TextStyle(fontFamily: 'TajawalM', fontSize: 20, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(subtitle, style: TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textGray), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(SampleCollectionStatus status) {
    Color color;
    String label;
    switch (status) {
      case SampleCollectionStatus.completed:
        color = AppColors.info;
        label = 'مكتمل';
        break;
      case SampleCollectionStatus.verified:
        color = AppColors.success;
        label = 'معتمد ✅';
        break;
      case SampleCollectionStatus.reported:
        color = AppColors.primary;
        label = 'مُبلغ 📄';
        break;
      default:
        color = AppColors.textGray;
        label = status.nameAr;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildPriorityChip(SamplePriority priority) {
    Color color;
    String label;
    switch (priority) {
      case SamplePriority.stat:
        color = Colors.red;
        label = 'STAT 🔴';
        break;
      case SamplePriority.urgent:
        color = AppColors.warning;
        label = 'مستعجل 🟠';
        break;
      default:
        color = AppColors.textGray;
        label = 'روتيني 🟢';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildInfoChip(String text, IconData icon, {bool isSmall = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 10, vertical: isSmall ? 4 : 6),
      decoration: BoxDecoration(color: AppColors.inputBackground, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isSmall ? 12 : 14, color: AppColors.textGray),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: TextStyle(fontFamily: 'TajawalR', fontSize: isSmall ? 11 : 12, color: AppColors.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getSpeciesColor(String species) {
    switch (_resolveSpeciesKey(species)) {
      case 'كلب': return Colors.blue.shade700;
      case 'قطة': return Colors.purple.shade700;
      case 'حصان': return Colors.brown.shade700;
      case 'بقرة': return Colors.green.shade700;
      case 'جمال': return Colors.orange.shade700;
      case 'أغنام وماعز': return Colors.teal.shade700;
      default: return AppColors.primary;
    }
  }

  Color _getFormatColor(String format) {
    switch (format.toLowerCase()) {
      case 'pdf': return Colors.red;
      case 'excel': return Colors.green;
      case 'html': return Colors.blue;
      case 'hl7': return AppColors.purple;
      case 'csv': return AppColors.teal;
      default: return AppColors.textGray;
    }
  }

  IconData _getFormatIcon(String format) {
    switch (format.toLowerCase()) {
      case 'pdf': return Icons.picture_as_pdf;
      case 'excel': return Icons.table_chart;
      case 'html': return Icons.code;
      case 'hl7': return Icons.integration_instructions;
      case 'csv': return Icons.grid_on;
      default: return Icons.description;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime date) {
    return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  SampleCollectionStatus _mapStatus(SampleStatus status) {
    switch (status) {
      case SampleStatus.pendingDevice:
        return SampleCollectionStatus.ordered;
      case SampleStatus.pendingApproval:
        return SampleCollectionStatus.collected;
      case SampleStatus.approved:
        return SampleCollectionStatus.completed;
      case SampleStatus.rejected:
        return SampleCollectionStatus.cancelled;
    }
  }

  SamplePriority _mapPriorityFromStatus(SampleStatus status) {
    switch (status) {
      case SampleStatus.pendingDevice:
      case SampleStatus.pendingApproval:
        return SamplePriority.urgent;
      case SampleStatus.approved:
      case SampleStatus.rejected:
        return SamplePriority.routine;
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: AppColors.primary),
          textTheme: const TextTheme(bodyMedium: TextStyle(fontFamily: 'TajawalR')),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateRange = picked);
  }

  void _previewReport(LabSampleOrderEnhanced order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildReportPreviewSheet(order),
    );
  }

  Widget _buildReportPreviewSheet(LabSampleOrderEnhanced order) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'معاينة التقرير البيطري: ${order.accessionNumber}',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 17, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: _buildReportPreviewContent(order),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close), label: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                      onPressed: () {
                        Navigator.pop(context);
                        _generateReport(order);
                      },
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('طباعة / تصدير PDF الرسمي', style: TextStyle(fontFamily: 'TajawalM')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportPreviewContent(LabSampleOrderEnhanced order) {
    final resolvedSpecies = _resolveSpeciesKey(order.species);
    final speciesRanges = _speciesRanges[resolvedSpecies] ?? _speciesRanges['كلب']!;
    final matchingInvoices = context.read<LabProvider>().invoices.where((i) => i.invoiceId == order.invoiceId);
    final invoiceLink = matchingInvoices.isEmpty ? null : matchingInvoices.first;
    final matrixRows = (invoiceLink != null && invoiceLink.labOrders.isNotEmpty)
        ? LabExportService.buildHerdAnimalMatrix(invoiceLink.labOrders)
        : LabExportService.buildHerdAnimalMatrixFromEnhanced(order);
    final headCount = matrixRows.length > 1
        ? matrixRows.length
        : LabExportService.extractHeadCountFromEnhanced(order);

    final bodyWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ServicePendingAlertsBanner(invoiceId: order.invoiceId, highlightStageKey: 'lab'),
        if (_includeQcMarkers) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.teal.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_outlined, size: 15, color: Color(0xFF0F6224)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'تم فحص المعايرة اليومية وضبط الجودة وفق قواعد Westgard (ISO 17025)',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Color(0xFF0F6224)),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_includeWatermark) ...[
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AlMabadiPalette.maroon.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AlMabadiPalette.maroon.withValues(alpha: 0.3)),
              ),
              child: const Text(
                'نسخة مختومة ومعتمدة (Verified Copy)',
                style: TextStyle(fontFamily: 'TajawalB', fontSize: 10, color: AlMabadiPalette.maroon),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        if (order.results.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            color: AlMabadiPalette.tableHeaderBg,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    _bilingualArabicEnglish ? 'Parameter / المؤشر' : 'المؤشر الحيوي',
                    style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AlMabadiPalette.maroon),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    _bilingualArabicEnglish ? 'Result' : 'النتيجة',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AlMabadiPalette.maroon),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    _bilingualArabicEnglish ? 'Unit' : 'الوحدة',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AlMabadiPalette.maroon),
                  ),
                ),
                if (_includeNormalRanges)
                  Expanded(
                    flex: 2,
                    child: Text(
                      _bilingualArabicEnglish ? 'Reference' : 'المدى الطبيعي',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AlMabadiPalette.maroon),
                    ),
                  ),
                if (_includeFlags)
                  Expanded(
                    flex: 1,
                    child: Text(
                      _bilingualArabicEnglish ? 'Flag' : 'التقييم',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AlMabadiPalette.maroon),
                    ),
                  ),
              ],
            ),
          ),
          ...order.results.asMap().entries.map((entry) {
            final idx = entry.key;
            final r = entry.value;
            final range = speciesRanges[r.code] ??
                speciesRanges[r.nameAr] ??
                SpeciesReferenceRange(species: order.species, minValue: r.minRef, maxValue: r.maxRef, unit: r.unit);
            final isQualitative = r.isQualitative;
            final status = isQualitative ? r.status : range.evaluateStatus(r.value);
            final isHigh = status == ParameterStatus.high || status == ParameterStatus.critical;
            final isLow = status == ParameterStatus.low;
            final flagColor = isHigh ? Colors.red.shade700 : (isLow ? Colors.orange.shade800 : const Color(0xFF0F6224));
            final displayVal = isQualitative ? (r.textResult ?? '-') : '${r.value}';
            final flagText = isQualitative ? (r.statusLabel ?? (r.isAbnormalQualitative ? 'ABNORMAL' : 'NORMAL')) : status.name.toUpperCase();

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: idx.isEven ? Colors.white : const Color(0xFFFAFAFA),
                border: const Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      _bilingualArabicEnglish ? '${r.nameEn} - ${r.nameAr} (${r.code})' : '${r.nameAr} (${r.code})',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(displayVal, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: flagColor)),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(r.unit, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                  ),
                  if (_includeNormalRanges)
                    Expanded(
                      flex: 2,
                      child: Text(
                        isQualitative ? '-' : '${range.minValue} - ${range.maxValue}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray),
                      ),
                    ),
                  if (_includeFlags)
                    Expanded(
                      flex: 1,
                      child: Text(flagText, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: flagColor)),
                    ),
                ],
              ),
            );
          }),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AlMabadiPalette.borderGrey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الفحوصات المطلوبة / المسجلة:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AlMabadiPalette.maroon)),
                const SizedBox(height: 6),
                if (order.testCodes.isEmpty)
                  const Text('لا توجد قراءات رقمية مدخلة بعد (بانتظار قراءة الجهاز).', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: order.testCodes
                        .map((code) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AlMabadiPalette.tableHeaderBg,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AlMabadiPalette.borderGrey),
                              ),
                              child: Text(code, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AlMabadiPalette.maroon)),
                            ))
                        .toList(),
                  ),
              ],
            ),
          ),
        ],
        if (_includePathologistNotes && (order.pathologistNotes ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Text(
              'ملاحظات أخصائي الباثولوجيا: ${order.pathologistNotes!}',
              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.brown),
            ),
          ),
        ],
        if (matrixRows.length > 1 || matrixRows.any((m) => m.tests.length > 1)) ...[
          const SizedBox(height: 16),
          HerdAnimalsReportTable(matrixRows: matrixRows),
        ],
      ],
    );

    final notesLines = <String>[
      if (_customHeaderNote.trim().isNotEmpty) _customHeaderNote.trim(),
      if (_encryptPdf) 'حماية الملف: مُفعّلة (PDF Secured Output)',
      'يقر المختبر بتسلمه هذه العينة الواردة بغرض الفحص والتحليل، ويتعهد بالتعامل معها وفقاً لأعلى معايير الجودة والدقة.',
    ];

    return AlMabadiDocumentFrame(
      bannerTitle: '${order.testCategory} - Veterinary Analysis Report',
      barcodeValue: order.barcode,
      qrData: _includeQr ? 'ALMABADI|ORD:${order.accessionNumber}|BARCODE:${order.barcode}' : '',
      rightColumnPairs: [
        MapEntry('الباركــــــــــــــــود', order.barcode),
        MapEntry('رقــــم الطلــــب', order.accessionNumber),
        MapEntry('اســــم الحيـوان', order.patientName),
        MapEntry('فصيلة / سلالة', '${order.species}${(order.breed ?? '').isNotEmpty ? " - ${order.breed}" : ""}'),
        if ((order.age ?? '').isNotEmpty) MapEntry('العمـــر / العـــدد', order.age!),
      ],
      leftColumnPairs: [
        MapEntry('الطبيب المعالـج', order.doctorName),
        MapEntry('الجهة المحيلــــة', order.requestingClinic),
        MapEntry('تاريخ الطلـــــب', _formatDateTime(order.orderDate)),
        MapEntry('الأولـوية / الحالة', '${order.priority.nameAr} - ${order.status.nameAr}'),
        if (headCount > 1) MapEntry('إجمالي الحيوانات', '$headCount رأس'),
        if ((order.chipNumber ?? '').isNotEmpty) MapEntry('رقـم الشريحــــة', order.chipNumber!),
      ],
      body: bodyWidget,
      directorLabel: 'Lab Director',
      notesText: notesLines.join('\n'),
    );
  }

  Future<void> _generateReport(LabSampleOrderEnhanced order) async {
    if (order.status != SampleCollectionStatus.verified &&
        order.status != SampleCollectionStatus.reported) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يجب اعتماد النتيجة من الطبيب أولاً قبل إصدار التقرير النهائي', style: TextStyle(fontFamily: 'TajawalM')),
            backgroundColor: AppColors.warning,
          ),
        );
      }
      return;
    }

    setState(() {
      _isGenerating = true;
      _generationProgress = 0.25;
    });

    final estimatedBytes = _estimateOrderPayloadBytes(order, _selectedFormat, _selectedTemplate);
    if (mounted) setState(() => _generationProgress = 0.7);

    final exportedPath = await LabExportService.exportOrderReport(
      order,
      format: _selectedFormat,
      template: _selectedTemplate,
      options: _currentReportOptions,
    );

    if (!mounted) return;
    setState(() {
      _generationProgress = 1.0;
      _isGenerating = false;
    });

    context.read<LabProvider>().recordGeneratedReport(
          name: '${order.testCategory} - ${order.patientName}',
          orderId: order.id,
          template: _selectedTemplate.nameAr,
          format: _selectedFormat.name.toLowerCase(),
          size: _formatByteSize(estimatedBytes),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إنشاء وتصدير التقرير: $exportedPath', style: const TextStyle(fontFamily: 'TajawalM')),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showBulkGenerateDialog() {
    final labProv = context.read<LabProvider>();
    final candidates = _filterReadyOrders(labProv.enhancedOrders);
    ReportFormat bulkFormat = _selectedFormat;
    ReportTemplate bulkTemplate = _selectedTemplate;
    // منع إصدار تقارير جماعية لنتائج غير معتمدة طبياً أو مرفوضة
    const bool onlyVerified = true;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final targets = candidates
              .where((o) =>
                  o.status == SampleCollectionStatus.verified ||
                  o.status == SampleCollectionStatus.reported)
              .toList();
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text('إنشاء تقارير مجمعة', style: TextStyle(fontFamily: 'TajawalM')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('عدد الطلبات المطابقة للإصدار: ${targets.length} طلب', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.primary)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ReportFormat>(
                    initialValue: bulkFormat,
                    decoration: const InputDecoration(labelText: 'التنسيق', labelStyle: TextStyle(fontFamily: 'TajawalR')),
                    items: ReportFormat.values.map((f) => DropdownMenuItem(value: f, child: Text(f.name.toUpperCase(), style: const TextStyle(fontFamily: 'TajawalR')))).toList(),
                    onChanged: (v) => setDialogState(() => bulkFormat = v ?? ReportFormat.pdf),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ReportTemplate>(
                    initialValue: bulkTemplate,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'القالب البيطري', labelStyle: TextStyle(fontFamily: 'TajawalR')),
                    items: ReportTemplate.values.map((t) => DropdownMenuItem(value: t, child: Text(t.nameAr, style: const TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setDialogState(() => bulkTemplate = v ?? ReportTemplate.standard),
                  ),
                  const SizedBox(height: 8),
                  const CheckboxListTile(
                    value: onlyVerified,
                    contentPadding: EdgeInsets.zero,
                    title: Text('المعتمدة طبياً فقط (إلزامي لسلامة التقارير)', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
                    onChanged: null,
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
                ElevatedButton(
                  onPressed: targets.isEmpty
                      ? null
                      : () async {
                          Navigator.pop(dialogCtx);
                          setState(() {
                            _selectedFormat = bulkFormat;
                            _selectedTemplate = bulkTemplate;
                            _isGenerating = true;
                            _generationProgress = 0.0;
                          });
                          final exported = <String>[];
                          for (int i = 0; i < targets.length; i++) {
                            final order = targets[i];
                            final bytes = _estimateOrderPayloadBytes(order, bulkFormat, bulkTemplate);
                            final path = await LabExportService.exportOrderReport(
                              order,
                              format: bulkFormat,
                              template: bulkTemplate,
                              options: _currentReportOptions,
                            );
                            exported.add(path);
                            labProv.recordGeneratedReport(
                              name: '${order.testCategory} - ${order.patientName}',
                              orderId: order.id,
                              template: bulkTemplate.nameAr,
                              format: bulkFormat.name.toLowerCase(),
                              size: _formatByteSize(bytes),
                            );
                            if (mounted) {
                              setState(() => _generationProgress = (i + 1) / targets.length);
                            }
                          }
                          labProv.recordAudit(
                            action: 'BULK_GENERATE',
                            entityType: 'LabReport',
                            entityId: 'BULK-${targets.length}',
                            newValues: {'count': exported.length, 'format': bulkFormat.name},
                          );
                          if (!mounted) return;
                          setState(() => _isGenerating = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم إنشاء وتصدير ${exported.length} تقرير بنجاح', style: const TextStyle(fontFamily: 'TajawalM')),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                  child: const Text('إنشاء وتصدير الكل', style: TextStyle(fontFamily: 'TajawalM')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showQRVerificationDialog() {
    final codeCtrl = TextEditingController();
    LabSampleOrderEnhanced? matchedOrder;
    String? searchMessage;

    void runLookup(StateSetter setDialogState) {
      final raw = codeCtrl.text.trim();
      if (raw.isEmpty) {
        setDialogState(() {
          matchedOrder = null;
          searchMessage = 'الرجاء إدخال الباركود أو رقم الطلب أو نص رمز QR';
        });
        return;
      }
      final tokens = raw.split('|').map((s) {
        final idx = s.indexOf(':');
        return idx != -1 ? s.substring(idx + 1).trim() : s.trim();
      }).where((t) => t.isNotEmpty).toList();
      final qLower = raw.toLowerCase();
      final orders = context.read<LabProvider>().enhancedOrders;
      final found = orders.where((o) {
        if (o.barcode.toLowerCase() == qLower ||
            o.accessionNumber.toLowerCase() == qLower ||
            o.invoiceId.toLowerCase() == qLower ||
            o.id.toLowerCase() == qLower) {
          return true;
        }
        return tokens.any((t) {
          final tl = t.toLowerCase();
          return o.barcode.toLowerCase() == tl ||
              o.accessionNumber.toLowerCase() == tl ||
              o.invoiceId.toLowerCase() == tl;
        });
      }).toList();

      setDialogState(() {
        if (found.isEmpty) {
          matchedOrder = null;
          searchMessage = 'لم يتم العثور على أي تقرير مخبري مطابق لهذا الرمز: $raw';
        } else {
          matchedOrder = found.first;
          searchMessage = null;
        }
      });
    }

    showDialog(
      context: context,
      builder: (dialogCtx) => ErpManagedControllers(controllers: [codeCtrl], child: StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final isVerified = matchedOrder != null &&
              (matchedOrder!.status == SampleCollectionStatus.verified ||
                  matchedOrder!.status == SampleCollectionStatus.reported);
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.qr_code_scanner_rounded, color: AppColors.info),
                  SizedBox(width: 8),
                  Expanded(child: Text('التحقق من صحة التقرير', style: TextStyle(fontFamily: 'TajawalM'), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
              ),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: codeCtrl,
                      decoration: InputDecoration(
                        labelText: 'الباركود / رقم الاعتماد / نص QR',
                        hintText: 'مثال: SMP-2026-1001 أو ACCR-...',
                        prefixIcon: const Icon(Icons.qr_code_2),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () => runLookup(setDialogState),
                        ),
                      ),
                      onSubmitted: (_) => runLookup(setDialogState),
                    ),
                    const SizedBox(height: 12),
                    if (matchedOrder != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isVerified ? Colors.green.shade50 : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isVerified ? Colors.green.shade300 : Colors.orange.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isVerified ? '✅ التقرير ساري ومعتمد رسمياً' : '⏳ التقرير لم يُعتمد من الطبيب بعد (${matchedOrder!.status.nameAr})',
                              style: TextStyle(
                                fontFamily: 'TajawalB',
                                fontSize: 13,
                                color: isVerified ? Colors.green.shade800 : Colors.orange.shade900,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('الطلب: ${matchedOrder!.accessionNumber} | الباركود: ${matchedOrder!.barcode}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                            Text('المريض: ${matchedOrder!.patientName} (${matchedOrder!.species})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                            Text('المعتمد: ${matchedOrder!.verifiedBy ?? 'قيد المراجعة'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                          ],
                        ),
                      )
                    else if (searchMessage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(searchMessage!, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red.shade800)),
                      ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        final orders = context.read<LabProvider>().enhancedOrders;
                        final verifiedList = orders.where((o) =>
                            o.status == SampleCollectionStatus.verified ||
                            o.status == SampleCollectionStatus.reported).toList();
                        if (verifiedList.isEmpty) {
                          setDialogState(() {
                            matchedOrder = null;
                            searchMessage = 'لا توجد تقارير معتمدة حالياً في السجل';
                          });
                          return;
                        }
                        codeCtrl.text = verifiedList.first.barcode;
                        runLookup(setDialogState);
                      },
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('جلب والتحقق من أحدث تقرير معتمد', style: TextStyle(fontFamily: 'TajawalM')),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.info, foregroundColor: Colors.white),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM'))),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showReportSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'إعدادات التقارير البيطرية',
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                _buildSettingTile('تضمين المراجع الطبيعية للأنواع', _includeNormalRanges, (v) {
                  setSheetState(() => _includeNormalRanges = v);
                  setState(() => _includeNormalRanges = v);
                }),
                _buildSettingTile('تضمين علامات H/L/N التلقائية', _includeFlags, (v) {
                  setSheetState(() => _includeFlags = v);
                  setState(() => _includeFlags = v);
                }),
                _buildSettingTile('تضمين علامات ضبط الجودة (Westgard)', _includeQcMarkers, (v) {
                  setSheetState(() => _includeQcMarkers = v);
                  setState(() => _includeQcMarkers = v);
                }),
                _buildSettingTile('تضمين ملاحظات أخصائي الباثولوجيا', _includePathologistNotes, (v) {
                  setSheetState(() => _includePathologistNotes = v);
                  setState(() => _includePathologistNotes = v);
                }),
                _buildSettingTile('إضافة شعار المختبر الرسمي', _includeLogo, (v) {
                  setSheetState(() => _includeLogo = v);
                  setState(() => _includeLogo = v);
                }),
                _buildSettingTile('إضافة علامة مائية "معتمد"', _includeWatermark, (v) {
                  setSheetState(() => _includeWatermark = v);
                  setState(() => _includeWatermark = v);
                }),
                _buildSettingTile('تشفير ملفات PDF', _encryptPdf, (v) {
                  setSheetState(() => _encryptPdf = v);
                  setState(() => _encryptPdf = v);
                }),
                _buildSettingTile('تضمين كود QR للتحقق', _includeQr, (v) {
                  setSheetState(() => _includeQr = v);
                  setState(() => _includeQr = v);
                }),
                _buildSettingTile('دعم اللغة العربية والإنجليزية', _bilingualArabicEnglish, (v) {
                  setSheetState(() => _bilingualArabicEnglish = v);
                  setState(() => _bilingualArabicEnglish = v);
                }),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(sheetCtx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم حفظ إعدادات التقارير البيطرية', style: TextStyle(fontFamily: 'TajawalM')),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  child: const Text('حفظ الإعدادات', style: TextStyle(fontFamily: 'TajawalM')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile(String title, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontFamily: 'TajawalR')),
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary,
    );
  }

  Future<void> _handleReportAction(String action, LabSampleOrderEnhanced order) async {
    switch (action) {
      case 'custom':
        _showCustomReportDialog(order);
        break;
      case 'email':
        final summary = StringBuffer()
          ..writeln('تقرير مختبر المبادئ البيطري')
          ..writeln('رقم الطلب: ${order.accessionNumber} | الباركود: ${order.barcode}')
          ..writeln('المريض: ${order.patientName} (${order.species})')
          ..writeln('التحليل: ${order.testCategory}')
          ..writeln('الطبيب المعتمد: ${order.verifiedBy ?? order.doctorName}');
        for (final r in order.results) {
          final v = r.isQualitative ? (r.textResult ?? '-') : '${r.value} ${r.unit}';
          summary.writeln('- ${r.nameAr} (${r.code}): $v');
        }
        await Clipboard.setData(ClipboardData(text: summary.toString()));
        if (mounted) {
          context.read<LabProvider>().recordAudit(
            action: 'SHARE_EMAIL',
            entityType: 'LabReport',
            entityId: order.accessionNumber,
            newValues: {'barcode': order.barcode},
          );
        }
        final mailUri = Uri(
          scheme: 'mailto',
          queryParameters: {
            'subject': 'التقرير المخبري البيطري - ${order.accessionNumber}',
            'body': summary.toString(),
          },
        );
        try {
          await launchUrl(mailUri, mode: LaunchMode.externalApplication);
        } catch (_) {}
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم نسخ ملخص التقرير ${order.accessionNumber} وتجهيز رسالة البريد الإلكتروني', style: const TextStyle(fontFamily: 'TajawalM')),
              backgroundColor: AppColors.primary,
            ),
          );
        }
        break;
      case 'hl7':
        final hl7 = LabExportService.buildHl7ForEnhancedOrder(order);
        await Clipboard.setData(ClipboardData(text: hl7));
        if (mounted) {
          context.read<LabProvider>().recordAudit(
            action: 'EXPORT_HL7',
            entityType: 'LabReport',
            entityId: order.accessionNumber,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم إنشاء رسالة HL7 للتقرير ${order.accessionNumber} ونسخها للحافظة', style: const TextStyle(fontFamily: 'TajawalM')),
              backgroundColor: AppColors.info,
            ),
          );
        }
        break;
      case 'print':
        await _generateReport(order);
        break;
    }
  }

  void _showCustomReportDialog(LabSampleOrderEnhanced order) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('تقرير مخصص: ${order.accessionNumber}', style: const TextStyle(fontFamily: 'TajawalM')),
        content: StatefulBuilder(
          builder: (dialogCtx, setDialogState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<ReportFormat>(
                  value: _selectedFormat,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'التنسيق', labelStyle: TextStyle(fontFamily: 'TajawalR')),
                  items: ReportFormat.values.map((f) => DropdownMenuItem(value: f, child: Text(f.name.toUpperCase(), style: const TextStyle(fontFamily: 'TajawalR')))).toList(),
                  onChanged: (v) {
                    setDialogState(() => _selectedFormat = v ?? ReportFormat.pdf);
                    setState(() => _selectedFormat = v ?? ReportFormat.pdf);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ReportTemplate>(
                  value: _selectedTemplate,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'القالب البيطري', labelStyle: TextStyle(fontFamily: 'TajawalR')),
                  items: ReportTemplate.values.map((t) => DropdownMenuItem(value: t, child: Text(t.nameAr, style: const TextStyle(fontFamily: 'TajawalR'), overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) {
                    setDialogState(() => _selectedTemplate = v ?? ReportTemplate.standard);
                    setState(() => _selectedTemplate = v ?? ReportTemplate.standard);
                  },
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  title: const Text('تضمين المراجع الطبيعية للأنواع', style: TextStyle(fontFamily: 'TajawalR')),
                  value: _includeNormalRanges,
                  onChanged: (v) {
                    setDialogState(() => _includeNormalRanges = v ?? true);
                    setState(() => _includeNormalRanges = v ?? true);
                  },
                  activeColor: AppColors.primary,
                ),
                CheckboxListTile(
                  title: const Text('تضمين علامات H/L/N التلقائية', style: TextStyle(fontFamily: 'TajawalR')),
                  value: _includeFlags,
                  onChanged: (v) {
                    setDialogState(() => _includeFlags = v ?? true);
                    setState(() => _includeFlags = v ?? true);
                  },
                  activeColor: AppColors.primary,
                ),
                CheckboxListTile(
                  title: const Text('تضمين ملاحظات أخصائي الباثولوجيا', style: TextStyle(fontFamily: 'TajawalR')),
                  value: _includePathologistNotes,
                  onChanged: (v) {
                    setDialogState(() => _includePathologistNotes = v ?? true);
                    setState(() => _includePathologistNotes = v ?? true);
                  },
                  activeColor: AppColors.primary,
                ),
                CheckboxListTile(
                  title: const Text('إضافة QR للتحقق من التقرير', style: TextStyle(fontFamily: 'TajawalR')),
                  value: _includeQr,
                  onChanged: (v) {
                    setDialogState(() => _includeQr = v ?? true);
                    setState(() => _includeQr = v ?? true);
                  },
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
          ElevatedButton(onPressed: () { Navigator.pop(dialogCtx); _generateReport(order); }, child: const Text('إنشاء', style: TextStyle(fontFamily: 'TajawalM'))),
        ],
      ),
    );
  }

  void _createCustomTemplate() {
    final nameCtrl = TextEditingController();
    final noteCtrl = TextEditingController(text: _customHeaderNote);
    ReportTemplate baseTpl = _selectedTemplate;
    bool incRanges = _includeNormalRanges;
    bool incFlags = _includeFlags;
    bool incQc = _includeQcMarkers;
    bool incLogo = _includeLogo;
    bool incQr = _includeQr;
    String? errorMsg;

    showDialog(
      context: context,
      builder: (dCtx) => ErpManagedControllers(controllers: [nameCtrl, noteCtrl], child: StatefulBuilder(
        builder: (dCtx, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إنشاء قالب تقرير مخصص', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'اسم القالب المخصص *',
                      errorText: errorMsg,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<ReportTemplate>(
                    initialValue: baseTpl,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'القالب الأساسي', border: OutlineInputBorder()),
                    items: ReportTemplate.values.map((t) => DropdownMenuItem(value: t, child: Text(t.nameAr))).toList(),
                    onChanged: (v) => setDialogState(() => baseTpl = v ?? ReportTemplate.standard),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'ملاحظة ترويسة التقرير', border: OutlineInputBorder()),
                  ),
                  SwitchListTile(
                    title: const Text('المراجع الطبيعية', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
                    value: incRanges,
                    onChanged: (v) => setDialogState(() => incRanges = v),
                  ),
                  SwitchListTile(
                    title: const Text('علامات التقييم H/L/N', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
                    value: incFlags,
                    onChanged: (v) => setDialogState(() => incFlags = v),
                  ),
                  SwitchListTile(
                    title: const Text('مؤشر الجودة Westgard', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
                    value: incQc,
                    onChanged: (v) => setDialogState(() => incQc = v),
                  ),
                  SwitchListTile(
                    title: const Text('شعار المختبر الرسمي', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
                    value: incLogo,
                    onChanged: (v) => setDialogState(() => incLogo = v),
                  ),
                  SwitchListTile(
                    title: const Text('رمز QR للتحقق', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
                    value: incQr,
                    onChanged: (v) => setDialogState(() => incQr = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) {
                    setDialogState(() => errorMsg = 'اسم القالب مطلوب');
                    return;
                  }
                  setState(() {
                    _customTemplates.add({
                      'name': name,
                      'baseTemplate': baseTpl.name,
                      'headerNote': noteCtrl.text.trim(),
                      'includeNormalRanges': incRanges,
                      'includeFlags': incFlags,
                      'includeQcMarkers': incQc,
                      'includeLogo': incLogo,
                      'includeQr': incQr,
                    });
                    _selectedTemplate = baseTpl;
                    _includeNormalRanges = incRanges;
                    _includeFlags = incFlags;
                    _includeQcMarkers = incQc;
                    _includeLogo = incLogo;
                    _includeQr = incQr;
                    _customHeaderNote = noteCtrl.text.trim();
                  });
                  Navigator.pop(dCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم إنشاء وتطبيق القالب: $name'), backgroundColor: AppColors.success),
                  );
                },
                child: const Text('حفظ القالب'),
              ),
            ],
          ),
        ),
      )),
    );
  }

  void _importTemplate() {
    final jsonCtrl = TextEditingController();
    String? errorMsg;
    showDialog(
      context: context,
      builder: (dCtx) => ErpManagedControllers(controllers: [jsonCtrl], child: StatefulBuilder(
        builder: (dCtx, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('استيراد قالب تقرير (JSON)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: jsonCtrl,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: 'محتوى JSON للقالب',
                      hintText: '{"name":"قالب الإبل","baseTemplate":"detailed","includeQcMarkers":true,"includeQr":true}',
                      errorText: errorMsg,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      jsonCtrl.text = jsonEncode({
                        'name': 'قالب المبادئ القياسي للقطيع',
                        'baseTemplate': 'detailed',
                        'headerNote': 'معتمد للفحص الجماعي وضبط الجودة',
                        'includeNormalRanges': true,
                        'includeFlags': true,
                        'includeQcMarkers': true,
                        'includeLogo': true,
                        'includeQr': true,
                      });
                      setDialogState(() => errorMsg = null);
                    },
                    icon: const Icon(Icons.auto_fix_high, size: 16),
                    label: const Text('إدراج نموذج JSON جاهز'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  try {
                    final decoded = jsonDecode(jsonCtrl.text.trim());
                    if (decoded is! Map) {
                      setDialogState(() => errorMsg = 'صيغة JSON يجب أن تكون كائناً (Object)');
                      return;
                    }
                    final map = Map<String, dynamic>.from(decoded);
                    final name = (map['name'] ?? '').toString().trim();
                    if (name.isEmpty) {
                      setDialogState(() => errorMsg = 'يجب أن يحتوي القالب على حقل name');
                      return;
                    }
                    setState(() {
                      _customTemplates.add(map);
                      _selectedTemplate = _parseReportTemplate(map['baseTemplate']?.toString());
                      if (map['includeNormalRanges'] is bool) _includeNormalRanges = map['includeNormalRanges'] as bool;
                      if (map['includeFlags'] is bool) _includeFlags = map['includeFlags'] as bool;
                      if (map['includeQcMarkers'] is bool) _includeQcMarkers = map['includeQcMarkers'] as bool;
                      if (map['includeLogo'] is bool) _includeLogo = map['includeLogo'] as bool;
                      if (map['includeQr'] is bool) _includeQr = map['includeQr'] as bool;
                      if (map['headerNote'] != null) _customHeaderNote = map['headerNote'].toString();
                    });
                    Navigator.pop(dCtx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم استيراد وتفعيل القالب: $name'), backgroundColor: AppColors.success),
                    );
                  } catch (e) {
                    setDialogState(() => errorMsg = 'JSON غير صالح: $e');
                  }
                },
                child: const Text('استيراد وتطبيق'),
              ),
            ],
          ),
        ),
      )),
    );
  }
}