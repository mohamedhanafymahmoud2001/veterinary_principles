import 'package:flutter_test/flutter_test.dart';
import 'package:veterinary_principles/models/accounting_models.dart';
import 'package:veterinary_principles/services/accounting_engine.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';

void main() {
  group('Accounting Engine & Provider Tests', () {
    late AccountingProvider provider;

    setUp(() {
      provider = AccountingProvider();
    });

    test('Monthly periods cover the full year once and preserve prior closures', () {
      expect(provider.createMonthlyPeriods(2026), 0);
      expect(provider.createMonthlyPeriods(2028), 12);
      final february = provider.periods.firstWhere((period) => period.id == 'PER-2028-02');
      expect(february.endDate, DateTime(2028, 2, 29));
      provider.closePeriod(february.id);
      expect(provider.createMonthlyPeriods(2028), 0);
      expect(provider.isPeriodClosed(DateTime(2028, 2, 29)), isTrue);
      expect(provider.isPeriodClosed(DateTime(2028, 3)), isFalse);
    });

    test('Annual closing preserves revenue posted in the next fiscal year', () {
      provider.createMonthlyPeriods(2027);
      provider.addJournalEntry(JournalEntry(
        id: 'JE-2027-REV',
        entryNumber: 'JE-2027-REV',
        date: DateTime(2027, 1, 15),
        statement: 'إيراد السنة التالية',
        createdBy: 'Tester',
        status: EntryStatus.posted,
        lines: [
          JournalEntryLine(accountId: 'ACC-111', accountCode: '11101', accountName: 'خزينة', debit: 500, credit: 0),
          JournalEntryLine(accountId: 'ACC-410', accountCode: '410', accountName: 'إيراد', debit: 0, credit: 500),
        ],
      ));

      provider.yearEndClosing(2026, 'Tester');

      expect(provider.getAccountByCode('410')?.balance, 500);
      expect(provider.isPeriodClosed(DateTime(2026, 12, 31)), isTrue);
      expect(provider.isPeriodClosed(DateTime(2027, 1, 15)), isFalse);
    });

    test('1. Chart of Accounts Initialization', () {
      expect(provider.accounts.isNotEmpty, isTrue);
      final mainAssets = provider.getAccountByCode('100');
      expect(mainAssets, isNotNull);
      expect(mainAssets!.nameAr, equals('الأصول'));
    });

    test('2. Validate Balanced Journal Entry (Total Debit == Total Credit)', () {
      final validEntry = JournalEntry(
        id: 'JE-TEST-1',
        entryNumber: 'JE-T1',
        date: DateTime.now(),
        statement: 'قيد متوازن تجريبي',
        createdBy: 'Tester',
        lines: [
          JournalEntryLine(accountId: 'ACC-111', accountCode: '11101', accountName: 'خزينة', debit: 500.0, credit: 0.0),
          JournalEntryLine(accountId: 'ACC-410', accountCode: '410', accountName: 'إيراد', debit: 0.0, credit: 500.0),
        ],
      );

      expect(validEntry.isBalanced, isTrue);
      expect(AccountingEngine.validateJournalEntry(validEntry), isTrue);
    });

    test('3. Reject Unbalanced Journal Entry', () {
      final invalidEntry = JournalEntry(
        id: 'JE-TEST-2',
        entryNumber: 'JE-T2',
        date: DateTime.now(),
        statement: 'قيد غير متوازن',
        createdBy: 'Tester',
        lines: [
          JournalEntryLine(accountId: 'ACC-111', accountCode: '11101', accountName: 'خزينة', debit: 500.0, credit: 0.0),
          JournalEntryLine(accountId: 'ACC-410', accountCode: '410', accountName: 'إيراد', debit: 0.0, credit: 200.0),
        ],
      );

      expect(invalidEntry.isBalanced, isFalse);
      expect(AccountingEngine.validateJournalEntry(invalidEntry), isFalse);
      expect(() => provider.addJournalEntry(invalidEntry), throwsException);
    });

    test('4. Add Receipt Voucher & Verify Auto Journal Posting', () {
      final initialCount = provider.vouchers.length;
      provider.addVoucher(
        FinancialVoucher(
          id: 'VOU-TEST-1',
          voucherNumber: 'REC-TEST-1',
          type: VoucherType.receipt,
          partyName: 'عميل اختبار',
          partyType: 'عميل',
          amount: 1000.0,
          paymentMethod: 'خزينة',
          accountUsed: 'خزينة الفرع الرئيسي',
          accountId: 'ACC-111',
          date: DateTime.now(),
          statement: 'سند قبض اختبار',
          createdBy: 'Tester',
        ),
      );

      expect(provider.vouchers.length, equals(initialCount + 1));
      expect(provider.journalEntries.first.statement, contains('سند قبض اختبار'));
    });

    test('5. Check Trial Balance Balance Status', () {
      expect(provider.isTrialBalanceBalanced, isTrue);
      final report = provider.trialBalanceReport;
      expect(report.isNotEmpty, isTrue);
    });

    test('6. Test Reverse Journal Entry', () {
      final originalCount = provider.journalEntries.length;
      final original = provider.journalEntries.first;
      provider.reverseJournalEntry(original.id, 'Tester', 'خطأ في البيان');

      expect(provider.journalEntries.length, equals(originalCount + 1));
      expect(provider.journalEntries.first.statement, contains('قيد عكسي'));
    });

    test('7. Period Lock Enforcement (Rejects Closed Period Posting)', () {
      final closedDate = DateTime(2026, 3, 15); // Falls inside closed PER-01
      expect(provider.isPeriodClosed(closedDate), isTrue);

      final entryInClosedPeriod = JournalEntry(
        id: 'JE-CLOSED-TEST',
        entryNumber: 'JE-CL-1',
        date: closedDate,
        statement: 'قيد بتاريخ فترة مغلقة',
        createdBy: 'Tester',
        lines: [
          JournalEntryLine(accountId: 'ACC-111', accountCode: '11101', accountName: 'خزينة', debit: 100.0, credit: 0.0),
          JournalEntryLine(accountId: 'ACC-410', accountCode: '410', accountName: 'إيراد', debit: 0.0, credit: 100.0),
        ],
      );

      expect(() => provider.addJournalEntry(entryInClosedPeriod), throwsException);
    });

    test('8. Bulk Depreciation Engine Execution', () {
      final initialJeCount = provider.journalEntries.length;
      provider.runAllDepreciation('مدير الحسابات');

      // Depreciation entries should have been created
      expect(provider.journalEntries.length, greaterThan(initialJeCount));
      expect(provider.journalEntries.first.statement, contains('إهلاك'));
    });

    test('9. Dynamic Income Statement and Balance Sheet Computation', () {
      final inc = provider.dynamicIncomeStatement;
      expect(inc.containsKey('totalRevenues'), isTrue);
      expect(inc.containsKey('totalCogs'), isTrue);
      expect(inc.containsKey('grossProfit'), isTrue);
      expect(inc.containsKey('netProfit'), isTrue);

      final bs = provider.dynamicBalanceSheet;
      expect(bs.containsKey('totalAssets'), isTrue);
      expect(bs.containsKey('totalLiabilities'), isTrue);
      expect(bs.containsKey('totalEquity'), isTrue);
      expect(bs.containsKey('totalLiabilitiesAndEquity'), isTrue);
      expect(bs['totalAssets'], greaterThan(0.0));
    });

    test('10. ZATCA VAT Summary Report', () {
      final vat = provider.vatSummaryReport;
      expect(vat.containsKey('outputVat'), isTrue);
      expect(vat.containsKey('inputVat'), isTrue);
      expect(vat.containsKey('netVatPayable'), isTrue);
    });

    test('11. Inventory Adjustment Journal Entry (Shortage & Surplus)', () {
      final initialJeCount = provider.journalEntries.length;
      final inventoryAcc = provider.getAccountByCode('11401')!;
      final initialBalance = inventoryAcc.balance;

      // Add shortage adjustment of 500 SAR
      provider.addInventoryAdjustment(
        itemName: 'مضاد حيوي أوكسي تتراسيكلين',
        amount: 500.0,
        isShortage: true,
        reason: 'عجز جرد مستودع دوري',
        userId: 'مدير الحسابات',
      );

      expect(provider.journalEntries.length, equals(initialJeCount + 1));
      final lastJe = provider.journalEntries.first;
      expect(lastJe.isBalanced, isTrue);
      expect(lastJe.statement, contains('عجز جرد'));
      expect(inventoryAcc.balance, equals(initialBalance - 500.0));
    });
  });
}
