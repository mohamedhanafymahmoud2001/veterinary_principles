import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/auth_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/view/erp/pharmacy_orders/pharmacy_invoice_detail_screen.dart';
import 'package:veterinary_principles/view/erp/vet_visits/vet_visits_screen.dart';

void main() {
  group('Reception-only billing permissions & Pharmacist role', () {
    test('Only reception/accountant/admin can collect payments; vet, pharmacist, lab cannot', () async {
      final authProv = AuthProvider();
      final finProv = FinancialProvider();
      final roles = finProv.jobRoles;

      // موظف استقبال -> مسموح له بالتحصيل
      expect(await authProv.login('rec@vetprinciples.com', 'Rec@123'), isTrue);
      expect(authProv.canCollectPayments(roles), isTrue);
      expect(authProv.canAccessRoute('invoices', roles), isTrue);

      // صيدلي -> ممنوع من التحصيل، مسموح له بطلبات وتفاصيل الصيدلية
      authProv.logout();
      expect(await authProv.login('pharm@vetprinciples.com', 'Pharm@123'), isTrue);
      expect(authProv.currentUserRole, 'صيدلي');
      expect(authProv.canCollectPayments(roles), isFalse);
      expect(authProv.canAccessRoute('invoices', roles), isFalse);
      expect(authProv.canAccessRoute('vet_visits', roles), isFalse);
      expect(authProv.canAccessRoute('pharmacy_purchase_orders', roles), isTrue);
      expect(authProv.canAccessRoute('pharmacy_invoice_detail', roles), isTrue);

      // طبيب بيطري -> ممنوع من التحصيل
      authProv.logout();
      expect(await authProv.login('vet@vetprinciples.com', 'Vet@123'), isTrue);
      expect(authProv.canCollectPayments(roles), isFalse);
      expect(authProv.canAccessRoute('invoices', roles), isFalse);

      // فني مختبر -> ممنوع من التحصيل
      authProv.logout();
      expect(await authProv.login('lab@vetprinciples.com', 'Lab@123'), isTrue);
      expect(authProv.canCollectPayments(roles), isFalse);
      expect(authProv.canAccessRoute('invoices', roles), isFalse);
    });
  });

  group('Pharmacy-only reservation & Pharmacist add/edit/delete medication sync', () {
    test('Pharmacist can add, edit, delete treatments on a pharmacy-only order and sync linked invoice', () {
      final vetProv = VeterinaryProvider();

      // 1. الاستقبال يفتح فاتورة فارغة لحجز «خدمة الصيدلية فقط» ويُنشئ طلب صيدلية مفتوح تلقائياً
      final invId = vetProv.createDirectInvoice(
        clientName: 'سعد العتيبي',
        phone: '0551112223',
        animalName: 'ناقة وضحى',
        species: 'إبل',
        serviceType: 'خدمة الصيدلية',
        items: const [],
      );
      final orderId = vetProv.ensurePharmacyOrderForReservation(
        bookingNo: '#9901',
        clientName: 'سعد العتيبي',
        phone: '0551112223',
        animalName: 'ناقة وضحى',
        species: 'إبل',
        linkedInvoiceId: invId,
        isPharmacyOnly: true,
      );

      // لا يمكن الصرف قبل إضافة علاج
      final emptyDispense = vetProv.dispensePharmacyOrder(orderId);
      expect(emptyDispense['ok'], isFalse);

      // 2. الصيدلي يضيف علاج أول مباشرة بدون مرور على الطبيب
      final stockItem = vetProv.pharmacyInventoryList.first;
      final medName = stockItem['name'].toString();
      final addRes = vetProv.addMedicineToPharmacyOrder(orderId, {
        'name': medName,
        'sku': stockItem['sku'],
        'barcode': stockItem['barcode'],
        'qty': 2,
        'unitPrice': 100.0,
        'total': 200.0,
        'dosageInstructions': '5 مل يومياً',
      });
      expect(addRes['ok'], isTrue);

      var inv = vetProv.findInvoiceById(invId)!;
      expect(inv['subtotal'], 200.0);
      expect(inv['taxAmount'], 30.0);
      expect(inv['grandTotal'], 230.0);
      expect(inv['paymentStatus'], 'غير مدفوعة');
      expect(inv['workflowStatus'], 'جاهزة للتحصيل');

      // 3. الصيدلي يعدّل الكمية إلى 3 بسعر 120 ر.س
      final editRes = vetProv.updateMedicineInPharmacyOrder(
        orderId,
        0,
        qty: 3,
        unitPrice: 120.0,
        dosageInstructions: '10 مل صباحاً ومساءً',
      );
      expect(editRes['ok'], isTrue);

      inv = vetProv.findInvoiceById(invId)!;
      expect(inv['subtotal'], 360.0);
      expect(inv['taxAmount'], 54.0);
      expect(inv['grandTotal'], 414.0);

      // 4. الصيدلي يضيف علاج ثانٍ ثم يحذف الأول
      final addRes2 = vetProv.addMedicineToPharmacyOrder(orderId, {
        'name': 'فيتامين هـ سيلينيوم',
        'qty': 1,
        'unitPrice': 80.0,
        'total': 80.0,
      });
      expect(addRes2['ok'], isTrue);
      expect(vetProv.findInvoiceById(invId)!['subtotal'], 440.0);

      final delRes = vetProv.removeMedicineFromPharmacyOrder(orderId, 0);
      expect(delRes['ok'], isTrue);

      inv = vetProv.findInvoiceById(invId)!;
      expect(inv['subtotal'], 80.0);
      expect(inv['taxAmount'], 12.0);
      expect(inv['grandTotal'], 92.0);

      // 5. الصيدلي يصرف الطلب بدون تحصيل مالي -> الفاتورة تظل غير مدفوعة حتى يحصّلها الاستقبال
      final dispRes = vetProv.dispensePharmacyOrder(orderId);
      expect(dispRes['ok'], isTrue);
      inv = vetProv.findInvoiceById(invId)!;
      expect(inv['paymentStatus'], 'غير مدفوعة');

      // 6. الاستقبال يحصّل الفاتورة
      vetProv.collectInvoicePayment(invId, 92.0, 'كاش');
      inv = vetProv.findInvoiceById(invId)!;
      expect(inv['paymentStatus'], 'مدفوعة');
      expect(inv['remainingAmount'], 0.0);
    });
  });

  group('UI workflow checks', () {
    testWidgets('VetVisitsScreen excludes pharmacy-only reservations and shows clinic reservations', (tester) async {
      final vetProv = VeterinaryProvider();
      vetProv.addReservationVisit({
        'id': 8801,
        'customerName': 'عميل صيدلية فقط',
        'phone': '0500001111',
        'animal': 'ناقة',
        'species': 'إبل',
        'services': ['خدمة الصيدلية'],
        'service': 'الصيدلية',
        'status': 'تم الحضور',
      });
      vetProv.addReservationVisit({
        'id': 8802,
        'customerName': 'عميل عيادة بيطرية',
        'phone': '0500002222',
        'animal': 'حصان',
        'species': 'خيول',
        'services': ['خدمة العيادة'],
        'service': 'العيادة',
        'status': 'تم الحضور',
      });

      await tester.pumpWidget(
        ChangeNotifierProvider<VeterinaryProvider>.value(
          value: vetProv,
          child: const MaterialApp(
            home: Scaffold(body: VetVisitsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('عميل صيدلية فقط'), findsNothing);
      expect(find.textContaining('عميل عيادة بيطرية'), findsOneWidget);
    });

    testWidgets('PharmacyInvoiceDetailScreen shows add-medicine button and no payment dropdown on dispense', (tester) async {
      final vetProv = VeterinaryProvider();
      final invId = vetProv.createDirectInvoice(
        clientName: 'خالد الحربي',
        phone: '0540009999',
        animalName: 'صقر حر',
        species: 'صقور',
        serviceType: 'خدمة الصيدلية',
        items: const [],
      );
      final orderId = vetProv.ensurePharmacyOrderForReservation(
        bookingNo: '#7701',
        clientName: 'خالد الحربي',
        phone: '0540009999',
        animalName: 'صقر حر',
        species: 'صقور',
        linkedInvoiceId: invId,
        isPharmacyOnly: true,
      );
      vetProv.addMedicineToPharmacyOrder(orderId, {
        'name': 'فيتامين د3',
        'qty': 1,
        'unitPrice': 50.0,
        'total': 50.0,
      });
      final order = vetProv.findPharmacyOrderByInvoiceId(invId)!;

      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<VeterinaryProvider>.value(value: vetProv),
            ChangeNotifierProvider<AccountingProvider>(create: (_) => AccountingProvider()),
            ChangeNotifierProvider<FinancialProvider>(create: (_) => FinancialProvider()),
            ChangeNotifierProvider<LabProvider>(create: (_) => LabProvider()),
          ],
          child: MaterialApp(
            home: PharmacyInvoiceDetailScreen(
              orderData: order,
              onBack: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إضافة علاج للفاتورة'), findsOneWidget);

      await tester.tap(find.text('صرف الفاتورة'));
      await tester.pumpAndSettle();

      // لا يوجد اختيار طريقة تحصيل في نافذة الصرف بالصيدلية
      expect(find.text('طريقة التحصيل / السداد'), findsNothing);
      expect(find.textContaining('التحصيل المالي يتم عبر الاستقبال فقط'), findsOneWidget);
    });
  });
}
