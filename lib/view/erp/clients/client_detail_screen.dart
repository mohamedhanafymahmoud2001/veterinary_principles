import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/al_mabadi_document_frame.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';

import '../erp_shared_widgets.dart';

class ClientDetailScreen extends StatefulWidget {
  final Map<String, dynamic> clientData;
  final VoidCallback onBack;

  const ClientDetailScreen({
    super.key,
    required this.clientData,
    required this.onBack,
  });

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Map<String, dynamic> get _client {
    final vetProv = context.read<VeterinaryProvider>();
    final id = widget.clientData['id']?.toString();
    final name = widget.clientData['name']?.toString();
    final live = vetProv.clientsList.where(
      (c) => (id != null && c['id'] == id) || (name != null && c['name'] == name),
    ).firstOrNull;
    return live ?? widget.clientData;
  }

  List<Map<String, dynamic>> get _animals {
    final raw = _client['animals'];
    if (raw is List) {
      return raw.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
    }
    return [];
  }

  List<Map<String, dynamic>> get _invoices {
    final vetProv = context.read<VeterinaryProvider>();
    final cName = (_client['name'] ?? '').toString().trim();
    final cPhone = (_client['phone'] ?? '').toString().trim();
    return vetProv.invoicesList
        .where((inv) {
          final invName = (inv['clientName'] ?? '').toString().trim();
          final invPhone = (inv['phone'] ?? '').toString().trim();
          return (cName.isNotEmpty && invName == cName) ||
              (cPhone.isNotEmpty && cPhone != '-' && invPhone == cPhone);
        })
        .map((inv) => {
              'invId': (inv['id'] ?? '').toString(),
              'date': (inv['date'] ?? '').toString(),
              'service': (inv['serviceType'] ?? inv['notes'] ?? 'خدمات بيطرية').toString(),
              'total': SafeCast.toDouble(inv['grandTotal']),
              'paid': SafeCast.toDouble(inv['paidAmount']),
              'remaining': SafeCast.toDouble(inv['remainingAmount']),
              'status': (inv['paymentStatus'] ?? 'معلقة').toString(),
              'qty': SafeCast.toInt(inv['headCount'], 1),
              'animalScope': (inv['animalScope'] ?? 'single').toString(),
              'headCount': SafeCast.toInt(inv['headCount'], 1),
            })
        .toList();
  }

  List<Map<String, dynamic>> get _visits {
    final vetProv = context.read<VeterinaryProvider>();
    final cName = (_client['name'] ?? '').toString().trim();
    final cPhone = (_client['phone'] ?? '').toString().trim();
    return vetProv.reservationsVisitsList
        .where((v) {
          final vName = (v['customerName'] ?? v['client'] ?? v['clientName'] ?? '').toString().trim();
          final vPhone = (v['phone'] ?? '').toString().trim();
          return (cName.isNotEmpty && vName == cName) ||
              (cPhone.isNotEmpty && cPhone != '-' && vPhone == cPhone);
        })
        .map((v) {
          final linkedId = v['linkedInvoiceId']?.toString();
          final linkedInv = (linkedId != null && linkedId.isNotEmpty)
              ? vetProv.findInvoiceById(linkedId)
              : null;
          final cost = linkedInv != null
              ? SafeCast.toDouble(linkedInv['grandTotal'])
              : SafeCast.toDouble(v['cost'] ?? v['totalAmount']);
          return {
            'visitId': 'VST-${v['id'] ?? ''}',
            'date': (v['date'] ?? '').toString(),
            'doctor': (v['doctor'] ?? v['doctorName'] ?? 'الفريق البيطري').toString(),
            'department': (v['service'] ?? 'العيادة البيطرية').toString(),
            'diagnosis': (v['latestDiagnosis'] ?? v['diagnosis'] ?? v['notes'] ?? v['status'] ?? 'زيارة مسجلة').toString(),
            'cost': cost,
          };
        })
        .toList();
  }

  List<Map<String, dynamic>> get _pointsHistory {
    final id = (_client['id'] ?? '').toString();
    return context.read<VeterinaryProvider>().loyaltyHistoryForClient(id);
  }

  List<String> _speciesOptions() {
    final fromProv = context
        .read<VeterinaryProvider>()
        .speciesList
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    return fromProv.isNotEmpty
        ? fromProv
        : ['إبل', 'ماعز', 'خراف', 'قطط', 'كلاب', 'خيل', 'طيور / صقور'];
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // 1. Single Animal Addition Dialog
  void _showAddAnimalDialog() {
    final nameCtrl = TextEditingController();
    final breedCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    final chipCtrl = TextEditingController();
    final speciesList = _speciesOptions();
    String type = speciesList.first;
    String gender = 'أنثى';

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [nameCtrl, breedCtrl, ageCtrl, chipCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.pets_rounded, color: AppColors.primary, size: 22),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('إضافة حيوان جديد لملف العميل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الحيوان *', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: type,
                              decoration: const InputDecoration(labelText: 'الفصيلة', border: OutlineInputBorder()),
                              items: speciesList
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                                  .toList(),
                              onChanged: (val) => setDialogState(() => type = val!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(controller: breedCtrl, decoration: const InputDecoration(labelText: 'السلالة', border: OutlineInputBorder())),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(controller: ageCtrl, decoration: const InputDecoration(labelText: 'العمر', border: OutlineInputBorder())),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: gender,
                              decoration: const InputDecoration(labelText: 'الجنس', border: OutlineInputBorder()),
                              items: ['ذكر', 'أنثى'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                              onChanged: (val) => setDialogState(() => gender = val!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(controller: chipCtrl, decoration: const InputDecoration(labelText: 'رقم الشريحة الإلكترونية (Microchip)', border: OutlineInputBorder())),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () {
                    final animalName = nameCtrl.text.trim();
                    if (animalName.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال اسم الحيوان'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    final clientId = (_client['id'] ?? '').toString();
                    this.context.read<VeterinaryProvider>().addClientAnimal(clientId, {
                      'name': animalName,
                      'type': type,
                      'breed': breedCtrl.text.trim().isEmpty ? 'أصيل' : breedCtrl.text.trim(),
                      'age': ageCtrl.text.trim().isEmpty ? 'سنة واحدة' : ageCtrl.text.trim(),
                      'gender': gender,
                      'microchip': chipCtrl.text.trim().isEmpty ? UniqueIdGenerator.next('CHIP') : chipCtrl.text.trim(),
                      'vaxStatus': 'تم تسجيل الحيوان ✅',
                      'isHerd': false,
                      'headCount': 1,
                      'notes': 'مسجل حديثاً بالملف',
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('تمت إضافة الحيوان ($animalName) لملف العميل وحفظه بنجاح'), backgroundColor: const Color(0xFF0F6224)),
                    );
                  },
                  child: const Text('حفظ الحيوان', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showEditAnimalDialog(int index, Map<String, dynamic> animal) {
    final nameCtrl = TextEditingController(text: (animal['name'] ?? '').toString());
    final breedCtrl = TextEditingController(text: (animal['breed'] ?? '').toString());
    final ageCtrl = TextEditingController(text: (animal['age'] ?? '').toString());
    final chipCtrl = TextEditingController(text: (animal['microchip'] ?? '').toString());
    final speciesList = _speciesOptions();
    final currentType = (animal['type'] ?? speciesList.first).toString();
    if (!speciesList.contains(currentType) && currentType.isNotEmpty) {
      speciesList.add(currentType);
    }
    String type = currentType;
    String gender = (animal['gender'] == 'ذكر') ? 'ذكر' : 'أنثى';

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [nameCtrl, breedCtrl, ageCtrl, chipCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('تعديل بيانات الحيوان / القطيع', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم *', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: type,
                        decoration: const InputDecoration(labelText: 'الفصيلة', border: OutlineInputBorder()),
                        items: speciesList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (val) => setDialogState(() => type = val!),
                      ),
                      const SizedBox(height: 10),
                      TextField(controller: breedCtrl, decoration: const InputDecoration(labelText: 'السلالة', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: TextField(controller: ageCtrl, decoration: const InputDecoration(labelText: 'العمر', border: OutlineInputBorder()))),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: gender,
                              decoration: const InputDecoration(labelText: 'الجنس', border: OutlineInputBorder()),
                              items: ['ذكر', 'أنثى'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                              onChanged: (val) => setDialogState(() => gender = val!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(controller: chipCtrl, decoration: const InputDecoration(labelText: 'الشريحة', border: OutlineInputBorder())),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () {
                    final cleanName = nameCtrl.text.trim();
                    if (cleanName.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('اسم الحيوان مطلوب'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    final clientId = (_client['id'] ?? '').toString();
                    this.context.read<VeterinaryProvider>().updateClientAnimal(clientId, index, {
                      ...animal,
                      'name': cleanName,
                      'type': type,
                      'breed': breedCtrl.text.trim(),
                      'age': ageCtrl.text.trim(),
                      'gender': gender,
                      'microchip': chipCtrl.text.trim(),
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(content: Text('تم تحديث بيانات الحيوان بنجاح'), backgroundColor: Color(0xFF0F6224)),
                    );
                  },
                  child: const Text('حفظ التعديلات', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _confirmDeleteAnimal(int index, Map<String, dynamic> animal) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد حذف السجل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
          content: Text('هل تريد حذف "${animal['name']}" من ملف العميل؟', style: const TextStyle(fontFamily: 'TajawalR')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
              onPressed: () {
                final clientId = (_client['id'] ?? '').toString();
                this.context.read<VeterinaryProvider>().deleteClientAnimal(clientId, index);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text('تم حذف سجل الحيوان من الملف'), backgroundColor: Colors.red),
                );
              },
              child: const Text('حذف', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // 2. Bulk Herd/Flock Animals Addition Dialog (إضافة كمية/قطيع حيوانات دفعة واحدة)
  void _showBulkAnimalDialog() {
    final qtyCtrl = TextEditingController(text: '20');
    final prefixCtrl = TextEditingController(text: 'HERD-TAG-');
    final breedCtrl = TextEditingController(text: 'محلي ممتاز');
    final ageCtrl = TextEditingController(text: 'سنتان');
    final speciesList = _speciesOptions();
    String type = speciesList.first;
    String vaxStatus = 'تطعيم البروسيلا والمالطية معتمد ✅';

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [qtyCtrl, prefixCtrl, breedCtrl, ageCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.groups_rounded, color: AppColors.primary, size: 24),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('إضافة كمية حيوانات / قطيع دفعة واحدة 🐑🐪', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200)),
                        child: const Text(
                          'تتيح هذه الخاصية إضافة قطيع كامل (أغنام، إبل، خيل، طيور) لملف العميل دفعة واحدة وحفظه في السجل الدائم للعميل.',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.indigo),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: qtyCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'العدد / الكمية المطلوب إضافتها', prefixIcon: Icon(Icons.numbers_rounded, size: 18), border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: type,
                              decoration: const InputDecoration(labelText: 'نوع القطيع', border: OutlineInputBorder()),
                              items: speciesList
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                                  .toList(),
                              onChanged: (val) => setDialogState(() => type = val!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(controller: prefixCtrl, decoration: const InputDecoration(labelText: 'بادئة التتبع (Prefix)', border: OutlineInputBorder())),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(controller: breedCtrl, decoration: const InputDecoration(labelText: 'السلالة / الصنف', border: OutlineInputBorder())),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(controller: ageCtrl, decoration: const InputDecoration(labelText: 'متوسط العمر', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: vaxStatus,
                        decoration: const InputDecoration(labelText: 'الحالة الصحية والتطعيمات الأولية', border: OutlineInputBorder()),
                        items: [
                          'تطعيم البروسيلا والمالطية معتمد ✅',
                          'تطعيم ساري وقيد المتابعة ✅',
                          'خالي من الأمراض وفحص ظاهري سليمة ✅',
                          'يحتاج فحص شامل ومتابعة ⚠️',
                        ].map((v) => DropdownMenuItem(value: v, child: Text(v, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)))).toList(),
                        onChanged: (val) => setDialogState(() => vaxStatus = val!),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224)),
                  onPressed: () {
                    final int qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                    if (qty <= 0) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال عدد رؤوس أكبر من الصفر'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    final String prefix = prefixCtrl.text.trim().isEmpty ? 'TAG-' : prefixCtrl.text.trim();
                    final clientId = (_client['id'] ?? '').toString();
                    if (clientId.isEmpty) return;

                    this.context.read<VeterinaryProvider>().addClientHerd(
                          clientId: clientId,
                          herdName: 'قطيع $type ($prefix - $qty رأس)',
                          species: type,
                          breed: breedCtrl.text.trim().isEmpty ? 'محلي' : breedCtrl.text.trim(),
                          headCount: qty,
                        );

                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text('تمت إضافة قطيع مكون من ($qty) رأس لملف العميل بنجاح! 🚀'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_task, color: Colors.white, size: 18),
                  label: const Text('تأكيد وإضافة القطيع دفعة واحدة', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  // 3. Bulk Invoicing Dialog for Quantity of Animals (فاتورة تجميعية لكمية حيوانات)
  void _showBulkInvoicingDialog() {
    final qtyCtrl = TextEditingController(text: '15');
    final pricePerHeadCtrl = TextEditingController(text: '120');
    final serviceNameCtrl = TextEditingController(text: 'فحص البروسيلا والتزريع البكتيري الميداني');
    String serviceCategory = 'تحاليل واختبارات مختبرية LIS';
    String paymentMethod = 'بطاقة شبكة / مدى';

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [qtyCtrl, pricePerHeadCtrl, serviceNameCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          final int qty = (int.tryParse(qtyCtrl.text.trim()) ?? 0).clamp(0, 100000);
          final double pricePerHead = double.tryParse(pricePerHeadCtrl.text.trim()) ?? 0.0;
          final double totalAmount = SafeCast.roundMoney(qty * pricePerHead);
          final double vatAmt = SafeCast.roundMoney(totalAmount * 0.15);
          final double grossTotal = SafeCast.roundMoney(totalAmount + vatAmt);

          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 24),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('إنشاء فاتورة تجميعية لقطيع / عدة حيوانات 🧾', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber.shade300)),
                        child: Text(
                          'إنشاء فاتورة موحدة لعدد غنم/إبل/خيل للعميل: ${_client['name']} وتطبيق أسعار الجملة للقطاع.',
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.brown),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: serviceCategory,
                        decoration: const InputDecoration(labelText: 'نوع الخدمة الجماعية', border: OutlineInputBorder()),
                        items: [
                          'تحاليل واختبارات مختبرية LIS',
                          'كشوفات وعلاجات عيادة ميدانية',
                          'صرف أدوية ولقاحات صيدلية جماعية',
                          'اشتراك باقة وحصص رعاية',
                        ].map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)))).toList(),
                        onChanged: (val) => setDialogState(() => serviceCategory = val!),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: serviceNameCtrl,
                        decoration: const InputDecoration(labelText: 'بيان الخدمة بالتفصيل', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: qtyCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setDialogState(() {}),
                              decoration: const InputDecoration(labelText: 'عدد الحيوانات / الماشية', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: pricePerHeadCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setDialogState(() {}),
                              decoration: const InputDecoration(labelText: 'سعر الرأس / الوحدة (ر.س)', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Builder(
                        builder: (payCtx) {
                          bool allowDirectCollection = true;
                          try {
                            final ap = payCtx.read<AuthProvider>();
                            final fp = payCtx.read<FinancialProvider>();
                            if (ap.isAuthenticated && !ap.canCollectPayments(fp.jobRoles)) {
                              allowDirectCollection = false;
                            }
                          } catch (_) {}
                          if (!allowDirectCollection) {
                            paymentMethod = 'آجل';
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.amber.shade300),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.info_outline, size: 18, color: Color(0xFF92400E)),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'سيتم إصدار الفاتورة وإحالتها للاستقبال للتحصيل (التحصيل المالي متاح لموظف الاستقبال فقط).',
                                      style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Color(0xFF92400E)),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return DropdownButtonFormField<String>(
                            initialValue: paymentMethod,
                            decoration: const InputDecoration(labelText: 'طريقة السداد والتحصيل', border: OutlineInputBorder()),
                            items: ['بطاقة شبكة / مدى', 'دفع نقدي (كاش)', 'تحويل بنكي مباشر', 'آجل']
                                .map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                                .toList(),
                            onChanged: (val) => setDialogState(() => paymentMethod = val!),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('الإجمالي شامل الضريبة 15%:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                            Text('${grossTotal.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () {
                    final serviceText = serviceNameCtrl.text.trim();
                    if (qty <= 0 || pricePerHead <= 0 || serviceText.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال الكمية وسعر الرأس والبيان بشكل صحيح'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    final accProv = this.context.read<AccountingProvider>();
                    if (accProv.isPeriodClosed(DateTime.now())) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('الفترة المحاسبية الحالية مغلقة! لا يمكن إصدار فاتورة جديدة.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    final vetProv = this.context.read<VeterinaryProvider>();
                    final finProv = this.context.read<FinancialProvider>();
                    final clientName = _client['name']?.toString() ?? 'عميل';
                    final clientPhone = _client['phone']?.toString() ?? '-';
                    final branch = _client['branch']?.toString() ?? 'الفرع الرئيسي';
                    bool canCollectNow = true;
                    try {
                      final ap = this.context.read<AuthProvider>();
                      if (ap.isAuthenticated && !ap.canCollectPayments(finProv.jobRoles)) {
                        canCollectNow = false;
                      }
                    } catch (_) {}
                    final bool isCredit = !canCollectNow || paymentMethod.trim() == 'آجل';
                    final double paidNow = isCredit ? 0.0 : grossTotal;

                    final bool isLabCategory = serviceCategory.contains('مختبر') || serviceCategory.contains('تحاليل');
                    final newInvId = vetProv.createDirectInvoice(
                      clientName: clientName,
                      phone: clientPhone,
                      animalName: 'قطيع ($qty رأس)',
                      species: 'قطيع / متعدد',
                      serviceType: serviceCategory,
                      items: [
                        {
                          'name': '$serviceText ($qty رأس)',
                          'qty': qty,
                          'unitPrice': pricePerHead,
                          'total': totalAmount,
                          if (isLabCategory) 'isLabItem': true,
                          if (isLabCategory) 'category': 'المختبر البيطري',
                        },
                      ],
                      notes: 'فاتورة جماعية لقطيع ($qty رأس) من ملف العميل',
                      paymentMethod: paymentMethod,
                      paidAmount: paidNow,
                      animalScope: 'herd',
                      headCount: qty,
                    );
                    accProv.recordInvoiceCreationEntry(
                      invoiceId: newInvId,
                      clientName: clientName,
                      serviceType: serviceCategory,
                      netSubtotal: totalAmount,
                      vatAmount: vatAmt,
                      createdBy: 'ملف العميل',
                      branch: branch,
                    );
                    if (!isCredit && paidNow > 0) {
                      final targetAcc = (paymentMethod.contains('بنك') ||
                              paymentMethod.contains('شبكة') ||
                              paymentMethod.contains('مدى') ||
                              paymentMethod.contains('شيك'))
                          ? 'البنك الأهلي السعودي (SNB)'
                          : 'خزينة الفرع الرئيسي';
                      accProv.recordInvoicePaymentEntry(
                        invoiceId: newInvId,
                        clientName: clientName,
                        amount: paidNow,
                        paymentMethod: paymentMethod,
                        accountUsed: targetAcc,
                        createdBy: 'ملف العميل',
                        branch: branch,
                      );
                      finProv.addReceiptVoucher(
                        account: targetAcc,
                        amount: paidNow,
                        party: clientName,
                        notes: 'تحصيل فاتورة قطيع ($newInvId - $qty رأس)',
                      );
                    }
                    if (serviceCategory.contains('مختبر')) {
                      final now = DateTime.now();
                      this.context.read<LabProvider>().addOrder(
                            LabSampleOrder(
                              id: UniqueIdGenerator.next('LAB'),
                              barcode: UniqueIdGenerator.next('SMP'),
                              invoiceId: newInvId,
                              patientName: 'قطيع $clientName ($qty رأس)',
                              speciesOrType: 'قطيع ($qty رأس)',
                              doctorName: 'د. المزرعة / العيادة',
                              testCategory: serviceText,
                              deviceName: 'HumaReader HS 96-Well',
                              orderDate: now,
                              status: SampleStatus.pendingDevice,
                              results: const [],
                              testPrice: totalAmount,
                              patientInfo: VetPatientInfo(
                                animalName: 'قطيع ($qty رأس)',
                                species: 'قطيع / ماشية',
                                breed: 'غير محدد',
                                age: '$qty رأس',
                                gender: 'مختلط / قطيع',
                                weight: '-',
                                region: _client['region']?.toString() ?? 'حفر الباطن',
                                animalScope: 'herd',
                                headCount: qty,
                              ),
                            ),
                            customerName: clientName,
                            customerPhone: clientPhone,
                            paymentStatus: isCredit ? 'غير مدفوعة' : 'مدفوعة',
                            sourceMode: 'فاتورة قطيع جماعية',
                          );
                    }
                    final dateStr = SafeCast.formatDate(DateTime.now());

                    Navigator.pop(ctx);
                    _showPrintPreviewDialog({
                      'invId': newInvId,
                      'date': dateStr,
                      'clientName': clientName,
                      'phone': clientPhone,
                      'service': serviceText,
                      'qty': qty,
                      'pricePerHead': pricePerHead,
                      'total': grossTotal,
                      'status': isCredit ? 'غير مدفوعة' : 'مدفوعة',
                      'animalScope': 'herd',
                      'headCount': qty,
                    });
                  },
                  icon: const Icon(Icons.receipt_rounded, color: Colors.white, size: 18),
                  label: const Text('اصدار وحفظ الفاتورة الجماعية', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  // 4. Individual Animal Medical Profile Dialog (السجل الطبي المستقل للحيوان — بيانات حقيقية)
  void _showAnimalMedicalProfileDialog(Map<String, dynamic> animal) {
    final vetProv = context.read<VeterinaryProvider>();
    final labProv = context.read<LabProvider>();
    final animalName = (animal['name'] ?? '').toString().trim();
    final clientName = (_client['name'] ?? '').toString().trim();

    bool matchesAnimal(String candidate, {String? owner}) {
      final cn = candidate.trim();
      if (animalName.isNotEmpty && cn.contains(animalName)) return true;
      if (owner != null && clientName.isNotEmpty && owner.trim() == clientName && cn.isEmpty) return true;
      return false;
    }

    final realLabOrders = labProv.orders.where((o) {
      final pName = o.patientName;
      final invOwner = labProv.resolveInvoiceOwnerName(o.invoiceId, '');
      return matchesAnimal(pName) ||
          (clientName.isNotEmpty && invOwner == clientName && (animalName.isEmpty || pName.contains(animalName) || pName.contains('قطيع')));
    }).toList();

    final realVisits = vetProv.reservationsVisitsList.where((v) {
      final vClient = (v['customerName'] ?? v['client'] ?? v['clientName'] ?? '').toString().trim();
      final vAnimal = (v['animalName'] ?? v['animal'] ?? '').toString().trim();
      return (clientName.isNotEmpty && vClient == clientName) &&
          (animalName.isEmpty || vAnimal.isEmpty || vAnimal.contains(animalName));
    }).toList();

    final realOperations = vetProv.clinicOperationsLog.where((op) {
      final opClient = (op['clientName'] ?? '').toString().trim();
      final opAnimal = (op['animalName'] ?? '').toString().trim();
      return (clientName.isNotEmpty && opClient == clientName) &&
          (animalName.isEmpty || opAnimal.isEmpty || opAnimal.contains(animalName));
    }).toList();

    final realPharmacy = vetProv.pharmacyOrdersList.where((po) {
      final poClient = (po['clientName'] ?? '').toString().trim();
      final poAnimal = (po['animalName'] ?? '').toString().trim();
      return (clientName.isNotEmpty && poClient == clientName) &&
          (animalName.isEmpty || poAnimal.isEmpty || poAnimal.contains(animalName));
    }).toList();

    final timelineTiles = <Widget>[];
    for (final o in realLabOrders) {
      final summary = o.results.isNotEmpty
          ? o.results.take(3).map((r) => '${r.code}: ${r.isQualitative ? r.textResult : r.value} ${r.unit}').join(' | ')
          : (o.pathologistNotes?.isNotEmpty == true ? o.pathologistNotes! : 'حالة العينة: ${o.status.name}');
      timelineTiles.add(
        ListTile(
          dense: true,
          leading: const Icon(Icons.science, color: Colors.purple),
          title: Text('${o.testCategory} (${o.barcode})', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
          subtitle: Text('${SafeCast.formatDate(o.orderDate)} | $summary', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
        ),
      );
    }
    for (final v in realVisits) {
      final diag = (v['latestDiagnosis'] ?? v['diagnosis'] ?? v['service'] ?? 'زيارة عيادة').toString();
      timelineTiles.add(
        ListTile(
          dense: true,
          leading: const Icon(Icons.medical_information, color: AppColors.primary),
          title: Text('زيارة #${v['id'] ?? '-'} — $diag', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
          subtitle: Text('${v['date'] ?? '-'} | الحالة: ${v['status'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
        ),
      );
    }
    for (final op in realOperations) {
      timelineTiles.add(
        ListTile(
          dense: true,
          leading: const Icon(Icons.healing, color: Colors.teal),
          title: Text('عملية: ${op['operationType'] ?? op['name'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
          subtitle: Text('${op['date'] ?? '-'} | ${op['status'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
        ),
      );
    }
    for (final po in realPharmacy) {
      final meds = ((po['prescribedMedicines'] as List?) ?? const [])
          .whereType<Map>()
          .map((m) => m['name']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .take(3)
          .join('، ');
      timelineTiles.add(
        ListTile(
          dense: true,
          leading: const Icon(Icons.medication, color: Colors.green),
          title: Text('وصفة صيدلية #${po['id'] ?? '-'} (${po['status'] ?? '-'})', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
          subtitle: Text('${po['date'] ?? '-'} | ${meds.isNotEmpty ? meds : "أدوية منصرفة"}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
        ),
      );
    }

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.medical_services_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('السجل الطبي الشامل: ${animal['name']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 16))),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('النوع والسلالة: ${animal['type'] ?? '-'} | ${animal['breed'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                        Text('العمر والجنس: ${animal['age'] ?? '-'} | ${animal['gender'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                        Text('الشريحة (Microchip): ${animal['microchip'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.primary)),
                        Text('حالة التطعيمات: ${animal['vaxStatus'] ?? 'غير محدد'}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Colors.green)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('سجل الفحوصات المختبرية والكشوفات والوصفات (${timelineTiles.length} سجل):', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13.5)),
                  const SizedBox(height: 8),
                  if (timelineTiles.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'لا توجد كشوفات أو تحاليل أو وصفات مسجلة لهذا الحيوان حتى الآن.',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                        ),
                      ),
                    )
                  else
                    for (int i = 0; i < timelineTiles.length; i++) ...[
                      timelineTiles[i],
                      if (i < timelineTiles.length - 1) const Divider(height: 1),
                    ],
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق السجل الطبي', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // 5. Printable Document Preview Sheet Dialog (معاينة الفاتورة وتصديرها للطباعة)
  void _showPrintPreviewDialog(Map<String, dynamic> invData) {
    final invId = invData['invId']?.toString() ?? 'INV-000';
    final dateStr = invData['date']?.toString() ?? '';
    final clientName = invData['clientName']?.toString() ?? _client['name']?.toString() ?? '-';
    final phone = invData['phone']?.toString() ?? _client['phone']?.toString() ?? '-';
    final service = invData['service']?.toString() ?? '-';
    final qty = invData['qty']?.toString() ?? '1';
    final pricePerHead = invData['pricePerHead']?.toString() ?? '0';
    final totalNum = (invData['total'] as num?)?.toDouble() ?? double.tryParse(invData['total']?.toString() ?? '0') ?? 0.0;

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(maxWidth: 780, maxHeight: MediaQuery.of(context).size.height * 0.9),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: AlMabadiDocumentFrame(
                      bannerTitle: 'فاتورة ضريبية مبسطة - Simplified Tax Invoice',
                      barcodeValue: invId,
                      qrData: ZatcaQrHelper.encodeTlvBase64(
                        sellerName: ClinicIdentity.nameAr,
                        vatNumber: ClinicIdentity.vatNumber,
                        timestamp: DateTime.tryParse(dateStr) ?? DateTime.now(),
                        totalWithVat: totalNum,
                        vatAmount: SafeCast.roundMoney(totalNum * 0.15 / 1.15),
                      ),
                      rightColumnPairs: [
                        MapEntry('اسم المالك / العميل', clientName),
                        MapEntry('الخدمة / البيان', service),
                        MapEntry('المنطقة', _client['region']?.toString() ?? 'حفر الباطن'),
                        MapEntry('نوع الحساب', _client['type']?.toString() ?? 'عميل مسجل'),
                      ],
                      leftColumnPairs: [
                        MapEntry('رقم الفاتورة', invId),
                        MapEntry('جوال العميل', phone),
                        MapEntry('الكمية / العدد', qty),
                        MapEntry('تاريخ الفاتورة', dateStr),
                      ],
                      directorLabel: 'المحاسب / الإدارة المالية',
                      notesText: 'فاتورة صادرة عن مختبر وعيادة المبادئ البيطري — ملف العميل.',
                      body: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Table(
                            border: TableBorder.all(color: Colors.grey.shade400),
                            children: [
                              const TableRow(
                                decoration: BoxDecoration(color: AlMabadiPalette.tableHeaderBg),
                                children: [
                                  Padding(padding: EdgeInsets.all(8), child: Text('البيان / الخدمة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12), textAlign: TextAlign.center)),
                                  Padding(padding: EdgeInsets.all(8), child: Text('العدد', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12), textAlign: TextAlign.center)),
                                  Padding(padding: EdgeInsets.all(8), child: Text('سعر الوحدة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12), textAlign: TextAlign.center)),
                                  Padding(padding: EdgeInsets.all(8), child: Text('الإجمالي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12), textAlign: TextAlign.center)),
                                ],
                              ),
                              TableRow(
                                children: [
                                  Padding(padding: const EdgeInsets.all(8), child: Text(service, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                  Padding(padding: const EdgeInsets.all(8), child: Text(qty, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12), textAlign: TextAlign.center)),
                                  Padding(padding: const EdgeInsets.all(8), child: Text('$pricePerHead ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12), textAlign: TextAlign.center)),
                                  Padding(padding: const EdgeInsets.all(8), child: Text('${totalNum.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12), textAlign: TextAlign.center)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: AlMabadiPalette.tableHeaderBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AlMabadiPalette.maroon),
                              ),
                              child: Text(
                                'الإجمالي النهائي: ${totalNum.toStringAsFixed(2)} ر.س',
                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AlMabadiPalette.maroon),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM'))),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AlMabadiPalette.green),
                      onPressed: () async {
                        final unitPrice = (invData['pricePerHead'] as num?)?.toDouble() ?? double.tryParse(pricePerHead) ?? totalNum;
                        final qtyNum = int.tryParse(qty) ?? 1;
                        final taxAmt = totalNum * 0.15 / 1.15;
                        final subAmt = totalNum - taxAmt;
                        final path = await LabExportService.exportTaxInvoiceHtml({
                          'id': invId,
                          'date': dateStr,
                          'clientName': clientName,
                          'phone': phone,
                          'region': _client['region']?.toString() ?? 'حفر الباطن',
                          'barcode': invId,
                          'animal': qtyNum > 1 ? 'قطيع ($qtyNum رأس)' : 'حيوان فردي',
                          'animalScope': invData['animalScope']?.toString() ?? (qtyNum > 1 ? 'herd' : 'single'),
                          'headCount': (invData['headCount'] as num?)?.toInt() ?? qtyNum,
                          'serviceType': service,
                          'subtotal': subAmt,
                          'discount': 0.0,
                          'taxAmount': taxAmt,
                          'grandTotal': totalNum,
                          'paidAmount': SafeCast.toDouble(invData['paid'], 0.0),
                          'remainingAmount': SafeCast.toDouble(invData['remaining'], (totalNum - SafeCast.toDouble(invData['paid'], 0.0)).clamp(0.0, double.infinity)),
                          'paymentStatus': invData['status']?.toString() ?? 'معلقة',
                          'items': [
                            {'name': service, 'qty': qtyNum, 'unitPrice': unitPrice, 'total': totalNum},
                          ],
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم تصدير الفاتورة الرسمية (PDF/Print): $path'),
                              backgroundColor: AlMabadiPalette.green,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.print_rounded, color: Colors.white, size: 18),
                      label: const Text('طباعة / تصدير PDF', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<VeterinaryProvider>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
            onPressed: widget.onBack,
          ),
          title: Text(
            'الملف الشامل للعميل: ${_client['name']}',
            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: AppColors.textDark),
          ),
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textGray,
            labelStyle: const TextStyle(fontFamily: 'TajawalB', fontSize: 13),
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(text: 'البيانات الشخصية'),
              Tab(text: 'الحيوانات والقطعان'),
              Tab(text: 'الفواتير والديونات'),
              Tab(text: 'سجل الزيارات والعيادة'),
              Tab(text: 'نقاط الولاء'),
            ],
          ),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 900;
            final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
            final double horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
            final double headerFontSize = isDesktop ? 18.0 : (isTablet ? 16.0 : 14.0);

            return TabBarView(
              controller: _tabController,
              children: [
                _buildProfileTab(horizontalPadding),
                _buildAnimalsTab(horizontalPadding, headerFontSize, isDesktop, isTablet),
                _buildInvoicesTab(horizontalPadding, headerFontSize, isDesktop, isTablet),
                _buildVisitsTab(horizontalPadding, headerFontSize),
                _buildLoyaltyTab(horizontalPadding, headerFontSize),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileTab(double horizontalPadding) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE0E0E0))),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, size: 36, color: AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_client['name'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 18)),
                      const SizedBox(height: 4),
                      Text('رقم الملف: ${_client['id']} | الفرع التابع: ${_client['branch']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(20)),
                  child: Text(_client['tier'].toString(), style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Colors.amber.shade900)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimalsTab(double horizontalPadding, double headerFontSize, bool isDesktop, bool isTablet) {
    final double maxCrossAxisExtent = isDesktop ? 400.0 : (isTablet ? 380.0 : 340.0);
    final double mainAxisExtent = isDesktop ? 230.0 : (isTablet ? 220.0 : 205.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'قائمة الحيوانات والقطعان المعتمدة (${_animals.length}):',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: headerFontSize),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (isDesktop || isTablet) ...[
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: _showAddAnimalDialog,
                  icon: const Icon(Icons.add, color: Colors.white, size: 16),
                  label: const Text('إضافة حيوان واحد', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 12)),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224)),
                  onPressed: _showBulkAnimalDialog,
                  icon: const Icon(Icons.groups_rounded, color: Colors.white, size: 16),
                  label: const Text('إضافة كمية حيوانات / قطيع 🐑🐪', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 12)),
                ),
              ] else ...[
                PopupMenuButton<String>(
                  icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 24),
                  onSelected: (value) {
                    if (value == 'single') _showAddAnimalDialog();
                    if (value == 'bulk') _showBulkAnimalDialog();
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'single', child: Text('إضافة حيوان واحد', style: TextStyle(fontFamily: 'TajawalM'))),
                    const PopupMenuItem(value: 'bulk', child: Text('إضافة كمية / قطيع 🐑🐪', style: TextStyle(fontFamily: 'TajawalM'))),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: maxCrossAxisExtent,
                mainAxisExtent: mainAxisExtent < 230 ? 230 : mainAxisExtent,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: _animals.length,
              itemBuilder: (context, index) {
                final animal = _animals[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.pets, color: AppColors.primary, size: 22),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text((animal['name'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                Text('${animal['type'] ?? '-'} - ${animal['breed'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'تعديل',
                            icon: const Icon(Icons.edit_outlined, size: 17, color: AppColors.primary),
                            onPressed: () => _showEditAnimalDialog(index, animal),
                          ),
                          IconButton(
                            tooltip: 'حذف',
                            icon: Icon(Icons.delete_outline, size: 17, color: Colors.red.shade700),
                            onPressed: () => _confirmDeleteAnimal(index, animal),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('العمر والجنس: ${animal['age'] ?? '-'} | ${animal['gender'] ?? 'غير محدد'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5)),
                      Text(
                        animal['isHerd'] == true
                            ? 'نطاق القطيع: ${SafeCast.toInt(animal['headCount'], 1)} رأس'
                            : 'الشريحة (Microchip): ${animal['microchip'] ?? '-'}',
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                      const SizedBox(height: 4),
                      Text((animal['vaxStatus'] ?? 'مسجل بالملف ✅').toString(), style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: Colors.green.shade900)),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 4), side: const BorderSide(color: AppColors.primary)),
                          onPressed: () => _showAnimalMedicalProfileDialog(animal),
                          icon: const Icon(Icons.medical_information, size: 14, color: AppColors.primary),
                          label: const Text('عرض السجل الطبي المستقل 📋', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AppColors.primary)),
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

  Widget _buildInvoicesTab(double horizontalPadding, double headerFontSize, bool isDesktop, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('سجل الفواتير والتحصيلات الماليات:', style: TextStyle(fontFamily: 'TajawalB', fontSize: headerFontSize)),
              const Spacer(),
              if (isDesktop || isTablet)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6224)),
                  onPressed: _showBulkInvoicingDialog,
                  icon: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 16),
                  label: const Text('فاتورة جماعية لقطيع / عدة حيوانات 🧾', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 12)),
                )
              else
                IconButton(
                  icon: const Icon(Icons.receipt_long_rounded, color: Color(0xFF0F6224), size: 22),
                  onPressed: _showBulkInvoicingDialog,
                  tooltip: 'فاتورة جماعية',
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _invoices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('لا توجد فواتير', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray)),
                        const SizedBox(height: 4),
                        const Text('ستظهر هنا الفواتير بعد إنشائها', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                      ],
                    ),
                  )
                : isDesktop
                    ? SingleChildScrollView(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 900),
                            child: _buildInvoicesDataTable(),
                          ),
                        ),
                      )
                    : _buildInvoicesCardList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoicesDataTable() {
    return DataTable(
      headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
      columns: const [
        DataColumn(label: Text('رقم الفاتورة / المستند', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
        DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
        DataColumn(label: Text('البيان والخدمة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
        DataColumn(label: Text('الإجمالي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
        DataColumn(label: Text('المسدد', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
        DataColumn(label: Text('المتبقي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
        DataColumn(label: Text('الحالة والطباعة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
      ],
      rows: _invoices.map((inv) {
        final double rem = SafeCast.toDouble(inv['remaining']);
        return DataRow(cells: [
          DataCell(Text((inv['invId'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
          DataCell(Text((inv['date'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
          DataCell(Text((inv['service'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
          DataCell(Text('${SafeCast.toDouble(inv['total']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
          DataCell(Text('${SafeCast.toDouble(inv['paid']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.green))),
          DataCell(Text('${rem.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: rem > 0 ? Colors.red : Colors.grey))),
          DataCell(
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: rem > 0 ? Colors.red.shade50 : Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
                  child: Text((inv['status'] ?? '').toString(), style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: rem > 0 ? Colors.red : Colors.green.shade900)),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.print, size: 18, color: AppColors.primary),
                  onPressed: () => _showPrintPreviewDialog({
                    'invId': inv['invId'],
                    'date': inv['date'],
                    'clientName': _client['name'],
                    'phone': _client['phone'],
                    'service': inv['service'],
                    'qty': inv['qty'] ?? 1,
                    'pricePerHead': inv['total'],
                    'total': inv['total'],
                    'status': inv['status'],
                    'animalScope': inv['animalScope'] ?? 'single',
                    'headCount': inv['headCount'] ?? 1,
                  }),
                ),
              ],
            ),
          ),
        ]);
      }).toList(),
    );
  }

  Widget _buildInvoicesCardList() {
    return ListView.builder(
      itemCount: _invoices.length,
      itemBuilder: (context, index) {
        final inv = _invoices[index];
        final double rem = SafeCast.toDouble(inv['remaining']);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text((inv['invId'] ?? '').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.primary)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: rem > 0 ? Colors.red.shade50 : Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
                    child: Text((inv['status'] ?? '').toString(), style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: rem > 0 ? Colors.red : Colors.green.shade900)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('التاريخ: ${inv['date']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
              Text('البيان: ${inv['service']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text('الإجمالي: ${SafeCast.toDouble(inv['total']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                  Expanded(child: Text('المسدد: ${SafeCast.toDouble(inv['paid']).toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.green))),
                ],
              ),
              const SizedBox(height: 4),
              Text('المتبقي: ${rem.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: rem > 0 ? Colors.red : Colors.grey)),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.print, size: 18, color: AppColors.primary),
                  onPressed: () => _showPrintPreviewDialog({
                    'invId': inv['invId'],
                    'date': inv['date'],
                    'clientName': _client['name'],
                    'phone': _client['phone'],
                    'service': inv['service'],
                    'qty': inv['qty'] ?? 1,
                    'pricePerHead': inv['total'],
                    'total': inv['total'],
                    'status': inv['status'],
                    'animalScope': inv['animalScope'] ?? 'single',
                    'headCount': inv['headCount'] ?? 1,
                  }),
                  tooltip: 'طباعة الفاتورة',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVisitsTab(double horizontalPadding, double headerFontSize) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('سجل كشوفات وزيارات العيادة والمختبر:', style: TextStyle(fontFamily: 'TajawalB', fontSize: headerFontSize)),
          const SizedBox(height: 12),
          Expanded(
            child: _visits.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.medical_information_outlined, size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('لا توجد زيارات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray)),
                        const SizedBox(height: 4),
                        const Text('ستظهر هنا زيارات العميل بعد تسجيلها', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _visits.length,
                    itemBuilder: (context, index) {
                      final v = _visits[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE0E0E0))),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                              child: const Icon(Icons.medical_information, color: AppColors.primary, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${v['visitId']} - ${v['department']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                                  Text('الطبيب: ${v['doctor']} | التاريخ: ${v['date']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  Text('التشخيص: ${v['diagnosis']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                ],
                              ),
                            ),
                            Text('${v['cost']} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AppColors.primary)),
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

  Widget _buildLoyaltyTab(double horizontalPadding, double headerFontSize) {
    final vetProv = context.read<VeterinaryProvider>();
    final int pts = SafeCast.toInt(_client['loyaltyPoints']);
    final double rate = vetProv.pointsPerSar;
    final double discountValueSar = rate <= 0 ? 0.0 : pts / rate;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.shade300)),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مجموع نقاط الولاء المكتسبة: $pts نقطة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: Colors.amber.shade900)),
                      Text('تعادل خصم نقدي بقيمة ${discountValueSar.toStringAsFixed(2)} ر.س يمكن استبدالها بالفواتير', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.brown)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('سجل حركات نقاط الولاء:', style: TextStyle(fontFamily: 'TajawalB', fontSize: headerFontSize)),
          const SizedBox(height: 10),
          Expanded(
            child: _pointsHistory.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star_border, size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('لا توجد حركات نقاط', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _pointsHistory.length,
                    itemBuilder: (context, index) {
                      final h = _pointsHistory[index];
                      return ListTile(
                        dense: true,
                        leading: Icon(h['points'].toString().contains('+') ? Icons.add_circle : Icons.remove_circle, color: h['points'].toString().contains('+') ? Colors.green : Colors.red),
                        title: Text('${h['type']} (${h['points']} نقطة)', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                        subtitle: Text('${h['reason']} - ${h['date']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}