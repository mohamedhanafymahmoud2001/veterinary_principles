import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';
import '../invoices/tax_invoice_receipt_dialog.dart';

class SurgeriesScreen extends StatefulWidget {
  final Map<String, dynamic>? initialVisitData;
  final void Function(
    String route, {
    Map<String, dynamic>? visitData,
    Map<String, dynamic>? pharmacyOrder,
  })? onNavigateToModule;

  const SurgeriesScreen({
    super.key,
    this.initialVisitData,
    this.onNavigateToModule,
  });

  @override
  State<SurgeriesScreen> createState() => _SurgeriesScreenState();
}

class _SurgeriesScreenState extends State<SurgeriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  static const int _itemsPerPage = 6;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showRecordClinicOperationDialog(BuildContext ctx) {
    final vetProv = ctx.read<VeterinaryProvider>();
    final catalog = vetProv.surgeriesCatalog;
    final invoices = vetProv.invoicesList.where((i) => i['paymentStatus'] != 'ملغاة').toList();

    String? selectedInvoiceId = widget.initialVisitData?['linkedInvoiceId']?.toString();
    if (selectedInvoiceId != null && !invoices.any((i) => i['id'] == selectedInvoiceId)) {
      selectedInvoiceId = null;
    }

    final initialHeads = ((widget.initialVisitData?['animalCount'] as num?) ?? 1).toInt().clamp(1, 100000);
    final clientCtrl = TextEditingController(text: widget.initialVisitData?['customerName']?.toString() ?? '');
    final phoneCtrl = TextEditingController(text: widget.initialVisitData?['phone']?.toString() ?? '');
    final animalCtrl = TextEditingController(text: widget.initialVisitData?['animal']?.toString() ?? '');
    final resolvedProfile = widget.initialVisitData != null
        ? VeterinaryProvider.resolveVisitPatientProfile(widget.initialVisitData, vetProv: vetProv)
        : null;
    final initialSp = (resolvedProfile?['species'] ?? widget.initialVisitData?['species'] ?? '').toString().trim();
    String selectedSpecies = vetProv.speciesList.contains(initialSp)
        ? initialSp
        : (initialSp.contains('خيل') && vetProv.speciesList.contains('خيل')
            ? 'خيل'
            : (initialSp.contains('إبل') && vetProv.speciesList.contains('إبل')
                ? 'إبل'
                : (initialSp.contains('أغنام') || initialSp.contains('غنم') || initialSp.contains('خراف')
                    ? (vetProv.speciesList.contains('خراف') ? 'خراف' : (vetProv.speciesList.isNotEmpty ? vetProv.speciesList.first : 'إبل'))
                    : (vetProv.speciesList.isNotEmpty ? vetProv.speciesList.first : 'إبل'))));
    String selectedOp = catalog.isNotEmpty ? catalog.first['name'].toString() : 'ولادة طبيعية';
    final double firstPrice = catalog.isNotEmpty ? ((catalog.first['price'] as num?)?.toDouble() ?? 350.0) : 350.0;
    String selectedStatus = 'تمت العملية';
    bool isHerd = initialHeads > 1;
    final headsCtrl = TextEditingController(text: '${isHerd ? initialHeads : 10}');
    final unitPriceCtrl = TextEditingController(text: firstPrice.toStringAsFixed(0));
    final totalPriceCtrl = TextEditingController(
      text: (firstPrice * (isHerd ? initialHeads : 1)).toStringAsFixed(0),
    );
    bool deferPaymentToOtherDays = false;
    DateTime? dueDate;
    final notesCtrl = TextEditingController();
    String? opValidationError;

    void applyInvoiceFields(String? invId, void Function(void Function()) ss) {
      ss(() {
        selectedInvoiceId = invId;
        if (invId == null || invId.isEmpty) return;
        final inv = vetProv.findInvoiceById(invId);
        if (inv == null) return;
        clientCtrl.text = (inv['clientName'] ?? '').toString();
        phoneCtrl.text = (inv['phone'] ?? '').toString();
        animalCtrl.text = (inv['animalName'] ?? '').toString();
        final sp = (inv['species'] ?? '').toString();
        if (vetProv.speciesList.contains(sp)) selectedSpecies = sp;
        final h = ((inv['headCount'] as num?) ?? 1).toInt().clamp(1, 100000);
        isHerd = h > 1;
        if (isHerd) headsCtrl.text = '$h';
        final unit = double.tryParse(unitPriceCtrl.text.trim()) ?? 0.0;
        totalPriceCtrl.text = (unit * (isHerd ? h : 1)).toStringAsFixed(0);
      });
    }

    showDialog(
      context: ctx,
      builder: (dlgCtx) => ErpManagedControllers(controllers: [clientCtrl, phoneCtrl, animalCtrl, headsCtrl, unitPriceCtrl, totalPriceCtrl, notesCtrl], child: StatefulBuilder(
        builder: (dlgCtx, ss) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.of(ctx).size.height * 0.9),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'تسجيل عملية جراحية / ولادة على الفاتورة',
                            style: TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: AppColors.primary),
                          ),
                        ),
                        IconButton(onPressed: () => Navigator.pop(dlgCtx), icon: const Icon(Icons.close)),
                      ],
                    ),
                    const Divider(),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('ربط بنفس فاتورة العميل (أو تركها لإنشاء فاتورة جديدة):', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: (selectedInvoiceId != null && invoices.any((i) => i['id'].toString() == selectedInvoiceId))
                                  ? selectedInvoiceId
                                  : '',
                              isExpanded: true,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              items: [
                                const DropdownMenuItem(value: '', child: Text('فاتورة جديدة مستقلة')),
                                ...invoices.map((inv) => DropdownMenuItem(
                                      value: inv['id'].toString(),
                                      child: Text(
                                        '${inv['id']} — ${inv['clientName']} (${inv['animalName']})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    )),
                              ],
                              onChanged: (v) => applyInvoiceFields(v == null || v.isEmpty ? null : v, ss),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(child: ErpDialogField(controller: clientCtrl, hint: 'اسم العميل')),
                                const SizedBox(width: 8),
                                Expanded(child: ErpDialogField(controller: phoneCtrl, hint: 'الجوال')),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(child: ErpDialogField(controller: animalCtrl, hint: 'اسم الحيوان أو القطيع')),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ErpSpeciesDropdown(
                                    speciesList: vetProv.speciesList,
                                    selectedSpecies: selectedSpecies,
                                    onChanged: (v) => ss(() => selectedSpecies = v ?? selectedSpecies),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              value: catalog.any((s) => s['name'].toString() == selectedOp)
                                  ? selectedOp
                                  : (catalog.isNotEmpty ? catalog.first['name'].toString() : null),
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'نوع العملية / الولادة',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              items: catalog
                                  .map((s) => DropdownMenuItem(
                                        value: s['name'].toString(),
                                        child: Text('${s['name']} (${s['price']} ر.س)', overflow: TextOverflow.ellipsis),
                                      ))
                                  .toList(),
                              onChanged: (v) => ss(() {
                                if (v == null) return;
                                selectedOp = v;
                                final found = catalog.firstWhere((e) => e['name'] == v, orElse: () => {'price': 350});
                                final p = (found['price'] as num).toDouble();
                                unitPriceCtrl.text = p.toStringAsFixed(0);
                                final h = isHerd ? (int.tryParse(headsCtrl.text.trim()) ?? 1).clamp(1, 100000) : 1;
                                totalPriceCtrl.text = (p * h).toStringAsFixed(0);
                              }),
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              value: selectedStatus,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'حالة العملية',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'تمت العملية', child: Text('تمت العملية بنجاح')),
                                DropdownMenuItem(value: 'جارية / متابعة', child: Text('جارية / متابعة على أيام')),
                              ],
                              onChanged: (v) => ss(() => selectedStatus = v ?? 'تمت العملية'),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8E1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.amber.shade300),
                              ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Material(
                                      color: Colors.transparent,
                                      child: CheckboxListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        title: const Text(
                                          'تطبيق لقطيع كامل (بدل رأس واحد) مع إمكانية تعديل سعر الرأس أو إجمالي القطيع',
                                          style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF7A0C0C)),
                                        ),
                                        value: isHerd,
                                        activeColor: AppColors.primary,
                                        onChanged: (v) => ss(() {
                                          isHerd = v ?? false;
                                          final h = isHerd ? (int.tryParse(headsCtrl.text.trim()) ?? 10).clamp(1, 100000) : 1;
                                          final u = double.tryParse(unitPriceCtrl.text.trim()) ?? 0.0;
                                          totalPriceCtrl.text = (u * h).toStringAsFixed(0);
                                        }),
                                      ),
                                    ),
                                  if (isHerd) ...[
                                    TextField(
                                      controller: headsCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(labelText: 'عدد الرؤوس في القطيع', border: OutlineInputBorder(), isDense: true),
                                      onChanged: (_) => ss(() {
                                        final h = (int.tryParse(headsCtrl.text.trim()) ?? 1).clamp(1, 100000);
                                        final u = double.tryParse(unitPriceCtrl.text.trim()) ?? 0.0;
                                        totalPriceCtrl.text = (u * h).toStringAsFixed(0);
                                      }),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: unitPriceCtrl,
                                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                          decoration: const InputDecoration(labelText: 'سعر الرأس (ر.س)', border: OutlineInputBorder(), isDense: true),
                                          onChanged: (v) => ss(() {
                                            final u = double.tryParse(v.trim()) ?? 0.0;
                                            final h = isHerd ? (int.tryParse(headsCtrl.text.trim()) ?? 1).clamp(1, 100000) : 1;
                                            totalPriceCtrl.text = (u * h).toStringAsFixed(0);
                                          }),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextField(
                                          controller: totalPriceCtrl,
                                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                          decoration: const InputDecoration(labelText: 'إجمالي العملية للقطيع/الرأس', border: OutlineInputBorder(), isDense: true),
                                          onChanged: (v) => ss(() {
                                            final tot = double.tryParse(v.trim()) ?? 0.0;
                                            final h = isHerd ? (int.tryParse(headsCtrl.text.trim()) ?? 1).clamp(1, 100000) : 1;
                                            if (h > 0) unitPriceCtrl.text = (tot / h).toStringAsFixed(1);
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFBFDBFE)),
                              ),
                              child: Column(
                                children: [
                                  Material(
                                    color: Colors.transparent,
                                    child: CheckboxListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      title: const Text(
                                        'العمل على نفس الفاتورة والسداد في أيام أخرى (مناسب للولادة والمتابعة)',
                                        style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5, color: Color(0xFF1E3A8A)),
                                      ),
                                      value: deferPaymentToOtherDays,
                                      activeColor: const Color(0xFF1E3A8A),
                                      onChanged: (v) => ss(() => deferPaymentToOtherDays = v ?? false),
                                    ),
                                  ),
                                  if (deferPaymentToOtherDays)
                                    OutlinedButton.icon(
                                      onPressed: () async {
                                        final picked = await showDatePicker(
                                          context: dlgCtx,
                                          initialDate: DateTime.now().add(const Duration(days: 7)),
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime(2030),
                                          builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
                                        );
                                        if (picked != null) ss(() => dueDate = picked);
                                      },
                                      icon: const Icon(Icons.event_available_rounded, size: 15),
                                      label: Text(
                                        dueDate != null
                                            ? 'تاريخ السداد: ${dueDate!.year}-${dueDate!.month.toString().padLeft(2, '0')}-${dueDate!.day.toString().padLeft(2, '0')}'
                                            : 'تحديد موعد السداد في يوم آخر',
                                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            ErpDialogField(controller: notesCtrl, hint: 'ملاحظات الطبيب (اختياري)'),
                            if (opValidationError != null) ...[
                              const SizedBox(height: 8),
                              Text(opValidationError!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                        onPressed: () {
                          final clientName = clientCtrl.text.trim().isEmpty ? 'عميل عيادة' : clientCtrl.text.trim();
                          final phone = phoneCtrl.text.trim().isEmpty ? '-' : phoneCtrl.text.trim();
                          final animal = animalCtrl.text.trim().isEmpty ? selectedSpecies : animalCtrl.text.trim();
                          final parsedHeads = isHerd ? int.tryParse(headsCtrl.text.trim()) : 1;
                          if (parsedHeads == null || parsedHeads < 1) {
                            ss(() => opValidationError = 'عدد الرؤوس يجب أن يكون 1 فأكثر');
                            return;
                          }
                          final heads = parsedHeads;
                          final parsedTotal = double.tryParse(totalPriceCtrl.text.trim());
                          if (parsedTotal == null || parsedTotal < 0 || !parsedTotal.isFinite) {
                            ss(() => opValidationError = 'الرجاء إدخال تكلفة صالحة (صفر فأكثر)');
                            return;
                          }
                          final totalCost = parsedTotal;
                          final accProv = ctx.read<AccountingProvider>();
                          if (totalCost > 0 && accProv.isPeriodClosed(DateTime.now())) {
                            ss(() => opValidationError = 'الفترة المحاسبية الحالية مقفلة — لا يمكن ترحيل العملية مالياً');
                            return;
                          }
                          final unitCost = heads > 0 ? totalCost / heads : totalCost;
                          final dueStr = dueDate != null
                              ? '${dueDate!.year}-${dueDate!.month.toString().padLeft(2, '0')}-${dueDate!.day.toString().padLeft(2, '0')}'
                              : null;

                          final invId = vetProv.recordClinicOperation(
                            existingInvoiceId: selectedInvoiceId,
                            visitId: widget.initialVisitData?['id'],
                            clientName: clientName,
                            phone: phone,
                            animalName: animal,
                            species: selectedSpecies,
                            operationName: selectedOp,
                            status: selectedStatus,
                            headCount: heads,
                            unitPrice: unitCost,
                            totalPrice: totalCost,
                            animalScope: isHerd ? 'herd' : 'single',
                            deferPaymentToOtherDays: deferPaymentToOtherDays,
                            paymentDueDate: dueStr,
                            notes: notesCtrl.text.trim(),
                          );

                          String? glWarn;
                          if (totalCost > 0) {
                            try {
                              accProv.recordInvoiceCreationEntry(
                                invoiceId: invId,
                                clientName: clientName,
                                serviceType: 'عملية / ولادة: $selectedOp',
                                netSubtotal: SafeCast.roundMoney(totalCost),
                                vatAmount: SafeCast.roundMoney(totalCost * 0.15),
                                createdBy: 'قسم العمليات بالعيادة',
                              );
                            } catch (e) {
                              glWarn = 'تنبيه محاسبي: $e';
                            }
                          }

                          Navigator.pop(dlgCtx);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(
                                glWarn == null
                                    ? 'تم تسجيل العملية وإدراجها في الفاتورة #$invId بنجاح'
                                    : 'تم تسجيل العملية على الفاتورة #$invId ($glWarn)',
                              ),
                              backgroundColor: glWarn == null ? const Color(0xFF0F6224) : Colors.orange.shade800,
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('اعتماد العملية وإدراجها بالفاتورة', style: TextStyle(fontFamily: 'TajawalB')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      )),
    );
  }

  void _showAddEditDialog(BuildContext ctx,
      [Map<String, dynamic>? old, int? index]) {
    final nameCtrl = TextEditingController(text: old?['name']?.toString());
    final priceCtrl =
        TextEditingController(text: old != null ? '${old['price']}' : '');
    final provider = ctx.read<VeterinaryProvider>();
    final speciesList = provider.speciesList;
    String? selectedSpecies = old?['species']?.toString();
    if (selectedSpecies == null || !speciesList.contains(selectedSpecies)) {
      selectedSpecies = speciesList.isNotEmpty ? speciesList.first : null;
    }
    final isEdit = old != null;
    String? errMsg;

    showDialog(
      context: ctx,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => ErpManagedControllers(controllers: [nameCtrl, priceCtrl], child: StatefulBuilder(
        builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              width: MediaQuery.of(context).size.width * 0.92,
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEdit ? 'تعديل عملية' : 'إضافة عملية',
                        style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.close,
                            size: 20, color: AppColors.textGray),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ErpDialogField(controller: nameCtrl, hint: 'اسم العملية'),
                  const SizedBox(height: 12),
                  speciesList.isEmpty
                      ? const ErpNoSpeciesWarning()
                      : ErpSpeciesDropdown(
                          speciesList: speciesList,
                          selectedSpecies: selectedSpecies,
                          onChanged: (v) => setS(() => selectedSpecies = v),
                        ),
                  const SizedBox(height: 12),
                  ErpDialogField(
                    controller: priceCtrl,
                    hint: 'سعر العملية',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: Icons.attach_money,
                  ),
                  if (errMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(errMsg!, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.red)),
                  ],
                  const SizedBox(height: 22),
                  Center(
                    child: ErpDialogSubmitButton(
                      onPressed: speciesList.isEmpty
                          ? null
                          : () {
                              final name = nameCtrl.text.trim();
                              final price = double.tryParse(priceCtrl.text.trim());
                              if (name.isEmpty) {
                                setS(() => errMsg = 'الرجاء إدخال اسم العملية');
                                return;
                              }
                              if (price == null || price < 0 || !price.isFinite) {
                                setS(() => errMsg = 'الرجاء إدخال سعر صحيح (صفر فأكثر)');
                                return;
                              }
                              if (selectedSpecies != null) {
                                if (isEdit && index != null) {
                                  provider.updateSurgeryCatalogItem(index, name, selectedSpecies!, price);
                                } else {
                                  provider.addSurgeryCatalogItem(name, selectedSpecies!, price);
                                }
                                setState(() => _currentPage = 1);
                                Navigator.of(context).pop();
                              }
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      )),
    );
  }

  void _confirmDelete(BuildContext ctx, int index, String name) {
    showDialog(
      context: ctx,
      barrierColor: Colors.black.withValues(alpha: 0.3),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: ErpDeleteDialog(
          itemName: name,
          onDelete: () {
            ctx.read<VeterinaryProvider>().deleteSurgeryCatalogItem(index);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vetProv = context.watch<VeterinaryProvider>();
    final catalog = vetProv.surgeriesCatalog;
    final opsLog = vetProv.clinicOperationsLog.where((op) {
      final q = _searchQuery.toLowerCase();
      if (q.isEmpty) return true;
      return op['operationName'].toString().toLowerCase().contains(q) ||
          op['clientName'].toString().toLowerCase().contains(q) ||
          op['invoiceId'].toString().toLowerCase().contains(q) ||
          (op['animalName'] ?? '').toString().toLowerCase().contains(q) ||
          (op['species'] ?? '').toString().toLowerCase().contains(q);
    }).toList();

    final filtered = catalog.where((s) {
      final q = _searchQuery.toLowerCase();
      if (q.isEmpty) return true;
      return s['name'].toString().toLowerCase().contains(q) ||
          (s['species'] ?? '').toString().toLowerCase().contains(q);
    }).toList();

    final int totalPages =
        (filtered.length / _itemsPerPage).ceil().clamp(1, 9999);
    if (_currentPage > totalPages) _currentPage = totalPages;
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = (start + _itemsPerPage).clamp(0, filtered.length);
    final paginated = filtered.sublist(start, end);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['العيادة البيطرية', 'قسم العمليات والولادة'],
            addButtonLabel: _tabController.index == 0 ? 'تسجيل عملية / ولادة على فاتورة' : 'إضافة عملية للكتالوج',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (v) => setState(() {
              _searchQuery = v.trim();
              _currentPage = 1;
            }),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
              _currentPage = 1;
            }),
            onAdd: () => _tabController.index == 0
                ? _showRecordClinicOperationDialog(context)
                : _showAddEditDialog(context),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TabBar(
              controller: _tabController,
              onTap: (_) => setState(() {}),
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textGray,
              indicatorColor: AppColors.primary,
              labelStyle: const TextStyle(fontFamily: 'TajawalB', fontSize: 13),
              tabs: [
                Tab(text: 'العمليات والولادة المنفذة (${opsLog.length})'),
                const Tab(text: 'دليل أسعار العمليات المرجعي'),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Live Clinic Operations & Obstetrics linked to Invoices
                opsLog.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.healing_outlined, size: 54, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text(
                              'لا توجد عمليات جراحية أو ولادة مسجلة حالياً',
                              style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, color: AppColors.textDark),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'سجّل أي عملية ولادة أو جراحة لرأس أو قطيع كامل مع ربطها بنفس الفاتورة وخيار الدفع في أيام أخرى',
                              style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: () => _showRecordClinicOperationDialog(context),
                              icon: const Icon(Icons.add_circle_outline, size: 18),
                              label: const Text('تسجيل عملية / ولادة الآن', style: TextStyle(fontFamily: 'TajawalB')),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: opsLog.length,
                        itemBuilder: (context, idx) {
                          final op = opsLog[idx];
                          final invId = op['invoiceId'].toString();
                          final inv = vetProv.findInvoiceById(invId);
                          final isDone = op['status'] == 'تمت العملية';
                          final bool deferred = op['deferPaymentToOtherDays'] == true;
                          final due = op['paymentDueDate']?.toString();
                          final heads = ((op['headCount'] as num?) ?? 1).toInt();

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: isDone ? Colors.green.shade300 : Colors.amber.shade300),
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 400),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            op['operationName'].toString(),
                                            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AppColors.primary),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: isDone ? const Color(0xFFDCFCE7) : Colors.amber.shade50,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              isDone ? '✓ تمت العملية' : op['status'].toString(),
                                              style: TextStyle(
                                                fontFamily: 'TajawalB',
                                                fontSize: 10.5,
                                                color: isDone ? const Color(0xFF166534) : Colors.amber.shade900,
                                              ),
                                            ),
                                          ),
                                          if (deferred)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFDBEAFE),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'دفع في أيام أخرى${due != null && due.isNotEmpty ? " ($due)" : ""}',
                                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: Color(0xFF1E3A8A)),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'العميل: ${op['clientName']} | الحيوان: ${op['animalName']} ($heads رأس) | الفاتورة: #$invId',
                                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                                      ),
                                    ],
                                  ),
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '${((op['totalPrice'] as num?) ?? 0).toStringAsFixed(0)} ر.س',
                                      style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AppColors.textDark),
                                    ),
                                    if (inv != null) ...[
                                      OutlinedButton.icon(
                                        onPressed: () => showDialog(
                                          context: context,
                                          builder: (_) => TaxInvoiceReceiptDialog(
                                            invoice: inv,
                                            onNavigateToModule: widget.onNavigateToModule,
                                          ),
                                        ),
                                        icon: const Icon(Icons.receipt_long_outlined, size: 15),
                                        label: const Text('الفاتورة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                      ),
                                      if (((inv['remainingAmount'] as num?) ?? 0) > 0)
                                        Builder(
                                          builder: (btnCtx) {
                                            bool canCollect = false;
                                            try {
                                              final ap = btnCtx.watch<AuthProvider>();
                                              final fp = btnCtx.watch<FinancialProvider>();
                                              canCollect = ap.canCollectPayments(fp.jobRoles);
                                            } catch (_) {}
                                            if (canCollect && widget.onNavigateToModule != null) {
                                              return ElevatedButton.icon(
                                                onPressed: () => widget.onNavigateToModule!('invoices'),
                                                icon: const Icon(Icons.point_of_sale, size: 15),
                                                label: const Text('شاشة التحصيل (الاستقبال)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5)),
                                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224), foregroundColor: Colors.white),
                                              );
                                            }
                                            return Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Colors.amber.shade50,
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: Colors.amber.shade300),
                                              ),
                                              child: const Text(
                                                'التحصيل عبر الاستقبال',
                                                style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Color(0xFF92400E)),
                                              ),
                                            );
                                          },
                                        ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                // Tab 2: Reference Catalog
                filtered.isEmpty
                    ? Center(
                        child: Text(
                          _searchQuery.isEmpty
                              ? 'لا توجد عمليات مسجلة'
                              : 'لا توجد نتائج مطابقة',
                          style: const TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 14,
                              color: AppColors.textGray),
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: GridView.builder(
                                itemCount: paginated.length,
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 260,
                                  mainAxisExtent: 128,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                ),
                                itemBuilder: (context, i) {
                                  final surgery = paginated[i];
                                  final globalIndex = catalog.indexOf(surgery);
                                  return ErpItemCard(
                                    name: surgery['name'],
                                    species: surgery['species'],
                                    price: surgery['price'],
                                    priceLabel: 'سعر العملية',
                                    nameLabel: 'اسم العملية',
                                    onEdit: () => _showAddEditDialog(
                                        context, surgery, globalIndex),
                                    onDelete: () => _confirmDelete(
                                        context, globalIndex, surgery['name']),
                                  );
                                },
                              ),
                            ),
                          ),
                          if (totalPages > 1)
                            ErpPaginationBar(
                              currentPage: _currentPage,
                              totalPages: totalPages,
                              onPageChanged: (p) =>
                                  setState(() => _currentPage = p),
                            ),
                        ],
                      ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
