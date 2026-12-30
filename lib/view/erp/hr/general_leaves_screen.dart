import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/financial_provider.dart';
import '../erp_shared_widgets.dart';

class GeneralLeavesScreen extends StatefulWidget {
  final VoidCallback? onNavigateToLeaveRequests;

  const GeneralLeavesScreen({
    super.key,
    this.onNavigateToLeaveRequests,
  });

  @override
  State<GeneralLeavesScreen> createState() => _GeneralLeavesScreenState();
}

class _GeneralLeavesScreenState extends State<GeneralLeavesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedBranchFilter = 'الكل';
  String _selectedRoleFilter = 'الكل';

  final List<String> _branches = ['الكل', 'فرع الرياض الرئيسي', 'فرع جدة', 'فرع الدمام'];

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

  IconData _policyIcon(String? iconKey) {
    switch (iconKey) {
      case 'date_range':
        return Icons.date_range;
      case 'medical':
        return Icons.medical_services_outlined;
      case 'warning':
        return Icons.warning_amber_rounded;
      case 'money_off':
        return Icons.money_off_outlined;
      case 'family':
        return Icons.child_friendly_outlined;
      case 'school':
        return Icons.school_outlined;
      default:
        return Icons.stars_outlined;
    }
  }

  String _safeInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'م';
    if (trimmed.length == 1) return trimmed;
    return trimmed.substring(0, 2);
  }

  List<Map<String, dynamic>> _filteredBalances(FinancialProvider finProv) {
    final q = _searchQuery.trim().toLowerCase();
    return finProv.hrEmployees.where((emp) {
      final matchesSearch = q.isEmpty ||
          emp['name'].toString().toLowerCase().contains(q) ||
          emp['id'].toString().toLowerCase().contains(q) ||
          emp['systemRole'].toString().toLowerCase().contains(q) ||
          emp['role'].toString().toLowerCase().contains(q);
      final matchesBranch = _selectedBranchFilter == 'الكل' || emp['branch'] == _selectedBranchFilter;
      final matchesRole = _selectedRoleFilter == 'الكل' || emp['systemRole'] == _selectedRoleFilter;
      return matchesSearch && matchesBranch && matchesRole;
    }).toList();
  }

  void _showAdjustBalanceDialog(FinancialProvider finProv, Map<String, dynamic> empData) {
    final addDaysCtrl = TextEditingController(text: '0');
    final reasonCtrl = TextEditingController();
    String adjustmentType = 'إضافة رصيد (مكافأة/ترحيل)';

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [addDaysCtrl, reasonCtrl], child: StatefulBuilder(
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
                    child: const Icon(Icons.edit_calendar, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تعديل رصيد إجازات الموظف',
                          style: TextStyle(fontFamily: 'TajawalB', fontSize: 16),
                        ),
                        Text(
                          '${empData['name']} (${empData['id']})',
                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6F8),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMiniBalanceStat('الرصيد المستحق', '${empData['totalEntitlement'] ?? 30} يوم'),
                            _buildMiniBalanceStat('المستهلك', '${empData['usedDays'] ?? 0} يوم'),
                            _buildMiniBalanceStat('المتبقي الحالي', '${empData['remainingDays'] ?? 0} يوم', color: Colors.green.shade700),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('نوع التعديل:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: adjustmentType,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          fillColor: AppColors.inputBackground,
                          filled: true,
                        ),
                        items: ['إضافة رصيد (مكافأة/ترحيل)', 'تسوية خصم رصيد', 'تعديل الاستحقاق السنوي']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13))))
                            .toList(),
                        onChanged: (val) => setDialogState(() => adjustmentType = val!),
                      ),
                      const SizedBox(height: 14),
                      const Text('عدد الأيام:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: addDaysCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'أدخل عدد الأيام',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          fillColor: AppColors.inputBackground,
                          filled: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('سبب التعديل والاعتماد:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: reasonCtrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'اكتب سبب التعديل بالتفصيل...',
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          fillColor: AppColors.inputBackground,
                          filled: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    final days = int.tryParse(addDaysCtrl.text.trim()) ?? 0;
                    if (days == 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال عدد أيام لا يساوي صفر'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    finProv.adjustLeaveBalance(
                      empId: empData['id'].toString(),
                      days: days,
                      adjustmentType: adjustmentType,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم تعديل رصيد إجازة الموظف ${empData['name']} بنجاح'),
                        backgroundColor: const Color(0xFF0F6224),
                      ),
                    );
                  },
                  child: const Text('حفظ التعديل', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showAddPolicyDialog(FinancialProvider finProv) {
    final titleCtrl = TextEditingController();
    final daysCtrl = TextEditingController(text: '30');
    final noticeCtrl = TextEditingController(text: '7');
    final descCtrl = TextEditingController();
    bool carryOver = true;

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [titleCtrl, daysCtrl, noticeCtrl, descCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.add_task, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('إضافة سياسة إجازة جديدة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 16)),
                  ),
                ],
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleCtrl,
                        decoration: InputDecoration(
                          labelText: 'اسم سياسة الإجازة',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: AppColors.inputBackground,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: daysCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'الأيام السنوية المتاحة',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                filled: true,
                                fillColor: AppColors.inputBackground,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: noticeCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'التقديم المسبق (أيام)',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                filled: true,
                                fillColor: AppColors.inputBackground,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        value: carryOver,
                        title: const Text('السماح بترحيل الرصيد للعام القادم', style: TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
                        onChanged: (val) => setDialogState(() => carryOver = val),
                        activeThumbColor: AppColors.primary,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'وصف وملاحظات السياسة',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: AppColors.inputBackground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    final daysAllowed = int.tryParse(daysCtrl.text.trim()) ?? 0;
                    final minNotice = int.tryParse(noticeCtrl.text.trim()) ?? 0;
                    if (titleCtrl.text.trim().isEmpty || daysAllowed <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال اسم السياسة وعدد أيام أكبر من الصفر'), backgroundColor: Colors.red),
                      );
                      return;
                    }
                    try {
                      finProv.addLeavePolicy(
                        title: titleCtrl.text,
                        daysAllowed: daysAllowed,
                        minNoticeDays: minNotice,
                        carryOverAllowed: carryOver,
                        description: descCtrl.text,
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تمت إضافة السياسة الجديدة بنجاح'), backgroundColor: Color(0xFF0F6224)),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text('حفظ السياسة', style: TextStyle(fontFamily: 'TajawalB', color: Colors.white)),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  Widget _buildMiniBalanceStat(String title, String val, {Color? color}) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
        const SizedBox(height: 4),
        Text(val, style: TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: color ?? AppColors.textDark)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final finProv = context.watch<FinancialProvider>();
    final employees = finProv.hrEmployees;
    final usedTotal = employees.fold<int>(0, (s, e) => s + SafeCast.toInt(e['usedDays']));
    final activePoliciesCount = finProv.leavePolicies.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['الموارد البشرية', 'إدارة الإجازات', 'أجازات عامة والسياسات'],
            addButtonLabel: 'إضافة سياسة إجازة',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (val) => setState(() => _searchQuery = val),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () => _showAddPolicyDialog(finProv),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 900;
                    final cards = [
                      _buildKpiCard('الموظفون في إجازة اليوم', '${finProv.onLeaveEmployeesCount} موظفين', Icons.beach_access, Colors.orange.shade700, 'مسجل بالحالة الآن'),
                      _buildKpiCard('الطلبات المعلقة', '${finProv.pendingLeaveRequestsCount} طلبات', Icons.hourglass_top, Colors.blue.shade700, 'تستوجب موافقة HR'),
                      _buildKpiCard('الأيام المستهلكة إجمالاً', '$usedTotal يوم', Icons.calendar_month, Colors.purple.shade700, 'عبر كافة الفروع'),
                      _buildKpiCard('السياسات المعتمدة', '$activePoliciesCount سياسات', Icons.verified_user_outlined, Colors.green.shade700, 'قواعد الاستحقاق السارية'),
                    ];
                    return isWide
                        ? Row(
                            children: [
                              Expanded(child: cards[0]),
                              const SizedBox(width: 12),
                              Expanded(child: cards[1]),
                              const SizedBox(width: 12),
                              Expanded(child: cards[2]),
                              const SizedBox(width: 12),
                              Expanded(child: cards[3]),
                            ],
                          )
                        : Column(
                            children: [
                              cards[0],
                              const SizedBox(height: 10),
                              cards[1],
                              const SizedBox(height: 10),
                              cards[2],
                              const SizedBox(height: 10),
                              cards[3],
                            ],
                          );
                  }),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7A0C0C), Color(0xFF4A0505)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.assignment_turned_in, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 14),
                            const Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'إدارة طلبات واعتمادات الإجازات الحية',
                                    style: TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: Colors.white),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'يمكنك استقبال ومراجعة طلبات الإجازات المقدمة من الكادر والاعتماد الفوري حسب الصلاحيات.',
                                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          onPressed: widget.onNavigateToLeaveRequests,
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: const Text('انتقال لطلبات الإجازة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicatorColor: AppColors.primary,
                      indicatorWeight: 3,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.textGray,
                      labelStyle: const TextStyle(fontFamily: 'TajawalB', fontSize: 14),
                      unselectedLabelStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 14),
                      tabs: const [
                        Tab(icon: Icon(Icons.policy_outlined, size: 20), text: 'أنواع وسياسات الإجازات المعرفة'),
                        Tab(icon: Icon(Icons.people_alt_outlined, size: 20), text: 'سجل أرصدة إجازات الموظفين'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    height: 620,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildPoliciesTab(finProv),
                        _buildBalancesTab(finProv),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 18, color: AppColors.textDark)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPoliciesTab(FinancialProvider finProv) {
    final q = _searchQuery.trim().toLowerCase();
    final policies = finProv.leavePolicies.where((p) {
      if (q.isEmpty) return true;
      return p['title'].toString().toLowerCase().contains(q) ||
          p['description'].toString().toLowerCase().contains(q);
    }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 380,
          mainAxisExtent: 250,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: policies.length,
        itemBuilder: (context, index) {
          final policy = policies[index];
          final Color pColor = Color(SafeCast.toInt(policy['colorHex'], 0xFF0F6224));
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE0E0E0)),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: pColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_policyIcon(policy['iconKey']?.toString()), color: pColor, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            policy['title'].toString(),
                            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            policy['id'].toString(),
                            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  policy['description'].toString(),
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                const Divider(),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildPolicyDetailBadge('الأيام المتاحة', '${policy['daysAllowed']} يوم/سنة', Colors.blue.shade800),
                    _buildPolicyDetailBadge('نسبة الراتب', '${policy['payPercentage']}%', Colors.green.shade800),
                    _buildPolicyDetailBadge('تقديم مسبق', '${policy['minNoticeDays']} أيام', Colors.orange.shade900),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPolicyDetailBadge(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: color)),
      ],
    );
  }

  Widget _buildBalancesTab(FinancialProvider finProv) {
    final roleOptions = ['الكل', ...finProv.jobRoles.map((r) => r['title'].toString())];
    if (!roleOptions.contains(_selectedRoleFilter)) _selectedRoleFilter = 'الكل';
    final balances = _filteredBalances(finProv);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedBranchFilter,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'الفرع',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    fillColor: AppColors.inputBackground,
                    filled: true,
                  ),
                  items: _branches
                      .map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedBranchFilter = val!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedRoleFilter,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'الدور الوظيفي',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    fillColor: AppColors.inputBackground,
                    filled: true,
                  ),
                  items: roleOptions
                      .map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedRoleFilter = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
                  columns: const [
                    DataColumn(label: Text('الموظف', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('الفرع والوظيفة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('الاستحقاق الكلي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('الأيام المستهلكة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('الرصيد المتبقي', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('الرصيد المدور', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('طلبات قيد المراجعة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13))),
                  ],
                  rows: balances.map((emp) {
                    final int remaining = SafeCast.toInt(emp['remainingDays']);
                    final empId = emp['id'].toString();
                    final pendingCount = finProv.leaveRequests
                        .where((r) => r['empId'] == empId && r['status'] == 'بانتظار الاعتماد')
                        .length;
                    return DataRow(cells: [
                      DataCell(
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                              child: Text(
                                _safeInitials(emp['name'].toString()),
                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AppColors.primary),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(emp['name'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                Text(empId, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(emp['branch'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                            Text(emp['systemRole'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          ],
                        ),
                      ),
                      DataCell(Text('${emp['totalEntitlement'] ?? 30} يوم', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                      DataCell(Text('${emp['usedDays'] ?? 0} يوم', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.orange))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: remaining > 10 ? Colors.green.shade50 : Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: remaining > 10 ? Colors.green : Colors.amber),
                          ),
                          child: Text(
                            '$remaining يوم',
                            style: TextStyle(
                              fontFamily: 'TajawalB',
                              fontSize: 12,
                              color: remaining > 10 ? Colors.green.shade800 : Colors.amber.shade900,
                            ),
                          ),
                        ),
                      ),
                      DataCell(Text('${emp['carriedOver'] ?? 0} يوم', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                      DataCell(
                        pendingCount > 0
                            ? Chip(
                                label: Text('$pendingCount طلب معلق', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10, color: Colors.white)),
                                backgroundColor: Colors.orange.shade800,
                                padding: EdgeInsets.zero,
                              )
                            : const Text('لا يوجد', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                      ),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.edit_note, color: AppColors.primary),
                          tooltip: 'تعديل الرصيد يدويًا',
                          onPressed: () => _showAdjustBalanceDialog(finProv, emp),
                        ),
                      ),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
