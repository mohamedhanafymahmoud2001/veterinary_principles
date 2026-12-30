import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class LoyaltyPointsScreen extends StatefulWidget {
  const LoyaltyPointsScreen({super.key});

  @override
  State<LoyaltyPointsScreen> createState() => _LoyaltyPointsScreenState();
}

class _LoyaltyPointsScreenState extends State<LoyaltyPointsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedTierFilter = 'الكل';

  final List<String> _tiers = ['الكل', 'ماسي 💎', 'ذهبي 🥇', 'فضي 🥈', 'برونزي 🥉'];

  double get _sarPerPoint => context.read<VeterinaryProvider>().sarPerPoint;
  double get _pointsPerSar => context.read<VeterinaryProvider>().pointsPerSar;
  double get _allocatedBudget => context.read<VeterinaryProvider>().allocatedLoyaltyBudget;
  List<Map<String, dynamic>> get _loyaltyClients => context.read<VeterinaryProvider>().clientsList;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _clientId(Map<String, dynamic> c) => (c['id'] ?? c['clientId'] ?? '').toString();
  String _clientName(Map<String, dynamic> c) => (c['name'] ?? c['clientName'] ?? '').toString();
  int _clientPoints(Map<String, dynamic> c) => SafeCast.toInt(c['loyaltyPoints'] ?? c['pointsBalance']);
  int _clientEarned(Map<String, dynamic> c) =>
      SafeCast.toInt(c['lifetimeEarned'], _clientPoints(c));
  int _clientRedeemed(Map<String, dynamic> c) => SafeCast.toInt(c['lifetimeRedeemed']);
  String _clientLastTx(Map<String, dynamic> c) =>
      (c['lastLoyaltyTx'] ?? c['lastTransaction'] ?? 'مسجل بالنظام').toString();

  List<Map<String, dynamic>> get _filteredClients {
    return _loyaltyClients.where((c) {
      final name = _clientName(c);
      final id = _clientId(c);
      final phone = (c['phone'] ?? '').toString();
      final tier = (c['tier'] ?? '').toString();
      final matchesSearch = name.contains(_searchQuery) ||
          id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          phone.contains(_searchQuery);
      final matchesTier = _selectedTierFilter == 'الكل' || tier == _selectedTierFilter;
      return matchesSearch && matchesTier;
    }).toList();
  }

  void _showEditBudgetAndRulesDialog() {
    final sarPerPointCtrl = TextEditingController(text: _sarPerPoint.toStringAsFixed(0));
    final pointsPerSarCtrl = TextEditingController(text: _pointsPerSar.toStringAsFixed(0));
    final allocatedBudgetCtrl = TextEditingController(text: _allocatedBudget.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [sarPerPointCtrl, pointsPerSarCtrl, allocatedBudgetCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.settings_suggest, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('ضبط ميزانية وقواعد برنامج الولاء', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('1. معدل اكتساب النقاط (Earning Rate):', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: sarPerPointCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'لكل (X) ريال مشتريات يمنح العميل 1 نقطة',
                          suffixText: 'ريال = 1 نقطة',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('2. معدل استبدال الخصم (Redemption Rate):', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: pointsPerSarCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'لكل (Y) نقاط استبدال تساوي 1 ريال خصم',
                          suffixText: 'نقاط = 1 ريال خصم',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('3. إجمالي الميزانية المالية المخصصة لبرنامج الولاء:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: allocatedBudgetCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'الميزانية المخصصة بالريال',
                          suffixText: 'ر.س',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () {
                    final double? sVal = double.tryParse(sarPerPointCtrl.text.trim());
                    final double? pVal = double.tryParse(pointsPerSarCtrl.text.trim());
                    final double? bVal = double.tryParse(allocatedBudgetCtrl.text.trim());
                    if (sVal == null || sVal <= 0 || pVal == null || pVal <= 0 || bVal == null || bVal <= 0) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('يرجى إدخال قيم رقمية موجبة صحيحة للمعدلات والميزانية'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    final vetProv = this.context.read<VeterinaryProvider>();
                    vetProv.updateLoyaltySettings(
                      sarPerPoint: sVal,
                      pointsPerSar: pVal,
                      allocatedBudget: bVal,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text('تم تحديث قواعد الميزانية: كل ${vetProv.sarPerPoint.toStringAsFixed(0)} ريال = 1 نقطة، وكل ${vetProv.pointsPerSar.toStringAsFixed(0)} نقاط = 1 ريال خصم.'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                  child: const Text('حفظ واحتساب القواعد', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showAdjustPointsDialog(Map<String, dynamic> client) {
    String type = 'إضافة نقاط مكافأة (Grant)';
    final pointsCtrl = TextEditingController(text: '200');
    final reasonCtrl = TextEditingController();
    final int currentBal = _clientPoints(client);
    final String cId = _clientId(client);
    final String cName = _clientName(client);

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [pointsCtrl, reasonCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          final double currentMonetary = _pointsPerSar <= 0 ? 0.0 : currentBal / _pointsPerSar;
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.stars, color: Colors.amber, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('منح / استبدال نقاط للعميل: $cName', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
                  ),
                ],
              ),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text('الرصيد الحالي: $currentBal نقطة', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                          Text('القيمة: ${currentMonetary.toStringAsFixed(1)} ر.س خصم', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.primary)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(labelText: 'نوع المعاملة', border: OutlineInputBorder()),
                      items: ['إضافة نقاط مكافأة (Grant)', 'استبدال نقاط بخصم فاتورة (Redeem)']
                          .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13))))
                          .toList(),
                      onChanged: (val) => setDialogState(() => type = val!),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: pointsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'عدد النقاط', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: reasonCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'سبب المعاملة والبيان', border: OutlineInputBorder()),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () {
                    final pts = int.tryParse(pointsCtrl.text.trim()) ?? 0;
                    if (pts <= 0) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال عدد نقاط صحيح أكبر من الصفر'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    final bool isGrant = type.contains('إضافة');
                    final vetProv = this.context.read<VeterinaryProvider>();
                    if (!isGrant) {
                      if (pts > currentBal) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('رصيد العميل الحالي ($currentBal نقطة) لا يكفي لاستبدال $pts نقطة'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      final accProv = this.context.read<AccountingProvider>();
                      if (accProv.isPeriodClosed(DateTime.now())) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text('الفترة المحاسبية الحالية مغلقة! لا يمكن ترحيل استبدال النقاط.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      final discountVal = SafeCast.roundMoney(pts / _pointsPerSar);
                      try {
                        vetProv.adjustClientLoyalty(
                          clientId: cId,
                          isGrant: false,
                          points: pts,
                          reason: reasonCtrl.text.trim(),
                        );
                        accProv.recordLoyaltyRedemptionEntry(
                          clientName: cName,
                          points: pts,
                          discountValue: discountVal,
                          reason: reasonCtrl.text.trim(),
                          createdBy: 'إدارة الولاء',
                          branch: (client['branch'] ?? 'الفرع الرئيسي').toString(),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                        );
                        return;
                      }
                    } else {
                      try {
                        vetProv.adjustClientLoyalty(
                          clientId: cId,
                          isGrant: true,
                          points: pts,
                          reason: reasonCtrl.text.trim(),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                        );
                        return;
                      }
                    }
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isGrant
                              ? 'تم منح $pts نقطة للعميل $cName وحفظها في سجل الولاء بنجاح'
                              : 'تم استبدال $pts نقطة للعميل $cName وترحيل القيد المحاسبي بنجاح',
                        ),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                  child: const Text('تأكيد التنفيذ', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  Widget _buildLoyaltyClientCard(Map<String, dynamic> client) {
    final int pts = _clientPoints(client);
    final double currentDiscountValue = _pointsPerSar <= 0 ? 0.0 : pts / _pointsPerSar;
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
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.2), shape: BoxShape.circle),
                  child: const Icon(Icons.stars_rounded, color: Colors.amber, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_clientName(client), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      const SizedBox(height: 2),
                      Text('${_clientId(client)} | ${client['branch']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('الرصيد: $pts نقطة', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Colors.amber)),
                Text('القيمة: ${currentDiscountValue.toStringAsFixed(1)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('المكتسبة: ${_clientEarned(client)} نقطة', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                Text('المستخدمة: ${_clientRedeemed(client)} نقطة', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text('آخر عملية: ${_clientLastTx(client)}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                  onPressed: () => _showAdjustPointsDialog(client),
                  icon: const Icon(Icons.swap_calls, size: 14, color: Colors.white),
                  label: const Text('إجراء نقاط', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 11)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetMetric(String label, String value, Color valColor) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.white70)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: valColor)),
      ],
    );
  }

  Widget _buildTierCard(String title, String threshold, String benefits, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: color)),
              Text(threshold, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
            ],
          ),
          const SizedBox(height: 6),
          Text(benefits, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textDark), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<VeterinaryProvider>();
    final filtered = _filteredClients;
    final int totalSystemPoints = _loyaltyClients.fold(0, (sum, c) => sum + _clientPoints(c));
    final double totalMonetaryLiability = _pointsPerSar <= 0 ? 0.0 : totalSystemPoints / _pointsPerSar;
    final double remainingBudget = _allocatedBudget - totalMonetaryLiability;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isDesktop = constraints.maxWidth >= 900;
          final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
          final horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);

          return Column(
            children: [
              ErpScreenHeader(
                breadcrumbItems: const ['العملاء و الحيوانات', 'إدارة برنامج وميزانية نقاط الولاء'],
                addButtonLabel: 'تعديل قواعد الميزانية ⚙️',
                searchController: _searchController,
                searchQuery: _searchQuery,
                onSearchChanged: (q) => setState(() => _searchQuery = q),
                onSearchCleared: () => setState(() {
                  _searchController.clear();
                  _searchQuery = '';
                }),
                onAdd: _showEditBudgetAndRulesDialog,
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Customizable Loyalty Budget & Conversion Banner
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF7A0C0C), Color(0xFF2E0000)]),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.2), shape: BoxShape.circle),
                                  child: const Icon(Icons.stars_rounded, color: Colors.amber, size: 30),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        spacing: 10,
                                        runSpacing: 8,
                                        children: [
                                          const Text('قواعد ومعادلة برنامج النقاط المحددة حالياً:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: Colors.white)),
                                          OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.amber)),
                                            onPressed: _showEditBudgetAndRulesDialog,
                                            icon: const Icon(Icons.edit_note, color: Colors.amber, size: 18),
                                            label: const Text('تخصيص القواعد والميزانية', style: TextStyle(fontFamily: 'TajawalB', color: Colors.amber, fontSize: 12)),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'معدل الاكتساب: كل ${_sarPerPoint.toStringAsFixed(0)} ريال مشتريات ➔ 1 نقطة | معدل الخصم: كل ${_pointsPerSar.toStringAsFixed(0)} نقاط ➔ 1 ريال خصم',
                                        style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Colors.amberAccent),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(color: Colors.white24, height: 24),
                            Wrap(
                              alignment: WrapAlignment.spaceAround,
                              spacing: 16,
                              runSpacing: 12,
                              children: [
                                _buildBudgetMetric('إجمالي ميزانية الولاء المعتمدة', '${_allocatedBudget.toStringAsFixed(0)} ر.س', Colors.white),
                                _buildBudgetMetric('القيمة المستحقة للخصم حالياً', '${totalMonetaryLiability.toStringAsFixed(0)} ر.س', Colors.amber),
                                _buildBudgetMetric('الميزانية المتبقية لبرنامج الولاء', '${remainingBudget.toStringAsFixed(0)} ر.س', remainingBudget >= 0 ? Colors.greenAccent : Colors.redAccent),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Tiers Policy Banner Grid - Responsive
                      if (isDesktop)
                        Row(
                          children: [
                            Expanded(child: _buildTierCard('ماسي 💎', '+5000 نقطة', 'مضاعفة النقاط 2x + خصم 15% شامل + أولويات المواعيد الطارئة', Colors.purple.shade800)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildTierCard('ذهبي 🥇', '2501-5000 نقطة', 'نقاط 1.5x + خصم 10% صيدلية + زيارة استشارية مجانية', Colors.amber.shade900)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildTierCard('فضي 🥈', '1001-2500 نقطة', 'نقاط 1.25x + خصم 5% فحوصات المختبر', Colors.blueGrey.shade700)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildTierCard('برونزي 🥉', '0-1000 نقطة', '1x نقاط أساسية عند كل فاتورة', Colors.brown.shade700)),
                          ],
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _buildTierCard('ماسي 💎', '+5000 نقطة', 'مضاعفة النقاط 2x + خصم 15% شامل + أولويات المواعيد الطارئة', Colors.purple.shade800),
                            _buildTierCard('ذهبي 🥇', '2501-5000 نقطة', 'نقاط 1.5x + خصم 10% صيدلية + زيارة استشارية مجانية', Colors.amber.shade900),
                            _buildTierCard('فضي 🥈', '1001-2500 نقطة', 'نقاط 1.25x + خصم 5% فحوصات المختبر', Colors.blueGrey.shade700),
                            _buildTierCard('برونزي 🥉', '0-1000 نقطة', '1x نقاط أساسية عند كل فاتورة', Colors.brown.shade700),
                          ],
                        ),

                      const SizedBox(height: 20),

                      // Tier Filter - Responsive
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
                        child: isDesktop
                            ? Row(
                                children: [
                                  const Text('تصفية حسب المستوى: ', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _selectedTierFilter,
                                        items: _tiers.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)))).toList(),
                                        onChanged: (val) => setState(() => _selectedTierFilter = val!),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('تصفية حسب المستوى: ', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                                  const SizedBox(height: 10),
                                  DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedTierFilter,
                                      items: _tiers.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)))).toList(),
                                      onChanged: (val) => setState(() => _selectedTierFilter = val!),
                                    ),
                                  ),
                                ],
                              ),
                      ),

                      const SizedBox(height: 16),

                      // Loyalty Points Table - Responsive
                      if (filtered.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.stars_outlined, size: 48, color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                Text('لا توجد بيانات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textGray)),
                                const SizedBox(height: 4),
                                Text('لا يوجد عملاء مطابقون للتصفية المحددة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                        )
                      else if (isDesktop)
                        // Desktop: DataTable with horizontal scroll
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
                              columns: const [
                                DataColumn(label: Text('العميل والفرع', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                DataColumn(label: Text('مستوى الفئة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                DataColumn(label: Text('رصيد النقاط الحالية', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                DataColumn(label: Text('القيمة الموازية للخصم بالديناميكية', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                DataColumn(label: Text('إجمالي النقاط المكتسبة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                DataColumn(label: Text('آخر معاملة نقاط', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                DataColumn(label: Text('منح / استبدال', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                              ],
                              rows: filtered.map((c) {
                                final int pts = _clientPoints(c);
                                final double currentDiscountValue = _pointsPerSar <= 0 ? 0.0 : pts / _pointsPerSar;
                                return DataRow(cells: [
                                  DataCell(
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(_clientName(c), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12.5)),
                                        Text('${_clientId(c)} | ${c['phone'] ?? '-'}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                      ],
                                    ),
                                  ),
                                  DataCell(Text((c['tier'] ?? 'برونزي 🥉').toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                                  DataCell(
                                    Text('$pts نقطة', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: Colors.amber)),
                                  ),
                                  DataCell(
                                    Text('${currentDiscountValue.toStringAsFixed(1)} ر.س خصم', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: Color(0xFF0F6224))),
                                  ),
                                  DataCell(Text('${_clientEarned(c)} نقطة', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                                  DataCell(Text(_clientLastTx(c), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                                  DataCell(
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                      onPressed: () => _showAdjustPointsDialog(c),
                                      icon: const Icon(Icons.swap_calls, size: 14, color: Colors.white),
                                      label: const Text('إجراء نقاط', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 11)),
                                    ),
                                  ),
                                ]);
                              }).toList(),
                            ),
                          ),
                        )
                      else
                        // Mobile/Tablet: Card list
                        Column(
                          children: filtered.map((c) => _buildLoyaltyClientCard(c)).toList(),
                        ),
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
}