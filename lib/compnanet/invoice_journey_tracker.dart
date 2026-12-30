import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/clinic_identity.dart';
import '../models/accounting_models.dart';
import '../models/lab_models.dart';
import '../prov/accounting_provider.dart';
import '../prov/lab_provider.dart';
import '../prov/veterinary_provider.dart';
import 'app_colors.dart';

enum JourneyStageState { done, active, pending, cancelled, unused }

class PendingServiceAlert {
  final String stageKey; // 'reception' | 'clinic' | 'lab' | 'pharmacy' | 'billing'
  final String stageTitle;
  final String message;
  final String actionRoute;
  final String actionLabel;
  final bool isCritical;

  const PendingServiceAlert({
    required this.stageKey,
    required this.stageTitle,
    required this.message,
    required this.actionRoute,
    required this.actionLabel,
    this.isCritical = false,
  });
}

class JourneyStageSummary {
  final String key;
  final String title;
  final String statusText;
  final String details;
  final JourneyStageState state;
  final IconData icon;

  const JourneyStageSummary({
    required this.key,
    required this.title,
    required this.statusText,
    required this.details,
    required this.state,
    required this.icon,
  });
}

class InvoiceJourneySnapshot {
  final String invoiceId;
  final Map<String, dynamic> invoice;
  final Map<String, dynamic>? reservation;
  final List<LabSampleOrder> labOrders;
  final List<Map<String, dynamic>> pharmacyOrders;
  final List<JournalEntry> accountingEntries;
  final List<JourneyStageSummary> stages;
  final List<PendingServiceAlert> pendingAlerts;

  const InvoiceJourneySnapshot({
    required this.invoiceId,
    required this.invoice,
    required this.reservation,
    required this.labOrders,
    required this.pharmacyOrders,
    required this.accountingEntries,
    required this.stages,
    this.pendingAlerts = const [],
  });

  /// استخراج مبلغ الفاتورة المحمّل على العميل من القيد (الإيراد 4xx + ضريبة المخرجات 251) بدون خلطه بتكلفة المخزون COGS
  static double entryClientBilledAmount(JournalEntry je) {
    if (je.status == EntryStatus.cancelled) return 0.0;
    double net = 0.0;
    for (final l in je.lines) {
      if (l.accountCode.startsWith('4') || l.accountCode == '251') {
        net += (l.credit - l.debit);
      }
    }
    return SafeCast.roundMoney(net);
  }

  /// استخراج مبلغ التحصيل النقدي/البنكي من القيد (حسابات 111xx و 112xx)
  static double entryCollectionAmount(JournalEntry je) {
    if (je.status == EntryStatus.cancelled) return 0.0;
    if (entryClientBilledAmount(je).abs() > 0.01 && je.source != EntrySource.receipt) {
      return 0.0;
    }
    double net = 0.0;
    for (final l in je.lines) {
      if (l.accountCode.startsWith('111') || l.accountCode.startsWith('112')) {
        net += (l.debit - l.credit);
      }
    }
    return SafeCast.roundMoney(net);
  }

  /// استخراج التكلفة الداخلية للمخزون/الكواشف من القيد (حسابات 5xx COGS — لا تُحمّل على العميل)
  static double entryInternalCostAmount(JournalEntry je) {
    if (je.status == EntryStatus.cancelled) return 0.0;
    double net = 0.0;
    for (final l in je.lines) {
      if (l.accountCode.startsWith('5')) {
        net += (l.debit - l.credit);
      }
    }
    return SafeCast.roundMoney(net);
  }

  double get totalBilledFromEntries => SafeCast.roundMoney(
        accountingEntries.fold<double>(0.0, (s, je) => s + entryClientBilledAmount(je)),
      );

  double get totalCollectedFromEntries => SafeCast.roundMoney(
        accountingEntries.fold<double>(0.0, (s, je) => s + entryCollectionAmount(je)),
      );

  double get totalInternalCostFromEntries => SafeCast.roundMoney(
        accountingEntries.fold<double>(0.0, (s, je) => s + entryInternalCostAmount(je)),
      );

  bool get hasPendingWork => pendingAlerts.isNotEmpty;

  factory InvoiceJourneySnapshot.fromProviders({
    required Map<String, dynamic> invoice,
    required VeterinaryProvider vetProv,
    required LabProvider labProv,
    required AccountingProvider accProv,
  }) {
    final invoiceId = (invoice['id'] ?? '').toString();
    final linkedOrderId = invoice['linkedOrderId']?.toString();
    final serviceType = (invoice['serviceType'] ?? '').toString();
    final paymentStatus = (invoice['paymentStatus'] ?? 'غير مدفوعة').toString();
    final isCancelled = paymentStatus == 'ملغاة';

    final reservation = vetProv.findReservationByInvoiceId(invoiceId);
    final resServices = (reservation?['services'] as List?)?.map((e) => e.toString()).toList() ?? const <String>[];

    final labOrders = labProv.orders.where((o) => o.invoiceId == invoiceId).toList();
    final pharmacyOrders = vetProv.pharmacyOrdersList
        .where((o) =>
            o['linkedInvoiceId'] == invoiceId ||
            (linkedOrderId != null && linkedOrderId.isNotEmpty && o['id'] == linkedOrderId))
        .toList();

    final refs = <String>{
      invoiceId,
      if (linkedOrderId != null && linkedOrderId.isNotEmpty) linkedOrderId,
      ...labOrders.map((o) => o.barcode),
      ...pharmacyOrders.map((o) => o['id'].toString()),
    };

    final accountingEntries = accProv.journalEntries.where((je) {
      final haystack = '${je.entryNumber} ${je.statement} ${je.source}';
      return refs.any((ref) {
        if (ref.isEmpty) return false;
        final escaped = RegExp.escape(ref);
        return RegExp('(?:^|[^A-Za-z0-9_-])$escaped(?:\$|[^A-Za-z0-9_-])').hasMatch(haystack);
      });
    }).toList();

    // 1. الاستقبال
    final JourneyStageSummary receptionStage;
    if (isCancelled) {
      receptionStage = JourneyStageSummary(
        key: 'reception',
        title: 'الاستقبال والحجز',
        statusText: 'ملغاة',
        details: reservation != null ? 'حجز رقم #${reservation['id']} تم إلغاؤه' : 'تم إلغاء الفاتورة',
        state: JourneyStageState.cancelled,
        icon: Icons.event_busy_rounded,
      );
    } else if (reservation != null) {
      final resStatus = (reservation['status'] ?? 'معلق').toString();
      final attended = resStatus == 'تم الحضور';
      receptionStage = JourneyStageSummary(
        key: 'reception',
        title: 'الاستقبال والحجز',
        statusText: attended ? 'تم الحضور' : resStatus,
        details: 'حجز #${reservation['id']} | الخدمات: ${resServices.join(" + ")}',
        state: attended ? JourneyStageState.done : JourneyStageState.pending,
        icon: Icons.how_to_reg_rounded,
      );
    } else {
      receptionStage = JourneyStageSummary(
        key: 'reception',
        title: 'الاستقبال والحجز',
        statusText: 'إصدار مباشر',
        details: 'فاتورة مباشرة: ${serviceType.isEmpty ? "خدمة عامة" : serviceType}',
        state: JourneyStageState.done,
        icon: Icons.receipt_long_rounded,
      );
    }

    // 2. العيادة البيطرية
    final needsClinic = resServices.any((s) =>
            s.contains('عيادة') ||
            s.contains('كشف') ||
            s.contains('استشارة') ||
            s.contains('جراح') ||
            s.contains('عملي') ||
            s.contains('ولاد') ||
            s.contains('تطعيم') ||
            s.contains('شامل')) ||
        serviceType.contains('عيادة') ||
        serviceType.contains('كشف') ||
        serviceType.contains('استشارة') ||
        serviceType.contains('جراح') ||
        serviceType.contains('عملي') ||
        serviceType.contains('ولاد') ||
        serviceType.contains('حقل') ||
        serviceType.contains('تطعيم') ||
        serviceType.contains('شامل') ||
        (reservation?['clinicCompleted'] == true);
    final clinicCompleted = reservation?['clinicCompleted'] == true;
    final JourneyStageSummary clinicStage;
    if (!needsClinic) {
      clinicStage = const JourneyStageSummary(
        key: 'clinic',
        title: 'العيادة البيطرية',
        statusText: 'غير مشمول',
        details: 'لم يُطلب كشف عيادي لهذه الفاتورة',
        state: JourneyStageState.unused,
        icon: Icons.local_hospital_outlined,
      );
    } else if (isCancelled) {
      clinicStage = const JourneyStageSummary(
        key: 'clinic',
        title: 'العيادة البيطرية',
        statusText: 'ملغاة',
        details: 'تم إيقاف الزيارة بعد إلغاء الفاتورة',
        state: JourneyStageState.cancelled,
        icon: Icons.local_hospital_outlined,
      );
    } else if (clinicCompleted) {
      final dx = (reservation?['latestDiagnosis'] ?? '').toString();
      clinicStage = JourneyStageSummary(
        key: 'clinic',
        title: 'العيادة البيطرية',
        statusText: 'تم الكشف',
        details: dx.isNotEmpty ? 'تشخيص: $dx' : 'تم تسجيل إجراءات الزيارة وتحديث الفاتورة',
        state: JourneyStageState.done,
        icon: Icons.medical_services_rounded,
      );
    } else {
      clinicStage = JourneyStageSummary(
        key: 'clinic',
        title: 'العيادة البيطرية',
        statusText: 'بانتظار الطبيب',
        details: reservation != null ? 'الزيارة مفتوحة برقم #${reservation['id']}' : 'بانتظار توثيق الكشف في العيادة',
        state: JourneyStageState.active,
        icon: Icons.medical_services_outlined,
      );
    }

    // 3. المختبر البيطري
    final needsLab = labOrders.isNotEmpty ||
        resServices.any((s) => s.contains('مختبر') || s.contains('تحل') || s.contains('فحص') || s.contains('حجر') || s.contains('شامل')) ||
        serviceType.contains('مختبر') ||
        serviceType.contains('تحاليل') ||
        serviceType.contains('تحليل') ||
        serviceType.contains('حجر') ||
        serviceType.contains('شامل');
    final JourneyStageSummary labStage;
    if (!needsLab) {
      labStage = const JourneyStageSummary(
        key: 'lab',
        title: 'المختبر البيطري',
        statusText: 'غير مشمول',
        details: 'لا توجد تحاليل مخبرية على الفاتورة',
        state: JourneyStageState.unused,
        icon: Icons.biotech_outlined,
      );
    } else if (isCancelled) {
      labStage = const JourneyStageSummary(
        key: 'lab',
        title: 'المختبر البيطري',
        statusText: 'ملغاة',
        details: 'تم إيقاف طلب المختبر بعد إلغاء الفاتورة',
        state: JourneyStageState.cancelled,
        icon: Icons.biotech_outlined,
      );
    } else if (labOrders.isEmpty) {
      labStage = const JourneyStageSummary(
        key: 'lab',
        title: 'المختبر البيطري',
        statusText: 'بانتظار العينة',
        details: 'مطلوب تسجيل/ربط العينة في استقبال المختبر',
        state: JourneyStageState.pending,
        icon: Icons.biotech_rounded,
      );
    } else {
      final approvedCount = labOrders.where((o) => o.status == SampleStatus.approved).length;
      final approvalWaitCount = labOrders.where((o) => o.status == SampleStatus.pendingApproval).length;
      final collectionCount = labOrders.where((o) => !o.readyForAnalysis).length;
      final deviceWaitCount = labOrders.where((o) => o.status == SampleStatus.pendingDevice && o.readyForAnalysis).length;
      final rejectedCount = labOrders.where((o) => o.status == SampleStatus.rejected).length;
      final barcodes = labOrders.map((o) => o.barcode).join('، ');
      if (approvedCount == labOrders.length) {
        labStage = JourneyStageSummary(
          key: 'lab',
          title: 'المختبر البيطري',
          statusText: 'معتمد ($approvedCount/${labOrders.length})',
          details: 'باركود: $barcodes — تم خصم المستهلكات وإصدار التقرير',
          state: JourneyStageState.done,
          icon: Icons.verified_rounded,
        );
      } else if (rejectedCount == labOrders.length) {
        labStage = JourneyStageSummary(
          key: 'lab',
          title: 'المختبر البيطري',
          statusText: 'مرفوضة',
          details: 'باركود: $barcodes — تتطلب إعادة سحب عينة',
          state: JourneyStageState.cancelled,
          icon: Icons.report_problem_rounded,
        );
      } else if (collectionCount > 0) {
        labStage = JourneyStageSummary(
          key: 'lab',
          title: 'المختبر البيطري',
          statusText: 'بانتظار السحب ($collectionCount)',
          details: 'تأكيد استلام العينات من استقبال المختبر • $barcodes',
          state: JourneyStageState.pending,
          icon: Icons.science_outlined,
        );
      } else if (approvalWaitCount > 0) {
        labStage = JourneyStageSummary(
          key: 'lab',
          title: 'المختبر البيطري',
          statusText: 'بانتظار الاعتماد',
          details: 'باركود: $barcodes — ($approvalWaitCount بانتظار طبيب المختبر، $deviceWaitCount بالأجهزة)',
          state: JourneyStageState.active,
          icon: Icons.fact_check_outlined,
        );
      } else if (deviceWaitCount > 0) {
        labStage = JourneyStageSummary(
          key: 'lab',
          title: 'المختبر البيطري',
          statusText: 'بالأجهزة ($deviceWaitCount)',
          details: 'باركود: $barcodes — بانتظار قراءة الأجهزة أو إدخال النتائج',
          state: JourneyStageState.pending,
          icon: Icons.memory_rounded,
        );
      } else {
        labStage = JourneyStageSummary(
          key: 'lab',
          title: 'المختبر البيطري',
          statusText: 'اعتماد جزئي ($approvedCount/${labOrders.length})',
          details: 'باركود: $barcodes — ($approvedCount معتمد، $rejectedCount مرفوضة لإعادة السحب)',
          state: JourneyStageState.active,
          icon: Icons.fact_check_outlined,
        );
      }
    }

    // 4. الصيدلية
    final needsPharmacy = pharmacyOrders.isNotEmpty ||
        resServices.any((s) => s.contains('صيدل') || s.contains('دوا') || s.contains('أدوية') || s.contains('علاج') || s.contains('وصف') || s.contains('شامل')) ||
        serviceType.contains('صيدل') ||
        serviceType.contains('دوا') ||
        serviceType.contains('أدوية') ||
        serviceType.contains('علاج') ||
        serviceType.contains('وصف') ||
        serviceType.contains('شامل');
    final JourneyStageSummary pharmacyStage;
    if (!needsPharmacy) {
      pharmacyStage = const JourneyStageSummary(
        key: 'pharmacy',
        title: 'الصيدلية والمخزون',
        statusText: 'غير مشمول',
        details: 'لا توجد طلبات أدوية على الفاتورة',
        state: JourneyStageState.unused,
        icon: Icons.local_pharmacy_outlined,
      );
    } else if (isCancelled && pharmacyOrders.isEmpty) {
      pharmacyStage = const JourneyStageSummary(
        key: 'pharmacy',
        title: 'الصيدلية والمخزون',
        statusText: 'ملغى',
        details: 'تم إيقاف طلب الصيدلية بعد إلغاء الفاتورة',
        state: JourneyStageState.cancelled,
        icon: Icons.cancel_outlined,
      );
    } else if (pharmacyOrders.isEmpty) {
      pharmacyStage = const JourneyStageSummary(
        key: 'pharmacy',
        title: 'الصيدلية والمخزون',
        statusText: 'بانتظار الوصفة',
        details: 'بانتظار وصفة أو طلب صرف من العيادة/الصيدلية',
        state: JourneyStageState.pending,
        icon: Icons.local_pharmacy_outlined,
      );
    } else {
      final dispensedCount = pharmacyOrders.where((o) => o['status'] == 'تم الصرف').length;
      final cancelledCount = pharmacyOrders.where((o) => o['status'] == 'ملغاة').length;
      final pendingCount = pharmacyOrders.length - dispensedCount - cancelledCount;
      final ids = pharmacyOrders.map((o) => o['id'].toString()).join('، ');
      if (dispensedCount == pharmacyOrders.length) {
        pharmacyStage = JourneyStageSummary(
          key: 'pharmacy',
          title: 'الصيدلية والمخزون',
          statusText: 'تم الصرف ($dispensedCount)',
          details: 'طلب: $ids — تم الصرف وخصم مخزون الصيدلية',
          state: JourneyStageState.done,
          icon: Icons.medication_rounded,
        );
      } else if (cancelledCount == pharmacyOrders.length) {
        pharmacyStage = JourneyStageSummary(
          key: 'pharmacy',
          title: 'الصيدلية والمخزون',
          statusText: 'ملغى',
          details: 'طلب: $ids — تم الإلغاء وإرجاع الكميات للمخزون',
          state: JourneyStageState.cancelled,
          icon: Icons.cancel_outlined,
        );
      } else if (pendingCount == 0) {
        pharmacyStage = JourneyStageSummary(
          key: 'pharmacy',
          title: 'الصيدلية والمخزون',
          statusText: 'صرف جزئي ($dispensedCount/${pharmacyOrders.length})',
          details: 'طلب: $ids — تم صرف $dispensedCount وإلغاء $cancelledCount',
          state: JourneyStageState.done,
          icon: Icons.medication_rounded,
        );
      } else {
        final hasAnyMeds = pharmacyOrders.any((o) => ((o['prescribedMedicines'] as List?) ?? const []).isNotEmpty);
        pharmacyStage = JourneyStageSummary(
          key: 'pharmacy',
          title: 'الصيدلية والمخزون',
          statusText: hasAnyMeds ? 'قيد الانتظار ($pendingCount)' : 'بانتظار إضافة الأدوية',
          details: hasAnyMeds
              ? 'طلب: $ids — جاهز للصرف من الصيدلية'
              : 'طلب: $ids — مفتوح في الصيدلية لإضافة العلاجات مباشرة',
          state: JourneyStageState.active,
          icon: Icons.local_pharmacy_rounded,
        );
      }
    }

    // 5. التحصيل والمحاسبة
    final double grandTotal = (invoice['grandTotal'] as num?)?.toDouble() ?? 0.0;
    final double remaining = (invoice['remainingAmount'] as num?)?.toDouble() ?? 0.0;
    final JourneyStageState finState;
    if (isCancelled) {
      finState = JourneyStageState.cancelled;
    } else if (paymentStatus == 'مدفوعة') {
      finState = JourneyStageState.done;
    } else if (paymentStatus == 'مدفوعة جزئياً') {
      finState = JourneyStageState.active;
    } else {
      finState = JourneyStageState.pending;
    }
    final billingStage = JourneyStageSummary(
      key: 'billing',
      title: 'التحصيل والمحاسبة',
      statusText: paymentStatus,
      details:
          'الإجمالي: ${grandTotal.toStringAsFixed(2)} ر.س | المتبقي: ${remaining.toStringAsFixed(2)} ر.س | القيود: ${accountingEntries.length}',
      state: finState,
      icon: Icons.account_balance_wallet_rounded,
    );

    final int maxLabHead = labOrders.fold<int>(
      1,
      (m, o) => (o.patientInfo?.headCount ?? 1) > m ? (o.patientInfo?.headCount ?? 1) : m,
    );
    final int invoiceHeadCount = [
      (invoice['headCount'] as num?)?.toInt() ?? 1,
      (reservation?['animalCount'] as num?)?.toInt() ?? 1,
      maxLabHead,
    ].reduce((a, b) => a > b ? a : b).clamp(1, 100000);
    final List<PendingServiceAlert> pendingAlerts = [];
    if (!isCancelled) {
      if (reservation != null && reservation['status']?.toString() != 'تم الحضور') {
        pendingAlerts.add(PendingServiceAlert(
          stageKey: 'reception',
          stageTitle: 'الاستقبال والحجز',
          message: 'لم يتم تأكيد حضور الحجز #${reservation['id']} في الاستقبال',
          actionRoute: 'daily_reservations',
          actionLabel: 'الاستقبال والحجوزات',
        ));
      }
      if (needsClinic && !clinicCompleted) {
        pendingAlerts.add(PendingServiceAlert(
          stageKey: 'clinic',
          stageTitle: 'العيادة البيطرية',
          message: 'لم يتم إتمام الكشف الطبي بالعيادة المطلوب للخدمة (${invoiceHeadCount > 1 ? "$invoiceHeadCount رأس" : "حيوان واحد"})',
          actionRoute: reservation != null ? 'visit_detail' : 'daily_reservations',
          actionLabel: reservation != null ? 'فتح الكشف بالعيادة' : 'حجوزات العيادة',
          isCritical: true,
        ));
      }
      if (needsLab) {
        if (labOrders.isEmpty) {
          pendingAlerts.add(PendingServiceAlert(
            stageKey: 'lab',
            stageTitle: 'المختبر البيطري',
            message: 'لم يتم تسجيل عينات التحليل بالمختبر حسب الخدمة المحددة (${invoiceHeadCount > 1 ? "$invoiceHeadCount رأس" : "حيوان واحد"})',
            actionRoute: 'lab_reception',
            actionLabel: 'استقبال المختبر',
            isCritical: true,
          ));
        } else {
          final collection = labOrders.where((o) => !o.readyForAnalysis).length;
          if (collection > 0) {
            pendingAlerts.add(PendingServiceAlert(
              stageKey: 'lab', stageTitle: 'المختبر البيطري',
              message: 'بانتظار سحب واستلام $collection عينة',
              actionRoute: 'lab_reception', actionLabel: 'استقبال العينات', isCritical: true,
            ));
          }
          final deviceWait = labOrders.where((o) => o.status == SampleStatus.pendingDevice && o.readyForAnalysis).toList();
          final approvalWait = labOrders.where((o) => o.status == SampleStatus.pendingApproval).toList();
          final rejected = labOrders.where((o) => o.status == SampleStatus.rejected).toList();
          if (rejected.isNotEmpty) {
            pendingAlerts.add(PendingServiceAlert(
              stageKey: 'lab',
              stageTitle: 'المختبر البيطري',
              message: 'يوجد ${rejected.length} عينة مرفوضة بالمختبر تتطلب إعادة سحب وفحص',
              actionRoute: 'lab_verification',
              actionLabel: 'مراجعة العينات',
              isCritical: true,
            ));
          }
          if (deviceWait.isNotEmpty || approvalWait.isNotEmpty) {
            final pendingHeads = labOrders
                .where((o) => o.status == SampleStatus.pendingDevice || o.status == SampleStatus.pendingApproval)
                .fold<int>(0, (maxH, o) => (o.patientInfo?.headCount ?? 1) > maxH ? (o.patientInfo?.headCount ?? 1) : maxH);
            final headSuffix = pendingHeads > 1 ? ' ($pendingHeads رأس)' : '';
            final detailParts = <String>[
              if (deviceWait.isNotEmpty) '${deviceWait.length} بانتظار قراءة الجهاز',
              if (approvalWait.isNotEmpty) '${approvalWait.length} بانتظار اعتماد الطبيب',
            ];
            pendingAlerts.add(PendingServiceAlert(
              stageKey: 'lab',
              stageTitle: 'المختبر البيطري',
              message: 'لم يكتمل التحليل المخبري$headSuffix: ${detailParts.join(" و")}',
              actionRoute: 'lab_verification',
              actionLabel: approvalWait.isNotEmpty ? 'اعتماد النتائج' : 'إدخال النتائج',
              isCritical: true,
            ));
          }
        }
      }
      if (needsPharmacy) {
        if (pharmacyOrders.isEmpty) {
          pendingAlerts.add(PendingServiceAlert(
            stageKey: 'pharmacy',
            stageTitle: 'الصيدلية والمخزون',
            message: 'لم يتم إصدار وصفة أو صرف الأدوية المطلوبة للخدمة من الصيدلية',
            actionRoute: 'pharmacy_purchase_orders',
            actionLabel: 'فتح الصيدلية',
            isCritical: true,
          ));
        } else {
          final activePending = pharmacyOrders
              .where((o) => o['status']?.toString() != 'تم الصرف' && o['status']?.toString() != 'ملغاة')
              .toList();
          if (activePending.isNotEmpty) {
            final allEmpty = activePending.every((o) => ((o['prescribedMedicines'] as List?) ?? const []).isEmpty);
            pendingAlerts.add(PendingServiceAlert(
              stageKey: 'pharmacy',
              stageTitle: 'الصيدلية والمخزون',
              message: allEmpty
                  ? 'طلب الصيدلية مفتوح — بانتظار إضافة الأدوية من الصيدلي على الفاتورة'
                  : 'لم يتم صرف ${activePending.length} طلب أدوية من الصيدلية بعد',
              actionRoute: 'pharmacy_invoice_detail',
              actionLabel: allEmpty ? 'إضافة الأدوية بالصيدلية' : 'صرف الدواء الآن',
              isCritical: true,
            ));
          }
        }
      }
      if (remaining > 0.01 && (invoice['subtotal'] as num? ?? 0) > 0) {
        pendingAlerts.add(PendingServiceAlert(
          stageKey: 'billing',
          stageTitle: 'التحصيل والفاتورة',
          message: invoice['deferredPaymentAllowed'] == true
              ? 'مفتوحة للسداد في أيام أخرى — المتبقي ${remaining.toStringAsFixed(2)} ر.س${(invoice['paymentDueDate'] ?? '').toString().isNotEmpty ? " (استحقاق: ${invoice['paymentDueDate']})" : ""}'
              : 'الفاتورة غير مسددة بالكامل — المتبقي ${remaining.toStringAsFixed(2)} ر.س',
          actionRoute: 'invoices',
          actionLabel: 'شاشة التحصيل',
        ));
      }
    }

    return InvoiceJourneySnapshot(
      invoiceId: invoiceId,
      invoice: invoice,
      reservation: reservation,
      labOrders: labOrders,
      pharmacyOrders: pharmacyOrders,
      accountingEntries: accountingEntries,
      stages: [receptionStage, clinicStage, labStage, pharmacyStage, billingStage],
      pendingAlerts: pendingAlerts,
    );
  }
}

Color _stageColor(JourneyStageState state) {
  switch (state) {
    case JourneyStageState.done:
      return const Color(0xFF0F6224);
    case JourneyStageState.active:
      return const Color(0xFF1D4ED8);
    case JourneyStageState.pending:
      return const Color(0xFFD97706);
    case JourneyStageState.cancelled:
      return const Color(0xFFDC2626);
    case JourneyStageState.unused:
      return Colors.grey.shade500;
  }
}

class InvoicePipelineChips extends StatelessWidget {
  final Map<String, dynamic> invoice;
  final VoidCallback? onTap;

  const InvoicePipelineChips({
    super.key,
    required this.invoice,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final vetProv = Provider.of<VeterinaryProvider>(context);
    final labProv = Provider.of<LabProvider>(context);
    final accProv = Provider.of<AccountingProvider>(context);
    final snap = InvoiceJourneySnapshot.fromProviders(
      invoice: invoice,
      vetProv: vetProv,
      labProv: labProv,
      accProv: accProv,
    );

    final activeStages = snap.stages.where((s) => s.state != JourneyStageState.unused).toList();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: activeStages.map((st) {
          final color = _stageColor(st.state);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(st.icon, size: 12, color: color),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    '${st.title.split(" ").first}: ${st.statusText}',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: color, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// شريط إنذار ذكي يعرض الخدمات غير المنفذة (كشف عيادة / تحليل مختبر / صرف أدوية / سداد) حسب الخدمة المحددة للطلب والفاتورة
class ServicePendingAlertsBanner extends StatelessWidget {
  final Map<String, dynamic>? invoice;
  final String? invoiceId;
  final bool compact;
  final String? highlightStageKey;
  final ValueChanged<String>? onNavigate;

  const ServicePendingAlertsBanner({
    super.key,
    this.invoice,
    this.invoiceId,
    this.compact = false,
    this.highlightStageKey,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    VeterinaryProvider? vetProv;
    LabProvider? labProv;
    AccountingProvider? accProv;
    try {
      vetProv = Provider.of<VeterinaryProvider>(context);
      labProv = Provider.of<LabProvider>(context);
      accProv = Provider.of<AccountingProvider>(context);
    } catch (_) {
      return const SizedBox.shrink();
    }

    final resolvedId = (invoiceId ?? invoice?['id'] ?? '').toString().trim();
    final targetInv = (resolvedId.isNotEmpty ? vetProv.findInvoiceById(resolvedId) : null) ?? invoice;
    if (targetInv == null) return const SizedBox.shrink();

    final snap = InvoiceJourneySnapshot.fromProviders(
      invoice: targetInv,
      vetProv: vetProv,
      labProv: labProv,
      accProv: accProv,
    );

    final alerts = snap.pendingAlerts;
    if (alerts.isEmpty) {
      if (compact) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.green.shade300),
        ),
        child: const Row(
          children: [
            Icon(Icons.verified_rounded, size: 16, color: Color(0xFF0F6224)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'تم إتمام جميع مراحل الخدمة المطلوبة (كشف / تحليل / صرف أدوية / سداد) لهذه الفاتورة.',
                style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF0F6224)),
              ),
            ),
          ],
        ),
      );
    }

    final hasCritical = alerts.any((a) => a.isCritical);
    final bgColor = hasCritical ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB);
    final borderColor = hasCritical ? Colors.red.shade300 : Colors.amber.shade400;
    final fgColor = hasCritical ? Colors.red.shade900 : Colors.amber.shade900;

    if (compact) {
      final summaryText = alerts.map((a) => a.stageTitle.split(' ').first).join(' • ');
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber_rounded, size: 14, color: fgColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'إنذار متبقي (${alerts.length}): $summaryText',
                style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: fgColor),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notification_important_rounded, size: 18, color: fgColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'إنذار: مهام غير منفذة حسب الخدمة المحددة للفاتورة #${snap.invoiceId} (${alerts.length})',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: fgColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...alerts.map((alert) {
            final isHighlighted = highlightStageKey != null && alert.stageKey == highlightStageKey;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    alert.isCritical ? Icons.error_outline_rounded : Icons.warning_amber_rounded,
                    size: 14,
                    color: alert.isCritical ? Colors.red.shade700 : Colors.amber.shade800,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${alert.stageTitle}: ${alert.message}',
                      style: TextStyle(
                        fontFamily: isHighlighted ? 'TajawalB' : 'TajawalM',
                        fontSize: 11.5,
                        color: isHighlighted ? Colors.red.shade900 : AppColors.textDark,
                      ),
                    ),
                  ),
                  if (onNavigate != null)
                    TextButton(
                      onPressed: () => onNavigate!(alert.actionRoute),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        alert.actionLabel,
                        style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: fgColor),
                      ),
                    ),
                ],
              ),
            );
          }),
          if (onNavigate != null) ...[
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => onNavigate!('invoices'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('عرض سجل الفواتير والمتابعات', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11)),
            ),
          ],
        ],
      ),
    );
  }
}

/// بنر تجميعي لأي قسم (عيادة / مختبر / صيدلية / استقبال) ينذر بكل الفواتير والطلبات التي تتضمن خدمة هذا القسم أو خدمات مرتبطة لم تُنجز بعد
class DepartmentPendingAlertsSummary extends StatelessWidget {
  final String stageKey; // 'reception' | 'clinic' | 'lab' | 'pharmacy'
  final String stageLabel;
  final ValueChanged<String>? onNavigate;

  const DepartmentPendingAlertsSummary({
    super.key,
    required this.stageKey,
    required this.stageLabel,
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    VeterinaryProvider? vetProv;
    LabProvider? labProv;
    AccountingProvider? accProv;
    try {
      vetProv = Provider.of<VeterinaryProvider>(context);
      labProv = Provider.of<LabProvider>(context);
      accProv = Provider.of<AccountingProvider>(context);
    } catch (_) {
      return const SizedBox.shrink();
    }

    final pendingEntries = <MapEntry<InvoiceJourneySnapshot, List<PendingServiceAlert>>>[];
    for (final inv in vetProv.invoicesList) {
      if (inv['paymentStatus'] == 'ملغاة') continue;
      final snap = InvoiceJourneySnapshot.fromProviders(
        invoice: inv,
        vetProv: vetProv,
        labProv: labProv,
        accProv: accProv,
      );
      final stageAlerts = snap.pendingAlerts.where((a) => a.stageKey == stageKey).toList();
      final relatedAlerts = snap.pendingAlerts.where((a) => a.isCritical).toList();
      if (stageAlerts.isNotEmpty || (snap.stages.any((s) => s.key == stageKey && s.state != JourneyStageState.unused) && relatedAlerts.isNotEmpty)) {
        pendingEntries.add(MapEntry(snap, stageAlerts.isNotEmpty ? stageAlerts : relatedAlerts));
      }
    }

    if (pendingEntries.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade400, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_active_rounded, size: 18, color: Colors.amber.shade900),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'إنذار متابعة $stageLabel: يوجد ${pendingEntries.length} فاتورة/طلب بمراحل غير مكتملة حسب الخدمة المحددة',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: Colors.amber.shade900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...pendingEntries.take(3).map((entry) {
            final snap = entry.key;
            final msgs = entry.value.map((a) => a.message).join(' • ');
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFB45309)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'فاتورة #${snap.invoiceId} (${snap.invoice['clientName'] ?? ''}): $msgs',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textDark),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  if (onNavigate != null && entry.value.isNotEmpty)
                    TextButton(
                      onPressed: () => onNavigate!(entry.value.first.actionRoute),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        entry.value.first.actionLabel,
                        style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: Color(0xFF92400E)),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

void showInvoiceJourneyDialog(
  BuildContext context, {
  required Map<String, dynamic> invoice,
  void Function(String route, {Map<String, dynamic>? visitData, Map<String, dynamic>? pharmacyOrder})? onNavigate,
}) {
  showDialog(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: Builder(
        builder: (innerCtx) {
          final vetProv = Provider.of<VeterinaryProvider>(innerCtx);
          final labProv = Provider.of<LabProvider>(innerCtx);
          final accProv = Provider.of<AccountingProvider>(innerCtx);
          final liveInv = vetProv.findInvoiceById((invoice['id'] ?? '').toString()) ?? invoice;
          final snap = InvoiceJourneySnapshot.fromProviders(
            invoice: liveInv,
            vetProv: vetProv,
            labProv: labProv,
            accProv: accProv,
          );

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: BoxConstraints(maxWidth: 760, maxHeight: MediaQuery.of(ctx).size.height * 0.9),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تتبع رحلة الفاتورة #${snap.invoiceId}',
                              style: const TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: AppColors.primary),
                            ),
                            Text(
                              '${liveInv['clientName'] ?? ''} | ${liveInv['animalName'] ?? ''}',
                              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 18),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (snap.pendingAlerts.isNotEmpty) ...[
                            ServicePendingAlertsBanner(
                              invoice: liveInv,
                              onNavigate: onNavigate == null
                                  ? null
                                  : (route) {
                                      Navigator.pop(ctx);
                                      onNavigate(
                                        route,
                                        visitData: snap.reservation,
                                        pharmacyOrder: snap.pharmacyOrders.isNotEmpty ? snap.pharmacyOrders.first : null,
                                      );
                                    },
                            ),
                            const SizedBox(height: 12),
                          ],
                          ...snap.stages.map((st) {
                            final color = _stageColor(st.state);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: st.state == JourneyStageState.unused ? Colors.grey.shade50 : color.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: color.withValues(alpha: 0.35)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: color.withValues(alpha: 0.14),
                                    child: Icon(st.icon, size: 18, color: color),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                st.title,
                                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.textDark),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              flex: 0,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: color.withValues(alpha: 0.14),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  st.statusText,
                                                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: color, fontWeight: FontWeight.bold),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(st.details, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                                        if (onNavigate != null && st.state != JourneyStageState.unused) ...[
                                          const SizedBox(height: 6),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            children: [
                                              if (st.key == 'reception' || (st.key == 'clinic' && snap.reservation != null))
                                                TextButton.icon(
                                                  onPressed: () {
                                                    Navigator.pop(ctx);
                                                    onNavigate(
                                                      snap.reservation != null ? 'visit_detail' : 'daily_reservations',
                                                      visitData: snap.reservation,
                                                    );
                                                  },
                                                  icon: const Icon(Icons.open_in_new, size: 14),
                                                  label: Text(snap.reservation != null ? 'فتح ملف الزيارة' : 'شاشة الاستقبال', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                                                ),
                                              if (st.key == 'lab')
                                                TextButton.icon(
                                                  onPressed: () {
                                                    Navigator.pop(ctx);
                                                    final targetRoute = snap.labOrders.isEmpty || snap.labOrders.any((o) => !o.readyForAnalysis)
                                                        ? 'lab_reception'
                                                        : (snap.labOrders.every((o) => o.status == SampleStatus.approved) ? 'lab_results' : 'lab_verification');
                                                    onNavigate(targetRoute);
                                                  },
                                                  icon: const Icon(Icons.biotech_rounded, size: 14),
                                                  label: Text(
                                                    snap.labOrders.isEmpty || snap.labOrders.any((o) => !o.readyForAnalysis)
                                                        ? 'تسجيل العينة بالمختبر'
                                                        : (snap.labOrders.every((o) => o.status == SampleStatus.approved) ? 'فتح تقرير النتائج' : 'فتح محطة الاعتماد'),
                                                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                                                  ),
                                                ),
                                              if (st.key == 'pharmacy' && snap.pharmacyOrders.isNotEmpty)
                                                TextButton.icon(
                                                  onPressed: () {
                                                    Navigator.pop(ctx);
                                                    onNavigate('pharmacy_invoice_detail', pharmacyOrder: snap.pharmacyOrders.first);
                                                  },
                                                  icon: const Icon(Icons.local_pharmacy_outlined, size: 14),
                                                  label: const Text('فتح طلب الصيدلية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                                                ),
                                              if (st.key == 'billing')
                                                TextButton.icon(
                                                  onPressed: () {
                                                    Navigator.pop(ctx);
                                                    onNavigate('journal_entries');
                                                  },
                                                  icon: const Icon(Icons.menu_book_rounded, size: 14),
                                                  label: const Text('عرض القيود المحاسبية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (snap.accountingEntries.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Builder(
                              builder: (_) {
                                final double invGrand = SafeCast.toDouble(liveInv['grandTotal']);
                                final double invPaid = SafeCast.toDouble(liveInv['paidAmount']);
                                final billedEntries = snap.accountingEntries
                                    .where((je) => InvoiceJourneySnapshot.entryClientBilledAmount(je).abs() > 0.01)
                                    .toList();
                                final collectionEntries = snap.accountingEntries
                                    .where((je) => InvoiceJourneySnapshot.entryCollectionAmount(je).abs() > 0.01)
                                    .toList();
                                final internalCostEntries = snap.accountingEntries
                                    .where((je) => InvoiceJourneySnapshot.entryInternalCostAmount(je).abs() > 0.01)
                                    .toList();
                                final billedTotal = snap.totalBilledFromEntries;
                                final collectedTotal = snap.totalCollectedFromEntries;
                                final internalCostTotal = snap.totalInternalCostFromEntries;
                                final isMatched = (billedTotal - invGrand).abs() < 0.05;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 1. قيود الفاتورة والإيرادات (المحمّلة على العميل فقط)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'قيود الفاتورة والإيرادات (المحمّلة على العميل):',
                                          style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5, color: AppColors.primary),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: isMatched ? const Color(0xFFDCFCE7) : Colors.amber.shade50,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: isMatched ? const Color(0xFF86EFAC) : Colors.amber.shade400,
                                            ),
                                          ),
                                          child: Text(
                                            'الإجمالي: ${billedTotal.toStringAsFixed(2)} ر.س ${isMatched ? "✓ مطابق للفاتورة" : "(الفاتورة: ${invGrand.toStringAsFixed(2)})"}',
                                            style: TextStyle(
                                              fontFamily: 'TajawalB',
                                              fontSize: 10.5,
                                              color: isMatched ? const Color(0xFF15803D) : const Color(0xFF92400E),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    if (billedEntries.isEmpty)
                                      const Padding(
                                        padding: EdgeInsets.only(bottom: 6),
                                        child: Text(
                                          'لا توجد قيود إيرادات مرحّلة لهذه الفاتورة بعد.',
                                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                        ),
                                      )
                                    else
                                      ...billedEntries.map((je) {
                                        final amt = InvoiceJourneySnapshot.entryClientBilledAmount(je);
                                        final isNegative = amt < 0;
                                        return Container(
                                          margin: const EdgeInsets.only(bottom: 6),
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade50,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: Colors.grey.shade200),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${je.entryNumber} — ${je.statement}',
                                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '${isNegative ? "-" : ""}${amt.abs().toStringAsFixed(2)} ر.س',
                                                style: TextStyle(
                                                  fontFamily: 'TajawalM',
                                                  fontSize: 11,
                                                  color: isNegative ? Colors.red.shade700 : const Color(0xFF0F6224),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),

                                    // 2. قيود التحصيل والسداد (إن وُجدت)
                                    if (collectionEntries.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'قيود التحصيل والسداد بالاستقبال:',
                                            style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF1D4ED8)),
                                          ),
                                          Text(
                                            'المحصّل: ${collectedTotal.toStringAsFixed(2)} ر.س${(collectedTotal - invPaid).abs() < 0.05 ? " ✓" : ""}',
                                            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: Color(0xFF1D4ED8)),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ...collectionEntries.map((je) {
                                        final amt = InvoiceJourneySnapshot.entryCollectionAmount(je);
                                        return Container(
                                          margin: const EdgeInsets.only(bottom: 6),
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEFF6FF),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: const Color(0xFFBFDBFE)),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${je.entryNumber} — ${je.statement}',
                                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '${amt.toStringAsFixed(2)} ر.س',
                                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Color(0xFF1D4ED8), fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ],

                                    // 3. قيود التكلفة والمخزون الداخلية (COGS / استهلاك الكواشف — لا تُحمّل على العميل)
                                    if (internalCostEntries.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Expanded(
                                            child: Text(
                                              'تكلفة المخزون والكواشف الداخلية (لا تُحمّل على العميل):',
                                              style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF64748B)),
                                            ),
                                          ),
                                          Text(
                                            'إجمالي التكلفة: ${internalCostTotal.toStringAsFixed(2)} ر.س',
                                            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: Color(0xFF475569)),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ...internalCostEntries.map((je) {
                                        final costAmt = InvoiceJourneySnapshot.entryInternalCostAmount(je);
                                        return Container(
                                          margin: const EdgeInsets.only(bottom: 6),
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF8FAFC),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: const Color(0xFFE2E8F0)),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${je.entryNumber} — تكلفة مخزون/كواشف (${je.statement})',
                                                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Color(0xFF475569)),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '${costAmt.toStringAsFixed(2)} ر.س',
                                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
