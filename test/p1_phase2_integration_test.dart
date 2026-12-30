import 'package:flutter_test/flutter_test.dart';
import 'package:veterinary_principles/models/lab_models_enhanced.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';

void main() {
  group('Phase 2 (P1) Cross-Module Integration & Logic Fixes', () {
    test('1. AuthProvider syncStaffAccount creates, updates, and blocks suspended accounts', () async {
      final auth = AuthProvider();
      auth.syncStaffAccount(
        name: 'د. موظف جديد',
        email: 'new.vet@vetprinciples.com',
        phone: '0551122334',
        role: 'طبيب بيطري',
        branch: 'الفرع الرئيسي',
        isActive: true,
      );
      expect(auth.countAccountsWithRole('طبيب بيطري'), greaterThanOrEqualTo(2));

      final loginOk = await auth.login('new.vet@vetprinciples.com', 'Staff@123');
      expect(loginOk, isTrue);

      // Suspending employee blocks login
      auth.syncStaffAccount(
        name: 'د. موظف جديد',
        email: 'new.vet@vetprinciples.com',
        phone: '0551122334',
        role: 'طبيب بيطري',
        branch: 'الفرع الرئيسي',
        isActive: false,
      );
      final suspendedLogin = await auth.login('new.vet@vetprinciples.com', 'Staff@123');
      expect(suspendedLogin, isFalse);
      expect(auth.lastError, contains('موقوف'));
    });

    test('2. FinancialProvider addBankAccount populates standard schema keys & blocks mutating paid payroll', () {
      final fin = FinancialProvider();
      fin.addBankAccount(
        name: 'بنك الإنماء التجاري',
        bankName: 'مصرف الإنماء',
        iban: 'SA1234567890',
        openingBalance: 10000.0,
      );
      final added = fin.bankAccounts.firstWhere((b) => b['name'] == 'بنك الإنماء التجاري');
      expect(added['type'], 'مصرف الإنماء');
      expect(added['accountNo'], 'SA1234567890');

      // Settle payroll from SNB bank account then ensure applyHrAdjustment rejects paid item
      final settled = fin.settleHrPayroll(
        accountUsed: 'البنك الأهلي السعودي (SNB)',
        onlyBranch: 'الكل',
        periodName: 'ديسمبر 2026',
      );
      expect(settled, isNotEmpty);
      final paidEmpName = settled.first['empName'].toString();
      expect(
        () => fin.applyHrAdjustment(
          empName: paidEmpName,
          isBonus: true,
          amount: 500.0,
          category: 'مكافأة',
          notes: 'اختبار بعد الصرف',
          periodName: 'ديسمبر 2026',
        ),
        throwsException,
      );
    });

    test('3. Sick leave does NOT drain annual leave balance', () {
      final fin = FinancialProvider();
      final emp = fin.hrEmployees.first;
      final empId = emp['id'].toString();
      final beforeRem = (emp['remainingDays'] as num).toInt();

      fin.submitLeaveRequest(
        empId: empId,
        leaveType: 'إجازة مرضية',
        startDate: '2026-10-01',
        endDate: '2026-10-03',
        totalDays: 3,
        substituteEmp: 'موظف بديل',
        reason: 'تقرير طبي',
      );
      final reqId = fin.leaveRequests.first['id'].toString();
      fin.processLeaveRequest(reqId: reqId, approve: true, approverNote: 'معتمد');

      final updatedEmp = fin.hrEmployees.firstWhere((e) => e['id'] == empId);
      expect((updatedEmp['remainingDays'] as num).toInt(), beforeRem);
    });

    test('4. AccountingProvider payroll JE respects explicit entryDate (and blocks closed period)', () {
      final acc = AccountingProvider();
      // Closed period (2026-07) must be rejected when entryDate is passed
      expect(
        () => acc.createPayrollJournalEntry(
          periodName: 'يوليو 2026',
          payrollItems: [
            {
              'empId': 'EMP-T0',
              'empName': 'موظف مغلق',
              'basicSalary': 5000.0,
              'allowances': 0.0,
              'overtime': 0.0,
              'bonus': 0.0,
              'socialInsurance': 0.0,
              'deductions': 0.0,
              'netSalary': 5000.0,
            },
          ],
          branch: 'الفرع الرئيسي',
          createdBy: 'HR System',
          entryDate: DateTime(2026, 7, 31),
        ),
        throwsException,
      );

      final periodDate = DateTime(2026, 9, 30);
      acc.createPayrollJournalEntry(
        periodName: 'سبتمبر 2026',
        payrollItems: [
          {
            'empId': 'EMP-T1',
            'empName': 'موظف فترة',
            'basicSalary': 5000.0,
            'allowances': 1000.0,
            'overtime': 0.0,
            'bonus': 0.0,
            'socialInsurance': 450.0,
            'deductions': 0.0,
            'netSalary': 5550.0,
          },
        ],
        branch: 'الفرع الرئيسي',
        createdBy: 'HR System',
        entryDate: periodDate,
      );
      expect(acc.journalEntries.first.date, periodDate);
    });

    test('5. Subscription duration parses 6-month package & respects explicit debt due date', () {
      final vet = VeterinaryProvider();
      final pkg6m = {
        'id': 'PKG-6M',
        'title': 'باقة نصف سنوية',
        'category': 'إبل',
        'price': 1200.0,
        'duration': '6 أشهر',
      };
      vet.activateClientSubscription(
        clientId: 'CL-1001',
        clientName: 'عميل باقة',
        packageData: pkg6m,
        paymentMethod: 'شيك معتمد',
      );
      final sub = vet.clientSubscriptions.first;
      final start = DateTime.parse(sub['startDate'].toString());
      final end = DateTime.parse(sub['endDate'].toString());
      final diffDays = end.difference(start).inDays;
      expect(diffDays, inInclusiveRange(175, 190));

      // Explicit deferred due date reflected in openDebtRecords
      final invId = vet.createDirectInvoice(
        clientName: 'عميل آجل',
        phone: '0559988776',
        animalName: 'ناقة',
        species: 'إبل',
        serviceType: 'كشف',
        items: [
          {'name': 'كشف عام', 'qty': 1, 'unitPrice': 300.0, 'total': 300.0},
        ],
        paymentMethod: 'آجل',
        paidAmount: 0.0,
      );
      vet.setInvoiceDeferredPayment(invId, deferred: true, dueDate: '2026-12-31');
      final debt = vet.openDebtRecords.firstWhere((d) => d['invoiceId'] == invId);
      expect(debt['dueDate'], '2026-12-31');
    });

    test('6. LabReagent isExpiringSoon is false for already-expired reagents', () {
      final expired = LabReagent(
        id: 'R-EXP',
        name: 'كاشف منتهي',
        code: 'EXP-01',
        manufacturer: 'Test',
        lotNumber: 'L1',
        expiryDate: DateTime.now().subtract(const Duration(days: 5)),
        quantityOnHand: 10,
        reorderLevel: 2,
        costPerTest: 5.0,
        compatibleDevices: const [],
        testCodes: const ['CBC'],
        storageCondition: '2-8C',
      );
      expect(expired.isExpired, isTrue);
      expect(expired.isExpiringSoon, isFalse);
    });
  });
}
