import '../core/clinic_identity.dart';
import '../models/accounting_models.dart';

/// محرك المحاسبة - دوال نقية لإنشاء القيود اليومية المعقدة
/// Accounting Engine - Pure functions for creating complex journal entries
class AccountingEngine {
  /// التحقق من صحة وتوازن القيد اليومي
  static bool validateJournalEntry(
    JournalEntry entry, {
    List<Account>? accounts,
  }) {
    if (entry.lines.length < 2 || entry.totalDebit <= 0 || !entry.isBalanced) {
      return false;
    }
    final validAmounts = entry.lines.every((l) =>
        l.debit >= 0 &&
        l.credit >= 0 &&
        l.debit.isFinite &&
        l.credit.isFinite &&
        !(l.debit > 0 && l.credit > 0));
    if (!validAmounts) return false;
    if (accounts != null && accounts.isNotEmpty) {
      for (final line in entry.lines) {
        final match = accounts.where((a) => a.id == line.accountId || a.code == line.accountCode).firstOrNull;
        if (match == null || match.isGroup || !match.isActive) {
          return false;
        }
      }
    }
    return true;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 1. BASIC VOUCHER ENTRIES (سندات القبض والصرف الأساسية)
  // ─────────────────────────────────────────────────────────────────────────────

  /// إنشاء قيد سند قبض
  static JournalEntry createReceiptVoucherEntry({
    required String voucherNumber,
    required String cashOrBankAccountId,
    required String cashOrBankAccountCode,
    required String cashOrBankAccountName,
    required String partyAccountId,
    required String partyAccountCode,
    required String partyAccountName,
    required double amount,
    required String statement,
    required String createdBy,
    required String branch,
    DateTime? date,
    String? costCenter,
    String? currencyCode,
    double? exchangeRate,
    Map<String, double>? analyticDistribution,
  }) {
    if (amount <= 0) {
      throw Exception('مبلغ سند القبض يجب أن يكون أكبر من الصفر');
    }
    final safeRate = (exchangeRate == null || exchangeRate <= 0) ? 1.0 : exchangeRate;
    final safeAmt = SafeCast.roundMoney(amount);

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-REC'),
      entryNumber: 'JE-$voucherNumber',
      date: date ?? DateTime.now(),
      statement: statement,
      source: EntrySource.receipt,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      currencyCode: currencyCode ?? 'SAR',
      exchangeRate: safeRate,
      lines: [
        JournalEntryLine(
          accountId: cashOrBankAccountId,
          accountCode: cashOrBankAccountCode,
          accountName: cashOrBankAccountName,
          debit: safeAmt,
          credit: 0.0,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: currencyCode != null && currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: exchangeRate,
          analyticDistribution: analyticDistribution,
        ),
        JournalEntryLine(
          accountId: partyAccountId,
          accountCode: partyAccountCode,
          accountName: partyAccountName,
          debit: 0.0,
          credit: safeAmt,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: currencyCode != null && currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: exchangeRate,
          analyticDistribution: analyticDistribution,
        ),
      ],
    );
  }

  /// إنشاء قيد سند صرف
  static JournalEntry createPaymentVoucherEntry({
    required String voucherNumber,
    required String partyAccountId,
    required String partyAccountCode,
    required String partyAccountName,
    required String cashOrBankAccountId,
    required String cashOrBankAccountCode,
    required String cashOrBankAccountName,
    required double amount,
    required String statement,
    required String createdBy,
    required String branch,
    DateTime? date,
    String? costCenter,
    String? currencyCode,
    double? exchangeRate,
    Map<String, double>? analyticDistribution,
  }) {
    if (amount <= 0) {
      throw Exception('مبلغ سند الصرف يجب أن يكون أكبر من الصفر');
    }
    final safeRate = (exchangeRate == null || exchangeRate <= 0) ? 1.0 : exchangeRate;
    final safeAmt = SafeCast.roundMoney(amount);

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-PAY'),
      entryNumber: 'JE-$voucherNumber',
      date: date ?? DateTime.now(),
      statement: statement,
      source: EntrySource.payment,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      currencyCode: currencyCode ?? 'SAR',
      exchangeRate: safeRate,
      lines: [
        JournalEntryLine(
          accountId: partyAccountId,
          accountCode: partyAccountCode,
          accountName: partyAccountName,
          debit: safeAmt,
          credit: 0.0,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: currencyCode != null && currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: exchangeRate,
          analyticDistribution: analyticDistribution,
        ),
        JournalEntryLine(
          accountId: cashOrBankAccountId,
          accountCode: cashOrBankAccountCode,
          accountName: cashOrBankAccountName,
          debit: 0.0,
          credit: safeAmt,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: currencyCode != null && currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: exchangeRate,
          analyticDistribution: analyticDistribution,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 2. DEPRECIATION ENTRIES (قيود الإهلاك)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createDepreciationEntry({
    required String assetName,
    required String assetNumber,
    required String deprecExpenseAccountId,
    required String deprecExpenseAccountCode,
    required String deprecExpenseAccountName,
    required String accumDeprecAccountId,
    required String accumDeprecAccountCode,
    required String accumDeprecAccountName,
    required double monthlyAmount,
    required String periodName,
    required String createdBy,
    required String branch,
    required String costCenter,
  }) {
    final safeAmt = SafeCast.roundMoney(monthlyAmount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ الإهلاك يجب أن يكون أكبر من الصفر');
    }
    final jeId = UniqueIdGenerator.next('JE-DEP');
    return JournalEntry(
      id: jeId,
      entryNumber: jeId,
      date: DateTime.now(),
      statement: 'إهلاك شهري للأصل ($assetName - $assetNumber) عن فترة $periodName',
      source: EntrySource.depreciation,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        JournalEntryLine(
          accountId: deprecExpenseAccountId,
          accountCode: deprecExpenseAccountCode,
          accountName: deprecExpenseAccountName,
          debit: safeAmt,
          credit: 0.0,
          costCenterId: costCenter,
          notes: 'إهلاك $assetName ($assetNumber)',
        ),
        JournalEntryLine(
          accountId: accumDeprecAccountId,
          accountCode: accumDeprecAccountCode,
          accountName: accumDeprecAccountName,
          debit: 0.0,
          credit: safeAmt,
          costCenterId: costCenter,
          notes: 'مجمع إهلاك $assetName ($assetNumber)',
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 3. REVERSE ENTRY (قيد عكسي)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createReverseEntry({
    required JournalEntry originalEntry,
    required String reversedByUserId,
    required String reason,
    DateTime? date,
  }) {
    return JournalEntry(
      id: UniqueIdGenerator.next('JE-REV'),
      entryNumber: 'JE-REV-${originalEntry.entryNumber}',
      date: date ?? DateTime.now(),
      statement: 'قيد عكسي: ${originalEntry.statement} - السبب: $reason',
      source: EntrySource.manual,
      status: EntryStatus.posted,
      createdBy: reversedByUserId,
      approvedBy: reversedByUserId,
      postedBy: reversedByUserId,
      branch: originalEntry.branch,
      costCenter: originalEntry.costCenter,
      currencyCode: originalEntry.currencyCode,
      exchangeRate: originalEntry.exchangeRate,
      lines: originalEntry.lines.map((line) => JournalEntryLine(
        accountId: line.accountId,
        accountCode: line.accountCode,
        accountName: line.accountName,
        debit: line.credit, // Swap debit/credit
        credit: line.debit,
        costCenterId: line.costCenterId,
        costCenterName: line.costCenterName,
        notes: 'عكس قيد: ${line.notes ?? ''}',
        currencyCode: line.currencyCode,
        amountFC: line.amountFC,
        exchangeRate: line.exchangeRate,
        analyticDistribution: line.analyticDistribution,
        deferralId: line.deferralId,
        intercompanyId: line.intercompanyId,
      )).toList(),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 4. MULTI-CURRENCY REVALUATION ENTRIES (قيود إعادة تقييم العملة)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createRevaluationEntry({
    required String accountId,
    required String accountCode,
    required String accountName,
    required double balanceLC, // Current balance in local currency
    required double balanceFC, // Current balance in foreign currency
    required double oldRate,
    required double newRate,
    required String currencyCode,
    required String gainAccountId,
    required String gainAccountCode,
    required String gainAccountName,
    required String lossAccountId,
    required String lossAccountCode,
    required String lossAccountName,
    required String createdBy,
    required String branch,
    String? costCenter,
    bool isLiabilityAccount = false,
  }) {
    if (newRate <= 0) {
      throw Exception('سعر الصرف الجديد يجب أن يكون أكبر من الصفر');
    }
    final newBalanceLC = balanceFC * newRate;
    final difference = SafeCast.roundMoney(newBalanceLC - balanceLC);

    if (difference.abs() < 0.01) {
      throw Exception('لا يوجد فرق جوهري في إعادة التقييم');
    }

    final isIncreaseInLc = difference > 0;
    final isGain = isLiabilityAccount ? !isIncreaseInLc : isIncreaseInLc;
    final amount = SafeCast.roundMoney(difference.abs());
    final revalId = UniqueIdGenerator.next('JE-REVAL');

    return JournalEntry(
      id: revalId,
      entryNumber: revalId,
      date: DateTime.now(),
      statement: 'إعادة تقييم عملة ($currencyCode) للحساب $accountName - سعر قديم: $oldRate، سعر جديد: $newRate',
      source: EntrySource.revaluation,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      currencyCode: currencyCode,
      exchangeRate: newRate,
      lines: [
        JournalEntryLine(
          accountId: accountId,
          accountCode: accountCode,
          accountName: accountName,
          debit: isGain ? amount : 0.0,
          credit: isGain ? 0.0 : amount,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: 0.0, // Adjustment modifies local value without mutating foreign balance
          exchangeRate: newRate,
          notes: 'تعديل رصيد العملة الأجنبية',
        ),
        JournalEntryLine(
          accountId: isGain ? gainAccountId : lossAccountId,
          accountCode: isGain ? gainAccountCode : lossAccountCode,
          accountName: isGain ? gainAccountName : lossAccountName,
          debit: isGain ? 0.0 : amount,
          credit: isGain ? amount : 0.0,
          costCenterId: costCenter,
          notes: isGain ? 'ربح إعادة تقييم عملة' : 'خسارة إعادة تقييم عملة',
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 5. INTERCOMPANY ENTRIES (قيود بين الشركات/الفروع)
  // ─────────────────────────────────────────────────────────────────────────────

  static IntercompanyTransaction createIntercompanyTransaction({
    required String fromEntityId,
    required String toEntityId,
    required DateTime date,
    required double amount,
    required String currencyCode,
    required double exchangeRate,
    required String description,
    required String fromEntityEntryId,
    required String toEntityEntryId,
    required String createdBy,
  }) {
    final ictId = UniqueIdGenerator.next('ICT');
    return IntercompanyTransaction(
      id: ictId,
      transactionNumber: ictId,
      fromEntityId: fromEntityId,
      toEntityId: toEntityId,
      date: date,
      amount: SafeCast.roundMoney(amount),
      currencyCode: currencyCode,
      exchangeRate: exchangeRate > 0 ? exchangeRate : 1.0,
      description: description,
      fromEntityEntryId: fromEntityEntryId,
      toEntityEntryId: toEntityEntryId,
      createdBy: createdBy,
    );
  }

  static JournalEntry createIntercompanyEntry({
    String? entityId,
    String? entityName,
    bool isFromEntity = true,
    String? fromCompanyId,
    String? toCompanyId,
    required String receivableAccountId,
    String receivableAccountCode = '11301',
    String receivableAccountName = 'العملاء والذمم المدينة',
    required String payableAccountId,
    String payableAccountCode = '210',
    String payableAccountName = 'الموردون والدائنون',
    required double amount,
    String currencyCode = 'SAR',
    String? currency,
    double exchangeRate = 1.0,
    required String description,
    required String createdBy,
    required String branch,
    String? costCenter,
    String? transactionId,
    DateTime? date,
    dynamic analyticDistribution,
  }) {
    if (amount <= 0) {
      throw Exception('مبلغ المعاملة بين الشركات يجب أن يكون أكبر من الصفر');
    }
    final safeRate = exchangeRate <= 0 ? 1.0 : exchangeRate;
    final safeAmt = SafeCast.roundMoney(amount);
    final cur = currency ?? currencyCode;
    final name = entityName ?? '$fromCompanyId -> $toCompanyId';
    final txnId = transactionId ?? UniqueIdGenerator.next('TXN');
    final jeId = UniqueIdGenerator.next('JE-IC');
    final Map<String, double>? analyticMap =
        analyticDistribution is Map<String, double> ? analyticDistribution : null;

    return JournalEntry(
      id: jeId,
      entryNumber: jeId,
      date: date ?? DateTime.now(),
      statement: 'معاملة بين الشركات: $name - $description',
      source: EntrySource.intercompany,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      currencyCode: cur,
      exchangeRate: safeRate,
      intercompanyTransactionId: txnId,
      lines: [
        JournalEntryLine(
          accountId: isFromEntity ? receivableAccountId : payableAccountId,
          accountCode: isFromEntity ? receivableAccountCode : payableAccountCode,
          accountName: isFromEntity ? receivableAccountName : payableAccountName,
          debit: safeAmt,
          credit: 0.0,
          costCenterId: costCenter,
          currencyCode: cur,
          amountFC: cur != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: safeRate,
          analyticDistribution: analyticMap,
          intercompanyId: txnId,
        ),
        JournalEntryLine(
          accountId: isFromEntity ? payableAccountId : receivableAccountId,
          accountCode: isFromEntity ? payableAccountCode : receivableAccountCode,
          accountName: isFromEntity ? payableAccountName : receivableAccountName,
          debit: 0.0,
          credit: safeAmt,
          costCenterId: costCenter,
          currencyCode: cur,
          amountFC: cur != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: safeRate,
          analyticDistribution: analyticMap,
          intercompanyId: txnId,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 6. DEFERRAL ENTRIES (قيود الإيرادات/المصروفات المؤجلة)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createDeferralInitialEntry({
    required String deferralId,
    required String deferralNumber,
    required DeferralType type,
    required double totalAmount,
    required String currencyCode,
    required double exchangeRate,
    required String partyName,
    required String revenueOrExpenseAccountId,
    required String revenueOrExpenseAccountCode,
    required String revenueOrExpenseAccountName,
    required String balanceSheetAccountId,
    required String balanceSheetAccountCode,
    required String balanceSheetAccountName,
    required String branch,
    required String costCenter,
    required String createdBy,
    Map<String, double>? analyticDistribution,
  }) {
    if (totalAmount <= 0) {
      throw Exception('المبلغ المؤجل يجب أن يكون أكبر من الصفر');
    }
    final safeRate = exchangeRate <= 0 ? 1.0 : exchangeRate;
    final safeAmt = SafeCast.roundMoney(totalAmount);
    final isDeferredRevenue = type == DeferralType.deferredRevenue ||
        type == DeferralType.unearnedRevenue;
    final isAccruedExpense = type == DeferralType.accruedExpense;
    final isPrepaidExpense = type == DeferralType.prepaidExpense ||
        type == DeferralType.deferredExpense;
    // Liability balance-sheet accounts (deferredRevenue & accruedExpense) are CREDITED initially.
    final creditBalanceSheetInitially = isDeferredRevenue || isAccruedExpense;

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-DEF'),
      entryNumber: 'JE-$deferralNumber',
      date: DateTime.now(),
      statement: 'قيد ابتدائي ${isDeferredRevenue ? 'إيراد مؤجل' : isPrepaidExpense ? 'مصروف مسبق' : 'استحقاق'}: $partyName - $deferralNumber',
      source: EntrySource.deferral,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      currencyCode: currencyCode,
      exchangeRate: safeRate,
      lines: [
        JournalEntryLine(
          accountId: balanceSheetAccountId,
          accountCode: balanceSheetAccountCode,
          accountName: balanceSheetAccountName,
          debit: creditBalanceSheetInitially ? 0.0 : safeAmt,
          credit: creditBalanceSheetInitially ? safeAmt : 0.0,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: safeRate,
          analyticDistribution: analyticDistribution,
          deferralId: deferralId,
          notes: 'رصيد افتتاحي ${creditBalanceSheetInitially ? 'التزام مؤجل/مستحق' : 'أصل مؤجل/مستحق'}',
        ),
        JournalEntryLine(
          accountId: revenueOrExpenseAccountId,
          accountCode: revenueOrExpenseAccountCode,
          accountName: revenueOrExpenseAccountName,
          debit: creditBalanceSheetInitially ? safeAmt : 0.0,
          credit: creditBalanceSheetInitially ? 0.0 : safeAmt,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: safeRate,
          analyticDistribution: analyticDistribution,
          deferralId: deferralId,
          notes: 'مقابل ${isDeferredRevenue ? 'إيراد مؤجل' : isAccruedExpense ? 'مصروف مستحق' : 'مصروف مسبق'}',
        ),
      ],
    );
  }

  static JournalEntry createDeferralPeriodicEntry({
    required String deferralId,
    required String deferralNumber,
    required int periodNumber,
    required double amount,
    required String currencyCode,
    required double exchangeRate,
    required String revenueOrExpenseAccountId,
    required String revenueOrExpenseAccountCode,
    required String revenueOrExpenseAccountName,
    required String balanceSheetAccountId,
    required String balanceSheetAccountCode,
    required String balanceSheetAccountName,
    required DeferralType type,
    required String branch,
    required String costCenter,
    required String createdBy,
    Map<String, double>? analyticDistribution,
  }) {
    if (amount <= 0) {
      throw Exception('قيمة القسط المؤجل يجب أن تكون أكبر من الصفر');
    }
    final safeRate = exchangeRate <= 0 ? 1.0 : exchangeRate;
    final safeAmt = SafeCast.roundMoney(amount);
    final isDeferredRevenue = type == DeferralType.deferredRevenue ||
        type == DeferralType.unearnedRevenue;
    final isAccruedExpense = type == DeferralType.accruedExpense;
    final isPrepaidExpense = type == DeferralType.prepaidExpense ||
        type == DeferralType.deferredExpense;
    final debitBalanceSheetOnRecognition = isDeferredRevenue || isAccruedExpense;

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-DEF-P'),
      entryNumber: 'JE-$deferralNumber-P$periodNumber',
      date: DateTime.now(),
      statement: 'إثبات القسط $periodNumber ${isDeferredRevenue ? 'للإيراد المؤجل' : isPrepaidExpense ? 'للمصروف المسبق' : 'للمصروف المستحق/المؤجل'} - $deferralNumber',
      source: EntrySource.deferral,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      currencyCode: currencyCode,
      exchangeRate: safeRate,
      lines: [
        JournalEntryLine(
          accountId: balanceSheetAccountId,
          accountCode: balanceSheetAccountCode,
          accountName: balanceSheetAccountName,
          debit: debitBalanceSheetOnRecognition ? safeAmt : 0.0,
          credit: debitBalanceSheetOnRecognition ? 0.0 : safeAmt,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: safeRate,
          analyticDistribution: analyticDistribution,
          deferralId: deferralId,
          notes: 'إثبات قسط $periodNumber',
        ),
        JournalEntryLine(
          accountId: revenueOrExpenseAccountId,
          accountCode: revenueOrExpenseAccountCode,
          accountName: revenueOrExpenseAccountName,
          debit: debitBalanceSheetOnRecognition ? 0.0 : safeAmt,
          credit: debitBalanceSheetOnRecognition ? safeAmt : 0.0,
          costCenterId: costCenter,
          currencyCode: currencyCode,
          amountFC: currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null,
          exchangeRate: safeRate,
          analyticDistribution: analyticDistribution,
          deferralId: deferralId,
          notes: 'إيراد/مصروف القسط $periodNumber',
        ),
      ],
    );
  }

  static JournalEntry createDeferralRecognitionEntry({
    required DeferralTemplate template,
    required DeferralEntry deferralEntry,
    required List<DeferralSchedule> schedule,
    required String periodName,
    required String createdBy,
    required String branch,
    String? costCenter,
    dynamic analyticDistribution,
  }) {
    final totalScheduleAmount = SafeCast.roundMoney(
        schedule.fold<double>(0.0, (sum, s) => sum + s.amount));
    if (totalScheduleAmount <= 0) {
      throw Exception('مبلغ إثبات الفترة المؤجلة يجب أن يكون أكبر من الصفر');
    }
    final isDeferredRevenue = deferralEntry.type == DeferralType.deferredRevenue ||
        deferralEntry.type == DeferralType.unearnedRevenue;
    final isAccruedExpense = deferralEntry.type == DeferralType.accruedExpense;
    final debitFirstLine = isDeferredRevenue || isAccruedExpense;
    final safeRate = deferralEntry.exchangeRate <= 0 ? 1.0 : deferralEntry.exchangeRate;
    final fcAmount = deferralEntry.currencyCode != 'SAR'
        ? SafeCast.roundMoney(totalScheduleAmount / safeRate)
        : null;
    final Map<String, double>? analyticMap =
        analyticDistribution is Map<String, double> ? analyticDistribution : null;

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-DEF-REC'),
      entryNumber: 'JE-REC-${deferralEntry.deferralNumber}-${schedule.isNotEmpty ? schedule.first.periodIndex : 1}',
      date: DateTime.now(),
      statement: 'إثبات قسط مؤجل للفترة $periodName (${deferralEntry.deferralNumber})',
      source: EntrySource.deferral,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      currencyCode: deferralEntry.currencyCode,
      exchangeRate: safeRate,
      lines: [
        JournalEntryLine(
          accountId: template.defaultDebitAccountId,
          accountCode: template.defaultDebitAccountCode,
          accountName: template.defaultDebitAccountName,
          debit: debitFirstLine ? totalScheduleAmount : 0.0,
          credit: debitFirstLine ? 0.0 : totalScheduleAmount,
          costCenterId: costCenter,
          currencyCode: deferralEntry.currencyCode,
          amountFC: fcAmount,
          exchangeRate: safeRate,
          analyticDistribution: analyticMap,
          deferralId: deferralEntry.id,
          notes: 'إثبات فترة مؤجلة $periodName',
        ),
        JournalEntryLine(
          accountId: template.defaultCreditAccountId,
          accountCode: template.defaultCreditAccountCode,
          accountName: template.defaultCreditAccountName,
          debit: debitFirstLine ? 0.0 : totalScheduleAmount,
          credit: debitFirstLine ? totalScheduleAmount : 0.0,
          costCenterId: costCenter,
          currencyCode: deferralEntry.currencyCode,
          amountFC: fcAmount,
          exchangeRate: safeRate,
          analyticDistribution: analyticMap,
          deferralId: deferralEntry.id,
          notes: 'إثبات فترة مؤجلة $periodName',
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 7. RECURRING JOURNAL ENTRIES (القيود الدورية)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createRecurringEntry({
    RecurringJournalTemplate? template,
    DateTime? processDate,
    String? templateId,
    String? templateCode,
    String? templateName,
    int? occurrenceNumber,
    List<RecurringLineTemplate>? lineTemplates,
    Map<String, dynamic>? formulaContext,
    double? baseAmount,
    required String branch,
    String? costCenter,
    required String createdBy,
    Map<String, double>? analyticDistribution,
  }) {
    final tId = template?.id ?? templateId ?? '';
    final tCode = template?.code ?? templateCode ?? 'REC';
    final tName = template?.nameAr ?? templateName ?? 'قيد دوري';
    final occNo = occurrenceNumber ?? (template != null ? template.occurrenceCount + 1 : 1);
    final lTemplates = template?.lines ?? lineTemplates ?? const [];
    final fContext = formulaContext ?? const {};
    final double resolvedBaseAmt = baseAmount ?? SafeCast.toDouble(fContext['baseAmount'], 5000.0);

    final lines = <JournalEntryLine>[];
    double totalDebit = 0;
    double totalCredit = 0;

    for (final lineTpl in lTemplates) {
      double debit = lineTpl.debit;
      double credit = lineTpl.credit;

      if (debit == 0 && credit == 0 && (lineTpl.debitPercent > 0 || lineTpl.creditPercent > 0)) {
        debit = SafeCast.roundMoney(resolvedBaseAmt * (lineTpl.debitPercent / 100.0));
        credit = SafeCast.roundMoney(resolvedBaseAmt * (lineTpl.creditPercent / 100.0));
      }

      // Evaluate formula if present
      if (lineTpl.formula != null && lineTpl.formula!.isNotEmpty) {
        final evaluated = SafeCast.roundMoney(_evaluateFormula(lineTpl.formula!, fContext));
        if (lineTpl.debit > 0 || lineTpl.debitPercent > 0) {
          debit = evaluated;
        } else {
          credit = evaluated;
        }
      }

      totalDebit += debit;
      totalCredit += credit;

      lines.add(JournalEntryLine(
        accountId: lineTpl.accountId,
        accountCode: lineTpl.accountCode,
        accountName: lineTpl.accountName,
        debit: debit,
        credit: credit,
        costCenterId: lineTpl.costCenterId ?? costCenter,
        costCenterName: lineTpl.costCenterName,
        notes: lineTpl.notes,
        analyticDistribution: (lineTpl.formula != null) ? null : analyticDistribution,
      ));
    }

    if (lines.length < 2 || totalDebit <= 0 || (totalDebit - totalCredit).abs() > 0.01) {
      throw Exception('قيد القالب الدوري غير متوازن أو فارغ: مدين=$totalDebit، دائن=$totalCredit');
    }

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-RJT'),
      entryNumber: 'JE-$tCode-$occNo',
      date: processDate ?? DateTime.now(),
      statement: 'قيد دوري آلي: $tName (التنفيذ #$occNo)',
      source: EntrySource.recurring,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      recurringTemplateId: tId,
      lines: lines,
    );
  }

  static double _evaluateFormula(String formula, Map<String, dynamic> context) {
    if (formula.startsWith('fixed:')) {
      return SafeCast.toDouble(formula.substring(6));
    }
    if (formula.startsWith('account:')) {
      final parts = formula.substring(8).split('*');
      final accountCode = parts[0].trim();
      final multiplier = parts.length > 1 ? SafeCast.toDouble(parts[1].trim(), 1.0) : 1.0;
      final accountBalance = SafeCast.toDouble(context[accountCode]);
      return accountBalance * multiplier;
    }
    return 0.0;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 8. ELIMINATION ENTRIES (قيود الإقصاء للتوحيد)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createEliminationEntry({
    required String transactionId,
    required String fromEntityName,
    required String toEntityName,
    required double amount,
    required String currencyCode,
    required double exchangeRate,
    required String eliminationAccountId,
    required String eliminationAccountCode,
    required String eliminationAccountName,
    String? counterAccountId,
    String? counterAccountCode,
    String? counterAccountName,
    required String createdBy,
    required String branch,
  }) {
    if (amount <= 0) {
      throw Exception('مبلغ الإقصاء يجب أن يكون أكبر من الصفر');
    }
    final safeRate = exchangeRate <= 0 ? 1.0 : exchangeRate;
    final safeAmt = SafeCast.roundMoney(amount);
    final fcAmt = currencyCode != 'SAR' ? SafeCast.roundMoney(safeAmt / safeRate) : null;

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-ELIM'),
      entryNumber: 'JE-ELIM-$transactionId',
      date: DateTime.now(),
      statement: 'إقصاء معاملة بين الشركات: $fromEntityName ↔ $toEntityName',
      source: EntrySource.intercompany,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      currencyCode: currencyCode,
      exchangeRate: safeRate,
      lines: [
        JournalEntryLine(
          accountId: eliminationAccountId,
          accountCode: eliminationAccountCode,
          accountName: eliminationAccountName,
          debit: safeAmt,
          credit: 0.0,
          notes: 'إقصاء التزامات بين الشركات',
          currencyCode: currencyCode,
          amountFC: fcAmt,
          exchangeRate: safeRate,
        ),
        JournalEntryLine(
          accountId: counterAccountId ?? eliminationAccountId,
          accountCode: counterAccountCode ?? eliminationAccountCode,
          accountName: counterAccountName ?? eliminationAccountName,
          debit: 0.0,
          credit: safeAmt,
          notes: 'إقصاء مستحقات بين الشركات (مقابل)',
          currencyCode: currencyCode,
          amountFC: fcAmt,
          exchangeRate: safeRate,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 9. FIXED ASSET DISPOSAL/REVALUATION (التخلص من الأصول/إعادة تقييم)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createAssetDisposalEntry({
    required String assetId,
    required String assetName,
    required String assetNumber,
    required double cost,
    required double accumulatedDepreciation,
    required double disposalValue,
    required String assetAccountId,
    required String assetAccountCode,
    required String assetAccountName,
    required String accumDeprecAccountId,
    required String accumDeprecAccountCode,
    required String accumDeprecAccountName,
    required String disposalAccountId,
    required String disposalAccountCode,
    required String disposalAccountName,
    required String cashOrBankAccountId,
    required String cashOrBankAccountCode,
    required String cashOrBankAccountName,
    required String branch,
    String? costCenter,
    required String createdBy,
  }) {
    final safeCost = SafeCast.roundMoney(cost);
    final safeAccum = SafeCast.roundMoney(accumulatedDepreciation);
    final safeDisposal = SafeCast.roundMoney(disposalValue);
    if (safeCost <= 0 || safeAccum < 0 || safeDisposal < 0) {
      throw Exception('قيم التخلص من الأصل غير صالحة');
    }
    final bookValue = SafeCast.roundMoney(safeCost - safeAccum);
    final gainLoss = SafeCast.roundMoney(safeDisposal - bookValue);
    final isGain = gainLoss > 0;
    final jeId = UniqueIdGenerator.next('JE-ASD');

    return JournalEntry(
      id: jeId,
      entryNumber: jeId,
      date: DateTime.now(),
      statement: 'التخلص من أصل ثابت: $assetName ($assetNumber) - قيمة التخلص: $safeDisposal',
      source: EntrySource.assetDisposal,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        // Remove asset cost
        JournalEntryLine(
          accountId: assetAccountId,
          accountCode: assetAccountCode,
          accountName: assetAccountName,
          debit: 0.0,
          credit: safeCost,
          costCenterId: costCenter,
          notes: 'إلغاء تكلفة الأصل',
        ),
        // Remove accumulated depreciation
        if (safeAccum > 0)
          JournalEntryLine(
            accountId: accumDeprecAccountId,
            accountCode: accumDeprecAccountCode,
            accountName: accumDeprecAccountName,
            debit: safeAccum,
            credit: 0.0,
            costCenterId: costCenter,
            notes: 'إلغاء إهلاك مجمع',
          ),
        // Cash/Bank received
        if (safeDisposal > 0)
          JournalEntryLine(
            accountId: cashOrBankAccountId,
            accountCode: cashOrBankAccountCode,
            accountName: cashOrBankAccountName,
            debit: safeDisposal,
            credit: 0.0,
            costCenterId: costCenter,
            notes: 'قيمة التخلص مستلمة',
          ),
        // Gain/Loss on disposal
        if (gainLoss.abs() >= 0.01)
          JournalEntryLine(
            accountId: disposalAccountId,
            accountCode: disposalAccountCode,
            accountName: disposalAccountName,
            debit: isGain ? 0.0 : gainLoss.abs(),
            credit: isGain ? gainLoss.abs() : 0.0,
            costCenterId: costCenter,
            notes: isGain ? 'ربح التخلص من أصل' : 'خسارة التخلص من أصل',
          ),
      ],
    );
  }

  static JournalEntry createAssetRevaluationEntry({
    required String assetId,
    required String assetName,
    required String assetNumber,
    required double oldCost,
    required double newCost,
    required String assetAccountId,
    required String assetAccountCode,
    required String assetAccountName,
    required String revaluationSurplusAccountId,
    required String revaluationSurplusAccountCode,
    required String revaluationSurplusAccountName,
    required String branch,
    String? costCenter,
    required String createdBy,
  }) {
    final difference = SafeCast.roundMoney(newCost - oldCost);
    if (difference.abs() < 0.01) {
      throw Exception('لا يوجد فرق في قيمة إعادة تقييم الأصل');
    }
    final isIncrease = difference > 0;
    final jeId = UniqueIdGenerator.next('JE-ASR');

    return JournalEntry(
      id: jeId,
      entryNumber: jeId,
      date: DateTime.now(),
      statement: 'إعادة تقييم أصل ثابت: $assetName ($assetNumber) - قيمة جديدة: $newCost',
      source: EntrySource.revaluation,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        JournalEntryLine(
          accountId: assetAccountId,
          accountCode: assetAccountCode,
          accountName: assetAccountName,
          debit: isIncrease ? difference.abs() : 0.0,
          credit: isIncrease ? 0.0 : difference.abs(),
          costCenterId: costCenter,
          notes: 'تعديل تكلفة الأصل بعد إعادة التقييم',
        ),
        JournalEntryLine(
          accountId: revaluationSurplusAccountId,
          accountCode: revaluationSurplusAccountCode,
          accountName: revaluationSurplusAccountName,
          debit: isIncrease ? 0.0 : difference.abs(),
          credit: isIncrease ? difference.abs() : 0.0,
          costCenterId: costCenter,
          notes: isIncrease ? 'فائض إعادة تقييم أصل' : 'انخفاض قيمة إعادة تقييم أصل',
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 10. PAYROLL ENTRIES (قيود الرواتب)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createPayrollEntry({
    required String periodName,
    required double basicSalary,
    required double allowances,
    required double deductions,
    required double netPay,
    required String salaryExpenseAccountId,
    required String salaryExpenseAccountCode,
    required String salaryExpenseAccountName,
    required String allowancesAccountId,
    required String allowancesAccountCode,
    required String allowancesAccountName,
    required String deductionsAccountId,
    required String deductionsAccountCode,
    required String deductionsAccountName,
    required String payableAccountId,
    required String payableAccountCode,
    required String payableAccountName,
    required String branch,
    String? costCenter,
    required String createdBy,
    Map<String, double>? analyticDistribution,
  }) {
    final sBasic = SafeCast.roundMoney(basicSalary);
    final sAllow = SafeCast.roundMoney(allowances);
    final sDed = SafeCast.roundMoney(deductions);
    final sNet = SafeCast.roundMoney(netPay);
    if (sBasic < 0 || sAllow < 0 || sDed < 0 || sNet < 0) {
      throw Exception('قيم قيد الرواتب لا يمكن أن تكون سالبة');
    }
    if (((sBasic + sAllow) - (sDed + sNet)).abs() > 0.05) {
      throw Exception('قيد الرواتب غير متوازن: إجمالي المستحق لا يطابق الصافي + الاستقطاعات');
    }
    final jeId = UniqueIdGenerator.next('JE-PAY');

    return JournalEntry(
      id: jeId,
      entryNumber: jeId,
      date: DateTime.now(),
      statement: 'قيد رواتب فترة $periodName - صافي المستحق: $sNet',
      source: EntrySource.payroll,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        if (sBasic > 0)
          JournalEntryLine(
            accountId: salaryExpenseAccountId,
            accountCode: salaryExpenseAccountCode,
            accountName: salaryExpenseAccountName,
            debit: sBasic,
            credit: 0.0,
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'رواتب أساسية',
          ),
        if (sAllow > 0)
          JournalEntryLine(
            accountId: allowancesAccountId,
            accountCode: allowancesAccountCode,
            accountName: allowancesAccountName,
            debit: sAllow,
            credit: 0.0,
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'بدلات',
          ),
        if (sDed > 0)
          JournalEntryLine(
            accountId: deductionsAccountId,
            accountCode: deductionsAccountCode,
            accountName: deductionsAccountName,
            debit: 0.0,
            credit: sDed,
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'خصومات',
          ),
        if (sNet > 0)
          JournalEntryLine(
            accountId: payableAccountId,
            accountCode: payableAccountCode,
            accountName: payableAccountName,
            debit: 0.0,
            credit: sNet,
            costCenterId: costCenter,
            analyticDistribution: analyticDistribution,
            notes: 'صافي مستحقات الموظفين',
          ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 11. TAX ENTRIES (قيود الضرائب - VAT, WHT, Zakat)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createVatEntry({
    required double outputVat,
    required double inputVat,
    required String outputVatAccountId,
    required String outputVatAccountCode,
    required String outputVatAccountName,
    required String inputVatAccountId,
    required String inputVatAccountCode,
    required String inputVatAccountName,
    required String vatPayableAccountId,
    required String vatPayableAccountCode,
    required String vatPayableAccountName,
    required String branch,
    String? costCenter,
    required String createdBy,
    required String periodName,
  }) {
    final sOut = SafeCast.roundMoney(outputVat);
    final sIn = SafeCast.roundMoney(inputVat);
    final netVat = SafeCast.roundMoney(sOut - sIn);
    final isPayable = netVat > 0;
    final jeId = UniqueIdGenerator.next('JE-VAT');

    return JournalEntry(
      id: jeId,
      entryNumber: jeId,
      date: DateTime.now(),
      statement: 'قيد ضريبة القيمة المضافة عن $periodName - مخرجات: $sOut، مدخلات: $sIn، صافي: ${netVat.abs()}',
      source: EntrySource.manual,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        if (sOut > 0)
          JournalEntryLine(
            accountId: outputVatAccountId,
            accountCode: outputVatAccountCode,
            accountName: outputVatAccountName,
            debit: sOut,
            credit: 0.0,
            costCenterId: costCenter,
            notes: 'ضريبة مخرجات',
          ),
        if (sIn > 0)
          JournalEntryLine(
            accountId: inputVatAccountId,
            accountCode: inputVatAccountCode,
            accountName: inputVatAccountName,
            debit: 0.0,
            credit: sIn,
            costCenterId: costCenter,
            notes: 'ضريبة مدخلات',
          ),
        if (netVat.abs() > 0)
          JournalEntryLine(
            accountId: vatPayableAccountId,
            accountCode: vatPayableAccountCode,
            accountName: vatPayableAccountName,
            debit: isPayable ? 0.0 : netVat.abs(),
            credit: isPayable ? netVat.abs() : 0.0,
            costCenterId: costCenter,
            notes: isPayable ? 'ضريبة مستحقة للدفع' : 'ضريبة مستحقة للاسترداد',
          ),
      ],
    );
  }

  static JournalEntry createFatooraInvoiceEntry({
    required FatooraInvoice invoice,
    required String receivableAccountId,
    required String receivableAccountCode,
    required String receivableAccountName,
    required String revenueAccountId,
    required String revenueAccountCode,
    required String revenueAccountName,
    required String vatAccountId,
    required String vatAccountCode,
    required String vatAccountName,
    required String createdBy,
    required String branch,
    String? costCenter,
    dynamic analyticDistribution,
  }) {
    final safeDisc = SafeCast.roundMoney((invoice.totalDiscount ?? 0.0).clamp(0.0, double.infinity));
    final safeVat = SafeCast.roundMoney(invoice.totalVat.clamp(0.0, double.infinity));
    final bool subtotalAlreadyNet = invoice.totalAmount > 0 &&
        ((invoice.subtotal + safeVat) - invoice.totalAmount).abs() <= 0.02;
    final safeNetRev = SafeCast.roundMoney(
      (subtotalAlreadyNet ? invoice.subtotal : (invoice.subtotal - safeDisc))
          .clamp(0.0, double.infinity),
    );
    final safeTotal = SafeCast.roundMoney(safeNetRev + safeVat);
    if (safeTotal <= 0) {
      throw Exception('إجمالي الفاتورة الإلكترونية يجب أن يكون أكبر من الصفر');
    }
    final isCreditNote = invoice.type == FatooraInvoiceType.creditNote ||
        invoice.invoiceType.toLowerCase().contains('credit');
    final Map<String, double>? analyticMap =
        analyticDistribution is Map<String, double> ? analyticDistribution : null;
    return JournalEntry(
      id: UniqueIdGenerator.next('JE-FAT'),
      entryNumber: 'JE-${invoice.invoiceNumber}',
      date: invoice.issueDate,
      statement: '${isCreditNote ? 'إشعار دائن إلكتروني' : 'فاتورة مبيعات إلكترونية'}: ${invoice.invoiceNumber} - ${invoice.customerName}',
      source: EntrySource.sales,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        JournalEntryLine(
          accountId: receivableAccountId,
          accountCode: receivableAccountCode,
          accountName: receivableAccountName,
          debit: isCreditNote ? 0.0 : safeTotal,
          credit: isCreditNote ? safeTotal : 0.0,
          costCenterId: costCenter,
          analyticDistribution: analyticMap,
          notes: '${isCreditNote ? 'تخفيض استحقاق عميل' : 'استحقاق عميل'}: ${invoice.customerName}',
        ),
        if (safeNetRev > 0)
          JournalEntryLine(
            accountId: revenueAccountId,
            accountCode: revenueAccountCode,
            accountName: revenueAccountName,
            debit: isCreditNote ? safeNetRev : 0.0,
            credit: isCreditNote ? 0.0 : safeNetRev,
            costCenterId: costCenter,
            analyticDistribution: analyticMap,
            notes: isCreditNote ? 'عكس إيراد المبيعات (إشعار دائن)' : 'صافي إيراد المبيعات',
          ),
        if (safeVat > 0)
          JournalEntryLine(
            accountId: vatAccountId,
            accountCode: vatAccountCode,
            accountName: vatAccountName,
            debit: isCreditNote ? safeVat : 0.0,
            credit: isCreditNote ? 0.0 : safeVat,
            costCenterId: costCenter,
            analyticDistribution: analyticMap,
            notes: isCreditNote ? 'عكس ضريبة القيمة المضافة' : 'ضريبة القيمة المضافة المحصلة (مخرجات)',
          ),
      ],
    );
  }

  static JournalEntry createWithholdingTaxEntry({
    WithholdingTaxCertificate? certificate,
    String? certificateNumber,
    String? supplierName,
    double? grossAmount,
    double? withholdingRate,
    double? withholdingAmount,
    double? netAmount,
    required String expenseAccountId,
    String expenseAccountCode = '680',
    String expenseAccountName = 'مصروفات عمومية أخرى',
    String? whtPayableAccountId,
    String? withholdingPayableAccountId,
    String whtPayableAccountCode = '250',
    String? withholdingPayableAccountCode,
    String whtPayableAccountName = 'الضرائب والزكاة المستحقة',
    String? withholdingPayableAccountName,
    required String cashOrBankAccountId,
    String cashOrBankAccountCode = '11201',
    String cashOrBankAccountName = 'البنك الأهلي السعودي (SNB)',
    required String branch,
    String? costCenter,
    required String createdBy,
    dynamic analyticDistribution,
  }) {
    final certNo = certificate?.certificateNumber ?? certificateNumber ?? 'CERT';
    final sName = certificate?.supplierName ?? supplierName ?? '';
    final gAmt = SafeCast.roundMoney(certificate?.grossAmount ?? grossAmount ?? 0.0);
    final wRate = certificate?.withholdingRate ?? withholdingRate ?? 5.0;
    final wAmt = SafeCast.roundMoney(certificate?.withholdingAmount ?? withholdingAmount ?? (gAmt * (wRate / 100)));
    final nAmt = SafeCast.roundMoney(certificate?.netAmount ?? netAmount ?? (gAmt - wAmt));
    if (gAmt <= 0 || wAmt < 0 || nAmt < 0) {
      throw Exception('قيم ضريبة الاستقطاع غير صالحة');
    }
    final payableId = withholdingPayableAccountId ?? whtPayableAccountId ?? 'ACC-250';
    final payableCode = withholdingPayableAccountCode ?? whtPayableAccountCode;
    final payableName = withholdingPayableAccountName ?? whtPayableAccountName;

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-WHT'),
      entryNumber: 'JE-WHT-$certNo',
      date: DateTime.now(),
      statement: 'ضريبة خصم من المصدر - شهادة $certNo - المورد: $sName',
      source: EntrySource.manual,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        JournalEntryLine(
          accountId: expenseAccountId,
          accountCode: expenseAccountCode,
          accountName: expenseAccountName,
          debit: gAmt,
          credit: 0.0,
          costCenterId: costCenter,
          notes: 'مصروف الخدمة/الإيجار/الأرباح',
        ),
        if (wAmt > 0)
          JournalEntryLine(
            accountId: payableId,
            accountCode: payableCode,
            accountName: payableName,
            debit: 0.0,
            credit: wAmt,
            costCenterId: costCenter,
            notes: 'ضريبة خصم من المصدر مستحقة ($wRate%)',
          ),
        if (nAmt > 0)
          JournalEntryLine(
            accountId: cashOrBankAccountId,
            accountCode: cashOrBankAccountCode,
            accountName: cashOrBankAccountName,
            debit: 0.0,
            credit: nAmt,
            costCenterId: costCenter,
            notes: 'صافي المبلغ المدفوع للمورد',
          ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 12. YEAR END CLOSING (إقفال نهاية السنة)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createYearEndClosingEntry({
    required int year,
    required Map<String, double> revenueAccounts,
    required Map<String, double> expenseAccounts,
    Map<String, Account>? accountCatalog,
    required String profitLossAccountId,
    required String profitLossAccountCode,
    required String profitLossAccountName,
    required String retainedEarningsAccountId,
    required String retainedEarningsAccountCode,
    required String retainedEarningsAccountName,
    required String branch,
    required String createdBy,
  }) {
    final double totalRevenue = SafeCast.roundMoney(revenueAccounts.values.fold(0.0, (a, b) => a + b));
    final double totalExpense = SafeCast.roundMoney(expenseAccounts.values.fold(0.0, (a, b) => a + b));
    final double netProfit = SafeCast.roundMoney(totalRevenue - totalExpense);

    final lines = <JournalEntryLine>[];

    // Close revenue accounts (credit-nature -> debit positive, credit negative contra)
    for (final entry in revenueAccounts.entries) {
      final val = SafeCast.roundMoney(entry.value);
      if (val.abs() >= 0.01) {
        final meta = accountCatalog?[entry.key];
        lines.add(JournalEntryLine(
          accountId: meta?.id ?? entry.key,
          accountCode: meta?.code ?? entry.key,
          accountName: meta?.nameAr ?? entry.key,
          debit: val > 0 ? val : 0.0,
          credit: val < 0 ? val.abs() : 0.0,
          notes: 'إقفال إيراد: ${meta?.nameAr ?? entry.key}',
        ));
      }
    }

    // Close expense/COGS accounts (debit-nature -> credit positive, debit negative contra)
    for (final entry in expenseAccounts.entries) {
      final val = SafeCast.roundMoney(entry.value);
      if (val.abs() >= 0.01) {
        final meta = accountCatalog?[entry.key];
        lines.add(JournalEntryLine(
          accountId: meta?.id ?? entry.key,
          accountCode: meta?.code ?? entry.key,
          accountName: meta?.nameAr ?? entry.key,
          debit: val < 0 ? val.abs() : 0.0,
          credit: val > 0 ? val : 0.0,
          notes: 'إقفال مصروف: ${meta?.nameAr ?? entry.key}',
        ));
      }
    }

    if (netProfit.abs() >= 0.01) {
      // 1) Summarize P&L in Profit/Loss account (Credit when profit, Debit when loss)
      lines.add(JournalEntryLine(
        accountId: profitLossAccountId,
        accountCode: profitLossAccountCode,
        accountName: profitLossAccountName,
        debit: netProfit >= 0 ? 0.0 : netProfit.abs(),
        credit: netProfit >= 0 ? netProfit : 0.0,
        notes: 'ملخص نتيجة العام: ${netProfit >= 0 ? 'ربح' : 'خسارة'}',
      ));

      // 2) Clear Profit/Loss account to Retained Earnings (Debit P&L, Credit RE on profit)
      lines.add(JournalEntryLine(
        accountId: profitLossAccountId,
        accountCode: profitLossAccountCode,
        accountName: profitLossAccountName,
        debit: netProfit >= 0 ? netProfit : 0.0,
        credit: netProfit >= 0 ? 0.0 : netProfit.abs(),
        notes: 'تصفير حساب أرباح وخسائر العام',
      ));
      lines.add(JournalEntryLine(
        accountId: retainedEarningsAccountId,
        accountCode: retainedEarningsAccountCode,
        accountName: retainedEarningsAccountName,
        debit: netProfit >= 0 ? 0.0 : netProfit.abs(),
        credit: netProfit >= 0 ? netProfit : 0.0,
        notes: 'ترحيل صافي نتيجة العام للأرباح المحتجزة',
      ));
    }

    return JournalEntry(
      id: UniqueIdGenerator.next('JE-YEC'),
      entryNumber: 'JE-CLOSE-$year',
      date: DateTime(year, 12, 31),
      statement: 'إقفال السنة المالية $year وترحيل الصافي للأرباح المحتجزة - ربح/خسارة: $netProfit',
      source: EntrySource.yearEndClosing,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      lines: lines,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // 13. BUDGET CONTROL ENTRIES (قيد التحكم في الميزانية)
  // ─────────────────────────────────────────────────────────────────────────────

  static JournalEntry createBudgetCommitmentEntry({
    required String budgetId,
    required String budgetLineId,
    required double amount,
    required String accountId,
    required String accountCode,
    required String accountName,
    required String commitmentAccountId,
    required String commitmentAccountCode,
    required String commitmentAccountName,
    required String branch,
    String? costCenter,
    required String createdBy,
  }) {
    final safeAmt = SafeCast.roundMoney(amount);
    if (safeAmt <= 0) {
      throw Exception('مبلغ التزام الميزانية يجب أن يكون أكبر من الصفر');
    }
    return JournalEntry(
      id: UniqueIdGenerator.next('JE-BUD'),
      entryNumber: 'JE-BUD-$budgetLineId',
      date: DateTime.now(),
      statement: 'التزام ميزانية: $accountName - المبلغ: $safeAmt',
      source: EntrySource.manual,
      status: EntryStatus.posted,
      createdBy: createdBy,
      approvedBy: createdBy,
      postedBy: createdBy,
      branch: branch,
      costCenter: costCenter,
      lines: [
        JournalEntryLine(
          accountId: accountId,
          accountCode: accountCode,
          accountName: accountName,
          debit: safeAmt,
          credit: 0.0,
          costCenterId: costCenter,
          notes: 'مصروف ملتزم به',
        ),
        JournalEntryLine(
          accountId: commitmentAccountId,
          accountCode: commitmentAccountCode,
          accountName: commitmentAccountName,
          debit: 0.0,
          credit: safeAmt,
          costCenterId: costCenter,
          notes: 'التزامات الميزانية',
        ),
      ],
    );
  }
}