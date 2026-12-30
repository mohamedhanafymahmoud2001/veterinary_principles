import '../core/clinic_identity.dart';
import '../models/lab_models.dart';
import '../prov/accounting_provider.dart';
import '../prov/lab_provider.dart';
import '../prov/veterinary_provider.dart';

class LabErpWorkflow {
  const LabErpWorkflow({
    required this.lab,
    required this.veterinary,
    required this.accounting,
  });

  final LabProvider lab;
  final VeterinaryProvider veterinary;
  final AccountingProvider accounting;

  void receiveRequest(
    String sampleId, {
    required DateTime collectedAt,
    required DateTime receivedAt,
    required String specimen,
    required String priority,
  }) {
    final order = lab.getOrder(sampleId);
    _checkInvoice(order.invoiceId);
    lab.receiveRequestedSample(
      sampleId,
      collectedAt: collectedAt,
      receivedAt: receivedAt,
      specimen: specimen,
      priority: priority,
    );
  }

  void validateOwner(String invoiceId, String owner, String phone) {
    final invoice = _checkInvoice(invoiceId);
    if (invoice == null) return;
    String digits(String value) {
      final number = value
          .replaceAllMapped(
            RegExp('[٠-٩۰-۹]'),
            (m) => (m[0]!.codeUnitAt(0) % 16).toString(),
          )
          .replaceAll(RegExp(r'\D'), '');
      return number.replaceFirst(RegExp(r'^(?:00966|966|0)(?=5\d{8}$)'), '');
    }

    final expected = digits(invoice['phone']?.toString() ?? '');
    final actual = digits(phone);
    final name = invoice['clientName']?.toString().trim() ?? '';
    if ((expected.isNotEmpty && actual.isNotEmpty && expected != actual) ||
        (name.isNotEmpty && name != owner.trim())) {
      throw Exception(
        'بيانات المالك لا تطابق الفاتورة المختارة. راجع الاسم ورقم الجوال',
      );
    }
  }

  void registerOrders(
    List<LabSampleOrder> incoming, {
    required String owner,
    required String phone,
    required String source,
    String? clinic,
    String? region,
  }) {
    if (incoming.isEmpty) throw Exception('اختر التحاليل المطلوبة');
    final id = incoming.first.invoiceId;
    final invoice = _checkInvoice(id);
    if (invoice == null)
      throw Exception('تعذر العثور على الفاتورة المرتبطة بالطلب');
    final ids = lab.orders.map((o) => o.id).toSet();
    final labels = lab.orders
        .map((o) => o.barcode.trim().toUpperCase())
        .toSet();
    for (final order in incoming) {
      if (order.invoiceId != id ||
          !order.testPrice.isFinite ||
          order.testPrice < 0 ||
          order.barcode.trim().isEmpty ||
          !ids.add(order.id) ||
          !labels.add(order.barcode.trim().toUpperCase())) {
        throw Exception(
          'راجع رقم الفاتورة والأسعار وتأكد من عدم تكرار الباركود',
        );
      }
    }
    final orders = [
      ...incoming,
      ...lab.orders.where((o) => o.invoiceId == id && !o.isIntakePlaceholder),
    ];
    final delta = veterinary.syncLabOrdersIntoInvoice(
      id,
      orders,
      preview: true,
    );
    _validatePosting(delta, 0);
    postBilling(
      id,
      reviewer: source,
      net: SafeCast.toDouble(delta['netDelta']),
      vat: SafeCast.toDouble(delta['vatDelta']),
    );
    veterinary.syncLabOrdersIntoInvoice(id, orders);
    lab.replacePlaceholderOrderForInvoice(id);
    final payment = invoice['paymentStatus']?.toString();
    if (incoming.length == 1) {
      lab.addOrder(
        incoming.single,
        customerName: owner,
        customerPhone: phone,
        sourceMode: source,
        region: region,
        referenceVetClinic: clinic,
        paymentStatus: payment,
      );
    } else {
      lab.addHerdBatchOrders(
        incoming,
        customerName: owner,
        customerPhone: phone,
        sourceMode: source,
        region: region,
        referenceVetClinic: clinic,
        paymentStatus: payment,
      );
    }
  }

  Map<String, dynamic> approve({
    required String sampleId,
    required String reviewer,
    required String notes,
    required List<Map<String, dynamic>> materials,
    List<TestResultParameter>? results,
    List<Map<String, dynamic>>? perHeadSamples,
    double? price,
    bool qcOverride = false,
    bool allowStockShortage = false,
  }) {
    final order = lab.getOrder(sampleId);
    _requireReviewable(order);
    if ((results == null || results.isEmpty) && !order.hasReportableResults) {
      throw Exception('سجّل نتيجة فعلية للعينة قبل الاعتماد');
    }
    if (lab.getLatestDeviceQCViolation(order.deviceName) != null &&
        !qcOverride) {
      throw Exception('يلزم تأكيد تجاوز تنبيه ضبط الجودة قبل الاعتماد');
    }
    if (price != null && (!price.isFinite || price < 0)) {
      throw Exception('أدخل سعر تحليل صالحاً');
    }
    final consumption = _planConsumption(
      lab.hasRecordedConsumption(sampleId) ? const [] : materials,
      allowShortage: allowStockShortage,
    );
    final projected = order.withBilling(
      status: SampleStatus.approved,
      price: price,
    );
    final billing = _previewBilling(order.invoiceId, [projected]);
    _validatePosting(billing, consumption.cost);

    if (results != null && results.isNotEmpty)
      lab.saveRecordedResults(sampleId, results);
    if (price != null && price != order.testPrice)
      lab.updateOrderTestPrice(sampleId, price);
    final result = lab.approveSampleOrder(
      sampleId,
      reviewer,
      notes,
      confirmedMaterials: consumption.materials,
      perHeadSamples: perHeadSamples,
      qcOverrideAccepted: qcOverride,
    )!;
    _postConsumption(order.invoiceId, order.barcode, reviewer, result);
    syncBilling(order.invoiceId, reviewer: reviewer);
    return result;
  }

  Map<String, dynamic>? approveBatch(
    String invoiceId,
    String reviewer,
    String notes, {
    bool qcOverride = false,
  }) {
    final orderList = lab.orders
        .where(
          (order) =>
              order.invoiceId == invoiceId &&
              order.status != SampleStatus.approved &&
              order.status != SampleStatus.rejected &&
              order.hasReportableResults &&
              !order.isIntakePlaceholder,
        )
        .toList();
    if (orderList.isEmpty) return null;
    if (!qcOverride &&
        orderList.any(
          (order) => lab.getLatestDeviceQCViolation(order.deviceName) != null,
        )) {
      throw Exception('يلزم تأكيد تجاوز تنبيه ضبط الجودة قبل الاعتماد');
    }
    final consumption = _planConsumption([
      for (final order in orderList)
        if (!lab.hasRecordedConsumption(order.id))
          ...lab.suggestMaterialsForOrder(order),
    ], allocateAcrossLots: true);
    final billing = _previewBilling(
      invoiceId,
      orderList
          .map((order) => order.withBilling(status: SampleStatus.approved))
          .toList(),
    );
    _validatePosting(billing, consumption.cost);
    final result = lab.approveInvoiceBatch(
      invoiceId,
      reviewer,
      notes,
      sampleIds: orderList.map((order) => order.id).toSet(),
      confirmedMaterials: consumption.materials,
      qcOverrideAccepted: qcOverride,
    );
    if (result == null) return null;
    _postConsumption(
      invoiceId,
      UniqueIdGenerator.next('LAB-BATCH'),
      reviewer,
      result,
    );
    syncBilling(invoiceId, reviewer: reviewer);
    return result;
  }

  void reject(String sampleId, String reviewer, String reason) {
    final order = lab.getOrder(sampleId);
    _requireReviewable(order);
    if (reason.trim().isEmpty) throw Exception('سجّل سبب رفض العينة');
    _validatePosting(
      _previewBilling(order.invoiceId, [
        order.withBilling(status: SampleStatus.rejected),
      ]),
      0,
    );
    lab.rejectSampleOrder(sampleId, reason.trim(), reviewer);
    syncBilling(order.invoiceId, reviewer: reviewer);
  }

  void reopen(String sampleId, String reviewer) {
    final order = lab.getOrder(sampleId);
    if (order.status != SampleStatus.rejected)
      throw Exception('العينة غير مرفوضة');
    _validatePosting(
      _previewBilling(order.invoiceId, [
        order.withBilling(status: SampleStatus.pendingDevice),
      ]),
      0,
    );
    lab.reopenSampleForDevice(sampleId);
    syncBilling(order.invoiceId, reviewer: reviewer);
  }

  void validateIntake(
    String invoiceId, {
    required double net,
    required double vat,
  }) {
    _checkInvoice(invoiceId);
    _validatePosting({'netDelta': net, 'vatDelta': vat}, 0);
  }

  void syncBilling(String invoiceId, {required String reviewer}) {
    final invoice = _checkInvoice(invoiceId);
    if (invoice == null) return;
    final orders = _projectOrders(invoiceId, const []);
    final billing = veterinary.syncLabOrdersIntoInvoice(
      invoiceId,
      orders,
      preview: true,
    );
    _validatePosting(billing, 0);
    postBilling(
      invoiceId,
      reviewer: reviewer,
      net: SafeCast.toDouble(billing['netDelta']),
      vat: SafeCast.toDouble(billing['vatDelta']),
    );
    veterinary.syncLabOrdersIntoInvoice(invoiceId, orders);
    lab.updateInvoicePaymentStatus(
      invoiceId,
      invoice['paymentStatus'].toString(),
    );
  }

  void postBilling(
    String invoiceId, {
    required String reviewer,
    required double net,
    required double vat,
  }) {
    final invoice = _checkInvoice(invoiceId);
    if (invoice == null || (net == 0 && vat == 0)) return;
    final client = (invoice['clientName'] ?? 'عميل').toString();
    final branch = (invoice['branch'] ?? 'المعمل المركزي').toString();
    const service = 'تحاليل المختبر البيطري';
    if (net < 0 || vat < 0) {
      accounting.recordInvoiceCreditNoteEntry(
        invoiceId: invoiceId,
        clientName: client,
        serviceType: service,
        netReduction: net.abs(),
        vatReduction: vat.abs(),
        createdBy: reviewer,
        branch: branch,
      );
    } else {
      accounting.recordInvoiceCreationEntry(
        invoiceId: invoiceId,
        clientName: client,
        serviceType: service,
        netSubtotal: net,
        vatAmount: vat,
        createdBy: reviewer,
        branch: branch,
      );
    }
  }

  Map<String, dynamic>? _checkInvoice(String invoiceId) {
    final invoice = veterinary.findInvoiceById(invoiceId);
    if (invoice?['paymentStatus'] == 'ملغاة')
      throw Exception('الفاتورة المرتبطة بالعينة ملغاة');
    return invoice;
  }

  List<LabSampleOrder> _projectOrders(
    String invoiceId,
    List<LabSampleOrder> projected,
  ) {
    final replacements = {for (final order in projected) order.id: order};
    return lab.orders
        .where((order) => order.invoiceId == invoiceId)
        .map((order) => replacements[order.id] ?? order)
        .toList();
  }

  Map<String, dynamic> _previewBilling(
    String invoiceId,
    List<LabSampleOrder> projected,
  ) {
    if (_checkInvoice(invoiceId) == null) return const {};
    return veterinary.syncLabOrdersIntoInvoice(
      invoiceId,
      _projectOrders(invoiceId, projected),
      preview: true,
    );
  }

  void _validatePosting(Map<String, dynamic> billing, double cost) {
    final net = SafeCast.toDouble(billing['netDelta']);
    final vat = SafeCast.toDouble(billing['vatDelta']);
    accounting.validateOperationalPosting({
      if (net != 0 || vat != 0) '11301',
      if (net != 0) '430',
      if (vat != 0) '251',
      if (cost > 0) ...{'520', '11401'},
    });
  }

  void _postConsumption(
    String invoiceId,
    String reference,
    String reviewer,
    Map<String, dynamic> result,
  ) {
    accounting.recordLabConsumptionEntry(
      referenceId: reference,
      invoiceId: invoiceId,
      itemName: result['reagentName'].toString(),
      totalCost: SafeCast.toDouble(result['consumedCost']),
      createdBy: reviewer,
    );
  }

  void _requireReviewable(LabSampleOrder order) {
    if (!order.readyForAnalysis ||
        order.status == SampleStatus.approved ||
        order.status == SampleStatus.rejected) {
      throw Exception('العينة غير مفتوحة للمراجعة');
    }
  }

  ({double cost, List<Map<String, dynamic>> materials}) _planConsumption(
    List<Map<String, dynamic>> materials, {
    bool allowShortage = false,
    bool allocateAcrossLots = false,
  }) {
    final demands = <String, int>{};
    final selected = <Map<String, dynamic>>[];
    for (final material in materials) {
      final code = material['code']?.toString() ?? '';
      if (allocateAcrossLots &&
          material['kind'] == 'reagent' &&
          code.isNotEmpty) {
        demands.update(
          code,
          (uses) => uses + SafeCast.toInt(material['uses']),
          ifAbsent: () => SafeCast.toInt(material['uses']),
        );
      } else {
        selected.add(material);
      }
    }
    for (final demand in demands.entries) {
      var remaining = demand.value;
      final lots =
          lab.reagents
              .where(
                (reagent) => reagent.code == demand.key && !reagent.isExpired,
              )
              .toList()
            ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
      for (final lot in lots) {
        final uses = remaining.clamp(0, lot.availableQuantity);
        if (uses > 0)
          selected.add({
            'kind': 'reagent',
            'id': lot.id,
            'name': lot.name,
            'uses': uses,
          });
        remaining -= uses;
        if (remaining <= 0) break;
      }
      if (remaining > 0)
        throw Exception('ينقص ${demand.key} للدفعة $remaining استخدام صالح');
    }
    final byItem = <String, Map<String, dynamic>>{};
    for (final material in selected) {
      final key = '${material['kind']}:${material['id']}';
      final uses = SafeCast.toInt(material['uses']);
      if (uses <= 0) continue;
      final entry = byItem.putIfAbsent(key, () => {...material, 'uses': 0});
      entry['uses'] = SafeCast.toInt(entry['uses']) + uses;
    }

    var cost = 0.0;
    final plan = <Map<String, dynamic>>[];
    for (final item in byItem.values) {
      final id = item['id'];
      final name = item['name'] ?? id;
      final needs = SafeCast.toInt(item['uses']);
      final reagent = lab.reagents.where((row) => row.id == id).firstOrNull;
      final consumable = lab.consumables
          .where((row) => row.id == id)
          .firstOrNull;
      final isReagent = item['kind'] == 'reagent';
      if (isReagent && reagent?.isExpired == true) {
        throw Exception('الكاشف $name منتهي الصلاحية');
      }
      final available =
          (isReagent
              ? reagent?.availableQuantity
              : consumable?.totalAvailableUses) ??
          0;
      if (needs > available && !allowShortage) {
        throw Exception(
          'المخزون المتاح من $name هو $available استخدام والمطلوب $needs',
        );
      }
      final unitCost =
          (isReagent ? reagent?.costPerTest : consumable?.costPerUse) ?? 0;
      if (isReagent
          ? reagent == null
          : item['kind'] != 'consumable' || consumable == null) {
        throw Exception('الصنف $name غير موجود في مخزون المختبر');
      }
      cost += LabProvider.consumptionValue(
        isReagent ? reagent!.quantityOnHand : available,
        needs > available ? available : needs,
        unitCost,
      );
      plan.add(item);
    }
    return (cost: SafeCast.roundMoney(cost), materials: plan);
  }
}
