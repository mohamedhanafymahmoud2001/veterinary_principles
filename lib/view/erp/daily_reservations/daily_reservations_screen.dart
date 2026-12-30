import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/invoice_journey_tracker.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class DailyReservationsScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> visitData)? onOpenVisit;
  final void Function(
    String route, {
    Map<String, dynamic>? visitData,
    Map<String, dynamic>? pharmacyOrder,
  })? onNavigateToModule;

  const DailyReservationsScreen({
    super.key,
    this.onOpenVisit,
    this.onNavigateToModule,
  });

  @override
  State<DailyReservationsScreen> createState() => _DailyReservationsScreenState();
}

class _DailyReservationsScreenState extends State<DailyReservationsScreen> {
  String _selectedStatusFilter = 'all'; // 'all', 'pending', 'checked_in'
  String _selectedServiceFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Reservation Details Modal
  void _showReservationDetailsDialog(Map<String, dynamic> item) {
    final int animalCount = item['animalCount'] ?? 1;
    final String selectionMode = item['selectionMode'] ?? 'single';
    final bool isCheckedIn = item['status'] == 'تم الحضور';
    final bool isCancelled = item['status'] == 'ملغي' || item['status'] == 'ملغاة';
    final List<String> servicesList = (item['services'] as List?)?.map((e) => e.toString()).toList() ?? const <String>[];
    final bool hasClinic = servicesList.any((s) => s.contains('عيادة') || s.contains('كشف') || s.contains('عملي'));
    final bool hasLab = servicesList.any((s) => s.contains('مختبر') || s.contains('تحل'));
    final bool hasPharmacy = servicesList.any((s) => s.contains('صيدل') || s.contains('دوا'));

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 540),
            padding: const EdgeInsets.all(24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const Text(
                          'تفاصيل الحجز والتوجيه :',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (!isCheckedIn && !isCancelled)
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _showCheckInModal(item);
                                },
                                icon: const Icon(Icons.how_to_reg_rounded, size: 16),
                                label: const Text(
                                  'إثبات الحضور وتوجيه العميل',
                                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1B7A32),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                ),
                              )
                            else ...[
                              if (hasClinic && widget.onOpenVisit != null)
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    widget.onOpenVisit?.call(item);
                                  },
                                  icon: const Icon(Icons.medical_services_outlined, size: 15),
                                  label: const Text('التوجه للعيادة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  ),
                                ),
                              if (hasClinic && widget.onNavigateToModule != null)
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    widget.onNavigateToModule!('surgeries', visitData: item);
                                  },
                                  icon: const Icon(Icons.healing_outlined, size: 15),
                                  label: const Text('العمليات والولادة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold)),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF7A0C0C),
                                    side: const BorderSide(color: Color(0xFF7A0C0C)),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  ),
                                ),
                              if (hasLab && widget.onNavigateToModule != null)
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    widget.onNavigateToModule!('lab_reception');
                                  },
                                  icon: const Icon(Icons.biotech_outlined, size: 15),
                                  label: const Text('التوجه للمختبر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E3A8A),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  ),
                                ),
                              if (hasPharmacy && widget.onNavigateToModule != null)
                                ElevatedButton.icon(
                                  onPressed: () {
                                    final vetProv = context.read<VeterinaryProvider>();
                                    final invId = (item['linkedInvoiceId'] ?? '').toString();
                                    final existingOrder = invId.isNotEmpty
                                        ? vetProv.findPharmacyOrderByInvoiceId(invId)
                                        : null;
                                    Navigator.pop(ctx);
                                    if (existingOrder != null) {
                                      widget.onNavigateToModule!(
                                        'pharmacy_invoice_detail',
                                        pharmacyOrder: existingOrder,
                                      );
                                    } else {
                                      widget.onNavigateToModule!('pharmacy_purchase_orders');
                                    }
                                  },
                                  icon: const Icon(Icons.local_pharmacy_outlined, size: 15),
                                  label: const Text('التوجه للصيدلية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0F6224),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  ),
                                ),
                            ],
                            InkWell(
                              onTap: () => Navigator.pop(ctx),
                              borderRadius: BorderRadius.circular(20),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(Icons.close, color: Colors.grey[600], size: 20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 1. حالة الحجز
                    _buildDetailsLabel('حالة الحجز :'),
                    _buildDetailsBox(item['status'] ?? 'معلق'),
                    const SizedBox(height: 12),

                    // 2. العميل
                    _buildDetailsLabel('العميل :'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFE5E7EB),
                            ),
                            child: const Icon(Icons.person, color: AppColors.textGray, size: 24),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['customerName'] ?? 'محمد خالد ابن سلمان',
                                  style: const TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item['phone'] ?? '0500000000',
                                  style: const TextStyle(
                                    fontFamily: 'TajawalR',
                                    fontSize: 11,
                                    color: AppColors.textGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'رقم الحجز : #${item['id']}',
                            style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 3. تحديد الحيوان / القطيع المعني
                    _buildDetailsLabel('تحديد الحيوان / القطيع في الفاتورة :'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: selectionMode == 'single' ? const Color(0xFFF8F9FA) : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: selectionMode == 'single' ? const Color(0xFFE5E7EB) : Colors.amber.shade300),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: const Color(0xFFE5E7EB)),
                            ),
                            child: Icon(
                              selectionMode == 'single' ? Icons.pets : (selectionMode == 'quantity' ? Icons.groups_rounded : Icons.select_all_rounded),
                              color: const Color(0xFF8B1E24),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['animal'] ?? 'حيوان',
                                  style: const TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  selectionMode == 'single'
                                      ? 'حيوان فردي محدد (${item['species'] ?? VeterinaryProvider.inferSpeciesFromText((item['animal'] ?? '').toString())})'
                                      : (selectionMode == 'quantity' || selectionMode == 'herd'
                                          ? 'دفعة قطيع (${item['species'] ?? VeterinaryProvider.inferSpeciesFromText((item['animal'] ?? '').toString())} - عدد: $animalCount رأس)'
                                          : 'شامل جميع حيوانات العميل المسجلة ($animalCount رؤوس)'),
                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'الكمية: $animalCount',
                              style: const TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 4. الخدمات والتسعير بالفاتورة
                    _buildDetailsLabel('حالة الخدمات والتسعير بعد التنفيذ :'),
                    Builder(
                      builder: (detCtx) {
                        final vetProv = detCtx.watch<VeterinaryProvider>();
                        final linkedInvId = (item['linkedInvoiceId'] ?? '').toString();
                        final linkedInv = linkedInvId.isNotEmpty ? vetProv.findInvoiceById(linkedInvId) : null;
                        final invItems = (linkedInv?['items'] as List?) ?? const [];
                        final completedActions = List<String>.from(linkedInv?['completedActions'] as List? ?? const []);
                        final double totalAmt = (linkedInv?['grandTotal'] as num?)?.toDouble() ?? 0.0;
                        final double remainingAmt = (linkedInv?['remainingAmount'] as num?)?.toDouble() ?? totalAmt;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (linkedInvId.isNotEmpty) ...[
                              ServicePendingAlertsBanner(
                                invoiceId: linkedInvId,
                                highlightStageKey: 'reception',
                              ),
                              const SizedBox(height: 8),
                            ],
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('الخدمات المحددة للتوجيه:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          (item['services'] as List? ?? ['خدمة العيادة']).join(' - '),
                                          style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.primary),
                                          textAlign: TextAlign.end,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (completedActions.isNotEmpty) ...[
                                    const Divider(height: 12),
                                    const Text('الخدمات والعمليات المكتملة:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF0F6224))),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: completedActions
                                          .map((act) => Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFDCFCE7),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text('✓ $act', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: Color(0xFF166534))),
                                              ))
                                          .toList(),
                                    ),
                                  ],
                                  const Divider(height: 12),
                                  if (invItems.isEmpty)
                                    const Text(
                                      'بانتظار إتمام الخدمات وتسعيرها في الأقسام المختصة — لا توجد أسعار مسبقة قبل تنفيذ الخدمة.',
                                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF475569)),
                                    )
                                  else ...[
                                    ...invItems.take(5).map((it) => Padding(
                                          padding: const EdgeInsets.only(bottom: 3),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '• ${it['name'] ?? '-'} (×${it['qty'] ?? 1})',
                                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                '${((it['total'] as num?) ?? 0).toStringAsFixed(0)} ر.س',
                                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark),
                                              ),
                                            ],
                                          ),
                                        )),
                                    const Divider(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Expanded(child: Text('إجمالي الفاتورة النهائية (شامل الضريبة):', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                        const SizedBox(width: 8),
                                        Text('${totalAmt.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AppColors.primary)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Text('حالة السداد: ${linkedInv?['paymentStatus'] ?? 'غير مدفوعة'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                        Text('المتبقي: ${remainingAmt.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: remainingAmt > 0 ? Colors.red.shade700 : Colors.green.shade700)),
                                      ],
                                    ),
                                  ],
                                  if (linkedInvId.isNotEmpty) ...[
                                    const Divider(height: 12),
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          'رقم الفاتورة المربوطة: $linkedInvId',
                                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF15803D)),
                                        ),
                                        TextButton.icon(
                                          onPressed: () {
                                            if (linkedInv != null) {
                                              Navigator.pop(ctx);
                                              showInvoiceJourneyDialog(context, invoice: linkedInv);
                                            }
                                          },
                                          icon: const Icon(Icons.route_outlined, size: 15),
                                          label: const Text('تتبع مسار الفاتورة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if ((item['notes']?.toString().trim().isNotEmpty ?? false) ||
                                      item['source'] == 'web' ||
                                      (item['id']?.toString().startsWith('WEB-') ?? false)) ...[
                                    const Divider(height: 12),
                                    Row(
                                      children: [
                                        if (item['source'] == 'web' ||
                                            (item['id']?.toString().startsWith('WEB-') ?? false))
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            margin: const EdgeInsets.only(left: 8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE0F2FE),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              '🌐 حجز إلكتروني',
                                              style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: Color(0xFF0369A1)),
                                            ),
                                          ),
                                        if ((item['branch']?.toString().isNotEmpty ?? false) ||
                                            (item['time']?.toString().isNotEmpty ?? false))
                                          Expanded(
                                            child: Text(
                                              '${item['branch'] ?? ''} ${item['time'] ?? ''}'.trim(),
                                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textGray),
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (item['notes']?.toString().trim().isNotEmpty ?? false) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        'ملاحظات العميل: ${item['notes']}',
                                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textDark),
                                      ),
                                    ],
                                  ],
                                  if (item['status'] != 'ملغي' && item['status'] != 'ملغاة') ...[
                                    const Divider(height: 12),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton.icon(
                                        onPressed: () {
                                          vetProv.cancelReservation(item['id'], reason: 'إلغاء من شاشة الحجوزات اليومية');
                                          Navigator.pop(ctx);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('تم إلغاء الحجز بنجاح'),
                                              backgroundColor: Colors.orange,
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                                        label: const Text('إلغاء الحجز', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Colors.red)),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildDetailsLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'TajawalM',
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF8B1E24),
        ),
      ),
    );
  }


  Widget _buildDetailsBox(String text, {TextAlign textAlign = TextAlign.start}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'TajawalR',
          fontSize: 13,
          color: AppColors.textDark,
        ),
        textAlign: textAlign,
      ),
    );
  }


  // Check-in Modal: confirm attendance & select one or more service departments (without premature dummy fees)
  void _showCheckInModal(Map<String, dynamic> reservation) {
    final existingServices = (reservation['services'] as List?)?.map((e) => e.toString()).toList() ?? const <String>[];
    bool pharmacyService = existingServices.any((s) => s.contains('صيدل'));
    bool labService = existingServices.any((s) => s.contains('مختبر') || s.contains('تحل'));
    bool clinicService = existingServices.isEmpty || existingServices.any((s) => s.contains('عيادة') || s.contains('كشف'));

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          backgroundColor: Colors.white,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            padding: const EdgeInsets.all(24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'إثبات حضور وتحديد الخدمة :',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.grey[600], size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'العميل: ${reservation['customerName']}',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الحيوان / القطيع بالفاتورة: ${reservation['animal']}',
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'تحديد الخدمات المطلوبة :',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B1E24),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildServiceCheckbox(
                    title: 'خدمة الصيدلية البيطرية',
                    value: pharmacyService,
                    onChanged: (v) => setModalState(() => pharmacyService = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  _buildServiceCheckbox(
                    title: 'خدمة المختبر LIS (تحاليل)',
                    value: labService,
                    onChanged: (v) => setModalState(() => labService = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  _buildServiceCheckbox(
                    title: 'خدمة العيادة (كشف طبي)',
                    value: clinicService,
                    onChanged: (v) => setModalState(() => clinicService = v ?? false),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: () {
                        final vetProv = context.read<VeterinaryProvider>();
                        final labProv = context.read<LabProvider>();
                        final profile = VeterinaryProvider.resolveVisitPatientProfile(reservation, vetProv: vetProv);
                        final int headCount = ((profile['headCount'] as num?) ?? 1).toInt().clamp(1, 100000);
                        final String mappedScope = profile['animalScope'].toString();
                        final animalName = profile['animalName'].toString();
                        final resolvedSpecies = profile['species'].toString();
                        final resolvedBreed = profile['breed'].toString();
                        final resolvedAge = profile['age'].toString();
                        final resolvedGender = profile['gender'].toString();
                        final resolvedWeight = profile['weight'].toString();
                        final clientName = reservation['customerName']?.toString() ?? 'عميل';
                        final clientPhone = reservation['phone']?.toString() ?? '-';

                        final selected = <String>[];
                        if (clinicService) selected.add('خدمة العيادة');
                        if (labService) selected.add('خدمة المختبر');
                        if (pharmacyService) selected.add('خدمة الصيدلية');
                        if (selected.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('يرجى تحديد خدمة واحدة على الأقل للتوجيه'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        final serviceSummary = selected.join(' + ');

                        String invId = (reservation['linkedInvoiceId'] ?? '').toString();
                        if (invId.isEmpty) {
                          // فتح ملف فاتورة قيد الخدمة بصفر رسوم مسبقة لحين إتمام الكشف/العملية/التحليل/الصيدلية
                          invId = vetProv.createDirectInvoice(
                            clientName: clientName,
                            phone: clientPhone,
                            animalName: animalName,
                            species: resolvedSpecies,
                            serviceType: serviceSummary,
                            items: const [],
                            notes: 'ملف إثبات حضور حجز رقم #${reservation['id']} (بانتظار إتمام الخدمات)',
                            animalScope: mappedScope,
                            headCount: headCount,
                          );
                        } else {
                          final existingInv = vetProv.findInvoiceById(invId);
                          if (existingInv != null) {
                            existingInv['serviceType'] = serviceSummary;
                            existingInv['species'] = resolvedSpecies;
                          }
                        }

                        vetProv.updateReservationCheckIn(
                          reservationId: reservation['id'],
                          services: selected,
                          linkedInvoiceId: invId,
                        );

                        if (pharmacyService && invId.isNotEmpty) {
                          vetProv.ensurePharmacyOrderForReservation(
                            bookingNo: '#${reservation['id']}',
                            clientName: clientName,
                            phone: clientPhone,
                            animalName: animalName,
                            species: resolvedSpecies,
                            breed: resolvedBreed,
                            linkedInvoiceId: invId,
                            animalScope: mappedScope,
                            headCount: headCount,
                            isPharmacyOnly: !clinicService && !labService,
                          );
                        }

                        if (!labService && invId.isNotEmpty) {
                          labProv.removePlaceholderOrdersForInvoice(invId);
                        }
                        if (labService && !labProv.orders.any((o) => o.invoiceId == invId)) {
                          final now = DateTime.now();
                          labProv.addOrder(
                            LabSampleOrder(
                              id: UniqueIdGenerator.next('LAB'),
                              barcode: UniqueIdGenerator.next('SMP-${now.year}'),
                              invoiceId: invId,
                              patientName: animalName,
                              speciesOrType: resolvedSpecies,
                              doctorName: 'د. الاستقبال',
                              testCategory: 'تحاليل الحجز اليومي (LIS)',
                              deviceName: 'Mindray BC-5000 Vet',
                              orderDate: now,
                              status: SampleStatus.pendingDevice,
                              results: [],
                              testPrice: 0.0,
                              patientInfo: VetPatientInfo(
                                animalName: animalName,
                                species: resolvedSpecies,
                                breed: resolvedBreed.isNotEmpty ? resolvedBreed : 'غير محدد',
                                age: resolvedAge.isNotEmpty ? resolvedAge : (headCount > 1 ? '$headCount رأس' : 'غير محدد'),
                                gender: resolvedGender.isNotEmpty ? resolvedGender : (headCount > 1 ? 'مختلط / قطيع' : 'غير محدد'),
                                weight: resolvedWeight.isNotEmpty ? resolvedWeight : '-',
                                region: 'حفر الباطن',
                                animalScope: mappedScope,
                                headCount: headCount,
                              ),
                            ),
                            customerName: clientName,
                            customerPhone: clientPhone,
                            paymentStatus: 'قيد الدفع',
                            sourceMode: 'حجز استقبال',
                          );
                        }
                        final updatedRes = vetProv.findReservationByInvoiceId(invId) ?? reservation;
                        Navigator.pop(ctx);
                        _showPostCheckInRoutingDialog(
                          reservation: updatedRes,
                          invoiceId: invId,
                          headCount: headCount,
                          clinicSelected: clinicService,
                          labSelected: labService,
                          pharmacySelected: pharmacyService,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B1E24),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'إثبات الحضور وبدء الخدمة',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  void _showPostCheckInRoutingDialog({
    required Map<String, dynamic> reservation,
    required String invoiceId,
    required int headCount,
    required bool clinicSelected,
    required bool labSelected,
    required bool pharmacySelected,
  }) {
    final chosenLabels = <String>[
      if (clinicSelected) 'العيادة البيطرية',
      if (labSelected) 'المختبر البيطري',
      if (pharmacySelected) 'الصيدلية البيطرية',
    ];
    showDialog(
      context: context,
      builder: (dlgCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Color(0xFF0F6224)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تم إثبات الحضور وتوجيه العميل',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 15),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ملف الطلب المفتوح: #$invoiceId ($headCount رأس)\nالخدمات المختارة: ${chosenLabels.join(" + ")}',
                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              const Text(
                'اختر القسم الذي تريد التوجه إليه الآن (سيتم تسعير الفاتورة وإظهارها في التحصيل بعد إتمام الخدمات):',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (clinicSelected && widget.onOpenVisit != null)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(dlgCtx);
                        widget.onOpenVisit?.call(reservation);
                      },
                      icon: const Icon(Icons.medical_services_outlined, size: 16),
                      label: const Text('التوجه للعيادة البيطرية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    ),
                  if (clinicSelected && widget.onNavigateToModule != null)
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(dlgCtx);
                        widget.onNavigateToModule!('surgeries', visitData: reservation);
                      },
                      icon: const Icon(Icons.healing_outlined, size: 16),
                      label: const Text('قسم العمليات والولادة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                    ),
                  if (labSelected && widget.onNavigateToModule != null)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(dlgCtx);
                        widget.onNavigateToModule!('lab_reception');
                      },
                      icon: const Icon(Icons.biotech_outlined, size: 16),
                      label: const Text('التوجه للمختبر البيطري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                    ),
                  if (pharmacySelected && widget.onNavigateToModule != null)
                    ElevatedButton.icon(
                      onPressed: () {
                        final vetProv = context.read<VeterinaryProvider>();
                        final pharmOrder = vetProv.findPharmacyOrderByInvoiceId(invoiceId);
                        Navigator.pop(dlgCtx);
                        if (pharmOrder != null) {
                          widget.onNavigateToModule!(
                            'pharmacy_invoice_detail',
                            pharmacyOrder: pharmOrder,
                          );
                        } else {
                          widget.onNavigateToModule!('pharmacy_purchase_orders');
                        }
                      },
                      icon: const Icon(Icons.local_pharmacy_outlined, size: 16),
                      label: const Text('التوجه للصيدلية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dlgCtx),
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCheckbox({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 13,
            color: AppColors.textDark,
          ),
        ),
        activeColor: const Color(0xFF8B1E24),
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
      ),
    );
  }


  // Launch Multi-Step Create Reservation Wizard
  void _showCreateReservationWizard() {
    final vetProv = context.read<VeterinaryProvider>();
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => _CreateReservationWizardDialog(
        customers: vetProv.clientsList,
        onReservationCreated: (newRes) {
          context.read<VeterinaryProvider>().addReservationVisit(newRes);
        },
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final reservations = context.watch<VeterinaryProvider>().reservationsVisitsList;
    final int pendingCount = reservations.where((r) => r['status'] == 'معلق' || r['status'] == 'لم يتم الحضور').length;
    final int checkedInCount = reservations.where((r) => r['status'] == 'تم الحضور').length;
    final int cancelledCount = reservations.where((r) => r['status'] == 'ملغي' || r['status'] == 'ملغاة').length;

    final filtered = reservations.where((res) {
      if (_selectedStatusFilter == 'pending' && res['status'] != 'معلق' && res['status'] != 'لم يتم الحضور') {
        return false;
      }
      if (_selectedStatusFilter == 'checked_in' && res['status'] != 'تم الحضور') {
        return false;
      }
      if (_selectedStatusFilter == 'cancelled' && res['status'] != 'ملغي' && res['status'] != 'ملغاة') {
        return false;
      }
      if (_selectedServiceFilter != 'all') {
        final servicesStr = '${(res['services'] as List? ?? []).join(' ')} ${res['service'] ?? ''}';
        if (_selectedServiceFilter == 'clinic' &&
            !(servicesStr.contains('العيادة') || servicesStr.contains('عيادة') || servicesStr.contains('كشف') || servicesStr.contains('الفحص'))) {
          return false;
        }
        if (_selectedServiceFilter == 'lab' &&
            !(servicesStr.contains('المختبر') || servicesStr.contains('مختبر') || servicesStr.contains('تحليل') || servicesStr.contains('مالطية'))) {
          return false;
        }
        if (_selectedServiceFilter == 'pharmacy' &&
            !(servicesStr.contains('الصيدلية') || servicesStr.contains('صيدل') || servicesStr.contains('دواء'))) {
          return false;
        }
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        if (!(res['customerName']?.toString().toLowerCase() ?? '').contains(q) &&
            !(res['phone']?.toString().toLowerCase() ?? '').contains(q) &&
            !(res['animal']?.toString().toLowerCase() ?? '').contains(q) &&
            !(res['id']?.toString().toLowerCase() ?? '').contains(q) &&
            !(res['linkedInvoiceId']?.toString().toLowerCase() ?? '').contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              const Icon(Icons.home_outlined, size: 15, color: AppColors.textGray),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              ),
              const Text('الاستقبال', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
              ),
              const Text(
                'الحجوزات اليومية',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textDark, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Top Controls Bar
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Create Reservation Button
              ElevatedButton.icon(
                onPressed: _showCreateReservationWizard,
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'إنشاء حجز',
                  style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B7A32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),

              // Filter Dropdown 1: All Bookings
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatusFilter,
                    icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGray),
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedStatusFilter = val);
                    },
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('كل الحجوزات')),
                      DropdownMenuItem(value: 'pending', child: Text('المعلقة')),
                      DropdownMenuItem(value: 'checked_in', child: Text('تم الحضور')),
                      DropdownMenuItem(value: 'cancelled', child: Text('الملغاة')),
                    ],
                  ),
                ),
              ),

              // Filter Dropdown 2: All Services
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedServiceFilter,
                    icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textGray),
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedServiceFilter = val);
                    },
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('كل الخدمات')),
                      DropdownMenuItem(value: 'clinic', child: Text('خدمة العيادة')),
                      DropdownMenuItem(value: 'lab', child: Text('خدمة المختبر')),
                      DropdownMenuItem(value: 'pharmacy', child: Text('خدمة الصيدلية')),
                    ],
                  ),
                ),
              ),

              // Search Input with Badge
              Container(
                width: 220,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'بحث بالاسم أو الفاتورة',
                    hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                    prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.clear, size: 16, color: AppColors.textGray),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Text(
                  'الإجمالي: ${reservations.length} | ظاهر: ${filtered.length}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const DepartmentPendingAlertsSummary(
            stageKey: 'reception',
            stageLabel: 'الاستقبال والحجوزات',
          ),

          // Stat Summary Cards
          LayoutBuilder(builder: (context, constraints) {
            final int crossCount = constraints.maxWidth < 600 ? 2 : 4;
            return GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 108,
              ),
              children: [
                _buildStatCard(count: '$pendingCount', label: 'الحجوزات المعلقة'),
                _buildStatCard(count: '${reservations.length}', label: 'إجمالي الحجوزات'),
                _buildStatCard(count: '$cancelledCount', label: 'حجوزات ملغية'),
                _buildStatCard(count: '$checkedInCount', label: 'حجوزات تم حضورها'),
              ],
            );
          }),
          const SizedBox(height: 24),

          // Reservation Grid Cards
          LayoutBuilder(builder: (context, constraints) {
            final int crossCount = constraints.maxWidth < 600
                ? 2
                : constraints.maxWidth < 900
                    ? 3
                    : 5;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: crossCount == 2 ? 196 : 184,
              ),
              itemBuilder: (context, index) {
                final item = filtered[index];
                return _buildReservationCard(item);
              },
            );
          }),
        ],
      ),
    );
  }


  Widget _buildStatCard({required String count, required String label}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF7A0C0C),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(count, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.white70), textAlign: TextAlign.center),
        ],
      ),
    );
  }


  Widget _buildReservationCard(Map<String, dynamic> item) {
    final String status = item['status'];
    Color badgeBorderColor = const Color(0xFFD1D5DB);
    Color badgeTextColor = const Color(0xFF6B7280);
    String badgeText = status;

    if (status == 'لم يتم الحضور' || status == 'معلق') {
      badgeBorderColor = const Color(0xFFD97706);
      badgeTextColor = const Color(0xFFD97706);
    } else if (status == 'تم الحضور') {
      badgeBorderColor = const Color(0xFF9333EA);
      badgeTextColor = const Color(0xFF9333EA);
    } else if (status == 'ملغي' || status == 'ملغاة') {
      badgeBorderColor = const Color(0xFFDC2626);
      badgeTextColor = const Color(0xFFDC2626);
    }

    final int animalCount = item['animalCount'] ?? 1;

    return InkWell(
      onTap: () => _showReservationDetailsDialog(item),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // User Row
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF3F4F6),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: const Icon(Icons.person, color: AppColors.textGray, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['customerName'], style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(item['phone'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 8, color: Color(0xFFF3F4F6)),

            Row(
              children: [
                Icon(animalCount > 1 ? Icons.groups_rounded : Icons.pets, size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item['animal']} ${animalCount > 1 ? "($animalCount رأس)" : ""}',
                    style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AppColors.primary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            // Booking Details & Status Badge Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'رقم الحجز: #${item['id']}',
                    style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: InkWell(
                    onTap: () => _showReservationDetailsDialog(item),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: badgeBorderColor, width: 1.2),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5, color: badgeTextColor, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if ((item['linkedInvoiceId'] ?? '').toString().isNotEmpty)
              ServicePendingAlertsBanner(
                invoiceId: item['linkedInvoiceId'].toString(),
                compact: true,
              ),
          ],
        ),
      ),
    );
  }

}

// ─────────────────────────── WIZARD DIALOG ───────────────────────────
class _CreateReservationWizardDialog extends StatefulWidget {
  final List<Map<String, dynamic>> customers;
  final Function(Map<String, dynamic> newReservation) onReservationCreated;

  const _CreateReservationWizardDialog({
    required this.customers,
    required this.onReservationCreated,
  });

  @override
  State<_CreateReservationWizardDialog> createState() => __CreateReservationWizardDialogState();
}

class __CreateReservationWizardDialogState extends State<_CreateReservationWizardDialog> {
  int _step = 1; // 1: Select Customer, 2: Select Animal Mode, 3: Select Service

  Map<String, dynamic>? _selectedCustomer;
  Map<String, dynamic>? _selectedAnimal;

  // Animal Selection Mode
  // 'single' = تحديد حيوان واحد
  // 'quantity' = تحديد عدد حيوانات / قطيع
  // 'all' = تحديد جميع حيوانات العميل المسجلة
  String _selectionMode = 'single';
  final _quantityCtrl = TextEditingController(text: '10');
  String _batchAnimalType = 'إبل / هجن';

  // New Animal Form Fields (if adding new animal)
  final _animalNameCtrl = TextEditingController();
  final _animalBreedCtrl = TextEditingController();
  final _animalAgeCtrl = TextEditingController();
  final _animalWeightCtrl = TextEditingController();
  String _animalType = 'قط';
  bool _isAddingNewAnimal = false;

  // Services Selected
  bool _pharmacyService = false;
  bool _labService = false;
  bool _clinicService = true;
  String _customerQuery = '';

  @override
  void dispose() {
    _quantityCtrl.dispose();
    _animalNameCtrl.dispose();
    _animalBreedCtrl.dispose();
    _animalAgeCtrl.dispose();
    _animalWeightCtrl.dispose();
    super.dispose();
  }

  void _showAddCustomerDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String? errMsg;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(
        controllers: [nameCtrl, phoneCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDlgState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'إضافة عميل جديد :',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(icon: Icon(Icons.close, color: Colors.grey[600], size: 20), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('اسم العميل :', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Color(0xFF8B1E24))),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10)),
                    child: TextField(
                      controller: nameCtrl,
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                      onChanged: (_) {
                        if (errMsg != null) setDlgState(() => errMsg = null);
                      },
                      decoration: const InputDecoration(hintText: 'أدخل الاسم الثلاثي', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('رقم الهاتف :', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: Color(0xFF8B1E24))),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10)),
                    child: TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
                      decoration: const InputDecoration(hintText: '05xxxxxxxx', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
                    ),
                  ),
                  if (errMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(errMsg!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: () {
                        final nm = nameCtrl.text.trim();
                        final normalizedPhone = normalizeAsciiDigits(phoneCtrl.text).trim();
                        final digitsOnly = normalizedPhone.replaceAll(RegExp(r'[^0-9]'), '');
                        if (nm.isEmpty) {
                          setDlgState(() => errMsg = 'الرجاء إدخال اسم العميل');
                          return;
                        }
                        if (normalizedPhone.isEmpty || digitsOnly.length < 7) {
                          setDlgState(() => errMsg = 'الرجاء إدخال رقم هاتف صحيح للعميل (7 أرقام على الأقل)');
                          return;
                        }
                        final newCust = context.read<VeterinaryProvider>().addClient(
                              name: nm,
                              phone: normalizedPhone,
                            );
                        setState(() {
                          _selectedCustomer = newCust;
                        });
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B1E24), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      child: const Text('حفظ واختيار العميل', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final double maxDialogHeight = MediaQuery.of(context).size.height * 0.88;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Container(
        constraints: BoxConstraints(maxWidth: 580, maxHeight: maxDialogHeight),
        padding: const EdgeInsets.all(24),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Wizard Progress Breadcrumbs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _step == 1
                          ? 'إجراء حجز > تحديد العميل :'
                          : _step == 2
                              ? 'إجراء حجز > تحديد العميل > تحديد الحيوان أو العدد المعني :'
                              : 'إجراء حجز > تحديد العميل > تحديد الخدمة والتسعير :',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(icon: Icon(Icons.close, color: Colors.grey[600], size: 20), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 16),

              // Scrollable Step Content
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_step == 1) _buildStep1CustomerSelection(),
                      if (_step == 2) _buildStep2AnimalSelectionMode(),
                      if (_step == 3) _buildStep3ServiceSelection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  // Step 1: Select Customer
  Widget _buildStep1CustomerSelection() {
    final liveClients = context.watch<VeterinaryProvider>().clientsList;
    final customers = liveClients.isNotEmpty ? liveClients : widget.customers;
    final filteredCustomers = _customerQuery.trim().isEmpty
        ? customers
        : customers.where((c) {
            final q = _customerQuery.trim().toLowerCase();
            return (c['name'] ?? '').toString().toLowerCase().contains(q) ||
                (c['phone'] ?? '').toString().toLowerCase().contains(q);
          }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              onTap: _showAddCustomerDialog,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: const Color(0xFF1B7A32), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 38,
                decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFEEEEEE))),
                child: TextField(
                  onChanged: (v) => setState(() => _customerQuery = v),
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12.5),
                  decoration: const InputDecoration(
                    hintText: 'بحث باسم العميل أو الهاتف',
                    hintStyle: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
                    prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textGray),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Customers Grid Cards
        SizedBox(
          height: 260,
          child: GridView.builder(
            itemCount: filteredCustomers.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 112,
            ),
            itemBuilder: (context, idx) {
              final cust = filteredCustomers[idx];
              final bool isSelected = _selectedCustomer?['id'] == cust['id'];

              return InkWell(
                onTap: () => setState(() {
                  if (_selectedCustomer?['id'] != cust['id']) {
                    _selectedAnimal = null;
                  }
                  _selectedCustomer = cust;
                  _isAddingNewAnimal = false;
                }),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF8B1E24).withValues(alpha: 0.05) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isSelected ? const Color(0xFF8B1E24) : const Color(0xFFE5E7EB), width: isSelected ? 1.5 : 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF3F4F6)),
                        child: const Icon(Icons.person, color: AppColors.textGray, size: 24),
                      ),
                      const SizedBox(height: 6),
                      Text(cust['name'], style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? const Color(0xFF8B1E24) : AppColors.textDark), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(cust['phone'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 9.5, color: AppColors.textGray), textAlign: TextAlign.center),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        Center(
          child: SizedBox(
            width: 140,
            height: 40,
            child: ElevatedButton(
              onPressed: _selectedCustomer == null ? null : () => setState(() => _step = 2),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A0C0C), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('التالي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13.5)),
            ),
          ),
        ),
      ],
    );
  }

  // Step 2: Select Animal Selection Mode (Single, Quantity, or All)
  Widget _buildStep2AnimalSelectionMode() {
    final List animals = (_selectedCustomer?['animals'] as List?) ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'خيارات تحديد الحيوان / القطيع بالفاتورة :',
          style: TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF8B1E24)),
        ),
        const SizedBox(height: 12),

        // Mode Selector Segmented Tabs
        Row(
          children: [
            _buildModeTab('single', 'حيوان واحد 🐾', Icons.pets),
            const SizedBox(width: 8),
            _buildModeTab('quantity', 'تحديد عدد / قطيع 🐑', Icons.numbers_rounded),
            const SizedBox(width: 8),
            _buildModeTab('all', 'جميع حيوانات العميل 📋', Icons.select_all_rounded),
          ],
        ),
        const SizedBox(height: 18),

        // MODE 1: SINGLE ANIMAL SELECTION
        if (_selectionMode == 'single') ...[
          if (animals.isNotEmpty && !_isAddingNewAnimal) ...[
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: animals.length + 1,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 74,
              ),
              itemBuilder: (context, idx) {
                if (idx < animals.length) {
                  final anim = animals[idx];
                  final bool isSelected = _selectedAnimal?['name'] == anim['name'];

                  return InkWell(
                    onTap: () => setState(() => _selectedAnimal = anim),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF8B1E24).withValues(alpha: 0.05) : const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? const Color(0xFF8B1E24) : const Color(0xFFE5E7EB), width: isSelected ? 1.5 : 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.pets, color: Color(0xFF8B1E24), size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(anim['name']?.toString() ?? 'حيوان', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: isSelected ? const Color(0xFF8B1E24) : AppColors.textDark)),
                                Text('${anim['type'] ?? ''} - ${anim['breed'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return InkWell(
                    onTap: () => setState(() => _isAddingNewAnimal = true),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF1B7A32), width: 1.2)),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, color: Color(0xFF1B7A32), size: 20),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'إضافة حيوان جديد',
                              style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF1B7A32)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
          ] else ...[
            // Add New Single Animal Form
            _buildNewAnimalForm(),
          ],
        ],

        // MODE 2: QUANTITY / BATCH ANIMAL SELECTION
        if (_selectionMode == 'quantity') ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.shade300)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('تحديد عدد الحيوانات / الرؤوس لخدمات القطعان والفاتورة الجماعية:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Colors.brown)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('العدد / عدد الرؤوس :', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary)),
                          const SizedBox(height: 4),
                          Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                            child: TextField(
                              controller: _quantityCtrl,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14),
                              decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10), suffixText: 'رأس'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('نوع القطيع بالفاتورة :', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.primary)),
                          const SizedBox(height: 4),
                          Builder(
                            builder: (ctx) {
                              final vetSpecies = ctx.read<VeterinaryProvider>().speciesList;
                              final batchOptions = <String>{
                                'إبل / هجن',
                                'خيل عربي',
                                'أغنام / مواشي',
                                'طيور / صقور',
                                ...vetSpecies,
                                _batchAnimalType,
                              }.toList();
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _batchAnimalType,
                                    isExpanded: true,
                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                                    onChanged: (val) {
                                      if (val != null) setState(() => _batchAnimalType = val);
                                    },
                                    items: batchOptions
                                        .map((sp) => DropdownMenuItem(value: sp, child: Text(sp)))
                                        .toList(),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],

        // MODE 3: ALL CLIENT ANIMALS
        if (_selectionMode == 'all') ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFBBF7D0))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'سيتم شمول جميع حيوانات العميل المسجلة بالنظام (إجمالي: ${_selectedCustomer != null ? context.read<VeterinaryProvider>().totalAnimalsCountForClient(_selectedCustomer!) : animals.length} رأس)',
                        style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Color(0xFF166534)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('يتم تطبيق الخدمة والفحص الشامل والاستهلاك على كامل الحيوانات وإدراجها كبنود واضحة بالفاتورة الحالية.', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Color(0xFF15803D))),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),

        // Navigation Actions
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _step = 1),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.textGray), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10)),
              child: const Text('السابق', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray)),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 140,
              height: 40,
              child: ElevatedButton(
                onPressed: () {
                  if (_selectionMode == 'single' && (_isAddingNewAnimal || animals.isEmpty)) {
                    final enteredName = _animalNameCtrl.text.trim();
                    if (enteredName.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('يرجى إدخال اسم الحيوان الجديد قبل المتابعة'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    final newAnim = {
                      'name': enteredName,
                      'type': _animalType,
                      'breed': _animalBreedCtrl.text.trim(),
                      'age': _animalAgeCtrl.text.trim().isNotEmpty ? '${_animalAgeCtrl.text.trim()} سنة' : 'غير محدد',
                      'weight': _animalWeightCtrl.text.trim().isNotEmpty ? '${_animalWeightCtrl.text.trim()} كيلوجرام' : '',
                      'isHerd': false,
                      'headCount': 1,
                    };
                    _selectedAnimal = newAnim;
                    _isAddingNewAnimal = false;
                    if (_selectedCustomer != null) {
                      context.read<VeterinaryProvider>().addClientAnimal(
                            _selectedCustomer!['id'].toString(),
                            newAnim,
                          );
                    }
                  } else if (_selectionMode == 'single' && _selectedAnimal == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('يرجى تحديد حيوان من القائمة أو إضافة حيوان جديد أولاً'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  } else if (_selectionMode == 'single' &&
                      _selectedAnimal != null &&
                      (_selectedAnimal!['isHerd'] == true || ((_selectedAnimal!['headCount'] as num?)?.toInt() ?? 1) > 1)) {
                    _selectionMode = 'quantity';
                    _quantityCtrl.text = ((_selectedAnimal!['headCount'] as num?)?.toInt() ?? 1).toString();
                    final animalType = (_selectedAnimal!['type'] ?? '').toString().trim();
                    if (animalType.isNotEmpty) {
                      _batchAnimalType = animalType;
                    }
                  }
                  setState(() => _step = 3);
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A0C0C), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text('التالي', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13.5)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModeTab(String modeKey, String label, IconData icon) {
    final bool isSelected = _selectionMode == modeKey;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          _selectionMode = modeKey;
          _isAddingNewAnimal = false;
        }),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF8B1E24) : const Color(0xFFF4F6F8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSelected ? const Color(0xFF8B1E24) : const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: isSelected ? Colors.white : AppColors.textDark),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: isSelected ? Colors.white : AppColors.textDark)),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildNewAnimalForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFormFieldLabel('اسم الحيوان :'),
        _buildFormTextField(_animalNameCtrl, hint: 'الاسم'),
        const SizedBox(height: 10),
        _buildFormFieldLabel('السلالة :'),
        _buildFormTextField(_animalBreedCtrl, hint: 'السلالة'),
        const SizedBox(height: 10),
        _buildFormFieldLabel('النوع :'),
        _buildTypeDropdown(),
        const SizedBox(height: 10),
        _buildFormFieldLabel('العمر والوزن :'),
        Row(
          children: [
            Expanded(child: _buildUnitTextField(_animalAgeCtrl, hint: 'العمر', unit: 'سنة')),
            const SizedBox(width: 8),
            Expanded(child: _buildUnitTextField(_animalWeightCtrl, hint: 'الوزن', unit: 'كيلو')),
          ],
        ),
      ],
    );
  }

  Widget _buildUnitTextField(TextEditingController ctrl, {required String hint, required String unit}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
              decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 12)),
            ),
          ),
          Text(unit, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark)),
        ],
      ),
    );
  }


  Widget _buildTypeDropdown() {
    final vetSpecies = context.read<VeterinaryProvider>().speciesList;
    final options = <String>{'قط', 'كلب', 'طير', ...vetSpecies, 'أخرى', _animalType.isEmpty ? 'قط' : _animalType}.toList();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _animalType.isEmpty ? 'قط' : _animalType,
          isExpanded: true,
          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
          onChanged: (val) {
            if (val != null) setState(() => _animalType = val);
          },
          items: options
              .map((sp) => DropdownMenuItem(value: sp, child: Text(sp)))
              .toList(),
        ),
      ),
    );
  }


  // Step 3: Select Services & Final Billing Summary
  Widget _buildStep3ServiceSelection() {
    final vetProv = context.read<VeterinaryProvider>();
    final int allClientHeads = _selectedCustomer != null
        ? vetProv.totalAnimalsCountForClient(_selectedCustomer!)
        : 1;
    int finalAnimalCount = 1;
    String animalDisplayLabel = _selectedAnimal?['name'] ?? 'حيوان';
    String resolvedSpecies = _selectedAnimal?['type']?.toString() ?? _batchAnimalType;
    String normalizedScope = 'single';
    String resolvedBreed = _selectedAnimal?['breed']?.toString() ?? 'غير محدد';
    String resolvedGender = _selectedAnimal?['gender']?.toString() ?? 'غير محدد';
    String resolvedAge = _selectedAnimal?['age']?.toString() ?? 'غير محدد';
    String resolvedWeight = _selectedAnimal?['weight']?.toString() ?? '';
    String resolvedColor = _selectedAnimal?['color']?.toString() ?? '';
    String resolvedBirthDate = _selectedAnimal?['birthDate']?.toString() ?? '';

    if (_selectionMode == 'quantity') {
      finalAnimalCount = (int.tryParse(_quantityCtrl.text) ?? 10).clamp(1, 100000);
      resolvedSpecies = _batchAnimalType;
      normalizedScope = 'herd';
      animalDisplayLabel = 'قطيع $_batchAnimalType (عدد $finalAnimalCount رأس)';
      resolvedGender = 'مختلط / قطيع';
      resolvedAge = 'قطيع ($finalAnimalCount رأس)';
      if (resolvedSpecies == 'خيل عربي' && (resolvedBreed.isEmpty || resolvedBreed == 'غير محدد')) {
        resolvedBreed = 'عربي أصيل';
      }
    } else if (_selectionMode == 'all') {
      finalAnimalCount = allClientHeads > 0 ? allClientHeads : 1;
      resolvedSpecies = 'متعدد الفصائل';
      normalizedScope = 'all';
      animalDisplayLabel = 'جميع حيوانات العميل (عدد $finalAnimalCount رأس)';
      resolvedBreed = 'سلالات متعددة';
      resolvedGender = 'مختلط / قطيع';
      resolvedAge = 'مجموعة ($finalAnimalCount رأس)';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('حدد الخدمة المطلوبة للفاتورة :', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF8B1E24))),
        const SizedBox(height: 16),

        _buildServiceCheckboxItem(
          title: 'خدمة الصيدلية البيطرية',
          value: _pharmacyService,
          onChanged: (v) => setState(() => _pharmacyService = v ?? false),
        ),
        const SizedBox(height: 10),
        _buildServiceCheckboxItem(
          title: 'خدمة المختبر (فحص البروسيلا / LIS)',
          value: _labService,
          onChanged: (v) => setState(() => _labService = v ?? false),
        ),
        const SizedBox(height: 10),
        _buildServiceCheckboxItem(
          title: 'خدمة العيادة (كشف وصيانة دورية)',
          value: _clinicService,
          onChanged: (v) => setState(() => _clinicService = v ?? false),
        ),
        const SizedBox(height: 16),

        // Service Notice Box (No Premature Pricing Until Services Are Completed)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade300)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الحيوان / القطيع المعني بالحجز: $animalDisplayLabel — الفصيلة: $resolvedSpecies', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: Color(0xFF0F6224))),
              const SizedBox(height: 6),
              const Text(
                'لن يتم احتساب أي أسعار مسبقة عند إنشاء الحجز — تُضاف البنود والأسعار تلقائياً وتظهر في الفواتير بعد إتمام الكشف أو العمليات أو التحاليل أو صرف الأدوية.',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Color(0xFF166534)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Action Buttons (Back / Create Reservation)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _step = 2),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.textGray), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10)),
              child: const Text('السابق', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray)),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 170,
              height: 42,
              child: ElevatedButton(
                onPressed: () {
                  final selectedServices = <String>[];
                  if (_pharmacyService) selectedServices.add('خدمة الصيدلية');
                  if (_labService) selectedServices.add('خدمة المختبر');
                  if (_clinicService) selectedServices.add('خدمة العيادة');
                  if (selectedServices.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('يرجى تحديد خدمة واحدة على الأقل للحجز'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  final serviceSummary = selectedServices.join(' + ');

                  final existingIds = vetProv.reservationsVisitsList.map((r) => r['id'].toString()).toSet();
                  int resId = 1001 + vetProv.reservationsVisitsList.length;
                  while (existingIds.contains(resId.toString())) {
                    resId++;
                  }
                  final clientName = _selectedCustomer?['name']?.toString() ?? 'عميل جديد';
                  final clientPhone = _selectedCustomer?['phone']?.toString() ?? '0500000000';

                  // فتح ملف فاتورة قيد التنفيذ بدون أسعار مسبقة (0 ر.س) لحين إتمام الخدمة بالأقسام المختصة
                  final linkedInvId = vetProv.createDirectInvoice(
                    clientName: clientName,
                    phone: clientPhone,
                    animalName: animalDisplayLabel,
                    species: resolvedSpecies,
                    serviceType: serviceSummary,
                    items: const [],
                    notes: 'ملف حجز استقبال رقم #$resId (بانتظار إتمام الخدمات وتسعيرها)',
                    animalScope: normalizedScope,
                    headCount: finalAnimalCount,
                  );

                  final newReservation = {
                    'id': resId,
                    'customerName': clientName,
                    'phone': clientPhone,
                    'status': 'معلق',
                    'date': SafeCast.formatDate(DateTime.now()),
                    'service': selectedServices.isNotEmpty ? selectedServices.first.replaceAll('خدمة ', '') : 'عيادة',
                    'services': selectedServices,
                    'animal': animalDisplayLabel,
                    'animalName': animalDisplayLabel,
                    'species': resolvedSpecies,
                    'breed': resolvedBreed,
                    'gender': resolvedGender,
                    'age': resolvedAge,
                    'weight': resolvedWeight,
                    'color': resolvedColor,
                    'birthDate': resolvedBirthDate,
                    'animalCount': finalAnimalCount,
                    'selectionMode': normalizedScope,
                    'linkedInvoiceId': linkedInvId,
                  };

                  if (_labService) {
                    final now = DateTime.now();
                    context.read<LabProvider>().addOrder(
                      LabSampleOrder(
                        id: UniqueIdGenerator.next('LAB'),
                        barcode: UniqueIdGenerator.next('SMP-${now.year}'),
                        invoiceId: linkedInvId,
                        patientName: animalDisplayLabel,
                        speciesOrType: resolvedSpecies,
                        doctorName: 'د. العيادة البيطرية',
                        testCategory: 'فحص مختبر (حجز جديد)',
                        deviceName: 'Mindray BC-5000 Vet',
                        orderDate: now,
                        status: SampleStatus.pendingDevice,
                        results: [],
                        testPrice: 0.0,
                        patientInfo: VetPatientInfo(
                          animalName: animalDisplayLabel,
                          species: resolvedSpecies,
                          breed: _selectedAnimal?['breed']?.toString() ?? 'غير محدد',
                          age: finalAnimalCount > 1 ? '$finalAnimalCount رأس' : 'غير محدد',
                          gender: finalAnimalCount > 1 ? 'مختلط / قطيع' : 'غير محدد',
                          weight: '-',
                          region: _selectedCustomer?['region']?.toString() ?? 'حفر الباطن',
                          animalScope: normalizedScope,
                          headCount: finalAnimalCount,
                        ),
                      ),
                      customerName: clientName,
                      customerPhone: clientPhone,
                      paymentStatus: 'قيد الدفع',
                      sourceMode: 'حجز عيادة',
                    );
                  }

                  widget.onReservationCreated(newReservation);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A0C0C), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text('إنشاء الحجز بالفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(label, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Color(0xFF8B1E24))),
    );
  }

  Widget _buildFormTextField(TextEditingController ctrl, {required String hint}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10)),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13),
        decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
      ),
    );
  }


  Widget _buildServiceCheckboxItem({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFEEEEEE))),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        title: Text(title, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark)),
        activeColor: const Color(0xFF8B1E24),
        controlAffinity: ListTileControlAffinity.trailing,
        dense: true,
      ),
    );
  }

}
