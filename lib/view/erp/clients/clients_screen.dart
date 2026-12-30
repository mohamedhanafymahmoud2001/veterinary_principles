import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

class ClientsScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> clientData)? onSelectClient;
  final VoidCallback? onNavigateToDebts;
  final VoidCallback? onNavigateToLoyalty;
  final VoidCallback? onNavigateToSubscriptions;

  const ClientsScreen({
    super.key,
    this.onSelectClient,
    this.onNavigateToDebts,
    this.onNavigateToLoyalty,
    this.onNavigateToSubscriptions,
  });

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedBranchFilter = 'الكل';
  String _selectedTierFilter = 'الكل';
  String _selectedDebtFilter = 'الكل';
  bool _isGridView = false;

  final List<String> _branches = ['الكل', 'فرع الرياض الرئيسي', 'فرع جدة', 'فرع الدمام'];
  final List<String> _loyaltyTiers = ['الكل', 'ماسي 💎', 'ذهبي 🥇', 'فضي 🥈', 'برونزي 🥉'];
  final List<String> _debtOptions = ['الكل', 'عملاء مدينون فقط ⚠️', 'عملاء مسددون بالكامل ✅'];

  List<Map<String, dynamic>> get _clients => context.watch<VeterinaryProvider>().clientsList;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredClients {
    return _clients.where((client) {
      final matchesSearch = client['name'].toString().contains(_searchQuery) ||
          client['id'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          client['phone'].toString().contains(_searchQuery);

      final matchesBranch = _selectedBranchFilter == 'الكل' || client['branch'] == _selectedBranchFilter;
      final matchesTier = _selectedTierFilter == 'الكل' || client['tier'] == _selectedTierFilter;
      final double debtBal = SafeCast.toDouble(client['debtBalance']);
      final bool matchesDebt = _selectedDebtFilter == 'الكل' ||
          (_selectedDebtFilter.contains('مدينون') && debtBal > 0) ||
          (_selectedDebtFilter.contains('مسددون') && debtBal == 0);

      return matchesSearch && matchesBranch && matchesTier && matchesDebt;
    }).toList();
  }

  void _openClientDetail(Map<String, dynamic> clientData) {
    if (widget.onSelectClient != null) {
      widget.onSelectClient!(clientData);
    }
  }

  void _showAddClientDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final nationalIdCtrl = TextEditingController();
    String branch = 'فرع الرياض الرئيسي';
    String tier = 'برونزي 🥉';

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [nameCtrl, phoneCtrl, emailCtrl, nationalIdCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.person_add_alt_1, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('إضافة عميل جديد للنظام', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'اسم العميل الرباعي *', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(labelText: 'رقم الجوال (05xxxxxxxx) *', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: nationalIdCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'رقم الهوية / السجل', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: branch,
                        decoration: const InputDecoration(labelText: 'الفرع المفضل / التابع له', border: OutlineInputBorder()),
                        items: _branches.where((b) => b != 'الكل').map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                        onChanged: (val) => setDialogState(() => branch = val!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: tier,
                        decoration: const InputDecoration(labelText: 'مستوى العضوية الأولية', border: OutlineInputBorder()),
                        items: _loyaltyTiers.where((t) => t != 'الكل').map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (val) => setDialogState(() => tier = val!),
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
                    final cleanName = nameCtrl.text.trim();
                    final cleanPhone = phoneCtrl.text.trim();
                    if (cleanName.isEmpty || cleanPhone.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('يرجى إدخال اسم العميل ورقم الجوال قبل الحفظ'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    final vetProv = this.context.read<VeterinaryProvider>();
                    final created = vetProv.addClient(
                      name: cleanName,
                      phone: cleanPhone,
                      email: emailCtrl.text.trim().isEmpty ? 'client@vet.sa' : emailCtrl.text.trim(),
                      nationalId: nationalIdCtrl.text.trim(),
                      branch: branch,
                    );
                    final clientId = created['id']?.toString() ?? '';
                    if (clientId.isNotEmpty) {
                      vetProv.updateClient(
                        clientId: clientId,
                        name: cleanName,
                        phone: cleanPhone,
                        email: emailCtrl.text.trim().isEmpty ? 'client@vet.sa' : emailCtrl.text.trim(),
                        nationalId: nationalIdCtrl.text.trim(),
                        branch: branch,
                        tier: tier,
                      );
                      vetProv.adjustClientLoyalty(
                        clientId: clientId,
                        isGrant: true,
                        points: 100,
                        reason: 'نقاط ترحيبية لتسجيل العميل الجديد',
                      );
                    }
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('تم تسجيل العميل $cleanName بنجاح'), backgroundColor: const Color(0xFF0F6224)),
                    );
                  },
                  child: const Text('حفظ العميل', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showEditClientDialog(Map<String, dynamic> client) {
    final nameCtrl = TextEditingController(text: (client['name'] ?? '').toString());
    final phoneCtrl = TextEditingController(text: (client['phone'] ?? '').toString());
    final emailCtrl = TextEditingController(text: (client['email'] ?? '').toString());
    final nationalIdCtrl = TextEditingController(text: (client['nationalId'] ?? '').toString());
    final validBranches = _branches.where((b) => b != 'الكل').toList();
    String branch = validBranches.contains(client['branch']) ? client['branch'].toString() : validBranches.first;
    final validTiers = _loyaltyTiers.where((t) => t != 'الكل').toList();
    String tier = validTiers.contains(client['tier']) ? client['tier'].toString() : validTiers.last;

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [nameCtrl, phoneCtrl, emailCtrl, nationalIdCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.edit_outlined, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('تعديل بيانات العميل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'اسم العميل *', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(labelText: 'رقم الجوال *', border: OutlineInputBorder()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: nationalIdCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'رقم الهوية / السجل', border: OutlineInputBorder()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: branch,
                        decoration: const InputDecoration(labelText: 'الفرع', border: OutlineInputBorder()),
                        items: validBranches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                        onChanged: (val) => setDialogState(() => branch = val!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: tier,
                        decoration: const InputDecoration(labelText: 'مستوى العضوية', border: OutlineInputBorder()),
                        items: validTiers.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (val) => setDialogState(() => tier = val!),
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
                    final cleanName = nameCtrl.text.trim();
                    final cleanPhone = phoneCtrl.text.trim();
                    if (cleanName.isEmpty || cleanPhone.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('اسم العميل ورقم الجوال حقول مطلوبة'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    this.context.read<VeterinaryProvider>().updateClient(
                          clientId: client['id'].toString(),
                          name: cleanName,
                          phone: cleanPhone,
                          email: emailCtrl.text.trim(),
                          nationalId: nationalIdCtrl.text.trim(),
                          branch: branch,
                          tier: tier,
                        );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('تم تحديث بيانات العميل $cleanName'), backgroundColor: const Color(0xFF0F6224)),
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

  // Responsive Builders
  Widget _buildResponsiveKpiRow(List<Map<String, dynamic>> filtered, bool isDesktop, bool isTablet) {
    final totalClients = _clients.length;
    final double totalDebts = _clients.fold(0.0, (sum, c) => sum + SafeCast.toDouble(c['debtBalance']));
    final int totalPoints = _clients.fold(0, (sum, c) => sum + SafeCast.toInt(c['loyaltyPoints']));
    final int activeClients = _clients.where((c) => SafeCast.toInt(c['totalVisits']) > 0).length;
    final int activePct = totalClients == 0 ? 0 : ((activeClients / totalClients) * 100).round();

    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: _buildKpiCard('إجمالي العملاء', '$totalClients عميل', Icons.people, Colors.blue.shade800, 'مسجلون بالنظام')),
          const SizedBox(width: 12),
          Expanded(child: _buildKpiCard('إجمالي الديون القائمة', '${totalDebts.toStringAsFixed(0)} ر.س', Icons.account_balance_wallet, Colors.red.shade800, 'مستحقات سداد')),
          const SizedBox(width: 12),
          Expanded(child: _buildKpiCard('رصيد نقاط الولاء', '$totalPoints نقطة', Icons.stars, Colors.amber.shade900, 'جاهز للخصم')),
          const SizedBox(width: 12),
          Expanded(child: _buildKpiCard('معدل الزيارات النشطة', '$activePct%', Icons.verified_user, Colors.green.shade800, '$activeClients عميل نشط')),
        ],
      );
    } else {
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _buildKpiCard('إجمالي العملاء', '$totalClients عميل', Icons.people, Colors.blue.shade800, 'مسجلون بالنظام'),
          _buildKpiCard('إجمالي الديون القائمة', '${totalDebts.toStringAsFixed(0)} ر.س', Icons.account_balance_wallet, Colors.red.shade800, 'مستحقات سداد'),
          _buildKpiCard('رصيد نقاط الولاء', '$totalPoints نقطة', Icons.stars, Colors.amber.shade900, 'جاهز للخصم'),
          _buildKpiCard('معدل الزيارات النشطة', '$activePct%', Icons.verified_user, Colors.green.shade800, '$activeClients عميل نشط'),
        ],
      );
    }
  }

  Widget _buildResponsiveFilters(bool isDesktop, bool isTablet) {
    final labelFontSize = isDesktop ? 12.0 : (isTablet ? 11.5 : 11.0);
    final contentPadding = isDesktop
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 6);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
      child: LayoutBuilder(builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 700;
        if (isSmall) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedBranchFilter,
                decoration: InputDecoration(
                  labelText: 'تصفية حسب الفرع',
                  contentPadding: contentPadding,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  fillColor: AppColors.inputBackground,
                  filled: true,
                  labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize),
                ),
                items: _branches.map((b) => DropdownMenuItem(value: b, child: Text(b, style: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize)))).toList(),
                onChanged: (val) => setState(() => _selectedBranchFilter = val!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedTierFilter,
                decoration: InputDecoration(
                  labelText: 'مستوى الولاء',
                  contentPadding: contentPadding,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  fillColor: AppColors.inputBackground,
                  filled: true,
                  labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize),
                ),
                items: _loyaltyTiers.map((t) => DropdownMenuItem(value: t, child: Text(t, style: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize)))).toList(),
                onChanged: (val) => setState(() => _selectedTierFilter = val!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedDebtFilter,
                decoration: InputDecoration(
                  labelText: 'حالة الديون',
                  contentPadding: contentPadding,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  fillColor: AppColors.inputBackground,
                  filled: true,
                  labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize),
                ),
                items: _debtOptions.map((d) => DropdownMenuItem(value: d, child: Text(d, style: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize)))).toList(),
                onChanged: (val) => setState(() => _selectedDebtFilter = val!),
              ),
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedBranchFilter,
                  decoration: InputDecoration(
                    labelText: 'تصفية حسب الفرع',
                    contentPadding: contentPadding,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    fillColor: AppColors.inputBackground,
                    filled: true,
                    labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize),
                  ),
                  items: _branches.map((b) => DropdownMenuItem(value: b, child: Text(b, style: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize)))).toList(),
                  onChanged: (val) => setState(() => _selectedBranchFilter = val!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedTierFilter,
                  decoration: InputDecoration(
                    labelText: 'مستوى الولاء',
                    contentPadding: contentPadding,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    fillColor: AppColors.inputBackground,
                    filled: true,
                    labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize),
                  ),
                  items: _loyaltyTiers.map((t) => DropdownMenuItem(value: t, child: Text(t, style: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize)))).toList(),
                  onChanged: (val) => setState(() => _selectedTierFilter = val!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedDebtFilter,
                  decoration: InputDecoration(
                    labelText: 'حالة الديون',
                    contentPadding: contentPadding,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    fillColor: AppColors.inputBackground,
                    filled: true,
                    labelStyle: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize),
                  ),
                  items: _debtOptions.map((d) => DropdownMenuItem(value: d, child: Text(d, style: TextStyle(fontFamily: 'TajawalR', fontSize: labelFontSize)))).toList(),
                  onChanged: (val) => setState(() => _selectedDebtFilter = val!),
                ),
              ),
            ],
          );
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredClients;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Screen Header Bar
          ErpScreenHeader(
            breadcrumbItems: const ['العملاء و الحيوانات', 'دليل وجدول العملاء الكلي'],
            addButtonLabel: 'إضافة عميل جديد 👤',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (q) => setState(() => _searchQuery = q),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: _showAddClientDialog,
          ),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isDesktop = constraints.maxWidth >= 900;
                final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
                final horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
                final cardPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Hero Section Card
                      Container(
                        padding: EdgeInsets.all(cardPadding),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7A0C0C), Color(0xFF4A0505)],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
                              child: const Icon(Icons.badge, color: Colors.white, size: 32),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('دليل إدارة وإعادة تتبع العملاء وشبكة الرعاية البيطرية',
                                      style: TextStyle(fontFamily: 'TajawalB', fontSize: isDesktop ? 18 : 16, color: Colors.white)),
                                  const SizedBox(height: 4),
                                  Text('اضغط على اسم أو صف أي عميل في الجدول للانتقال الفوري إلى شاشة تفاصيل العميل الكلية لمتابعة حيواناته وفواتيره وديونه.',
                                      style: TextStyle(fontFamily: 'TajawalR', fontSize: isDesktop ? 13 : 12, color: Colors.white70)),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(_isGridView ? Icons.table_chart : Icons.grid_view, color: Colors.white),
                                  tooltip: _isGridView ? 'عرض جدول' : 'عرض شبكة كروت',
                                  onPressed: () => setState(() => _isGridView = !_isGridView),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Quick Navigation Bar
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: cardPadding, vertical: isDesktop ? 16 : 12),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
                        child: LayoutBuilder(builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 700;
                          if (isSmall) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.explore, color: AppColors.primary, size: 22),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text('الوصول السريع للمشاريع والوحدات:', style: TextStyle(fontFamily: 'TajawalB', fontSize: isDesktop ? 14 : 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                                      onPressed: widget.onNavigateToDebts,
                                      icon: const Icon(Icons.account_balance_wallet, color: Colors.red, size: 16),
                                      label: const Text('شاشة الديونات', style: TextStyle(fontFamily: 'TajawalB', color: Colors.red, fontSize: 11)),
                                    ),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.amber)),
                                      onPressed: widget.onNavigateToLoyalty,
                                      icon: const Icon(Icons.stars, color: Colors.amber, size: 16),
                                      label: const Text('نقاط الولاء والميزانية', style: TextStyle(fontFamily: 'TajawalB', color: Colors.amber, fontSize: 11)),
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                      onPressed: widget.onNavigateToSubscriptions,
                                      icon: const Icon(Icons.card_membership, color: Colors.white, size: 16),
                                      label: const Text('اشتراكات الباقات', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 11)),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          } else {
                            return Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.explore, color: AppColors.primary, size: 22),
                                    const SizedBox(width: 8),
                                    Text('الوصول السريع للمشاريع والوحدات:', style: TextStyle(fontFamily: 'TajawalB', fontSize: isDesktop ? 14 : 13)),
                                  ],
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                                      onPressed: widget.onNavigateToDebts,
                                      icon: const Icon(Icons.account_balance_wallet, color: Colors.red, size: 16),
                                      label: const Text('شاشة الديونات', style: TextStyle(fontFamily: 'TajawalB', color: Colors.red, fontSize: 11)),
                                    ),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.amber)),
                                      onPressed: widget.onNavigateToLoyalty,
                                      icon: const Icon(Icons.stars, color: Colors.amber, size: 16),
                                      label: const Text('نقاط الولاء والميزانية', style: TextStyle(fontFamily: 'TajawalB', color: Colors.amber, fontSize: 11)),
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                      onPressed: widget.onNavigateToSubscriptions,
                                      icon: const Icon(Icons.card_membership, color: Colors.white, size: 16),
                                      label: const Text('اشتراكات الباقات', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 11)),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }
                        }),
                      ),

                      const SizedBox(height: 16),

                      // KPI Stat Summary - Responsive
                      _buildResponsiveKpiRow(filtered, isDesktop, isTablet),

                      const SizedBox(height: 20),

                      // Filters Bar - Responsive
                      _buildResponsiveFilters(isDesktop, isTablet),

                      const SizedBox(height: 16),

                      // Clients List / Data Table View
                      if (filtered.isEmpty)
                        Container(
                          padding: EdgeInsets.all(cardPadding * 2),
                          width: double.infinity,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                Text('لا توجد عملاء تطابق التصفية الحالية', style: TextStyle(fontFamily: 'TajawalM', fontSize: isDesktop ? 16 : 14, color: AppColors.textGray)),
                              ],
                            ),
                          ),
                        )
                      else if (isDesktop && !_isGridView) ...[
                        // Desktop: DataTable with horizontal scroll
                        Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E0))),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 1200),
                              child: DataTable(
                                showCheckboxColumn: false,
                                headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
                                columns: const [
                                  DataColumn(label: Text('كود والاسم والفرع', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('بيانات التواصل', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('الحيوانات المسجلة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('مستوى الولاء والنقاط', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('باقة الاشتراك النشطة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('رصيد الدين القائم', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('إجمالي الإنفاق والزيارات', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                  DataColumn(label: Text('الدخول لملف العميل الكلي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                                ],
                                rows: filtered.map((client) {
                                  final double debt = SafeCast.toDouble(client['debtBalance']);
                                  final List animals = (client['animals'] as List?) ?? [];

                                  return DataRow(
                                    onSelectChanged: (_) => _openClientDetail(client),
                                    cells: [
                                      // Client ID & Name
                                      DataCell(
                                        InkWell(
                                          onTap: () => _openClientDetail(client),
                                          child: Row(
                                            children: [
                                              CircleAvatar(
                                                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                                child: Text(
                                                  SafeCast.prefix(client['name'], 2, 'ع'),
                                                  style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AppColors.primary),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(client['name'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: AppColors.primary)),
                                                  Text('${client['id']} | ${client['branch']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // Contact
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(client['phone'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                            Text(client['email'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                                          ],
                                        ),
                                      ),

                                      // Animals Badge
                                      DataCell(
                                        Chip(
                                          avatar: const Icon(Icons.pets, size: 14, color: AppColors.primary),
                                          label: Text('${animals.length} حيوانات', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11)),
                                          backgroundColor: const Color(0xFFF4F6F8),
                                          padding: EdgeInsets.zero,
                                        ),
                                      ),

                                      // Loyalty Tier
                                      DataCell(
                                        Row(
                                          children: [
                                            Text(client['tier'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11)),
                                            const SizedBox(width: 4),
                                            Text('(${client['loyaltyPoints']} ن)', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.amber)),
                                          ],
                                        ),
                                      ),

                                      // Subscription
                                      DataCell(
                                        Text(client['subscription'], style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.primary)),
                                      ),

                                      // Debt Status
                                      DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: debt > 0 ? Colors.red.shade50 : Colors.green.shade50,
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: debt > 0 ? Colors.red : Colors.green),
                                          ),
                                          child: Text(
                                            debt > 0 ? '${debt.toStringAsFixed(0)} ر.س (مدين)' : '0 ر.س (خالي الديون)',
                                            style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: debt > 0 ? Colors.red.shade900 : Colors.green.shade900),
                                          ),
                                        ),
                                      ),

                                      // Total Spent & Visits
                                      DataCell(
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('${client['totalSpent']} ر.س', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                            Text('${client['totalVisits']} زيارات', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                          ],
                                        ),
                                      ),

                                      // Open Detail & Edit Action Buttons
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip: 'تعديل بيانات العميل',
                                              icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                                              onPressed: () => _showEditClientDialog(client),
                                            ),
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.primary,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                              ),
                                              onPressed: () => _openClientDetail(client),
                                              icon: const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                                              label: const Text('فتح ملف العميل الكامل ➔', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 11)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // Mobile/Tablet: Card list / Grid
                        if (_isGridView) ...[
                          LayoutBuilder(builder: (context, constraints) {
                            const cardWidth = 380.0;
                            final crossAxisCount = (constraints.maxWidth / cardWidth).floor().clamp(1, 4);
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisExtent: 280,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final client = filtered[index];
                                final double debt = SafeCast.toDouble(client['debtBalance']);
                                final List animals = (client['animals'] as List?) ?? [];

                                return Container(
                                  padding: EdgeInsets.all(cardPadding * 0.6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFFE0E0E0)),
                                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 20,
                                            backgroundColor: AppColors.primary,
                                            child: Text(SafeCast.prefix(client['name'], 2, 'ع'), style: const TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 13)),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(client['name'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                                Text('${client['id']} | ${client['branch']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                              ],
                                            ),
                                          ),
                                          Text(client['tier'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11)),
                                        ],
                                      ),
                                      const Divider(height: 20),
                                      Text('الجوال: ${client['phone']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                      Text('الحيوانات: ${animals.length} مسجلة | النقاط: ${client['loyaltyPoints']} نقطة', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              'الدين المستحق: ${debt.toStringAsFixed(0)} ر.س',
                                              style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: debt > 0 ? Colors.red : Colors.green),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              'إجمالي المشتروات: ${client['totalSpent']} ر.س',
                                              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                              onPressed: () => _openClientDetail(client),
                                              icon: const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                                              label: const Text('فتح الملف الشخصي ➔', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 12)),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                              side: const BorderSide(color: AppColors.primary),
                                            ),
                                            onPressed: () => _showEditClientDialog(client),
                                            child: const Icon(Icons.edit_outlined, size: 16, color: AppColors.primary),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          }),
                        ] else ...[
                          // Mobile/Tablet: Card list
                          ...filtered.map((client) {
                            final double debt = SafeCast.toDouble(client['debtBalance']);
                            final List animals = (client['animals'] as List?) ?? [];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 1,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                              child: Padding(
                                padding: EdgeInsets.all(cardPadding * 0.6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 22,
                                          backgroundColor: AppColors.primary,
                                          child: Text(SafeCast.prefix(client['name'], 2, 'ع'), style: const TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 14)),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(client['name'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: AppColors.primary), maxLines: 1, overflow: TextOverflow.ellipsis),
                                              Text('${client['id']} | ${client['branch']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                            ],
                                          ),
                                        ),
                                        Text(client['tier'], style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Container(height: 1, color: const Color(0xFFEEEEEE)),
                                      const SizedBox(height: 8),
                                      Text('الجوال: ${client['phone']} | الإيميل: ${client['email']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Text('الحيوانات: ${animals.length} مسجلة | النقاط: ${client['loyaltyPoints']} نقطة | الباقة: ${client['subscription']}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              'الدين المستحق: ${debt.toStringAsFixed(0)} ر.س',
                                              style: TextStyle(fontFamily: 'TajawalB', fontSize: 13, color: debt > 0 ? Colors.red : Colors.green),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              'إجمالي المشتروات: ${client['totalSpent']} ر.س | ${client['totalVisits']} زيارات',
                                              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                          onPressed: () => _openClientDetail(client),
                                          icon: const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                                          label: const Text('فتح الملف الشخصي التفصيلي ➔', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white, fontSize: 12)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                          }).toList(),
                        ],
                      ],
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

  Widget _buildKpiCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFEEEEEE))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: AppColors.textDark)),
                Text(subtitle, style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
