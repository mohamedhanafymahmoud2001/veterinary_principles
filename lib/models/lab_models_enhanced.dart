import 'lab_models.dart';

/// Enhanced LIS Models for Professional Veterinary Laboratory Information System
///Compatible with Odoo-like architecture

// ==========================================
// TEST CATALOG & REFERENCE RANGES
// ==========================================

enum TestCategory {
  hematology('علم الدم', 'bloodtype'),
  biochemistry('الكيمياء الحيوية', 'science'),
  urinalysis('تحليل البول', 'water_drop'),
  microbiology('الميكروبيولوجيا', 'biotech'),
  immunology('المناعة', 'shield'),
  parasitology('الطفيليات', 'bug_report'),
  endocrinology('الهرمونات', 'timer'),
  pathology('الباثولوجيا', 'microscope'),
  serology('المصلية', 'vaccines'),
  molecular('البيولوجيا الجزيئية', 'dna');

  const TestCategory(this.nameAr, this.iconName);
  final String nameAr;
  final String iconName; // Icon name as string for UI layer mapping
}

enum TestUrgency { routine('روتيني'), stat('عاجل (STAT)'), urgent('مستعجل');
  const TestUrgency(this.nameAr);
  final String nameAr;
}

enum SpecimenType {
  wholeBlood('دم كامل', 'WB', 'أنبوب EDTA أرجواني'),
  serum('مصل', 'SER', 'أنبوب أحمر/أصفر'),
  plasma('بلازما', 'PL', 'أنبوب أزرق/أخضر'),
  urine('بول', 'URN', 'كوب بول معقم'),
  feces('براز', 'STL', 'حاوية براز'),
  swab('مسحة', 'SWA', 'مسحة معقمة'),
  tissue('نسيج', 'TIS', 'فورمالين 10%'),
  csf('سائل نخاعي', 'CSF', 'أنبوب معقم'),
  synovial('سائل مفصلي', 'SYN', 'أنبوب معقم'),
  other('أخرى', 'OTH', 'حسب النوع');

  const SpecimenType(this.nameAr, this.code, this.containerHint);
  final String nameAr;
  final String code;
  final String containerHint;
}

/// Species-specific reference range
class SpeciesReferenceRange {
  final String species;        // e.g., "Dog", "Cat", "Equine", "Cattle"
  final String? breed;         // Optional breed-specific range
  final String? ageGroup;      // e.g., "Puppy", "Adult", "Senior"
  final String? gender;        // "Male", "Female", or null for both
  final double minValue;
  final double maxValue;
  final double? criticalLow;   // Panic value low
  final double? criticalHigh;  // Panic value high
  final String unit;
  final String? notes;

  const SpeciesReferenceRange({
    required this.species,
    this.breed,
    this.ageGroup,
    this.gender,
    required this.minValue,
    required this.maxValue,
    this.criticalLow,
    this.criticalHigh,
    required this.unit,
    this.notes,
  });

  bool matches(String species, {String? breed, String? ageGroup, String? gender}) {
    if (this.species.toLowerCase() != species.toLowerCase()) return false;
    if (breed != null && this.breed != null && this.breed!.toLowerCase() != breed.toLowerCase()) return false;
    if (ageGroup != null && this.ageGroup != null && this.ageGroup!.toLowerCase() != ageGroup.toLowerCase()) return false;
    if (gender != null && this.gender != null && this.gender!.toLowerCase() != gender.toLowerCase()) return false;
    return true;
  }

  ParameterStatus evaluateStatus(double value) {
    if (criticalLow != null && value <= criticalLow!) return ParameterStatus.critical;
    if (criticalHigh != null && value >= criticalHigh!) return ParameterStatus.critical;
    if (value < minValue) return ParameterStatus.low;
    if (value > maxValue) return ParameterStatus.high;
    return ParameterStatus.normal;
  }
}

/// Test Definition - Enhanced catalog item
class LabTestDefinition {
  final String id;
  final String code;              // Short code e.g., "CBC", "ALT", "CREA"
  final String nameAr;
  final String nameEn;
  final TestCategory category;
  final SpecimenType specimenType;
  final TestUrgency defaultUrgency;
  final List<String> supportedDevices;  // Device IDs that can run this test
  final double basePrice;         // Base price in SAR
  final Map<String, double> speciesPricing; // Species-specific pricing
  final List<SpeciesReferenceRange> referenceRanges;
  final String? preparationAr;    // Patient preparation instructions (Arabic)
  final String? preparationEn;
  final int turnaroundTimeHours;  // Expected TAT
  final bool isActive;
  final bool isPanel;             // Is this a panel/profile (group of tests)
  final List<String> panelTestIds; // If panel, list of included test IDs
  final String? loincCode;        // LOINC code for interoperability
  final String? snomedCode;       // SNOMED-CT code
  final List<Map<String, dynamic>> materialConsumptions; // المواد الكاشفة والمستهلكات المسجلة لكل تحليل

  const LabTestDefinition({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.specimenType,
    this.defaultUrgency = TestUrgency.routine,
    required this.supportedDevices,
    required this.basePrice,
    required this.speciesPricing,
    required this.referenceRanges,
    this.preparationAr,
    this.preparationEn,
    this.turnaroundTimeHours = 24,
    this.isActive = true,
    this.isPanel = false,
    this.panelTestIds = const [],
    this.loincCode,
    this.snomedCode,
    this.materialConsumptions = const [],
  });

  /// Get price for a specific species (case-insensitive)
  double getPriceForSpecies(String species) {
    final lower = species.trim().toLowerCase();
    final direct = speciesPricing[species] ?? speciesPricing[lower];
    if (direct != null) return direct;
    for (final entry in speciesPricing.entries) {
      if (entry.key.trim().toLowerCase() == lower) return entry.value;
    }
    return basePrice;
  }

  /// Get reference range for specific animal
  SpeciesReferenceRange? getReferenceRange({
    required String species,
    String? breed,
    String? ageGroup,
    String? gender,
  }) {
    // Try exact match first
    for (var range in referenceRanges) {
      if (range.matches(species, breed: breed, ageGroup: ageGroup, gender: gender)) {
        return range;
      }
    }
    // Fallback to species-only match
    for (var range in referenceRanges) {
      if (range.species.toLowerCase() == species.toLowerCase()) {
        return range;
      }
    }
    return null;
  }
}

// ==========================================
// QUALITY CONTROL (WESTGARD RULES)
// ==========================================

enum QCMaterialType { control('مادة ضبط'), calibrator('معايرة'), blank('فراغ');
  const QCMaterialType(this.nameAr);
  final String nameAr;
}

enum QCRule {
  rule1_2s('1:2s', 'قاعدة 1:2s - قيمة واحدة خارج 2SD'),
  rule1_3s('1:3s', 'قاعدة 1:3s - قيمة واحدة خارج 3SD'),
  rule2_2s('2:2s', 'قاعدة 2:2s - قيمتان متتاليتان خارج 2SD نفس الجانب'),
  ruleR_4s('R:4s', 'قاعدة R:4s - فرق بين قيمتين متتاليتين > 4SD'),
  rule4_1s('4:1s', 'قاعدة 4:1s - 4 قيم متتالية خارج 1SD نفس الجانب'),
  rule10x('10:x', 'قاعدة 10:x - 10 قيم متتالية نفس الجانب للمتوسط');

  const QCRule(this.code, this.description);
  final String code;
  final String description;
}

class QCMaterial {
  final String id;
  final String name;
  final String lotNumber;
  final QCMaterialType type;
  final String analyte;           // Test code this QC is for
  final double targetMean;
  final double targetSD;
  final DateTime expiryDate;
  final DateTime openedDate;
  final String manufacturer;
  final String level;             // Level 1, 2, 3 (Low, Normal, High)
  final bool isActive;

  const QCMaterial({
    required this.id,
    required this.name,
    required this.lotNumber,
    required this.type,
    required this.analyte,
    required this.targetMean,
    required this.targetSD,
    required this.expiryDate,
    required this.openedDate,
    required this.manufacturer,
    required this.level,
    this.isActive = true,
  });

  double get upper2SD => targetMean + (2 * targetSD);
  double get lower2SD => targetMean - (2 * targetSD);
  double get upper3SD => targetMean + (3 * targetSD);
  double get lower3SD => targetMean - (3 * targetSD);
}

class QCResult {
  final String id;
  final String qcMaterialId;
  final String deviceId;
  final DateTime runDateTime;
  final double value;
  final String? techId;
  final List<QCRule> violatedRules;
  final String? comment;
  final bool isAccepted;

  const QCResult({
    required this.id,
    required this.qcMaterialId,
    required this.deviceId,
    required this.runDateTime,
    required this.value,
    this.techId,
    this.violatedRules = const [],
    this.comment,
    this.isAccepted = true,
  });

  bool get hasViolation => violatedRules.any((r) => r != QCRule.rule1_2s);

  bool get hasWarning => violatedRules.contains(QCRule.rule1_2s);
}

// ==========================================
// SAMPLE LIFECYCLE MANAGEMENT
// ==========================================

enum SampleCollectionStatus {
  ordered('مطلوب'),
  collected('تم السحب'),
  received('تم الاستلام'),
  accessioned('تم التسجيل'),
  processing('قيد المعالجة'),
  completed('مكتمل'),
  verified('معتمد'),
  reported('تم الإبلاغ'),
  cancelled('ملغي'),
  rejected('مرفوض');

  const SampleCollectionStatus(this.nameAr);
  final String nameAr;
}

enum SamplePriority { routine('روتيني'), urgent('مستعجل'), stat('فوري STAT');
  const SamplePriority(this.nameAr);
  final String nameAr;
}

enum RejectionReason {
  hemolyzed('محلول دموي'),
  lipemic('دهني'),
  icteric('يرقاني'),
  clotted('متخثر'),
  insufficientVolume('حجم غير كافي'),
  wrongContainer('حاوية خاطئة'),
  mislabeled('مسمى خاطئ'),
  expired('منتهي الصلاحية'),
  other('أخرى');

  const RejectionReason(this.nameAr);
  final String nameAr;
}

class SampleContainer {
  final String id;
  final String barcode;
  final SpecimenType specimenType;
  final String? additive;         // EDTA, Heparin, Citrate, etc.
  final double volumeMl;
  final String? location;         // Rack/Position in lab
  final DateTime? collectedAt;
  final String? collectedBy;
  final DateTime? receivedAt;
  final String? receivedBy;
  final SampleCollectionStatus status;
  final SamplePriority priority;
  final List<String> testCodes;   // Tests to run on this container
  final RejectionReason? rejectionReason;
  final String? rejectionNotes;

  const SampleContainer({
    required this.id,
    required this.barcode,
    required this.specimenType,
    this.additive,
    required this.volumeMl,
    this.location,
    this.collectedAt,
    this.collectedBy,
    this.receivedAt,
    this.receivedBy,
    this.status = SampleCollectionStatus.ordered,
    this.priority = SamplePriority.routine,
    required this.testCodes,
    this.rejectionReason,
    this.rejectionNotes,
  });
}

// Enhanced LabSampleOrder with full lifecycle
class LabSampleOrderEnhanced {
  final String id;
  final String accessionNumber;    // Lab accession number
  final String barcode;
  final String invoiceId;
  final String patientName;
  final String species;
  final String? breed;
  final String? age;
  final String? gender;
  final String? weight;
  final String? chipNumber;
  final String doctorName;
  final String requestingClinic;
  final String testCategory;
  final List<String> testCodes;    // Individual test codes
  final String? deviceId;          // Assigned device
  final DateTime orderDate;
  final DateTime? collectedAt;
  final DateTime? receivedAt;
  final DateTime? completedAt;
  final DateTime? verifiedAt;
  final SampleCollectionStatus status;
  final SamplePriority priority;
  final List<SampleContainer> containers;
  final List<TestResultParameter> results;
  final String? pathologistNotes;
  final String? verifiedBy;
  final double totalPrice;
  final String? clinicalHistory;
  final String? provisionalDiagnosis;
  final Map<String, dynamic> metadata; // Extensible for custom fields

  const LabSampleOrderEnhanced({
    required this.id,
    required this.accessionNumber,
    required this.barcode,
    required this.invoiceId,
    required this.patientName,
    required this.species,
    this.breed,
    this.age,
    this.gender,
    this.weight,
    this.chipNumber,
    required this.doctorName,
    required this.requestingClinic,
    required this.testCategory,
    required this.testCodes,
    this.deviceId,
    required this.orderDate,
    this.collectedAt,
    this.receivedAt,
    this.completedAt,
    this.verifiedAt,
    this.status = SampleCollectionStatus.ordered,
    this.priority = SamplePriority.routine,
    this.containers = const [],
    this.results = const [],
    this.pathologistNotes,
    this.verifiedBy,
    this.totalPrice = 0.0,
    this.clinicalHistory,
    this.provisionalDiagnosis,
    this.metadata = const {},
  });

  bool get isComplete => status == SampleCollectionStatus.verified || status == SampleCollectionStatus.reported;
  bool get canVerify => status == SampleCollectionStatus.completed;
  bool get isPendingVerification => status == SampleCollectionStatus.completed;
}

// ==========================================
// DEVICE INTEGRATION - HL7/ASTM PARSING
// ==========================================

enum HL7MessageType { oru('ORU^R01 - Observation Result'), ack('ACK - Acknowledgment'), orm('ORM^O01 - Order Message');
  const HL7MessageType(this.description);
  final String description;
}

class HL7Message {
  final String rawMessage;
  final HL7MessageType messageType;
  final String sendingApplication;
  final String sendingFacility;
  final String receivingApplication;
  final String receivingFacility;
  final DateTime messageDateTime;
  final String messageControlId;
  final String processingId;
  final String versionId;
  final List<HL7Segment> segments;
  final bool isValid;
  final String? parseError;

  const HL7Message({
    required this.rawMessage,
    required this.messageType,
    required this.sendingApplication,
    required this.sendingFacility,
    required this.receivingApplication,
    required this.receivingFacility,
    required this.messageDateTime,
    required this.messageControlId,
    required this.processingId,
    required this.versionId,
    required this.segments,
    this.isValid = true,
    this.parseError,
  });
}

class HL7Segment {
  final String segmentType;  // MSH, PID, OBR, OBX, etc.
  final List<String> fields; // Pipe-delimited fields
  final Map<String, String> fieldMap; // Named fields for OBX

  const HL7Segment({
    required this.segmentType,
    required this.fields,
    this.fieldMap = const {},
  });

  String? getField(int index) => index < fields.length ? fields[index] : null;
}

class ASTMMessage {
  final String rawMessage;
  final String recordType;    // H, P, O, R, C, L, T
  final Map<String, String> fields;
  final bool isValid;
  final String? parseError;

  const ASTMMessage({
    required this.rawMessage,
    required this.recordType,
    required this.fields,
    this.isValid = true,
    this.parseError,
  });
}

/// Device Communication Result
class DeviceCommunicationResult {
  final String deviceId;
  final DateTime timestamp;
  final bool success;
  final String? sampleBarcode;
  final List<TestResultParameter> parsedResults;
  final String? rawHL7;
  final String? rawASTM;
  final String? errorMessage;

  const DeviceCommunicationResult({
    required this.deviceId,
    required this.timestamp,
    required this.success,
    this.sampleBarcode,
    this.parsedResults = const [],
    this.rawHL7,
    this.rawASTM,
    this.errorMessage,
  });
}

// ==========================================
// INVENTORY INTEGRATION (REAGENTS/CONSUMABLES)
// ==========================================

class LabReagent {
  final String id;
  final String name;
  final String code;
  final String manufacturer;
  final String lotNumber;
  final DateTime expiryDate;
  final int quantityOnHand;      // Tests/uses remaining
  final int quantityReserved;
  final int reorderLevel;
  final int usesPerUnit;         // Number of uses/tests per pack/bottle
  final String unit;
  final double costPerTest;
  final List<String> compatibleDevices;
  final List<String> testCodes;  // Tests this reagent is used for
  final String storageCondition; // e.g., "2-8°C", "Room Temp"

  const LabReagent({
    required this.id,
    required this.name,
    required this.code,
    required this.manufacturer,
    required this.lotNumber,
    required this.expiryDate,
    required this.quantityOnHand,
    this.quantityReserved = 0,
    required this.reorderLevel,
    this.usesPerUnit = 25,
    this.unit = 'عبوة',
    required this.costPerTest,
    required this.compatibleDevices,
    required this.testCodes,
    required this.storageCondition,
  });

  int get availableQuantity => (quantityOnHand - quantityReserved).clamp(0, 999999);
  int get safeUsesPerUnit => usesPerUnit > 0 ? usesPerUnit : 25;
  int get packsOnHand => availableQuantity <= 0 ? 0 : ((availableQuantity - 1) ~/ safeUsesPerUnit) + 1;
  int get currentUnitRemainingUses => availableQuantity <= 0 ? 0 : (((availableQuantity - 1) % safeUsesPerUnit) + 1);
  int get sealedPacksCount => packsOnHand <= 1 ? 0 : (packsOnHand - 1);
  int get suggestedSupplyPacks {
    final targetUses = reorderLevel > 0 ? reorderLevel * 2 : safeUsesPerUnit;
    final deficitUses = (targetUses - availableQuantity).clamp(safeUsesPerUnit, safeUsesPerUnit * 10);
    return (deficitUses / safeUsesPerUnit).ceil().clamp(1, 50);
  }

  bool get isOutOfStock => availableQuantity <= 0;
  bool get isLowStock => availableQuantity <= reorderLevel;
  bool get isNearDepletion => !isOutOfStock && isLowStock;
  bool get isExpired => DateTime.now().isAfter(expiryDate);
  bool get isExpiringSoon => !isExpired && expiryDate.difference(DateTime.now()).inDays <= 30;
  double get depletionRatio => reorderLevel <= 0 ? (availableQuantity > 0 ? 1.0 : 0.0) : (availableQuantity / (reorderLevel * 2)).clamp(0.0, 1.0);
}

class LabConsumable {
  final String id;
  final String name;
  final String code;
  final String category;         // Tubes, Tips, Cups, Gloves, etc.
  final int quantityOnHand;      // Units/boxes/packs remaining
  final int reorderLevel;
  final int usesPerUnit;         // How many test analyses each unit provides
  final int? remainingUsesInCurrentUnit; // Remaining uses in the currently opened unit
  final String unit;             // pcs, box, pack
  final double unitCost;
  final String? supplierId;

  const LabConsumable({
    required this.id,
    required this.name,
    required this.code,
    required this.category,
    required this.quantityOnHand,
    required this.reorderLevel,
    this.usesPerUnit = 1,
    this.remainingUsesInCurrentUnit,
    required this.unit,
    required this.unitCost,
    this.supplierId,
  });

  int get safeUsesPerUnit => usesPerUnit > 0 ? usesPerUnit : 1;
  int get currentUnitRemainingUses =>
      quantityOnHand <= 0 ? 0 : (remainingUsesInCurrentUnit ?? safeUsesPerUnit).clamp(1, safeUsesPerUnit);
  int get totalAvailableUses =>
      quantityOnHand <= 0 ? 0 : ((quantityOnHand - 1) * safeUsesPerUnit) + currentUnitRemainingUses;
  double get costPerUse => usesPerUnit > 0 ? (unitCost / usesPerUnit) : unitCost;
  int get suggestedSupplyUnits {
    final target = reorderLevel > 0 ? reorderLevel * 2 : 20;
    return (target - quantityOnHand).clamp(1, 200);
  }

  bool get isOutOfStock => quantityOnHand <= 0 || totalAvailableUses <= 0;
  bool get isLowStock => quantityOnHand <= reorderLevel;
  bool get isNearDepletion => !isOutOfStock && isLowStock;
  double get depletionRatio => reorderLevel <= 0 ? (quantityOnHand > 0 ? 1.0 : 0.0) : (quantityOnHand / (reorderLevel * 2)).clamp(0.0, 1.0);
}

// ==========================================
// REPORTING & ANALYTICS
// ==========================================

enum ReportFormat { pdf('PDF'), excel('Excel'), html('HTML'), hl7('HL7'), csv('CSV');
  const ReportFormat(this.name);
  final String name;
}

enum ReportTemplate {
  standard('التقرير القياسي'),
  detailed('التفصيلي مع المراجع'),
  summary('الملخص التنفيذي'),
  referral('للتحويل الطبي'),
  research('للأبحاث'),
  qc('تقرير ضبط الجودة');

  const ReportTemplate(this.nameAr);
  final String nameAr;
}

class LabReportRequest {
  final String orderId;
  final ReportFormat format;
  final ReportTemplate template;
  final bool includeReferenceRanges;
  final bool includeQCFlags;
  final bool includePathologistNotes;
  final String? customHeader;
  final String? customFooter;
  final List<String>? selectedTestCodes; // If null, include all

  const LabReportRequest({
    required this.orderId,
    this.format = ReportFormat.pdf,
    this.template = ReportTemplate.standard,
    this.includeReferenceRanges = true,
    this.includeQCFlags = true,
    this.includePathologistNotes = true,
    this.customHeader,
    this.customFooter,
    this.selectedTestCodes,
  });
}

// ==========================================
// MULTI-BRANCH SUPPORT
// ==========================================

class LabBranch {
  final String id;
  final String nameAr;
  final String nameEn;
  final String code;             // Short code for prefixes
  final String address;
  final String phone;
  final String email;
  final String managerName;
  final List<String> deviceIds;  // Devices at this branch
  final List<String> testCodes;  // Tests offered at this branch
  final bool isMainLab;
  final bool isActive;
  final String? timeZone;

  const LabBranch({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.code,
    required this.address,
    required this.phone,
    required this.email,
    required this.managerName,
    required this.deviceIds,
    required this.testCodes,
    this.isMainLab = false,
    this.isActive = true,
    this.timeZone,
  });
}

// ==========================================
// AUDIT TRAIL & COMPLIANCE
// ==========================================

class LabAuditLog {
  final String id;
  final DateTime timestamp;
  final String userId;
  final String userName;
  final String action;           // CREATE, UPDATE, DELETE, APPROVE, REJECT, PRINT, VERIFY
  final String entityType;       // SampleOrder, TestResult, QCResult, Device, etc.
  final String entityId;
  final Map<String, dynamic> oldValues;
  final Map<String, dynamic> newValues;
  final String? ipAddress;
  final String? deviceInfo;

  const LabAuditLog({
    required this.id,
    required this.timestamp,
    required this.userId,
    required this.userName,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.oldValues,
    required this.newValues,
    this.ipAddress,
    this.deviceInfo,
  });
}

// ==========================================
// STATISTICS & KPIs
// ==========================================

class LabKPIs {
  final int totalOrders;
  final int pendingOrders;
  final int completedOrders;
  final int verifiedOrders;
  final double avgTurnaroundHours;
  final double revenue;
  final int totalTestsPerformed;
  final Map<String, int> testsByCategory;
  final Map<String, int> testsBySpecies;
  final Map<String, int> ordersByDevice;
  final int qcViolations;
  final int rejectedSamples;
  final double deviceUtilization; // Percentage

  const LabKPIs({
    required this.totalOrders,
    required this.pendingOrders,
    required this.completedOrders,
    required this.verifiedOrders,
    required this.avgTurnaroundHours,
    required this.revenue,
    required this.totalTestsPerformed,
    required this.testsByCategory,
    required this.testsBySpecies,
    required this.ordersByDevice,
    required this.qcViolations,
    required this.rejectedSamples,
    required this.deviceUtilization,
  });
}