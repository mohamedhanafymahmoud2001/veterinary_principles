import '../core/clinic_identity.dart';

// ─────────────────────────────────────────────────────────────────────────────
// 1. ACCOUNT MODEL (نموذج الحساب المحاسبي)
// ─────────────────────────────────────────────────────────────────────────────
enum AccountType {
  asset,       // أصول
  liability,   // التزامات
  equity,      // حقوق ملكية
  revenue,     // إيرادات
  cogs,        // تكلفة المبيعات
  expense,     // مصروفات
}

enum AccountNature {
  debit,  // مدين
  credit, // دائن
}

class Account {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String? parentId;
  final AccountType accountType;
  final int level;
  final AccountNature nature;
  final bool isGroup;
  bool isActive;
  final String branch;
  final String? costCenter;
  double balance;
  // NEW: Multi-currency support
  final String? currencyCode;
  double balanceFC;
  // NEW: Analytic accounting
  final bool allowAnalytic;
  final DateTime createdAt;
  final DateTime updatedAt;

  Account({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.parentId,
    required this.accountType,
    required this.level,
    required this.nature,
    this.isGroup = false,
    this.isActive = true,
    this.branch = 'الفرع الرئيسي',
    this.costCenter,
    this.balance = 0.0,
    this.currencyCode,
    this.balanceFC = 0.0,
    this.allowAnalytic = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Account copyWith({
    String? nameAr,
    String? nameEn,
    bool? isActive,
    double? balance,
    double? balanceFC,
    String? costCenter,
    String? currencyCode,
    bool? allowAnalytic,
  }) {
    return Account(
      id: id,
      code: code,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      parentId: parentId,
      accountType: accountType,
      level: level,
      nature: nature,
      isGroup: isGroup,
      isActive: isActive ?? this.isActive,
      branch: branch,
      costCenter: costCenter ?? this.costCenter,
      balance: balance ?? this.balance,
      currencyCode: currencyCode ?? this.currencyCode,
      balanceFC: balanceFC ?? this.balanceFC,
      allowAnalytic: allowAnalytic ?? this.allowAnalytic,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'nameAr': nameAr,
      'nameEn': nameEn,
      'parentId': parentId,
      'accountType': accountType.name,
      'level': level,
      'nature': nature.name,
      'isGroup': isGroup,
      'isActive': isActive,
      'branch': branch,
      'costCenter': costCenter,
      'balance': balance,
      'currencyCode': currencyCode,
      'balanceFC': balanceFC,
      'allowAnalytic': allowAnalytic,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. JOURNAL ENTRY & LINES (نموذج القيود اليومية والسطور)
// ─────────────────────────────────────────────────────────────────────────────
enum EntryStatus {
  draft,            // مسودة
  pendingApproval,  // بانتظار الاعتماد
  approved,         // معتمد
  posted,           // مرحل
  cancelled,        // ملغى
}

enum EntrySource {
  manual,           // قيد يدوي
  sales,            // مبيعات
  purchases,        // مشتريات
  payroll,          // رواتب
  depreciation,     // إهلاك
  receipt,          // سند قبض
  payment,          // سند صرف
  inventory,        // مخزون/جرد
  deferral,         // إيراد/مصروف مؤجل
  revaluation,      // إعادة تقييم عملة
  intercompany,     // بين الشركات
  bankReconciliation, // تسوية بنكية
  recurring,        // قيد دوري
  yearEndClosing,   // إقفال سنوي
  assetDisposal,    // تخلص من أصل
}

extension EntrySourceX on EntrySource {
  String get labelAr {
    switch (this) {
      case EntrySource.manual:
        return 'قيد يدوي';
      case EntrySource.sales:
        return 'مبيعات';
      case EntrySource.purchases:
        return 'مشتريات';
      case EntrySource.payroll:
        return 'رواتب';
      case EntrySource.depreciation:
        return 'إهلاك';
      case EntrySource.receipt:
        return 'سند قبض';
      case EntrySource.payment:
        return 'سند صرف';
      case EntrySource.inventory:
        return 'مخزون / جرد';
      case EntrySource.deferral:
        return 'مؤجل / استحقاق';
      case EntrySource.revaluation:
        return 'إعادة تقييم عملة';
      case EntrySource.intercompany:
        return 'بين الشركات';
      case EntrySource.bankReconciliation:
        return 'تسوية بنكية';
      case EntrySource.recurring:
        return 'قيد دوري';
      case EntrySource.yearEndClosing:
        return 'إقفال سنوي';
      case EntrySource.assetDisposal:
        return 'استبعاد أصل';
    }
  }
}

extension EntryStatusX on EntryStatus {
  String get labelAr {
    switch (this) {
      case EntryStatus.draft:
        return 'مسودة';
      case EntryStatus.pendingApproval:
        return 'بانتظار الاعتماد';
      case EntryStatus.approved:
        return 'معتمد';
      case EntryStatus.posted:
        return 'مرحل';
      case EntryStatus.cancelled:
        return 'ملغى';
    }
  }
}

extension AccountNatureX on AccountNature {
  String get labelAr => this == AccountNature.debit ? 'مدين' : 'دائن';
}

class JournalEntryLine {
  final String id;
  final String accountId;
  final String accountCode;
  final String accountName;
  final double debit;
  final double credit;
  final String? costCenterId;
  final String? costCenterName;
  final String? notes;
  final DateTime? date;
  // NEW: Multi-currency
  final String? currencyCode;
  final double? amountFC;
  final double? exchangeRate;
  // NEW: Analytic distribution (percentage or amount per analytic account)
  final Map<String, double>? analyticDistribution;
  // NEW: Tax lines for this journal entry line
  final List<TaxLine>? taxLines;
  // NEW: Deferral reference
  final String? deferralId;
  // NEW: Intercompany reference
  final String? intercompanyId;

  JournalEntryLine({
    String? id,
    required this.accountId,
    required this.accountCode,
    required this.accountName,
    this.debit = 0.0,
    this.credit = 0.0,
    this.costCenterId,
    this.costCenterName,
    this.notes,
    this.date,
    this.currencyCode,
    this.amountFC,
    this.exchangeRate,
    this.analyticDistribution,
    this.taxLines,
    this.deferralId,
    this.intercompanyId,
  }) : id = id ?? UniqueIdGenerator.next('JEL');

  double get amountLC => debit - credit; // Local currency amount (signed)

  Map<String, dynamic> toJson() => {
        'id': id,
        'accountId': accountId,
        'accountCode': accountCode,
        'accountName': accountName,
        'debit': debit,
        'credit': credit,
        'costCenterId': costCenterId,
        'costCenterName': costCenterName,
        'notes': notes,
        if (date != null) 'date': date!.toIso8601String(),
        'currencyCode': currencyCode,
        'amountFC': amountFC,
        'exchangeRate': exchangeRate,
        'analyticDistribution': analyticDistribution,
        'taxLines': taxLines?.map((t) => t.toJson()).toList(),
        'deferralId': deferralId,
        'intercompanyId': intercompanyId,
      };

  JournalEntryLine copyWith({
    String? id,
    DateTime? date,
    double? debit,
    double? credit,
    String? costCenterId,
    String? costCenterName,
    String? notes,
    String? currencyCode,
    double? amountFC,
    double? exchangeRate,
    Map<String, double>? analyticDistribution,
    List<TaxLine>? taxLines,
    String? deferralId,
    String? intercompanyId,
  }) {
    return JournalEntryLine(
      id: id ?? this.id,
      date: date ?? this.date,
      accountId: accountId,
      accountCode: accountCode,
      accountName: accountName,
      debit: debit ?? this.debit,
      credit: credit ?? this.credit,
      costCenterId: costCenterId ?? this.costCenterId,
      costCenterName: costCenterName ?? this.costCenterName,
      notes: notes ?? this.notes,
      currencyCode: currencyCode ?? this.currencyCode,
      amountFC: amountFC ?? this.amountFC,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      analyticDistribution: analyticDistribution ?? this.analyticDistribution,
      taxLines: taxLines ?? this.taxLines,
      deferralId: deferralId ?? this.deferralId,
      intercompanyId: intercompanyId ?? this.intercompanyId,
    );
  }
}

class JournalEntry {
  final String id;
  final String entryNumber;
  final DateTime date;
  final String statement;
  final EntrySource source;
  EntryStatus status;
  final String createdBy;
  String? approvedBy;
  String? postedBy;
  final String branch;
  final String? costCenter;
  final List<JournalEntryLine> lines;
  final List<String> attachments;
  final List<AuditTrailRecord> auditTrail;
  // NEW: Multi-currency
  final String? currencyCode;
  final double? exchangeRate;
  // NEW: Analytic plan reference
  final String? analyticPlanId;
  // NEW: Reconciliation reference
  final String? reconciliationId;
  // NEW: Recurring template reference
  final String? recurringTemplateId;
  // NEW: Intercompany transaction reference
  final String? intercompanyTransactionId;

  JournalEntry({
    required this.id,
    required this.entryNumber,
    required this.date,
    required this.statement,
    this.source = EntrySource.manual,
    this.status = EntryStatus.draft,
    required this.createdBy,
    this.approvedBy,
    this.postedBy,
    this.branch = 'الفرع الرئيسي',
    this.costCenter,
    required this.lines,
    this.attachments = const [],
    List<AuditTrailRecord>? auditTrail,
    this.currencyCode,
    this.exchangeRate,
    this.analyticPlanId,
    this.reconciliationId,
    this.recurringTemplateId,
    this.intercompanyTransactionId,
  }) : auditTrail = auditTrail ?? [];

  double get totalDebit => lines.fold(0.0, (sum, l) => sum + l.debit);
  double get totalCredit => lines.fold(0.0, (sum, l) => sum + l.credit);
  bool get isBalanced => (totalDebit - totalCredit).abs() < 0.01;

  // NEW: Check if entry has foreign currency lines
  bool get hasForeignCurrency => lines.any((l) => l.currencyCode != null && l.currencyCode!.isNotEmpty);

  // NEW: Total in foreign currency
  double get totalDebitFC => lines
      .where((l) => l.debit > 0 && l.amountFC != null)
      .fold(0.0, (sum, l) => sum + (l.amountFC ?? 0.0));
  double get totalCreditFC => lines
      .where((l) => l.credit > 0 && l.amountFC != null)
      .fold(0.0, (sum, l) => sum + (l.amountFC ?? 0.0));

  Map<String, dynamic> toJson() => {
        'id': id,
        'entryNumber': entryNumber,
        'date': date.toIso8601String(),
        'statement': statement,
        'source': source.name,
        'status': status.name,
        'createdBy': createdBy,
        'approvedBy': approvedBy,
        'postedBy': postedBy,
        'branch': branch,
        'costCenter': costCenter,
        'totalDebit': totalDebit,
        'totalCredit': totalCredit,
        'currencyCode': currencyCode,
        'exchangeRate': exchangeRate,
        'analyticPlanId': analyticPlanId,
        'reconciliationId': reconciliationId,
        'recurringTemplateId': recurringTemplateId,
        'intercompanyTransactionId': intercompanyTransactionId,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. TAX MODELS (نماذج الضرائب)
// ─────────────────────────────────────────────────────────────────────────────
enum TaxType {
  vat,              // ضريبة قيمة مضافة
  withholding,      // ضريبة خصم من المصدر
  zakat,            // زكاة
  custom,           // ضريبة مخصصة
}

enum TaxScope {
  sales,            // على المبيعات
  purchase,         // على المشتريات
  both,             // كلاهما
}

class TaxCode {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final TaxType taxType;
  final TaxScope scope;
  final double rate; // Percentage (e.g., 15.0 for 15%)
  final String accountId; // Tax account (payable/receivable)
  final String? description;
  final bool isActive;
  // ZATCA specific
  final String? zatcaCode;
  final bool isZatcaReportable;

  TaxCode({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.taxType,
    required this.scope,
    required this.rate,
    required this.accountId,
    this.description,
    this.isActive = true,
    this.zatcaCode,
    this.isZatcaReportable = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'taxType': taxType.name,
        'scope': scope.name,
        'rate': rate,
        'accountId': accountId,
        'description': description,
        'isActive': isActive,
        'zatcaCode': zatcaCode,
        'isZatcaReportable': isZatcaReportable,
      };
}

class TaxLine {
  final String taxCodeId;
  final String taxCode;
  final String taxName;
  final double rate;
  final double baseAmount;
  final double taxAmount;
  final TaxType taxType;
  final String accountId;
  final String? partyId; // Customer/Supplier for WHT

  TaxLine({
    required this.taxCodeId,
    required this.taxCode,
    required this.taxName,
    required this.rate,
    required this.baseAmount,
    required this.taxAmount,
    required this.taxType,
    required this.accountId,
    this.partyId,
  });

  Map<String, dynamic> toJson() => {
        'taxCodeId': taxCodeId,
        'taxCode': taxCode,
        'taxName': taxName,
        'rate': rate,
        'baseAmount': baseAmount,
        'taxAmount': taxAmount,
        'taxType': taxType.name,
        'accountId': accountId,
        'partyId': partyId,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. VOUCHERS (سندات القبض والصرف)
// ─────────────────────────────────────────────────────────────────────────────
enum VoucherType {
  receipt, // سند قبض
  payment, // سند صرف
}

class FinancialVoucher {
  final String id;
  final String voucherNumber;
  final VoucherType type;
  final String partyName;
  final String partyType; // عميل، مورد، موظف، عام
  final double amount;
  final String paymentMethod; // خزينة، تحويل بنكي، شيك
  final String accountUsed; // اسم الخزينة أو البنك
  final String accountId;
  final DateTime date;
  final String statement;
  final String? referenceInvoiceId;
  final String? journalEntryId;
  EntryStatus status;
  final String branch;
  final String createdBy;
  // NEW: Multi-currency
  final String? currencyCode;
  final double? amountFC;
  final double? exchangeRate;
  // NEW: Check details
  final String? checkNumber;
  final DateTime? checkDate;
  final String? checkBank;
  // NEW: Analytic
  final Map<String, double>? analyticDistribution;

  FinancialVoucher({
    required this.id,
    required this.voucherNumber,
    required this.type,
    required this.partyName,
    required this.partyType,
    required this.amount,
    required this.paymentMethod,
    required this.accountUsed,
    required this.accountId,
    required this.date,
    required this.statement,
    this.referenceInvoiceId,
    this.journalEntryId,
    this.status = EntryStatus.posted,
    this.branch = 'الفرع الرئيسي',
    required this.createdBy,
    this.currencyCode,
    this.amountFC,
    this.exchangeRate,
    this.checkNumber,
    this.checkDate,
    this.checkBank,
    this.analyticDistribution,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. COST CENTER MODEL (نموذج مراكز التكلفة)
// ─────────────────────────────────────────────────────────────────────────────
class CostCenterModel {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String? parentId;
  final int level;
  final bool isGroup;
  final String branch;
  double totalRevenue;
  double totalCogs;
  double totalExpenses;

  CostCenterModel({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.parentId,
    required this.level,
    this.isGroup = false,
    this.branch = 'الفرع الرئيسي',
    this.totalRevenue = 0.0,
    this.totalCogs = 0.0,
    this.totalExpenses = 0.0,
  });

  double get netProfit => totalRevenue - totalCogs - totalExpenses;
}

// ─────────────────────────────────────────────────────────────────────────────
// 6. FIXED ASSET & DEPRECIATION (الأصول الثابتة والإهلاك)
// ─────────────────────────────────────────────────────────────────────────────
enum DepreciationMethod {
  straightLine,     // القسط الثابت
  decliningBalance, // التناقصية
  unitsOfProduction, // وحدات الإنتاج
  sumOfYearsDigits, // مجموع أرقام السنوات
}

enum AssetStatus {
  active,       // نشط
  disposed,     // متخلص منه
  sold,         // مباع
  transferred,  // محول
  impaired,     // انخفاض قيمة
  underMaintenance, // تحت الصيانة
}

class FixedAssetModel {
  final String id;
  final String assetNumber;
  final String name;
  final String category;
  final DateTime purchaseDate;
  final double cost;
  final int usefulLifeYears;
  final double salvageValue;
  final String assetAccountId;
  final String accumDeprecAccountId;
  final String deprecExpenseAccountId;
  final String branch;
  final String costCenter;
  double accumulatedDepreciation;
  bool isDisposed;
  // NEW: Enhanced depreciation
  final DepreciationMethod depreciationMethod;
  final double? decliningRate; // For declining balance (e.g., 2.0 for double declining)
  final DateTime? disposalDate;
  final double? disposalValue;
  final String? disposalAccountId;
  AssetStatus status;
  // NEW: Revaluation
  double? revaluedAmount;
  DateTime? revaluationDate;
  String? revaluationAccountId;

  FixedAssetModel({
    required this.id,
    required this.assetNumber,
    required this.name,
    required this.category,
    required this.purchaseDate,
    required this.cost,
    required this.usefulLifeYears,
    this.salvageValue = 0.0,
    required this.assetAccountId,
    required this.accumDeprecAccountId,
    required this.deprecExpenseAccountId,
    this.branch = 'الفرع الرئيسي',
    required this.costCenter,
    this.accumulatedDepreciation = 0.0,
    this.isDisposed = false,
    this.depreciationMethod = DepreciationMethod.straightLine,
    this.decliningRate,
    this.disposalDate,
    this.disposalValue,
    this.disposalAccountId,
    this.status = AssetStatus.active,
    this.revaluedAmount,
    this.revaluationDate,
    this.revaluationAccountId,
  });

  double get depreciableAmount => ((revaluedAmount ?? cost) - salvageValue).clamp(0.0, double.infinity);
  double get bookValue => (revaluedAmount ?? cost) - accumulatedDepreciation;

  double get annualDepreciation {
    if (isDisposed || status != AssetStatus.active || usefulLifeYears <= 0 || cost <= 0) return 0.0;
    final basis = revaluedAmount ?? cost;
    final maxDepreciable = (basis - salvageValue).clamp(0.0, double.infinity);
    final remainingDepreciable =
        (basis - salvageValue - accumulatedDepreciation).clamp(0.0, double.infinity);
    if (remainingDepreciable <= 0) return 0.0;

    switch (depreciationMethod) {
      case DepreciationMethod.straightLine:
        return (maxDepreciable / usefulLifeYears).clamp(0.0, remainingDepreciable);
      case DepreciationMethod.decliningBalance:
        final rate = (decliningRate ?? 2.0) / usefulLifeYears;
        return (bookValue * rate).clamp(0.0, remainingDepreciable);
      case DepreciationMethod.sumOfYearsDigits:
        final sum = usefulLifeYears * (usefulLifeYears + 1) / 2;
        if (sum <= 0) return 0.0;
        // Calculate exact SYD year index by accumulating scheduled SYD years until accumulatedDepreciation is reached.
        int elapsedYears = 0;
        double cumSyd = 0.0;
        for (int yr = 0; yr < usefulLifeYears; yr++) {
          final yrDep = maxDepreciable * ((usefulLifeYears - yr) / sum);
          if (accumulatedDepreciation + 0.01 >= cumSyd + yrDep) {
            cumSyd += yrDep;
            elapsedYears++;
          } else {
            break;
          }
        }
        final remainingYears =
            (usefulLifeYears - elapsedYears).clamp(0, usefulLifeYears);
        return (maxDepreciable * (remainingYears / sum))
            .clamp(0.0, remainingDepreciable);
      case DepreciationMethod.unitsOfProduction:
        return 0.0; // Calculated per usage
    }
  }

  double get monthlyDepreciation => annualDepreciation / 12.0;
}

// ─────────────────────────────────────────────────────────────────────────────
// 7. FINANCIAL PERIOD & YEAR (الفترات المالية والإغلاق)
// ─────────────────────────────────────────────────────────────────────────────
enum PeriodStatus {
  open,        // مفتوحة
  underReview, // تحت المراجعة
  approved,    // معتمدة
  closed,      // مغلقة
}

class FinancialPeriodModel {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  PeriodStatus status;

  FinancialPeriodModel({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.status = PeriodStatus.open,
  });

  bool contains(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = DateTime(startDate.year, startDate.month, startDate.day);
    final e = DateTime(endDate.year, endDate.month, endDate.day);
    return !d.isBefore(s) && !d.isAfter(e);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 8. AUDIT TRAIL RECORD (سجل مراجعة الحسابات والتدقيق)
// ─────────────────────────────────────────────────────────────────────────────
class AuditTrailRecord {
  final String id;
  final DateTime timestamp;
  final String userId;
  final String userName;
  final String action;
  final String details;
  final String? entityType;
  final String? entityId;

  AuditTrailRecord({
    required this.id,
    DateTime? timestamp,
    required this.userId,
    required this.userName,
    required this.action,
    required this.details,
    this.entityType,
    this.entityId,
  }) : timestamp = timestamp ?? DateTime.now();
}

// ─────────────────────────────────────────────────────────────────────────────
// 9. ANALYTIC ACCOUNTING (المحاسبة التحليلية)
// ─────────────────────────────────────────────────────────────────────────────
enum AnalyticPlanType {
  project,      // مشروع
  department,   // قسم
  employee,     // موظف
  veterinaryCase, // حالة بيطرية
  customer,     // عميل
  custom,       // مخصص
}

enum AnalyticApplicability {
  always,
  optional,
  mandatory,
  never,
}

class AnalyticPlan {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final AnalyticPlanType type;
  final AnalyticApplicability defaultApplicability;
  final String? description;
  final bool isActive;
  final dynamic color; // Hex color string or int
  final DateTime createdAt;
  final List<AnalyticAccount> accounts;

  AnalyticPlan({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.type = AnalyticPlanType.custom,
    this.defaultApplicability = AnalyticApplicability.optional,
    this.description,
    this.isActive = true,
    this.color,
    DateTime? createdAt,
    this.accounts = const [],
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'type': type.name,
        'defaultApplicability': defaultApplicability.name,
        'description': description,
        'isActive': isActive,
        'color': color?.toString(),
        'createdAt': createdAt.toIso8601String(),
        'accounts': accounts.map((a) => a.toJson()).toList(),
      };
}

class AnalyticAccount {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String planId;
  final String? parentId;
  final int level;
  final bool isGroup;
  final bool isActive;
  final dynamic color;
  // Budget tracking
  double budgetedAmount;
  double actualAmount;
  double committedAmount;
  // Veterinary specific
  final String? veterinaryCaseId;
  final String? employeeId;
  final String? departmentId;
  final String? customerId;

  AnalyticAccount({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.planId,
    this.parentId,
    this.level = 1,
    this.isGroup = false,
    this.isActive = true,
    this.color,
    this.budgetedAmount = 0.0,
    this.actualAmount = 0.0,
    this.committedAmount = 0.0,
    this.veterinaryCaseId,
    this.employeeId,
    this.departmentId,
    this.customerId,
  });

  double get variance => actualAmount - budgetedAmount;
  double get variancePercent => budgetedAmount != 0 ? (variance / budgetedAmount) * 100 : 0.0;
  double get availableBudget => budgetedAmount - actualAmount - committedAmount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'planId': planId,
        'parentId': parentId,
        'level': level,
        'isGroup': isGroup,
        'isActive': isActive,
        'color': color,
        'budgetedAmount': budgetedAmount,
        'actualAmount': actualAmount,
        'committedAmount': committedAmount,
        'veterinaryCaseId': veterinaryCaseId,
        'employeeId': employeeId,
        'departmentId': departmentId,
        'customerId': customerId,
      };
}

class AnalyticLine {
  final String id;
  final String analyticAccountId;
  final String analyticAccountCode;
  final String analyticAccountName;
  final String journalEntryId;
  final String journalEntryNumber;
  final DateTime date;
  final double amount;
  final String currencyCode;
  final String description;
  final String branch;
  final String? costCenterId;
  final String? veterinaryCaseId;
  final String? employeeId;

  AnalyticLine({
    required this.id,
    required this.analyticAccountId,
    required this.analyticAccountCode,
    required this.analyticAccountName,
    required this.journalEntryId,
    required this.journalEntryNumber,
    required this.date,
    required this.amount,
    required this.currencyCode,
    required this.description,
    required this.branch,
    this.costCenterId,
    this.veterinaryCaseId,
    this.employeeId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'analyticAccountId': analyticAccountId,
        'analyticAccountCode': analyticAccountCode,
        'analyticAccountName': analyticAccountName,
        'journalEntryId': journalEntryId,
        'journalEntryNumber': journalEntryNumber,
        'date': date.toIso8601String(),
        'amount': amount,
        'currencyCode': currencyCode,
        'description': description,
        'branch': branch,
        'costCenterId': costCenterId,
        'veterinaryCaseId': veterinaryCaseId,
        'employeeId': employeeId,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// 10. MULTI-CURRENCY (العملات المتعددة)
// ─────────────────────────────────────────────────────────────────────────────
class Currency {
  final String id;
  final String code; // ISO 4217 (SAR, USD, EUR, etc.)
  final String nameAr;
  final String nameEn;
  final String symbol;
  final int decimalPlaces;
  final bool isBaseCurrency;
  final bool isActive;
  final DateTime createdAt;

  Currency({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.symbol,
    this.decimalPlaces = 2,
    this.isBaseCurrency = false,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'symbol': symbol,
        'decimalPlaces': decimalPlaces,
        'isBaseCurrency': isBaseCurrency,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
      };
}

class ExchangeRate {
  final String id;
  final String fromCurrencyCode;
  final String toCurrencyCode;
  final double rate; // 1 fromCurrency = rate toCurrency
  final DateTime date;
  final String source; // SAMA, Manual, API
  final String createdBy;

  ExchangeRate({
    required this.id,
    required this.fromCurrencyCode,
    required this.toCurrencyCode,
    required this.rate,
    required this.date,
    this.source = 'Manual',
    required this.createdBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromCurrencyCode': fromCurrencyCode,
        'toCurrencyCode': toCurrencyCode,
        'rate': rate,
        'date': date.toIso8601String(),
        'source': source,
        'createdBy': createdBy,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// 11. BANK RECONCILIATION (تسوية البنوك)
// ─────────────────────────────────────────────────────────────────────────────
enum BankStatementSource {
  manual,   // إدخال يدوي
  csv,      // ملف CSV
  mt940,    // تنسيق MT940
  api,      // API بنكي
}

enum BankTransactionType {
  debit,  // مدين (سحب/مصروف)
  credit, // دائن (إيداع/إيراد)
}

enum ReconciliationStatus {
  unreconciled,     // غير متسوى
  matched,          // مطابق
  partiallyMatched, // مطابق جزئياً
  needsReview,      // يحتاج مراجعة
  inProgress,       // قيد التنفيذ
  completed,        // مكتمل
}

class BankStatement {
  final String id;
  final String accountId; // Bank account (Chart of Accounts)
  final String accountName;
  final String statementNumber;
  final DateTime statementDate;
  final DateTime startDate;
  final DateTime endDate;
  final double openingBalance;
  final double closingBalance;
  final BankStatementSource source;
  final String? fileName;
  final List<BankStatementLine> lines;
  final String createdBy;
  final DateTime createdAt;
  final String? currencyCode;

  String get bankAccountId => accountId;
  String get bankAccountName => accountName;
  DateTime get date => statementDate;
  String? get currency => currencyCode;

  BankStatement({
    required this.id,
    String? accountId,
    String? bankAccountId,
    String? accountName,
    String? bankAccountName,
    required this.statementNumber,
    DateTime? statementDate,
    DateTime? date,
    DateTime? startDate,
    DateTime? endDate,
    required this.openingBalance,
    required this.closingBalance,
    this.source = BankStatementSource.manual,
    this.fileName,
    this.lines = const [],
    String? createdBy,
    String? currency,
    String? currencyCode,
    DateTime? createdAt,
  })  : accountId = accountId ?? bankAccountId ?? '',
        accountName = accountName ?? bankAccountName ?? '',
        statementDate = statementDate ?? date ?? DateTime.now(),
        startDate = startDate ?? statementDate ?? date ?? DateTime.now(),
        endDate = endDate ?? statementDate ?? date ?? DateTime.now(),
        createdBy = createdBy ?? 'system',
        currencyCode = currencyCode ?? currency ?? 'SAR',
        createdAt = createdAt ?? DateTime.now();
}

class BankStatementLine {
  final String id;
  final String statementId;
  final DateTime date;
  final String description;
  final String reference;
  final double amount; // Positive = deposit, Negative = withdrawal
  final double balance;
  final BankTransactionType? type;
  final String? currencyCode;
  final double? amountFC;
  ReconciliationStatus status;
  String? matchedJournalEntryId;
  String? matchedVoucherId;
  String? notes;

  BankStatementLine({
    required this.id,
    required this.statementId,
    required this.date,
    required this.description,
    required this.reference,
    required this.amount,
    this.balance = 0.0,
    this.type,
    this.currencyCode,
    this.amountFC,
    this.status = ReconciliationStatus.unreconciled,
    this.matchedJournalEntryId,
    this.matchedVoucherId,
    this.notes,
  });
}

class ReconciliationSession {
  final String id;
  final String bankAccountId;
  final String bankAccountName;
  final String? bankStatementId;
  final DateTime periodStart;
  final DateTime periodEnd;
  final double bookBalance;
  final double bankBalance;
  double difference;
  dynamic status; // ReconciliationStatus or String ('in_progress', 'completed')
  final String createdBy;
  final String? startedBy;
  final DateTime createdAt;
  final DateTime? startedAt;
  DateTime? completedAt;
  String? completedBy;
  final List<ReconciliationMatch> matchedLines;
  final List<String> unmatchedBankLines;
  final List<String> unmatchedBookLines;

  ReconciliationSession({
    required this.id,
    String? bankAccountId,
    String? bankAccountName,
    this.bankStatementId,
    DateTime? periodStart,
    DateTime? periodEnd,
    this.bookBalance = 0.0,
    this.bankBalance = 0.0,
    this.difference = 0.0,
    dynamic status = ReconciliationStatus.inProgress,
    String? createdBy,
    this.startedBy,
    DateTime? createdAt,
    this.startedAt,
    this.completedAt,
    this.completedBy,
    List<ReconciliationMatch>? matchedLines,
    List<String>? unmatchedBankLines,
    List<String>? unmatchedBookLines,
  })  : bankAccountId = bankAccountId ?? '',
        bankAccountName = bankAccountName ?? '',
        periodStart = periodStart ?? DateTime.now(),
        periodEnd = periodEnd ?? DateTime.now(),
        status = status ?? ReconciliationStatus.inProgress,
        createdBy = createdBy ?? startedBy ?? 'system',
        createdAt = createdAt ?? startedAt ?? DateTime.now(),
        matchedLines = matchedLines ?? [],
        unmatchedBankLines = unmatchedBankLines ?? [],
        unmatchedBookLines = unmatchedBookLines ?? [];
}

// ─────────────────────────────────────────────────────────────────────────────
// 12. DEFERRED REVENUE/EXPENSE (الإيرادات/المصروفات المؤجلة)
// ─────────────────────────────────────────────────────────────────────────────
enum DeferralType {
  deferredRevenue,   // إيراد مؤجل
  deferredExpense,   // مصروف مؤجل (مُدفوع مقدماً)
  prepaidExpense,    // مصروف مسبق الدفع
  accruedRevenue,    // إيراد مستحق
  accruedExpense,    // مصروف مستحق
  unearnedRevenue,   // إيرادات غير محققة
}

enum DeferralStatus {
  draft,
  active,
  completed,
  terminated,
  reversed,
  fullyRecognized,
}

enum DeferralMethod {
  straightLine,
  daysInMonth,
  manual,
}

enum DeferralFrequency {
  daily,
  weekly,
  monthly,
  quarterly,
  annually,
}

enum DeferralScheduleStatus {
  pendingRecognition,
  recognized,
  cancelled,
  reversed,
}

class DeferralTemplate {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final DeferralType type;
  final String revenueOrExpenseAccountId;
  final String balanceSheetAccountId;
  final int totalMonths;
  final String? description;
  final bool isActive;
  final String defaultDebitAccountId;
  final String defaultDebitAccountCode;
  final String defaultDebitAccountName;
  final String defaultCreditAccountId;
  final String defaultCreditAccountCode;
  final String defaultCreditAccountName;
  final DeferralMethod method;
  final int numberOfPeriods;
  final DeferralFrequency frequency;

  DeferralTemplate({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.type,
    String? revenueOrExpenseAccountId,
    String? balanceSheetAccountId,
    int? totalMonths,
    this.description,
    this.isActive = true,
    String? defaultDebitAccountId,
    String? defaultDebitAccountCode,
    String? defaultDebitAccountName,
    String? defaultCreditAccountId,
    String? defaultCreditAccountCode,
    String? defaultCreditAccountName,
    this.method = DeferralMethod.straightLine,
    int? numberOfPeriods,
    this.frequency = DeferralFrequency.monthly,
  })  : totalMonths = totalMonths ?? numberOfPeriods ?? 12,
        numberOfPeriods = numberOfPeriods ?? totalMonths ?? 12,
        defaultDebitAccountId = defaultDebitAccountId ?? balanceSheetAccountId ?? '',
        defaultDebitAccountCode = defaultDebitAccountCode ?? '',
        defaultDebitAccountName = defaultDebitAccountName ?? '',
        defaultCreditAccountId = defaultCreditAccountId ?? revenueOrExpenseAccountId ?? '',
        defaultCreditAccountCode = defaultCreditAccountCode ?? '',
        defaultCreditAccountName = defaultCreditAccountName ?? '',
        revenueOrExpenseAccountId = revenueOrExpenseAccountId ?? defaultCreditAccountId ?? '',
        balanceSheetAccountId = balanceSheetAccountId ?? defaultDebitAccountId ?? '';
}

class DeferralEntry {
  final String id;
  final String deferralNumber;
  final DeferralTemplate template;
  final DeferralType type;
  final DateTime startDate;
  final DateTime endDate;
  final double totalAmount;
  final String currencyCode;
  final double exchangeRate;
  final String partyName; // Customer/Vendor
  final String? partyId;
  final String? veterinaryCaseId;
  final String? contractNumber;
  final String? reference;
  final String? description;
  final String revenueOrExpenseAccountId;
  final String balanceSheetAccountId;
  final String branch;
  final String costCenter;
  final String createdBy;
  final dynamic analyticDistribution;
  DeferralStatus status;
  final List<DeferralSchedule> schedule;
  final List<String> generatedEntryIds;
  DateTime? terminatedDate;
  String? terminatedBy;
  String? terminationReason;

  String get templateId => template.id;

  DeferralEntry({
    required this.id,
    String? deferralNumber,
    DeferralTemplate? template,
    String? templateId,
    DeferralType? type,
    required this.startDate,
    required this.endDate,
    required this.totalAmount,
    this.currencyCode = 'SAR',
    this.exchangeRate = 1.0,
    this.partyName = '',
    this.partyId,
    this.veterinaryCaseId,
    this.contractNumber,
    this.reference,
    this.description,
    String? revenueOrExpenseAccountId,
    String? balanceSheetAccountId,
    this.branch = 'الفرع الرئيسي',
    this.costCenter = '',
    this.createdBy = 'system',
    this.analyticDistribution,
    this.status = DeferralStatus.draft,
    this.schedule = const [],
    this.generatedEntryIds = const [],
    this.terminatedDate,
    this.terminatedBy,
    this.terminationReason,
  })  : deferralNumber = deferralNumber ?? 'DEF-${DateTime.now().millisecondsSinceEpoch}',
        template = template ??
            DeferralTemplate(
              id: templateId ?? 'DT-DEF',
              code: 'DEF',
              nameAr: 'قالب افتراضي',
              nameEn: 'Default Template',
              type: type ?? DeferralType.prepaidExpense,
            ),
        type = type ?? template?.type ?? DeferralType.prepaidExpense,
        revenueOrExpenseAccountId = revenueOrExpenseAccountId ?? template?.revenueOrExpenseAccountId ?? '',
        balanceSheetAccountId = balanceSheetAccountId ?? template?.balanceSheetAccountId ?? '';

  double get monthlyAmount => totalMonthsCount != 0 ? totalAmount / totalMonthsCount : totalAmount;
  int get totalMonthsCount => template.totalMonths > 0 ? template.totalMonths : (template.numberOfPeriods > 0 ? template.numberOfPeriods : 12);
  double get recognizedAmount => schedule.where((s) => s.isPosted || s.status == DeferralScheduleStatus.recognized).fold(0.0, (sum, s) => sum + s.amount);
  double get remainingAmount => totalAmount - recognizedAmount;
}

class DeferralSchedule {
  final String id;
  final String deferralEntryId;
  final int periodNumber; // 1, 2, 3...
  final DateTime periodStart;
  final DateTime periodEnd;
  final double amount;
  final DateTime postingDate;
  bool isPosted;
  String? journalEntryId;
  String? postedBy;
  DateTime? recognizedAt;
  DeferralScheduleStatus status;

  int get periodIndex => periodNumber;
  DateTime get scheduledDate => postingDate;

  DeferralSchedule({
    required this.id,
    required this.deferralEntryId,
    int? periodNumber,
    int? periodIndex,
    DateTime? periodStart,
    DateTime? periodEnd,
    required this.amount,
    DateTime? postingDate,
    DateTime? scheduledDate,
    this.isPosted = false,
    this.journalEntryId,
    this.postedBy,
    this.recognizedAt,
    this.status = DeferralScheduleStatus.pendingRecognition,
  })  : periodNumber = periodNumber ?? periodIndex ?? 1,
        periodStart = periodStart ?? scheduledDate ?? postingDate ?? DateTime.now(),
        periodEnd = periodEnd ?? scheduledDate ?? postingDate ?? DateTime.now(),
        postingDate = postingDate ?? scheduledDate ?? DateTime.now();
}

// ─────────────────────────────────────────────────────────────────────────────
// 13. BUDGET MANAGEMENT (إدارة الميزانيات)
// ─────────────────────────────────────────────────────────────────────────────
enum BudgetStatus {
  draft,
  submitted,
  approved,
  active,
  closed,
  cancelled,
}

enum BudgetControlAction {
  warn,     // تحذير فقط
  block,    // منع التجاوز
  approve,  // يحتاج اعتماد
}

class Budget {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final int fiscalYear;
  final DateTime startDate;
  final DateTime endDate;
  final BudgetStatus status;
  final String branch;
  final String? costCenterId;
  final String? analyticPlanId;
  final String createdBy;
  final String? approvedBy;
  final DateTime? approvedAt;
  final List<BudgetLine> lines;
  final DateTime createdAt;
  final double? totalAmount;

  Budget({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.fiscalYear,
    DateTime? startDate,
    DateTime? endDate,
    this.status = BudgetStatus.draft,
    this.branch = 'الفرع الرئيسي',
    this.costCenterId,
    this.analyticPlanId,
    String? createdBy,
    this.approvedBy,
    this.approvedAt,
    this.lines = const [],
    DateTime? createdAt,
    this.totalAmount,
  })  : startDate = startDate ?? DateTime(fiscalYear, 1, 1),
        endDate = endDate ?? DateTime(fiscalYear, 12, 31),
        createdBy = createdBy ?? 'system',
        createdAt = createdAt ?? DateTime.now();

  double get totalBudgeted => lines.fold(0.0, (sum, l) => sum + l.budgetedAmount);
  double get totalActual => lines.fold(0.0, (sum, l) => sum + l.actualAmount);
  double get totalCommitted => lines.fold(0.0, (sum, l) => sum + l.committedAmount);
  double get totalVariance => totalActual - totalBudgeted;
}

class BudgetLine {
  final String id;
  final String budgetId;
  final String accountId;
  final String accountCode;
  final String accountName;
  final String? costCenterId;
  final String? analyticAccountId;
  final String? period;
  double budgetedAmount;
  double actualAmount;
  double committedAmount;
  final BudgetControlAction controlAction;
  final double? alertThresholdPercent; // e.g., 80% for warning
  final String? notes;

  BudgetLine({
    required this.id,
    required this.budgetId,
    required this.accountId,
    required this.accountCode,
    required this.accountName,
    this.costCenterId,
    this.analyticAccountId,
    this.period,
    this.budgetedAmount = 0.0,
    this.actualAmount = 0.0,
    this.committedAmount = 0.0,
    this.controlAction = BudgetControlAction.warn,
    this.alertThresholdPercent,
    this.notes,
  });

  double get variance => actualAmount - budgetedAmount;
  double get variancePercent => budgetedAmount != 0 ? (variance / budgetedAmount) * 100 : 0.0;
  double get availableBudget => budgetedAmount - actualAmount - committedAmount;
  bool get isOverBudget => actualAmount > budgetedAmount;
  bool get isNearThreshold =>
      budgetedAmount > 0 &&
      alertThresholdPercent != null &&
      (actualAmount / budgetedAmount) * 100 >= alertThresholdPercent!;
}

// ─────────────────────────────────────────────────────────────────────────────
// 14. INTERCOMPANY (المعاملات بين الشركات/الفروع)
// ─────────────────────────────────────────────────────────────────────────────
class CompanyEntity {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String? parentId;
  final String currencyCode;
  final bool isConsolidationParent;
  final String? consolidationGroupId;
  final bool isActive;
  final String address;
  final String taxNumber;
  final String commercialRegister;

  bool get isParent => isConsolidationParent;
  String get baseCurrency => currencyCode;
  String get vatNumber => taxNumber;
  String get commercialRegNumber => commercialRegister;

  CompanyEntity({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.parentId,
    String? currencyCode,
    String? baseCurrency,
    bool isConsolidationParent = false,
    bool? isParent,
    this.consolidationGroupId,
    this.isActive = true,
    this.address = '',
    String taxNumber = '',
    String? vatNumber,
    String commercialRegister = '',
    String? commercialRegNumber,
  })  : currencyCode = currencyCode ?? baseCurrency ?? 'SAR',
        isConsolidationParent = isParent ?? isConsolidationParent,
        taxNumber = vatNumber ?? taxNumber,
        commercialRegister = commercialRegNumber ?? commercialRegister;
}

class IntercompanyAccount {
  final String id;
  final String fromEntityId;
  final String toEntityId;
  final String receivableAccountId; // Asset in fromEntity
  final String payableAccountId; // Liability in toEntity
  final String currencyCode;
  final bool isActive;

  String get fromCompanyId => fromEntityId;
  String get toCompanyId => toEntityId;
  String get currency => currencyCode;

  IntercompanyAccount({
    required this.id,
    String? fromEntityId,
    String? fromCompanyId,
    String? toEntityId,
    String? toCompanyId,
    required this.receivableAccountId,
    required this.payableAccountId,
    String? currencyCode,
    String? currency,
    this.isActive = true,
  })  : fromEntityId = fromEntityId ?? fromCompanyId ?? '',
        toEntityId = toEntityId ?? toCompanyId ?? '',
        currencyCode = currencyCode ?? currency ?? 'SAR';
}

enum IntercompanyStatus {
  pending,
  matched,
  eliminated,
  rejected,
}

enum IntercompanyTransactionStatus {
  draft,
  posted,
  eliminated,
  reconciled,
}

class IntercompanyTransaction {
  final String id;
  final String transactionNumber;
  final String fromEntityId;
  final String toEntityId;
  final DateTime date;
  final double amount;
  final String currencyCode;
  final double exchangeRate;
  final String description;
  final String fromEntityEntryId;
  final String toEntityEntryId;
  final String? intercompanyAccountId;
  dynamic status; // IntercompanyTransactionStatus or IntercompanyStatus
  final String createdBy;
  final DateTime createdAt;
  DateTime? eliminatedAt;
  String? eliminationEntryId;
  final List<AnalyticLine> analyticLines;

  String get fromCompanyId => fromEntityId;
  String get toCompanyId => toEntityId;
  String get currency => currencyCode;

  IntercompanyTransaction({
    required this.id,
    String? transactionNumber,
    String? fromEntityId,
    String? fromCompanyId,
    String? toEntityId,
    String? toCompanyId,
    required this.date,
    required this.amount,
    String? currencyCode,
    String? currency,
    this.exchangeRate = 1.0,
    required this.description,
    String? fromEntityEntryId,
    String? toEntityEntryId,
    this.intercompanyAccountId,
    dynamic status,
    required this.createdBy,
    DateTime? createdAt,
    this.eliminatedAt,
    this.eliminationEntryId,
    List<AnalyticLine>? analyticLines,
  })  : transactionNumber = transactionNumber ?? 'ICT-${DateTime.now().millisecondsSinceEpoch}',
        fromEntityId = fromEntityId ?? fromCompanyId ?? '',
        toEntityId = toEntityId ?? toCompanyId ?? '',
        currencyCode = currencyCode ?? currency ?? 'SAR',
        fromEntityEntryId = fromEntityEntryId ?? '',
        toEntityEntryId = toEntityEntryId ?? '',
        status = status ?? IntercompanyTransactionStatus.draft,
        createdAt = createdAt ?? DateTime.now(),
        analyticLines = analyticLines ?? const [];
}

// ─────────────────────────────────────────────────────────────────────────────
// 15. RECURRING JOURNAL ENTRIES (القيود الدورية)
// ─────────────────────────────────────────────────────────────────────────────
enum RecurringFrequency {
  daily,
  weekly,
  monthly,
  quarterly,
  semiAnnually,
  annually,
}

enum RecurrenceFrequency {
  daily,
  weekly,
  monthly,
  quarterly,
  yearly,
}

enum RecurringStatus {
  active,
  paused,
  completed,
  cancelled,
}

class RecurringJournalTemplate {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String description;
  final dynamic frequency; // RecurringFrequency or RecurrenceFrequency
  final DateTime startDate;
  final DateTime? endDate;
  final int maxOccurrences;
  final int occurrenceCount;
  final String branch;
  final String? costCenter;
  final Map<String, double>? analyticDistribution;
  final List<RecurringLineTemplate> lines;
  final RecurringStatus status;
  final String createdBy;
  final DateTime createdAt;
  DateTime? nextRunDate;
  DateTime? lastRunDate;
  String? lastRunEntryId;
  final int? dayOfMonth;
  final int? dayOfWeek;
  final bool isActive;

  RecurringJournalTemplate({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.description,
    required this.frequency,
    required this.startDate,
    this.endDate,
    this.maxOccurrences = 0, // 0 = unlimited
    this.occurrenceCount = 0,
    this.branch = 'الفرع الرئيسي',
    this.costCenter,
    this.analyticDistribution,
    this.lines = const [],
    this.status = RecurringStatus.active,
    String? createdBy,
    DateTime? createdAt,
    this.nextRunDate,
    this.lastRunDate,
    this.lastRunEntryId,
    this.dayOfMonth,
    this.dayOfWeek,
    bool? isActive,
  })  : createdBy = createdBy ?? 'system',
        isActive = isActive ?? (status == RecurringStatus.active),
        createdAt = createdAt ?? DateTime.now();

  DateTime calculateNextRunDate(DateTime fromDate) {
    if (frequency == RecurringFrequency.daily || frequency == RecurrenceFrequency.daily) {
      return fromDate.add(const Duration(days: 1));
    } else if (frequency == RecurringFrequency.weekly || frequency == RecurrenceFrequency.weekly) {
      return fromDate.add(const Duration(days: 7));
    } else if (frequency == RecurringFrequency.monthly || frequency == RecurrenceFrequency.monthly) {
      return _addMonthsClamped(fromDate, 1);
    } else if (frequency == RecurringFrequency.quarterly || frequency == RecurrenceFrequency.quarterly) {
      return _addMonthsClamped(fromDate, 3);
    } else if (frequency == RecurringFrequency.semiAnnually) {
      return _addMonthsClamped(fromDate, 6);
    } else {
      return _addMonthsClamped(fromDate, 12);
    }
  }

  static DateTime _addMonthsClamped(DateTime date, int months) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final daysInTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = date.day > daysInTargetMonth ? daysInTargetMonth : date.day;
    return DateTime(targetYear, targetMonth, clampedDay);
  }
}

class RecurringLineTemplate {
  final String id;
  final String templateId;
  final String accountId;
  final String accountCode;
  final String accountName;
  final double debit;
  final double credit;
  final double debitPercent;
  final double creditPercent;
  final String? costCenterId;
  final String? costCenterName;
  final String? notes;
  final String? formula; // e.g., "account:11301 * 0.05" or "fixed:5000"

  RecurringLineTemplate({
    required this.id,
    required this.templateId,
    required this.accountId,
    required this.accountCode,
    required this.accountName,
    this.debit = 0.0,
    this.credit = 0.0,
    this.debitPercent = 0.0,
    this.creditPercent = 0.0,
    this.costCenterId,
    this.costCenterName,
    this.notes,
    this.formula,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// 16. RECONCILIATION ENGINE (محرك التسوية المتقدم)
// ─────────────────────────────────────────────────────────────────────────────
enum MatchType {
  exact,          // تطابق تام (المبلغ + المرجع)
  amountOnly,     // تطابق المبلغ فقط
  referenceOnly,  // تطابق المرجع فقط
  fuzzy,          // تطابق تقريبي (نطاق مبلغ + تاريخ)
  ruleBased,      // قاعدة مخصصة
}

enum ReconciliationMatchType {
  auto,
  manual,
  ruleBased,
  exact,
  amountDate,
  reference,
  fuzzy,
}

class ReconciliationRule {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String description;
  final dynamic matchType; // MatchType or ReconciliationMatchType
  final double? amountTolerance; // For fuzzy matching
  final int? dateRangeDays; // For fuzzy matching
  final int? dateToleranceDays;
  final List<AccountType>? accountTypes;
  final String? referencePattern; // Regex pattern
  final String? accountFilter; // Account codes to apply rule
  final String? partyTypeFilter; // Customer, Vendor, Employee
  final int priority; // Higher = applied first
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;

  ReconciliationRule({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.description,
    required this.matchType,
    this.amountTolerance,
    int? dateRangeDays,
    this.dateToleranceDays,
    this.accountTypes,
    this.referencePattern,
    this.accountFilter,
    this.partyTypeFilter,
    this.priority = 0,
    this.isActive = true,
    String? createdBy,
    DateTime? createdAt,
  })  : dateRangeDays = dateRangeDays ?? dateToleranceDays,
        createdBy = createdBy ?? 'system',
        createdAt = createdAt ?? DateTime.now();
}

class ReconciliationMatch {
  final String id;
  final String ruleId;
  final String ruleName;
  final String journalEntryId;
  final String journalEntryNumber;
  final String? journalEntryLineId;
  final String bankStatementLineId;
  final double matchScore; // 0.0 - 1.0
  final dynamic matchType;
  final String status; // proposed, confirmed, rejected
  final String? confirmedBy;
  final DateTime? confirmedAt;
  final String? matchedBy;
  final DateTime? matchedAt;
  final String? notes;
  final double? differenceAmount;

  ReconciliationMatch({
    required this.id,
    String? ruleId,
    String? ruleName,
    String? journalEntryId,
    String? journalEntryNumber,
    this.journalEntryLineId,
    required this.bankStatementLineId,
    double? matchScore,
    dynamic matchType,
    this.status = 'proposed',
    this.confirmedBy,
    this.confirmedAt,
    this.matchedBy,
    this.matchedAt,
    this.notes,
    this.differenceAmount,
  })  : ruleId = ruleId ?? '',
        ruleName = ruleName ?? '',
        journalEntryId = journalEntryId ?? '',
        journalEntryNumber = journalEntryNumber ?? '',
        matchScore = matchScore ?? 1.0,
        matchType = matchType ?? MatchType.exact;
}

// ─────────────────────────────────────────────────────────────────────────────
// 17. CASH FLOW FORECASTING (التنبؤ بالتدفقات النقدية)
// ─────────────────────────────────────────────────────────────────────────────
enum ForecastMethod {
  ets,        // Exponential Smoothing
  arima,      // ARIMA
  linearRegression, // انحدار خطي
  movingAverage,    // متوسط متحرك
  manual,     // يدوي
  veterinary, // نموذج بيطري مخصص (موسمية، حالات)
}

enum ForecastStatus {
  draft,
  generated,
  approved,
  archived,
  active,
}

enum ForecastType {
  openingBalance,
  cashInflow,
  cashOutflow,
  closingBalance,
}

class ForecastModel {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final ForecastMethod method;
  final String description;
  final int forecastHorizonWeeks; // e.g., 13 weeks
  final String currencyCode;
  final Map<String, dynamic> parameters; // Method-specific parameters
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;

  ForecastModel({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.method,
    required this.description,
    required this.forecastHorizonWeeks,
    this.currencyCode = 'SAR',
    this.parameters = const {},
    this.isActive = true,
    required this.createdBy,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class CashFlowForecast {
  final String id;
  final String modelId;
  final String modelName;
  final String? nameAr;
  final String? nameEn;
  final DateTime forecastDate;
  final DateTime? startDate;
  final DateTime? endDate;
  final int horizonWeeks;
  final String currencyCode;
  final List<CashFlowForecastPoint> points;
  final ForecastStatus status;
  final String createdBy;
  final DateTime createdAt;
  DateTime? approvedAt;
  String? approvedBy;

  String get currency => currencyCode;

  CashFlowForecast({
    required this.id,
    String? modelId,
    String? modelName,
    this.nameAr,
    this.nameEn,
    DateTime? forecastDate,
    this.startDate,
    this.endDate,
    int? horizonWeeks,
    String? currencyCode,
    String? currency,
    this.points = const [],
    this.status = ForecastStatus.draft,
    String? createdBy,
    DateTime? createdAt,
    this.approvedAt,
    this.approvedBy,
  })  : modelId = modelId ?? 'default-model',
        modelName = modelName ?? nameAr ?? 'Default Model',
        forecastDate = forecastDate ?? startDate ?? DateTime.now(),
        horizonWeeks = horizonWeeks ?? 12,
        currencyCode = currencyCode ?? currency ?? 'SAR',
        createdBy = createdBy ?? 'system',
        createdAt = createdAt ?? DateTime.now();
}

class CashFlowForecastPoint {
  final String id;
  final String forecastId;
  final DateTime weekStart;
  final DateTime weekEnd;
  final DateTime? date;
  final ForecastType? type;
  final String? description;
  final double? _amount;
  final double probability;
  final double predictedInflow;
  final double predictedOutflow;
  final double netCashFlow;
  final double cumulativeCashFlow;
  final double confidenceIntervalLow;
  final double confidenceIntervalHigh;
  final Map<String, double> drivers; // Veterinary drivers: cases, lab tests, pharmacy sales

  double get amount => _amount ?? (predictedInflow > 0 ? predictedInflow : predictedOutflow);

  CashFlowForecastPoint({
    required this.id,
    required this.forecastId,
    DateTime? weekStart,
    DateTime? weekEnd,
    this.date,
    this.type,
    this.description,
    double? amount,
    double? probability,
    double? predictedInflow,
    double? predictedOutflow,
    double? netCashFlow,
    double? cumulativeCashFlow,
    this.confidenceIntervalLow = 0.0,
    this.confidenceIntervalHigh = 0.0,
    this.drivers = const {},
  })  : _amount = amount,
        probability = probability ?? 1.0,
        weekStart = weekStart ?? date ?? DateTime.now(),
        weekEnd = weekEnd ?? date ?? DateTime.now(),
        predictedInflow = predictedInflow ?? (type == ForecastType.cashInflow ? (amount ?? 0.0) : 0.0),
        predictedOutflow = predictedOutflow ?? (type == ForecastType.cashOutflow ? (amount ?? 0.0) : 0.0),
        netCashFlow = netCashFlow ??
            ((predictedInflow ?? (type == ForecastType.cashInflow ? (amount ?? 0.0) : 0.0)) -
                (predictedOutflow ?? (type == ForecastType.cashOutflow ? (amount ?? 0.0) : 0.0))),
        cumulativeCashFlow = cumulativeCashFlow ?? 0.0;
}

// ─────────────────────────────────────────────────────────────────────────────
// 18. ZATCA/FATOORA (الفوترة الإلكترونية السعودية)
// ─────────────────────────────────────────────────────────────────────────────
enum FatooraInvoiceType {
  standard,       // فاتورة ضريبية قياسية
  simplified,     // فاتورة ضريبية مبسطة (B2C)
  debitNote,      // إشعار مدين (Debit Note)
  creditNote,     // إشعار دائن (Credit Note)
}

enum FatooraInvoiceStatus {
  draft,
  signed,         // موقعة تشفيرياً
  submitted,      // مرسلة لهيئة الزكاة
  cleared,        // مقبولة
  rejected,       // مرفوضة
  cancelled,      // ملغية
}

enum FatooraStatus {
  draft,
  signed,
  submitted,
  cleared,
  rejected,
  cancelled,
}

class FatooraInvoice {
  final String id;
  final String invoiceNumber;
  final String uuid; // UUID for ZATCA
  final dynamic type; // FatooraInvoiceType or String
  final DateTime issueDate;
  final DateTime issueTime;
  final String supplierName;
  final String supplierTaxNumber;
  final String supplierAddress;
  final String customerName;
  final String? customerTaxNumber;
  final String? customerAddress;
  final String currencyCode;
  final double exchangeRate;
  final List<FatooraInvoiceLine> lines;
  final double subtotal;
  final double totalVat;
  final double totalWithVat;
  final double? totalDiscount;
  final String qrCodeData; // Base64 encoded TLV
  String? cryptographicStamp;
  final String? piih; // Previous Invoice Hash
  final String? icv; // Invoice Counter Value
  dynamic status; // FatooraInvoiceStatus or FatooraStatus
  final String? zatcaResponse;
  final String? zatcaError;
  final String createdBy;
  final String branch;
  final DateTime createdAt;
  DateTime? submittedAt;
  DateTime? clearedAt;
  DateTime? signedAt;
  String? signedBy;
  String? submittedBy;
  String? zatcaReference;

  dynamic get invoiceType => type;
  DateTime get invoiceDate => issueDate;
  String? get customerVatNumber => customerTaxNumber;
  String get currency => currencyCode;
  double get totalAmount => totalWithVat;
  String? get pih => piih;

  FatooraInvoice({
    required this.id,
    required this.invoiceNumber,
    String? uuid,
    dynamic type,
    dynamic invoiceType,
    DateTime? issueDate,
    DateTime? invoiceDate,
    DateTime? issueTime,
    String? supplierName,
    String? supplierTaxNumber,
    String? supplierAddress,
    required this.customerName,
    String? customerTaxNumber,
    String? customerVatNumber,
    this.customerAddress,
    String? currencyCode,
    String? currency,
    this.exchangeRate = 1.0,
    this.lines = const [],
    this.subtotal = 0.0,
    this.totalVat = 0.0,
    double? totalWithVat,
    double? totalAmount,
    this.totalDiscount,
    this.qrCodeData = '',
    this.cryptographicStamp,
    this.piih,
    this.icv,
    dynamic status,
    this.zatcaResponse,
    this.zatcaError,
    required this.createdBy,
    this.branch = 'الفرع الرئيسي',
    DateTime? createdAt,
    this.submittedAt,
    this.clearedAt,
    this.signedAt,
    this.signedBy,
    this.submittedBy,
    this.zatcaReference,
  })  : uuid = uuid ?? UniqueIdGenerator.next('UUID'),
        type = type ?? invoiceType ?? FatooraInvoiceType.standard,
        issueDate = issueDate ?? invoiceDate ?? DateTime.now(),
        issueTime = issueTime ?? issueDate ?? invoiceDate ?? DateTime.now(),
        supplierName = supplierName ?? ClinicIdentity.nameAr,
        supplierTaxNumber = supplierTaxNumber ?? ClinicIdentity.vatNumber,
        supplierAddress = supplierAddress ?? ClinicIdentity.mainCity,
        customerTaxNumber = customerTaxNumber ?? customerVatNumber,
        currencyCode = currencyCode ?? currency ?? 'SAR',
        totalWithVat = totalWithVat ?? totalAmount ?? 0.0,
        status = status ?? FatooraInvoiceStatus.draft,
        createdAt = createdAt ?? DateTime.now();
}

class FatooraInvoiceLine {
  final String id;
  final String invoiceId;
  final int lineNumber;
  final String productName;
  final String? productCode;
  final String? description;
  final double quantity;
  final String unitOfMeasure;
  final double unitPrice;
  final double discount;
  final double netAmount;
  final String vatCategory; // Standard, Zero, Exempt
  final double vatRate;
  final double vatAmount;
  final String? taxCodeId;

  double get lineAmount => netAmount;
  double get discountAmount => discount;

  FatooraInvoiceLine({
    required this.id,
    this.invoiceId = '',
    this.lineNumber = 1,
    required this.productName,
    this.productCode,
    this.description,
    this.quantity = 1.0,
    this.unitOfMeasure = 'حبة',
    this.unitPrice = 0.0,
    this.discount = 0.0,
    double? netAmount,
    double? lineAmount,
    this.vatCategory = 'Standard',
    this.vatRate = 15.0,
    this.vatAmount = 0.0,
    this.taxCodeId,
  }) : netAmount = netAmount ?? lineAmount ?? (unitPrice * quantity - discount);
}

// ─────────────────────────────────────────────────────────────────────────────
// 19. WITHHOLDING TAX & ZAKAT (ضريبة الخصم من المصدر والزكاة)
// ─────────────────────────────────────────────────────────────────────────────
enum WithholdingStatus {
  draft,
  issued,
  submitted,
  acknowledged,
  paid,
}

class WithholdingTaxCertificate {
  final String id;
  final String certificateNumber;
  final DateTime issueDate;
  final String supplierName;
  final String supplierTaxNumber;
  final String supplierAddress;
  final String paymentType; // Services, Rent, Dividends, etc.
  final double grossAmount;
  final double withholdingRate;
  final double withholdingAmount;
  final double netAmountPaid;
  final String journalEntryId;
  final String voucherId;
  dynamic status; // issued, submitted, acknowledged, or WithholdingStatus
  final String createdBy;
  final String branch;
  final DateTime? paymentDate;
  final DateTime createdAt;

  String get supplierVatNumber => supplierTaxNumber;
  double get netAmount => netAmountPaid;

  WithholdingTaxCertificate({
    required this.id,
    required this.certificateNumber,
    required this.issueDate,
    required this.supplierName,
    String? supplierTaxNumber,
    String? supplierVatNumber,
    required this.supplierAddress,
    required this.paymentType,
    required this.grossAmount,
    required this.withholdingRate,
    required this.withholdingAmount,
    double? netAmountPaid,
    double? netAmount,
    this.journalEntryId = '',
    this.voucherId = '',
    dynamic status = 'issued',
    required this.createdBy,
    this.branch = 'الفرع الرئيسي',
    this.paymentDate,
    DateTime? createdAt,
  })  : supplierTaxNumber = supplierTaxNumber ?? supplierVatNumber ?? '',
        netAmountPaid = netAmountPaid ?? netAmount ?? (grossAmount - withholdingAmount),
        status = status ?? 'issued',
        createdAt = createdAt ?? DateTime.now();
}

enum ZakatStatus {
  draft,
  submitted,
  approved,
  paid,
}

class ZakatReturn {
  final String id;
  final int fiscalYear;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? returnDate;
  final double zakatBase;
  final double zakatDue;
  final double zakatPaid;
  final double? totalAssets;
  final double? totalLiabilities;
  final double? netAssets;
  dynamic status; // draft, submitted, paid, or ZakatStatus
  final String? submissionReference;
  final String createdBy;
  final String? preparedBy;
  final String branch;
  final DateTime createdAt;
  DateTime? submittedAt;
  DateTime? paidAt;
  String? submittedBy;
  String? zatcaReference;

  double get zakatAmount => zakatDue;

  ZakatReturn({
    required this.id,
    required this.fiscalYear,
    DateTime? startDate,
    DateTime? endDate,
    this.returnDate,
    required this.zakatBase,
    double? zakatDue,
    double? zakatAmount,
    this.zakatPaid = 0.0,
    this.totalAssets,
    this.totalLiabilities,
    this.netAssets,
    dynamic status = 'draft',
    this.submissionReference,
    String? createdBy,
    this.preparedBy,
    this.branch = 'الفرع الرئيسي',
    DateTime? createdAt,
    this.submittedAt,
    this.paidAt,
    this.submittedBy,
    this.zatcaReference,
  })  : startDate = startDate ?? returnDate ?? DateTime(fiscalYear, 1, 1),
        endDate = endDate ?? returnDate ?? DateTime(fiscalYear, 12, 31),
        zakatDue = zakatDue ?? zakatAmount ?? 0.0,
        status = status ?? 'draft',
        createdBy = createdBy ?? preparedBy ?? 'system',
        createdAt = createdAt ?? DateTime.now();
}