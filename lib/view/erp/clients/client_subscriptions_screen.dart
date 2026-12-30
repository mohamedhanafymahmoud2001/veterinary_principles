import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/financial_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class ClientSubscriptionsScreen extends StatefulWidget {
  const ClientSubscriptionsScreen({super.key});

  @override
  State<ClientSubscriptionsScreen> createState() => _ClientSubscriptionsScreenState();
}

class _ClientSubscriptionsScreenState extends State<ClientSubscriptionsScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategoryFilter = 'الكل';
  String _selectedStatusFilter = 'الكل';
  late TabController _tabController;

  final List<String> _categories = [
    'الكل',
    'باقات المزارع والقطعان',
    'باقات الخيل والإبل',
    'باقات الطيور والصقور',
    'باقات الفحوصات والمختبر',
    'باقات العناية بالحيوانات الأليفة',
  ];

  final List<String> _statusOptions = [
    'الكل',
    'نشط',
    'قريب الانتهاء',
    'منتهي',
  ];

  List<Map<String, dynamic>> get _portfolioPackages =>
      context.read<VeterinaryProvider>().packagesCatalog;

  List<Map<String, dynamic>> get _activeSubscriptions =>
      context.read<VeterinaryProvider>().clientSubscriptions;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  IconData _iconForPackage(Map<String, dynamic> pkg) {
    if (pkg['icon'] is IconData) return pkg['icon'] as IconData;
    switch (pkg['iconKey']?.toString()) {
      case 'premium':
        return Icons.workspace_premium_rounded;
      case 'health':
        return Icons.health_and_safety_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'pets':
        return Icons.pets_rounded;
      case 'trophy':
        return Icons.emoji_events_rounded;
      case 'favorite':
        return Icons.favorite_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  Color _colorForPackage(Map<String, dynamic> pkg) {
    if (pkg['color'] is Color) return pkg['color'] as Color;
    return Color(SafeCast.toInt(pkg['colorHex'], 0xFF0F6224));
  }

  void _renewSubscription(Map<String, dynamic> sub) {
    final accProv = context.read<AccountingProvider>();
    if (accProv.isPeriodClosed(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الفترة المحاسبية الحالية مغلقة! لا يمكن تجديد الاشتراك مالياً.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final vetProv = context.read<VeterinaryProvider>();
    final finProv = context.read<FinancialProvider>();
    final subId = (sub['subId'] ?? '').toString();
    final clientName = (sub['clientName'] ?? 'عميل').toString();
    final pkgName = (sub['packageName'] ?? 'باقة اشتراك').toString();
    final paymentMethod = (sub['paymentMethod'] ?? 'بطاقة شبكة / مدى').toString();
    final double pkgPrice = SafeCast.toDouble(sub['price']);
    final double vatAmt = SafeCast.roundMoney(pkgPrice * 0.15);
    final double grossAmt = SafeCast.roundMoney(pkgPrice + vatAmt);
    final matchedClient = vetProv.clientsList
        .where((c) => c['id'] == sub['clientId'] || c['name'] == clientName)
        .firstOrNull;
    final phone = (matchedClient?['phone'] ?? '-').toString();

    try {
      final invId = vetProv.createDirectInvoice(
        clientName: clientName,
        phone: phone,
        animalName: 'تجديد باقة اشتراك',
        species: 'عام',
        serviceType: 'اشتراك باقة عملاء',
        items: [
          {
            'name': 'تجديد: $pkgName',
            'qty': 1,
            'unitPrice': pkgPrice,
            'total': pkgPrice,
          }
        ],
        notes: 'تجديد اشتراك الباقة ($subId - $pkgName)',
        paymentMethod: paymentMethod,
        paidAmount: grossAmt,
      );
      accProv.recordInvoiceCreationEntry(
        invoiceId: invId,
        clientName: clientName,
        serviceType: 'اشتراك باقة عملاء',
        netSubtotal: pkgPrice,
        vatAmount: vatAmt,
        createdBy: 'إدارة الاشتراكات',
      );
      accProv.recordInvoicePaymentEntry(
        invoiceId: invId,
        clientName: clientName,
        amount: grossAmt,
        paymentMethod: paymentMethod,
        createdBy: 'إدارة الاشتراكات',
      );
      final targetAcc = (paymentMethod.contains('بنك') ||
              paymentMethod.contains('شبكة') ||
              paymentMethod.contains('مدى') ||
              paymentMethod.contains('شيك'))
          ? 'البنك الأهلي السعودي (SNB)'
          : 'خزينة الفرع الرئيسي';
      finProv.addReceiptVoucher(
        account: targetAcc,
        amount: grossAmt,
        party: clientName,
        notes: 'تحصيل تجديد اشتراك $pkgName ($invId)',
      );
      vetProv.renewClientSubscription(subId: subId, paymentMethod: paymentMethod);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تجديد اشتراك ($clientName) وإصدار الفاتورة ($invId) وترحيل القيد المالي بنجاح 🔄'),
          backgroundColor: const Color(0xFF0F6224),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredSubscriptions {
    return _activeSubscriptions.where((s) {
      final matchesSearch = s['clientName'].toString().contains(_searchQuery) ||
          s['clientId'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s['subId'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s['packageName'].toString().contains(_searchQuery);

      final matchesCategory = _selectedCategoryFilter == 'الكل' || s['category'] == _selectedCategoryFilter;
      final matchesStatus = _selectedStatusFilter == 'الكل' || s['status'] == _selectedStatusFilter;

      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredPackages {
    return _portfolioPackages.where((p) {
      final matchesSearch = p['title'].toString().contains(_searchQuery) || p['description'].toString().contains(_searchQuery);
      final matchesCategory = _selectedCategoryFilter == 'الكل' || p['category'] == _selectedCategoryFilter;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  // Calculation Metrics
  int get _totalActiveCount => _activeSubscriptions.where((s) => s['status'] == 'نشط').length;
  int get _totalExpiringCount => _activeSubscriptions.where((s) => s['status'] == 'قريب الانتهاء').length;
  double get _totalRevenue => _activeSubscriptions.fold(0.0, (sum, s) => sum + SafeCast.toDouble(s['price']));

  void _showAddNewPackageDialog() {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final durationCtrl = TextEditingController(text: '12 شهر');
    final descCtrl = TextEditingController();
    final featuresCtrl = TextEditingController();
    final tagCtrl = TextEditingController(text: 'جديدة ✨');
    String selectedCat = _categories.firstWhere((c) => c != 'الكل', orElse: () => 'باقات الفحوصات والمختبر');

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [titleCtrl, priceCtrl, durationCtrl, descCtrl, featuresCtrl, tagCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.add_box_rounded, color: AppColors.primary, size: 22),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('إضافة باقة اشتراك جديدة إلى الكتالوج', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم باقة الاشتراك',
                          hintText: 'مثلاً: باقة الرعاية الوقائية للإبل والخيل',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.workspace_premium_outlined, size: 18),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedCat,
                              decoration: const InputDecoration(labelText: 'تصنيف الباقة', border: OutlineInputBorder()),
                              items: _categories.where((c) => c != 'الكل').map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)))).toList(),
                              onChanged: (val) => setDialogState(() => selectedCat = val!),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: tagCtrl,
                              decoration: const InputDecoration(labelText: 'وسام / شارة الباقة', hintText: 'مثال: ممتازة 🔥', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: priceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'سعر الباقة (ر.س)', prefixIcon: Icon(Icons.attach_money, size: 18), border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: durationCtrl,
                              decoration: const InputDecoration(labelText: 'مدة الصلاحية', hintText: '12 شهر', prefixIcon: Icon(Icons.calendar_today, size: 18), border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'وصف تفصيلي للباقة', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: featuresCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'المزايا والخدمات المشمولة (كل ميزة في سطر أو مفصولة بفواصل)',
                          hintText: 'فحص CBC دوري\nخصم 15% على الصيدلية\nاستجابة طوارئ 24/7',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onPressed: () {
                    final double? priceVal = double.tryParse(priceCtrl.text.trim());
                    if (titleCtrl.text.trim().isEmpty || priceVal == null || priceVal <= 0) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال اسم الباقة وسعر أكبر من الصفر'), backgroundColor: Colors.orange),
                      );
                      return;
                    }

                    final List<String> parsedFeatures = featuresCtrl.text.isNotEmpty
                        ? featuresCtrl.text.split(RegExp(r'[\n,]')).map((f) => f.trim()).where((f) => f.isNotEmpty).toList()
                        : ['فحوصات واختبارات معتمدة بالمركز', 'أولوية المواعيد والدعم المستمر'];

                    final pkgTitle = titleCtrl.text.trim();
                    this.context.read<VeterinaryProvider>().addSubscriptionPackage(
                          title: pkgTitle,
                          category: selectedCat,
                          price: priceVal.toInt(),
                          duration: durationCtrl.text.trim(),
                          tag: tagCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          features: parsedFeatures,
                        );

                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('تمت إضافة باقة ($pkgTitle) لكتالوج النظام بنجاح! 🎉'), backgroundColor: const Color(0xFF0F6224)),
                    );
                  },
                  icon: const Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                  label: const Text('حفظ وإضافة الباقة للنظام', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showNewSubscribeDialog(Map<String, dynamic>? preselectedPackage) {
    final vetProv = context.read<VeterinaryProvider>();
    final packages = vetProv.packagesCatalog;
    if (packages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إضافة باقة واحدة على الأقل قبل تفعيل اشتراك'), backgroundColor: Colors.orange),
      );
      return;
    }
    final clients = vetProv.clientsList;
    String selectedClientId = clients.isNotEmpty ? (clients.first['id']?.toString() ?? 'CL-NEW') : 'CL-CASH';
    String selectedPkgId = (preselectedPackage ?? packages.first)['id']?.toString() ?? packages.first['id'].toString();
    String paymentMethod = 'بطاقة شبكة / مدى';
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [notesCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          final selectedPkg = packages.firstWhere(
            (p) => p['id'].toString() == selectedPkgId,
            orElse: () => packages.first,
          );
          final clientOptions = clients.isNotEmpty
              ? clients
              : [
                  {'id': 'CL-CASH', 'name': 'عميل نقدي عام', 'phone': '-'},
                ];
          final selectedClient = clientOptions.firstWhere(
            (c) => c['id'].toString() == selectedClientId,
            orElse: () => clientOptions.first,
          );
          final String clientName = (selectedClient['name'] ?? 'عميل').toString();
          final String clientPhone = (selectedClient['phone'] ?? '-').toString();

          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.card_membership_rounded, color: AppColors.primary, size: 22),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('تفعيل اشتراك جديد لعميل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedClient['id'].toString(),
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'اختر العميل المستفيد',
                          prefixIcon: Icon(Icons.person_outline, size: 18),
                          border: OutlineInputBorder(),
                        ),
                        items: clientOptions
                            .map((c) => DropdownMenuItem<String>(
                                  value: c['id'].toString(),
                                  child: Text('${c['name']} (${c['id']})', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13), overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (val) => setDialogState(() => selectedClientId = val!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedPkg['id'].toString(),
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'اختيار باقة الاشتراك',
                          prefixIcon: Icon(Icons.inventory_2_outlined, size: 18),
                          border: OutlineInputBorder(),
                        ),
                        items: packages
                            .map((p) => DropdownMenuItem<String>(
                                  value: p['id'].toString(),
                                  child: Text('${p['title']} (${p['price']} ر.س)', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12), overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (val) => setDialogState(() => selectedPkgId = val!),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('سعر الاشتراك: ${selectedPkg['price']} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.primary)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                                  child: Text('المدة: ${selectedPkg['duration']}', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AppColors.textDark)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(selectedPkg['description'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: paymentMethod,
                        decoration: const InputDecoration(
                          labelText: 'وسيلة دفع قيمة الاشتراك',
                          prefixIcon: Icon(Icons.payment_rounded, size: 18),
                          border: OutlineInputBorder(),
                        ),
                        items: ['بطاقة شبكة / مدى', 'دفع نقدي (كاش)', 'تحويل بنكي مباشر', 'شيك معتمد']
                            .map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13))))
                            .toList(),
                        onChanged: (val) => setDialogState(() => paymentMethod = val!),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: notesCtrl,
                        decoration: const InputDecoration(
                          labelText: 'ملاحظات وتفاصيل إضافية للطلب',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM')),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6224),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  onPressed: () {
                    final accProv = this.context.read<AccountingProvider>();
                    if (accProv.isPeriodClosed(DateTime.now())) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('الفترة المحاسبية الحالية مغلقة! لا يمكن تفعيل اشتراك مالي.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    final pkgPrice = SafeCast.toDouble(selectedPkg['price']);
                    final vatAmt = SafeCast.roundMoney(pkgPrice * 0.15);
                    final grossAmt = SafeCast.roundMoney(pkgPrice + vatAmt);
                    final noteSuffix = notesCtrl.text.trim().isNotEmpty ? ' - ${notesCtrl.text.trim()}' : '';

                    try {
                      final finProv = this.context.read<FinancialProvider>();
                      final invId = vetProv.createDirectInvoice(
                        clientName: clientName,
                        phone: clientPhone,
                        animalName: 'باقة اشتراك',
                        species: 'عام',
                        serviceType: 'اشتراك باقة عملاء',
                        items: [
                          {
                            'name': selectedPkg['title'],
                            'qty': 1,
                            'unitPrice': pkgPrice,
                            'total': pkgPrice,
                          }
                        ],
                        notes: 'تفعيل اشتراك باقة ${selectedPkg['title']}$noteSuffix',
                        paymentMethod: paymentMethod,
                        paidAmount: grossAmt,
                      );
                      accProv.recordInvoiceCreationEntry(
                        invoiceId: invId,
                        clientName: clientName,
                        serviceType: 'اشتراك باقة عملاء',
                        netSubtotal: pkgPrice,
                        vatAmount: vatAmt,
                        createdBy: 'إدارة الاشتراكات',
                      );
                      accProv.recordInvoicePaymentEntry(
                        invoiceId: invId,
                        clientName: clientName,
                        amount: grossAmt,
                        paymentMethod: paymentMethod,
                        createdBy: 'إدارة الاشتراكات',
                      );
                      final targetAcc = (paymentMethod.contains('بنك') ||
                              paymentMethod.contains('شبكة') ||
                              paymentMethod.contains('مدى') ||
                              paymentMethod.contains('شيك'))
                          ? 'البنك الأهلي السعودي (SNB)'
                          : 'خزينة الفرع الرئيسي';
                      finProv.addReceiptVoucher(
                        account: targetAcc,
                        amount: grossAmt,
                        party: clientName,
                        notes: 'تحصيل اشتراك باقة ${selectedPkg['title']} ($invId)',
                      );
                      vetProv.activateClientSubscription(
                        clientId: selectedClient['id'].toString(),
                        clientName: clientName,
                        packageData: selectedPkg,
                        paymentMethod: paymentMethod,
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                      return;
                    }

                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text('تم تفعيل اشتراك العميل ($clientName) وإصدار الفاتورة وترحيل القيد بنجاح! ✅'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                  icon: const Icon(Icons.verified, color: Colors.white, size: 18),
                  label: const Text('تأكيد وتفعيل الاشتراك', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<VeterinaryProvider>();
    final filteredSubs = _filteredSubscriptions;
    final filteredPkgs = _filteredPackages;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isDesktop = constraints.maxWidth >= 900;
          final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
          final bool isMobile = constraints.maxWidth < 600;
          final double horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);

          return Column(
            children: [
              ErpScreenHeader(
                breadcrumbItems: const ['العملاء و الحيوانات', 'إدارة باقات واشتراكات العملاء'],
                addButtonLabel: 'تفعيل اشتراك لعميل 💳',
                searchController: _searchController,
                searchQuery: _searchQuery,
                onSearchChanged: (q) => setState(() => _searchQuery = q),
                onSearchCleared: () => setState(() {
                  _searchController.clear();
                  _searchQuery = '';
                }),
                onAdd: () => _showNewSubscribeDialog(null),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Summary Performance Metrics
                      _buildKpiCards(constraints, isMobile),
                      const SizedBox(height: 20),

                      // Category Filter Toolbar
                      _buildCategoryFilter(isDesktop, isTablet),
                      const SizedBox(height: 20),

                      // Section Header with Add New Package Button
                      _buildSectionHeader(isDesktop),
                      const SizedBox(height: 14),

                      // Portfolio Packages Grid
                      _buildPackagesGrid(filteredPkgs, constraints),
                      const SizedBox(height: 28),

                      // Subscriptions Directory & Status Filters Header
                      _buildSubscriptionsHeader(isDesktop, isTablet),
                      const SizedBox(height: 12),

                      // Active Subscriptions Table
                      _buildSubscriptionsTable(filteredSubs, isDesktop, isTablet, isMobile),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildKpiCards(BoxConstraints constraints, bool isMobile) {
    if (isMobile) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard(
                title: 'الاشتراكات النشطة',
                value: '$_totalActiveCount اشتراكات',
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF2E7D32),
                width: (constraints.maxWidth - 12) / 2,
              ),
              _buildMetricCard(
                title: 'إجمالي إيرادات الباقات',
                value: '${_totalRevenue.toStringAsFixed(0)} ر.س',
                icon: Icons.account_balance_wallet_rounded,
                color: const Color(0xFF7A0C0C),
                width: (constraints.maxWidth - 12) / 2,
              ),
              _buildMetricCard(
                title: 'اشتراكات تنتهي قريباً',
                value: '$_totalExpiringCount اشتراكات',
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFED6C02),
                width: (constraints.maxWidth - 12) / 2,
              ),
              _buildMetricCard(
                title: 'الباقات المتاحة بالنظام',
                value: '${_portfolioPackages.length} باقة',
                icon: Icons.inventory_2_rounded,
                color: const Color(0xFF1E88E5),
                width: (constraints.maxWidth - 12) / 2,
              ),
            ],
          );
        },
      );
    } else {
      return Row(
        children: [
          Expanded(child: _buildMetricCard(title: 'الاشتراكات النشطة', value: '$_totalActiveCount اشتراكات', icon: Icons.check_circle_rounded, color: const Color(0xFF2E7D32), width: double.infinity)),
          const SizedBox(width: 12),
          Expanded(child: _buildMetricCard(title: 'إجمالي إيرادات الباقات', value: '${_totalRevenue.toStringAsFixed(0)} ر.س', icon: Icons.account_balance_wallet_rounded, color: const Color(0xFF7A0C0C), width: double.infinity)),
          const SizedBox(width: 12),
          Expanded(child: _buildMetricCard(title: 'اشتراكات تنتهي قريباً', value: '$_totalExpiringCount اشتراكات', icon: Icons.warning_amber_rounded, color: const Color(0xFFED6C02), width: double.infinity)),
          const SizedBox(width: 12),
          Expanded(child: _buildMetricCard(title: 'الباقات المتاحة بالنظام', value: '${_portfolioPackages.length} باقة', icon: Icons.inventory_2_rounded, color: const Color(0xFF1E88E5), width: double.infinity)),
        ],
      );
    }
  }

  Widget _buildCategoryFilter(bool isDesktop, bool isTablet) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.filter_alt_outlined, color: AppColors.primary, size: 18),
                  const SizedBox(width: 6),
                  const Expanded(child: Text('تصفية حسب تصنيف الباقة:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategoryFilter == cat;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(cat, style: TextStyle(fontFamily: isSelected ? 'TajawalB' : 'TajawalR', fontSize: 12)),
                        selected: isSelected,
                        selectedColor: AppColors.primary.withValues(alpha: 0.15),
                        labelStyle: TextStyle(color: isSelected ? AppColors.primary : AppColors.textDark),
                        onSelected: (_) => setState(() => _selectedCategoryFilter = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(bool isDesktop) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        const Text('كتالوج باقات رعاية واختبارات البيطرة المتاحة بالنظام', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F6224),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          onPressed: _showAddNewPackageDialog,
          icon: const Icon(Icons.add_circle_outline, size: 18),
          label: const Text('إضافة باقة جديدة للنظام ➕', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5)),
        ),
      ],
    );
  }

  Widget _buildPackagesGrid(List<Map<String, dynamic>> filteredPkgs, BoxConstraints constraints) {
    if (filteredPkgs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(30),
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: const Center(
          child: Text('لا توجد باقات تطابق التصفية الحالية', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray)),
        ),
      );
    }

    double cardWidth = 360;
    int crossAxisCount = (constraints.maxWidth / cardWidth).floor().clamp(1, 4);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisExtent: 315,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: filteredPkgs.length,
      itemBuilder: (context, index) {
        final pkg = filteredPkgs[index];
        final Color color = _colorForPackage(pkg);
        final IconData iconData = _iconForPackage(pkg);
        final List features = (pkg['features'] as List?) ?? [];

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1.2),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                    child: Icon(iconData, color: color, size: 24),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pkg['title'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text('${pkg['price']} ر.س / ${pkg['duration']}', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: color)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                    child: Text(pkg['tag'].toString(), style: TextStyle(fontFamily: 'TajawalB', fontSize: 10, color: color)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(pkg['description'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray), maxLines: 2, overflow: TextOverflow.ellipsis),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: features.take(3).map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, size: 14, color: Color(0xFF0F6224)),
                        const SizedBox(width: 6),
                        Expanded(child: Text(f.toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () => _showNewSubscribeDialog(pkg),
                  icon: const Icon(Icons.add_shopping_cart, color: Colors.white, size: 16),
                  label: const Text('اشترك لعميل بهذه الباقة 💳', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubscriptionsHeader(bool isDesktop, bool isTablet) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        const Text('سجل اشتراكات العملاء وقيد المتابعة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
        if (isDesktop || isTablet)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _statusOptions.map((st) {
              final isSel = _selectedStatusFilter == st;
              return InkWell(
                onTap: () => setState(() => _selectedStatusFilter = st),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSel ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: isSel ? AppColors.primary : const Color(0xFFCCCCCC)),
                  ),
                  child: Text(st, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: isSel ? Colors.white : AppColors.textDark)),
                ),
              );
            }).toList(),
          )
        else
          SizedBox(
            width: 180,
            child: DropdownButtonFormField<String>(
              initialValue: _selectedStatusFilter,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'تصفية الحالة',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: _statusOptions.map((st) => DropdownMenuItem(value: st, child: Text(st, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12), overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (val) => setState(() => _selectedStatusFilter = val!),
            ),
          ),
      ],
    );
  }

  Widget _buildSubscriptionsTable(List<Map<String, dynamic>> filteredSubs, bool isDesktop, bool isTablet, bool isMobile) {
    if (filteredSubs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text('لا توجد اشتراكات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray)),
              const SizedBox(height: 4),
              Text('سيظهر هنا اشتراكات العملاء بعد التفعيل', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
            ],
          ),
        ),
      );
    }

    if (isDesktop) {
      // Desktop: DataTable with horizontal scroll
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 900),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
              columns: const [
                DataColumn(label: Text('رقم الاشتراك والعميل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5))),
                DataColumn(label: Text('اسم الباقة والتصنيف', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5))),
                DataColumn(label: Text('السعر وطريقة الدفع', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5))),
                DataColumn(label: Text('تاريخ البداية والانتهاء', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5))),
                DataColumn(label: Text('الحصص والخدمات المتبقية', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5))),
                DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5))),
                DataColumn(label: Text('الإجراءات والتجديد', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5))),
              ],
              rows: filteredSubs.map((s) {
                final String statusStr = s['status'] ?? 'نشط';
                final bool isActive = statusStr == 'نشط';
                final bool isExpiring = statusStr == 'قريب الانتهاء';

                Color statusBg = isActive ? Colors.green.shade50 : (isExpiring ? Colors.amber.shade50 : Colors.grey.shade100);
                Color statusText = isActive ? Colors.green.shade900 : (isExpiring ? Colors.amber.shade900 : Colors.grey.shade700);

                return DataRow(cells: [
                  DataCell(
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s['clientName'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                        Text('${s['subId']} | ${s['clientId']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                      ],
                    ),
                  ),
                  DataCell(
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s['packageName'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.primary)),
                        Text(s['category'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                      ],
                    ),
                  ),
                  DataCell(
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${s['price']} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                        Text(s['paymentMethod'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                      ],
                    ),
                  ),
                  DataCell(
                    Text('${s['startDate']} ➔ ${s['endDate']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                  ),
                  DataCell(
                    Text(s['remainingQuota'], style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: isExpiring ? Colors.red : Colors.green.shade800)),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(6)),
                      child: Text(statusStr, style: TextStyle(fontFamily: 'TajawalB', fontSize: 10.5, color: statusText)),
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                          onPressed: () => _renewSubscription(s),
                          child: const Text('تجديد 🔄', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                ]);
              }).toList(),
            ),
          ),
        ),
      );
    } else {
      // Mobile/Tablet: Card list
      return Column(
        children: filteredSubs.map((s) => _buildSubscriptionCard(s)).toList(),
      );
    }
  }

  Widget _buildSubscriptionCard(Map<String, dynamic> s) {
    final String statusStr = s['status'] ?? 'نشط';
    final bool isActive = statusStr == 'نشط';
    final bool isExpiring = statusStr == 'قريب الانتهاء';

    Color statusBg = isActive ? Colors.green.shade50 : (isExpiring ? Colors.amber.shade50 : Colors.grey.shade100);
    Color statusText = isActive ? Colors.green.shade900 : (isExpiring ? Colors.amber.shade900 : Colors.grey.shade700);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                      Text(s['clientName'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: AppColors.textDark)),
                      const SizedBox(height: 4),
                      Text('${s['subId']} | ${s['clientId']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: statusText.withValues(alpha: 0.3))),
                  child: Text(statusStr, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, fontWeight: FontWeight.bold, color: statusText)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s['packageName'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.primary)),
                      Text(s['category'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${s['price']} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      Text(s['paymentMethod'] ?? '', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('البداية: ${s['startDate']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                      Text('النهاية: ${s['endDate']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الحصص المتبقية:', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                      Text(s['remainingQuota'], style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: isExpiring ? Colors.red : Colors.green.shade800)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                onPressed: () => _renewSubscription(s),
                child: const Text('تجديد الاشتراك 🔄', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontFamily: 'TajawalB', fontSize: 14.5, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}