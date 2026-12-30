part of 'lab_reception_data_entry_screen.dart';

class _LabCollectionQueue extends StatefulWidget {
  const _LabCollectionQueue({this.onNavigate});
  final ValueChanged<String>? onNavigate;

  @override
  State<_LabCollectionQueue> createState() => _LabCollectionQueueState();
}

class _LabCollectionQueueState extends State<_LabCollectionQueue> {
  String search = '';

  Future<void> receive(LabSampleOrder order, String owner) async {
    final workflow = LabErpWorkflow(
      lab: context.read<LabProvider>(),
      veterinary: context.read<VeterinaryProvider>(),
      accounting: context.read<AccountingProvider>(),
    );
    var collected = DateTime.now();
    var received = collected;
    var specimen = SpecimenType.values
        .where((s) => s.nameAr == order.intakeDetails['specimen'])
        .firstOrNull;
    var priority =
        SamplePriority.values
            .where((s) => s.nameAr == order.intakeDetails['priority'])
            .firstOrNull ??
        SamplePriority.routine;
    String? error;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, change) => AlertDialog(
          title: const Text('تأكيد استلام العينة'),
          scrollable: true,
          content: SizedBox(
            width: 440,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$owner • ${order.patientName}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(order.testCategory),
                SelectableText(
                  '${order.barcode}   /   ${order.invoiceId}',
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<SpecimenType>(
                  initialValue: specimen,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'نوع العينة المستلمة',
                  ),
                  items: [
                    for (final s in SpecimenType.values)
                      DropdownMenuItem(value: s, child: Text(s.nameAr)),
                  ],
                  onChanged: (v) => change(() => specimen = v),
                ),
                DropdownButtonFormField<SamplePriority>(
                  initialValue: priority,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'أولوية التحليل',
                  ),
                  items: [
                    for (final p in SamplePriority.values)
                      DropdownMenuItem(value: p, child: Text(p.nameAr)),
                  ],
                  onChanged: (v) => change(() => priority = v ?? priority),
                ),
                const SizedBox(height: 16),
                ErpDateField(
                  pickTime: true,
                  label: 'وقت السحب',
                  initialDate: collected,
                  onChanged: (v) => change(() => collected = v),
                ),
                const SizedBox(height: 12),
                ErpDateField(
                  pickTime: true,
                  label: 'وقت الاستلام',
                  initialDate: received,
                  onChanged: (v) => change(() => received = v),
                ),
                const SizedBox(height: 12),
                const Text(
                  'سيُستكمل الطلب على نفس الفاتورة دون إضافة رسوم جديدة.',
                ),
                if (error != null)
                  Text(error!, style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.check_rounded),
              label: const Text('تأكيد الاستلام'),
              onPressed: () {
                try {
                  workflow.receiveRequest(
                    order.id,
                    collectedAt: collected,
                    receivedAt: received,
                    specimen: specimen?.nameAr ?? '',
                    priority: priority.nameAr,
                  );
                  Navigator.pop(ctx, true);
                } on Exception catch (e) {
                  change(
                    () => error = e.toString().replaceFirst('Exception: ', ''),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
    if (!mounted || accepted != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم استلام ${order.barcode} وأصبحت العينة جاهزة للتحليل'),
        action: widget.onNavigate == null
            ? null
            : SnackBarAction(
                label: 'إدخال النتائج',
                onPressed: () => widget.onNavigate!('lab_verification'),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lab = context.watch<LabProvider>();
    final vet = context.watch<VeterinaryProvider>();
    final invoices = {for (final inv in lab.invoices) inv.invoiceId: inv};
    final waiting =
        lab.orders
            .where(
              (o) =>
                  o.awaitingCollection &&
                  (vet.findInvoiceById(o.invoiceId)?['paymentStatus'] ??
                          invoices[o.invoiceId]?.paymentStatus) !=
                      'ملغاة',
            )
            .toList()
          ..sort((a, b) => a.orderDate.compareTo(b.orderDate));
    if (waiting.isEmpty) return const SizedBox.shrink();
    final visible = waiting.where((o) {
      final inv = invoices[o.invoiceId];
      return [
        o.barcode,
        o.invoiceId,
        o.patientName,
        o.testCategory,
        inv?.customerName,
        inv?.customerPhone,
      ].any(
        (v) => normalizeAsciiDigits(v ?? '').toLowerCase().contains(search),
      );
    }).toList();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: .3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'طلبات بانتظار السحب (${waiting.length})',
            style: const TextStyle(
              fontFamily: 'TajawalB',
              fontSize: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'اسم العميل، الجوال، الباركود أو الفاتورة',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(
              () => search = normalizeAsciiDigits(v.trim()).toLowerCase(),
            ),
          ),
          if (visible.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('لا توجد طلبات مطابقة'),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.separated(
              primary: false,
              shrinkWrap: true,
              itemCount: visible.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, index) {
                final order = visible[index];
                final owner = invoices[order.invoiceId]!.customerName;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$owner • ${order.patientName}',
                            style: const TextStyle(fontFamily: 'TajawalB'),
                          ),
                          Text(order.testCategory),
                          Text(
                            '${order.barcode}   /   ${order.invoiceId}',
                            style: const TextStyle(fontSize: 12),
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => receive(order, owner),
                        icon: const Icon(Icons.science_outlined, size: 18),
                        label: Text(
                          order.intakeDetails['recollection'] == true
                              ? 'إعادة سحب العينة'
                              : 'استلام العينة',
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
