import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/section_header.dart';
import 'package:veterinary_principles/models/accounting_models.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/language_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/view/portofolio/profile/profile_screen.dart';

void main() {
  group('Phase 4 Local-Data Backend & Portfolio Sync Tests', () {
    test('1. buildCtaContacts uses live WebsiteSettingsProvider contacts when provided', () {
      final live = [
        {'type': 'هاتف', 'label': 'خط ساخن', 'value': '920001234'},
        {'type': 'email', 'label': 'دعم', 'value': 'support@vet.sa'},
      ];
      final items = buildCtaContacts(liveContacts: live);
      expect(items.length, 2);
      expect(items.first.value, '920001234');
      expect(items.last.value, 'support@vet.sa');
    });

    test('2. AccountingProvider reconcileAllPendingBankLines reconciles unmatched bank lines', () {
      final acc = AccountingProvider();
      final unmatchedBefore = acc.bankStatements
          .expand((s) => s.lines)
          .where((l) => l.status == ReconciliationStatus.unreconciled)
          .length;
      final reconciled = acc.reconcileAllPendingBankLines();
      expect(reconciled, unmatchedBefore);
      final unmatchedAfter = acc.bankStatements
          .expand((s) => s.lines)
          .where((l) => l.status == ReconciliationStatus.unreconciled)
          .length;
      expect(unmatchedAfter, 0);
    });

    test('3. VeterinaryProvider recordPurchaseReturn deducts Main Warehouse qty & validates stock', () {
      final vet = VeterinaryProvider();
      final firstItem = vet.mainWarehouseInventoryList.first;
      final sku = firstItem['sku'].toString();
      final beforeQty = (firstItem['mainQty'] as num).toInt();

      final ret = vet.recordPurchaseReturn(
        skuOrName: sku,
        returnQty: 2,
        supplierName: 'محمد خالد أبو السعود',
      );
      expect(ret['ok'], isTrue);
      expect(ret['qty'], 2);
      expect((vet.mainWarehouseInventoryList.firstWhere((i) => i['sku'] == sku)['mainQty'] as num).toInt(), beforeQty - 2);

      // Returning more than available must throw
      expect(
        () => vet.recordPurchaseReturn(
          skuOrName: sku,
          returnQty: beforeQty + 50,
          supplierName: 'محمد خالد أبو السعود',
        ),
        throwsException,
      );
    });

    testWidgets('4. ProfileScreen renders live appointments without hardcoded dummy items', (tester) async {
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
      // Hardcoded dummy 'فحص دوري - ريان' must no longer appear
      expect(find.text('فحص دوري - ريان'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 300));
    });
  });
}
