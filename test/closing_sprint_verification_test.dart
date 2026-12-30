import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/language_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/view/portofolio/profile/profile_screen.dart';

void main() {
  group('Closing Sprint Verification Tests (HR, Online Booking, Portal)', () {
    test('1. FinancialProvider prevents duplicate attendance on same date and overlapping leave requests', () {
      final fin = FinancialProvider();
      final emp = fin.hrEmployees.first;
      final empId = emp['id'].toString();
      final targetDate = DateTime(2026, 11, 15);

      fin.addAttendanceLog(
        empQuery: empId,
        checkIn: '08:00 ص',
        checkOut: '04:00 م',
        status: 'حاضر',
        notes: 'أول تسجيل',
        date: targetDate,
      );
      expect(
        () => fin.addAttendanceLog(
          empQuery: empId,
          checkIn: '08:05 ص',
          checkOut: '04:00 م',
          status: 'متأخر',
          notes: 'تسجيل مكرر',
          date: targetDate,
        ),
        throwsException,
      );

      fin.submitLeaveRequest(
        empId: empId,
        leaveType: 'إجازة سنوية',
        startDate: '2026-11-20',
        endDate: '2026-11-25',
        totalDays: 6,
        substituteEmp: 'بديل',
        reason: 'إجازة سنوية',
      );
      expect(
        () => fin.submitLeaveRequest(
          empId: empId,
          leaveType: 'إجازة مرضية',
          startDate: '2026-11-22',
          endDate: '2026-11-24',
          totalDays: 3,
          substituteEmp: 'بديل',
          reason: 'متداخلة',
        ),
        throwsException,
      );
    });

    test('2. applyHrAdjustment leaves no phantom ledger entry when period is already paid', () {
      final fin = FinancialProvider();
      final settled = fin.settleHrPayroll(
        accountUsed: 'البنك الأهلي السعودي (SNB)',
        onlyBranch: 'الكل',
        periodName: 'نوفمبر 2026',
      );
      final empName = settled.first['empName'].toString();
      final beforeLedgerCount = fin.hrAdjustmentsLedger.length;
      expect(
        () => fin.applyHrAdjustment(
          empName: empName,
          isBonus: true,
          amount: 250.0,
          category: 'مكافأة',
          notes: 'يجب رفضها',
          periodName: 'نوفمبر 2026',
        ),
        throwsException,
      );
      expect(fin.hrAdjustmentsLedger.length, beforeLedgerCount);
    });

    test('3. AuthProvider adminResetStaffPassword updates password and deactivateStaffAccount logs out active user', () async {
      final auth = AuthProvider();
      auth.syncStaffAccount(
        name: 'موظف اختبار إقفال',
        email: 'close.staff@vetprinciples.com',
        phone: '0550011223',
        role: 'موظف استقبال',
        branch: 'الفرع الرئيسي',
        isActive: true,
      );
      final resetOk = auth.adminResetStaffPassword('close.staff@vetprinciples.com', 'NewPass@2026');
      expect(resetOk, isTrue);

      final loginOk = await auth.login('close.staff@vetprinciples.com', 'NewPass@2026');
      expect(loginOk, isTrue);
      expect(auth.isAuthenticated, isTrue);

      auth.deactivateStaffAccount('close.staff@vetprinciples.com');
      expect(auth.isAuthenticated, isFalse);
    });

    testWidgets('4. ProfileScreen renders 4-tab client portal cleanly', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final auth = AuthProvider();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider(create: (_) => LanguageProvider()),
            ChangeNotifierProvider(create: (_) => VeterinaryProvider()),
            ChangeNotifierProvider(create: (_) => LabProvider()),
            ChangeNotifierProvider(create: (_) => WebsiteSettingsProvider()),
          ],
          child: const MaterialApp(home: ProfileScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('بوابة متابعة العميل'), findsOneWidget);
      expect(find.textContaining('حجوزاتي'), findsOneWidget);
      expect(find.textContaining('فواتيري'), findsOneWidget);
      expect(find.textContaining('نتائج المختبر'), findsOneWidget);
      expect(find.textContaining('حيواناتي'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 300));
    });
  });
}
