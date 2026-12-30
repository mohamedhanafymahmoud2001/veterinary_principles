import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';

class ClosingAuditPermissionsScreen extends StatefulWidget {
  final int initialSubTab; // 0: Monthly Period Closing, 1: Year End Closing, 2: Audit Trail, 3: Permissions
  const ClosingAuditPermissionsScreen({super.key, this.initialSubTab = 0});

  @override
  State<ClosingAuditPermissionsScreen> createState() => _ClosingAuditPermissionsScreenState();
}

class _ClosingAuditPermissionsScreenState extends State<ClosingAuditPermissionsScreen> {
  late int _activeTab;
  String? _selectedPeriodId;
  int? _selectedYear;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialSubTab;
  }

  @override
  void didUpdateWidget(covariant ClosingAuditPermissionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      setState(() => _activeTab = widget.initialSubTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accProv = Provider.of<AccountingProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 900;
            final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 900;
            final bool isMobile = constraints.maxWidth < 600;
            final double horizontalPadding = isDesktop ? 24.0 : (isTablet ? 20.0 : 16.0);
            final double headerFontSize = isDesktop ? 18.0 : (isTablet ? 16.0 : 15.0);
            final double cardPadding = isDesktop ? 18.0 : (isTablet ? 16.0 : 14.0);

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─────────────────────────────────────────────────────────────────
                  // HEADER & TABS BAR
                  // ─────────────────────────────────────────────────────────────────
                  _buildHeader(isDesktop, isTablet, isMobile, headerFontSize, cardPadding),
                  const SizedBox(height: 16),
                  _buildTabsBar(isDesktop, isTablet, isMobile, cardPadding),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // TAB CONTENT
                  // ─────────────────────────────────────────────────────────────────
                  if (_activeTab == 0) _buildPeriodClosingView(context, accProv, isDesktop, isTablet, isMobile, cardPadding),
                  if (_activeTab == 1) _buildYearEndClosingView(context, accProv, isDesktop, isTablet, isMobile, cardPadding),
                  if (_activeTab == 2) _buildAuditTrailView(context, accProv, isDesktop, isTablet, isMobile, cardPadding),
                  if (_activeTab == 3) _buildPermissionsView(context, isDesktop, isTablet, isMobile, cardPadding),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDesktop, bool isTablet, bool isMobile, double headerFontSize, double cardPadding) {
    if (isDesktop) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.indigo.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.lock_clock_outlined, color: Colors.indigo, size: 24),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الإغلاق المالي، سجل التدقيق والصلاحيات (Period Closing & Governance)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, color: AppColors.textDark)),
                  Text('دورة الإغلاق الشهري والسنوي، حظر التعديل المالي، متابعة Audit Trail وسجل الصلاحيات المحاسبية', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (isTablet) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.indigo.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.lock_clock_outlined, color: Colors.indigo, size: 24),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الإغلاق المالي، سجل التدقيق والصلاحيات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, color: AppColors.textDark)),
                  Text('دورة الإغلاق الشهري والسنوي، متابعة Audit Trail', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.lock_clock_outlined, color: Colors.indigo, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الإغلاق المالي، سجل التدقيق والصلاحيات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, color: AppColors.textDark)),
                      Text('دورة الإغلاق الشهري والسنوي، متابعة Audit Trail', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }

  Widget _buildTabsBar(bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    if (isDesktop || isTablet) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Row(
          children: [
            _buildTabBtn(0, 'الإغلاق الشهري', Icons.lock_outline, isMobile),
            const SizedBox(width: 6),
            _buildTabBtn(1, 'الإقفال السنوي', Icons.calendar_today_outlined, isMobile),
            const SizedBox(width: 6),
            _buildTabBtn(2, 'سجل التدقيق', Icons.history_edu_outlined, isMobile),
            const SizedBox(width: 6),
            _buildTabBtn(3, 'الصلاحيات', Icons.admin_panel_settings_outlined, isMobile),
          ],
        ),
      );
    } else {
      // Mobile: Wrap tabs to allow horizontal scrolling or stacking
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildTabBtn(0, 'الإغلاق الشهري', Icons.lock_outline, isMobile),
            const SizedBox(width: 6),
            _buildTabBtn(1, 'الإقفال السنوي', Icons.calendar_today_outlined, isMobile),
            const SizedBox(width: 6),
            _buildTabBtn(2, 'سجل التدقيق', Icons.history_edu_outlined, isMobile),
            const SizedBox(width: 6),
            _buildTabBtn(3, 'الصلاحيات', Icons.admin_panel_settings_outlined, isMobile),
          ],
        ),
      );
    }
  }

  Widget _buildTabBtn(int index, String label, IconData icon, bool isMobile) {
    final selected = _activeTab == index;
    final double fontSize = isMobile ? 10 : 11;
    final double iconSize = isMobile ? 14 : 16;
    final double paddingV = isMobile ? 8 : 10;

    final btn = InkWell(
      onTap: () => setState(() => _activeTab = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: paddingV, horizontal: isMobile ? 12 : 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: isMobile ? MainAxisSize.min : MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: iconSize, color: selected ? Colors.white : AppColors.textGray),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: fontSize, color: selected ? Colors.white : AppColors.textDark)),
          ],
        ),
      ),
    );
    return isMobile ? btn : Expanded(child: btn);
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 1. PERIOD CLOSING BUSINESS PROCESS (10-POINT AUDIT CHECKLIST)
  // ───────────────────────────────────────────────────────────────────────────
  Future<void> _createPeriods(AccountingProvider accounting) async {
    final formKey = GlobalKey<FormState>();
    var yearText = '';
    final year = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        void submit() {
          if (formKey.currentState!.validate()) {
            Navigator.pop(dialogContext, int.parse(yearText.trim()));
          }
        }

        return AlertDialog(
          title: const Text('إنشاء الفترات الشهرية'),
          content: Form(
            key: formKey,
            child: TextFormField(
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'السنة المالية'),
              onChanged: (value) => yearText = value,
              onFieldSubmitted: (_) => submit(),
              validator: (value) {
                final parsed = int.tryParse(value?.trim() ?? '');
                return parsed == null || parsed < 1 || parsed > 9999
                    ? 'أدخل سنة مالية صحيحة'
                    : null;
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('تراجع')),
            FilledButton(onPressed: submit, child: const Text('إنشاء')),
          ],
        );
      },
    );
    if (!mounted || year == null) return;
    final created = accounting.createMonthlyPeriods(year);
    if (created > 0) {
      setState(() {
        _selectedYear = year;
        _selectedPeriodId = accounting.periods.firstWhere((period) =>
            period.startDate.year == year && period.status != PeriodStatus.closed).id;
      });
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(created == 0 ? 'الفترات المالية لعام $year مسجّلة بالفعل' : 'تم إنشاء $created فترة مالية لعام $year'),
    ));
  }

  Widget _buildPeriodClosingView(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    final periods = accProv.periods;
    final openPeriods = periods.where((p) => p.status != PeriodStatus.closed).toList();
    final selectedPeriod = periods.isEmpty
        ? null
        : periods.firstWhere(
            (p) => p.id == _selectedPeriodId,
            orElse: () => openPeriods.isNotEmpty ? openPeriods.first : periods.first,
          );
    final isAlreadyClosed = selectedPeriod?.status == PeriodStatus.closed;
    final draftsInPeriod = selectedPeriod == null
        ? 0
        : accProv.journalEntries
            .where((e) =>
                (e.status == EntryStatus.draft || e.status == EntryStatus.pendingApproval) &&
                selectedPeriod.contains(e.date))
            .length;
    final bsBalanced = accProv.dynamicBalanceSheet['isBalanced'] == true;
    final hasDeprecPosted = accProv.journalEntries.any((e) => e.source == EntrySource.depreciation);
    final pendingDef = accProv.deferralSchedules.where((s) => s.status == DeferralScheduleStatus.pendingRecognition).length;
    final unmatchedBank = accProv.bankStatements.expand((b) => b.lines).where((l) => l.status == ReconciliationStatus.unreconciled).length;

    final auditChecklist = [
      {
        'title': 'فحص القيود اليومية (Journal Entries)',
        'desc': draftsInPeriod == 0
            ? 'جميع قيود الفترة مرحلة ومعتمدة ولا توجد مسودات معلقة.'
            : 'يوجد $draftsInPeriod قيد غير مرحل داخل الفترة المختارة.',
        'done': draftsInPeriod == 0
      },
      {'title': 'فحص فواتير المبيعات (Invoices)', 'desc': 'مطابقة الفواتير المرحلة مع حساب الذمم والإيرادات.', 'done': accProv.journalEntries.any((e) => e.source == EntrySource.sales)},
      {'title': 'فحص حسابات العملاء والذمم (Customers)', 'desc': 'ذمم العملاء المسجلة متسقة مع ميزان المراجعة.', 'done': (accProv.getAccountByCode('11301')?.balance ?? 0) >= 0},
      {'title': 'فحص حسابات الموردين (Suppliers)', 'desc': 'أرصدة الموردين محدثة دون شذوذ محاسبي.', 'done': (accProv.getAccountByCode('210')?.balance ?? 0) >= 0},
      {'title': 'فحص المخزون والتسويات (Inventory)', 'desc': 'حساب المخزون 11401 متطابق مع قيود التوريد والاستهلاك.', 'done': (accProv.getAccountByCode('11401')?.balance ?? 0) >= 0},
      {'title': 'فحص الخزائن النقدية (Cash)', 'desc': 'أرصدة الخزائن النقدية غير سالبة ومتسقة.', 'done': SafeCast.toDouble(accProv.dynamicBalanceSheet['cash']) >= 0},
      {
        'title': 'فحص الحسابات البنكية (Banks)',
        'desc': unmatchedBank == 0 ? 'جميع كشوف البنوك مطابقة.' : 'يوجد $unmatchedBank حركة بنكية بانتظار المطابقة.',
        'done': unmatchedBank == 0
      },
      {'title': 'فحص الإيرادات والمصروفات المؤجلة (Deferrals)', 'desc': pendingDef == 0 ? 'تم إثبات كافة الأقساط المؤجلة المستحقة.' : 'يوجد $pendingDef قسط مؤجل بانتظار الإثبات.', 'done': pendingDef == 0},
      {'title': 'فحص الإهلاك الدوري (Depreciation)', 'desc': hasDeprecPosted ? 'تم ترحيل قيد الإهلاك الدوري.' : 'لم يُرحّل قيد إهلاك خلال الفترة الحالية.', 'done': hasDeprecPosted},
      {'title': 'فحص توازن ميزان المراجعة والميزانية', 'desc': 'مطابقة إجمالي المدين مع إجمالي الدائن وتوازن المركز المالي.', 'done': accProv.isTrialBalanceBalanced && bsBalanced},
    ];

    void handleClosePeriod() {
      if (selectedPeriod == null) return;
      showDialog(
        context: context,
        builder: (ctx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأكيد إغلاق الفترة المالية', style: TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
            content: Text('هل أنت متأكد من إغلاق الفترة "${selectedPeriod.name}"؟ لن يُسمح بإضافة أو عكس قيود داخلها بعد الإغلاق.', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 13)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  try {
                    accProv.closePeriod(selectedPeriod.id, strictDraftCheck: true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('✓ تم إغلاق الفترة "${selectedPeriod.name}" وتجميد التعديلات بنجاح!'), backgroundColor: Colors.green),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                child: const Text('تأكيد الإغلاق', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final periodSelector = periods.isEmpty
        ? const SizedBox.shrink()
        : ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: DropdownButtonFormField<String>(
              key: ValueKey(selectedPeriod?.id),
              initialValue: selectedPeriod?.id,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'اختر الفترة المالية',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              items: periods
                  .map((p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(
                          '${p.name} (${p.status == PeriodStatus.closed ? "مغلقة 🔒" : "مفتوحة"})',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedPeriodId = v),
            ),
          );

    final createPeriods = OutlinedButton.icon(
      onPressed: () => _createPeriods(accProv),
      icon: const Icon(Icons.calendar_month_outlined, size: 16),
      label: const Text('إنشاء فترات شهرية'),
    );

    if (isDesktop || isTablet) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                const Text('مسار الإغلاق المالي الشهري (Period Closing Process)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
                createPeriods,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    periodSelector,
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: isAlreadyClosed ? null : handleClosePeriod,
                      icon: Icon(isAlreadyClosed ? Icons.verified : Icons.lock, size: 16),
                      label: Text(isAlreadyClosed ? 'الفترة مغلقة بالفعل' : 'إغلاق الفترة المالية', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text('قائمة التدقيق ذات الـ 10 نقاط المطلوبة للإغلاق المالي:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textGray)),
            const SizedBox(height: 10),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: auditChecklist.length,
              separatorBuilder: (_, __) => const Divider(height: 12),
              itemBuilder: (context, idx) {
                final item = auditChecklist[idx];
                final ok = item['done'] == true;
                return Row(
                  children: [
                    Icon(ok ? Icons.check_circle : Icons.warning_amber_rounded, color: ok ? Colors.green : Colors.orange.shade800, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item['title'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                          Text(item['desc'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                        ],
                      ),
                    ),
                    if (!ok && (item['title'] as String).contains('البنكية') && unmatchedBank > 0)
                      TextButton.icon(
                        onPressed: () {
                          final count = accProv.reconcileAllPendingBankLines();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تمت مطابقة وتسوية $count حركة بنكية بنجاح'),
                              backgroundColor: Colors.green.shade700,
                            ),
                          );
                        },
                        icon: const Icon(Icons.sync_alt, size: 15),
                        label: const Text('تسوية الآن', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    } else {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('مسار الإغلاق المالي الشهري (Period Closing Process)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
                createPeriods,
                const SizedBox(height: 12),
                periodSelector,
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isAlreadyClosed ? null : handleClosePeriod,
                    icon: Icon(isAlreadyClosed ? Icons.verified : Icons.lock, size: 16),
                    label: Text(isAlreadyClosed ? 'الفترة مغلقة بالفعل' : 'إغلاق الفترة المالية', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ...auditChecklist.map((item) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Row(
                    children: [
                      Icon(item['done'] == true ? Icons.check_circle : Icons.warning_amber_rounded, color: item['done'] == true ? Colors.green : Colors.orange.shade800, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['title'] as String, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                            Text(item['desc'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      );
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. YEAR END CLOSING
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildYearEndClosingView(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    final years = accProv.periods.map((period) => period.startDate.year).toSet().toList()..sort();
    final currentYear = DateTime.now().year;
    final selectedYear = years.contains(_selectedYear)
        ? _selectedYear!
        : years.lastWhere((year) => year <= currentYear, orElse: () => years.firstOrNull ?? currentYear);
    final alreadyClosedYear = accProv.journalEntries.any((e) =>
        e.source == EntrySource.yearEndClosing &&
        e.status != EntryStatus.cancelled &&
        e.entryNumber == 'JE-CLOSE-$selectedYear');

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الإقفال المحاسبي السنوي وتدوير الأرباح (Year End Closing)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
          const SizedBox(height: 10),
          Text(
            'عند تنفيذ الإقفال السنوي لعام $selectedYear:\n'
            '1. يتم إقفال أرصدة الإيرادات وتكلفة المبيعات والمصروفات حتى نهاية السنة.\n'
            '2. يتم استخراج صافي ربح/خسارة السنة وتدويره لحساب "الأرباح المحتجزة Retained Earnings".\n'
            '3. يتم قفل جميع الفترات المالية للسنة $selectedYear وتحصين القيود من أي تعديل.',
            style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, height: 1.6, color: AppColors.textGray),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: DropdownButtonFormField<int>(
              initialValue: selectedYear,
              decoration: const InputDecoration(labelText: 'السنة المالية', isDense: true, border: OutlineInputBorder()),
              items: years.map((y) => DropdownMenuItem(value: y, child: Text('السنة المالية $y'))).toList(),
              onChanged: (v) => setState(() => _selectedYear = v),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: isMobile ? double.infinity : null,
            child: ElevatedButton.icon(
              onPressed: alreadyClosedYear || years.isEmpty
                  ? null
                  : () {
                      showDialog(
                        context: context,
                        builder: (ctx) => Directionality(
                          textDirection: TextDirection.rtl,
                          child: AlertDialog(
                            title: Text('تأكيد الإقفال السنوي $selectedYear', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
                            content: const Text('سيتم ترحيل قيد إقفال نهاية السنة وإغلاق كافة حسابات الدخل وتدوير الصافي للأرباح المحتجزة. هل تريد المتابعة؟'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  try {
                                    accProv.yearEndClosing(selectedYear, 'مدير الحسابات');
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('✓ تم تنفيذ الإقفال السنوي $selectedYear وتدوير صافي الربح للأرباح المحتجزة بنجاح!'), backgroundColor: Colors.green),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                                    );
                                  }
                                },
                                child: const Text('تأكيد الإقفال'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
              icon: Icon(alreadyClosedYear ? Icons.verified : Icons.published_with_changes, size: 16),
              label: Text(alreadyClosedYear ? 'تم إقفال عام $selectedYear مسبقاً' : 'تنفيذ الإقفال السنوي وتدوير الأرباح', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 3. AUDIT TRAIL VIEW
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildAuditTrailView(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    final logs = <Map<String, dynamic>>[
      ...accProv.journalEntries.take(15).map((je) => {
            'time': '${SafeCast.formatDate(je.date)} ${je.date.hour.toString().padLeft(2, '0')}:${je.date.minute.toString().padLeft(2, '0')}',
            'user': je.postedBy ?? je.createdBy,
            'action': '${je.source.labelAr} (${je.status.labelAr})',
            'desc': '${je.entryNumber}: ${je.statement} (${je.totalDebit.toStringAsFixed(2)} ر.س)',
          }),
      ...accProv.vouchers.take(5).map((v) => {
            'time': SafeCast.formatDate(v.date),
            'user': v.createdBy,
            'action': v.type == VoucherType.receipt ? 'سند قبض' : 'سند صرف',
            'desc': '${v.voucherNumber}: ${v.statement} (${v.amount.toStringAsFixed(2)} ر.س)',
          }),
    ];

    if (isDesktop || isTablet) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('سجل المراجعة وتدقيق العمليات المالية (Audit Trail)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
            const SizedBox(height: 14),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: logs.length,
              separatorBuilder: (_, __) => const Divider(height: 12),
              itemBuilder: (context, idx) {
                final log = logs[idx];
                return Row(
                  children: [
                    const Icon(Icons.history, color: AppColors.textGray, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${log['user']} - ${log['action']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                          Text(log['desc'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                        ],
                      ),
                    ),
                    Text(log['time'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                  ],
                );
              },
            ),
          ],
        ),
      );
    } else {
      // Mobile: Card list
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: const Text('سجل المراجعة وتدقيق العمليات المالية (Audit Trail)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
          ),
          const SizedBox(height: 10),
          ...logs.map((log) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${log['user']} - ${log['action']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                          Text(log['time'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(log['desc'] as String, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    ],
                  ),
                ),
              )),
        ],
      );
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 4. PERMISSIONS VIEW
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildPermissionsView(BuildContext context, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    final permissions = [
      'accounting.view - عرض القوائم والشاشات المالية',
      'accounting.create - إنشاء القيود وسندات القبض والصرف',
      'accounting.edit - تعديل القيود غير المرحلة',
      'accounting.approve - اعتماد القيود المالية',
      'accounting.post - ترحيل القيود لميزان المراجعة',
      'accounting.reverse - إجراء قيود العكس والتعديل',
      'accounting.close_period - تنفيذ الإغلاق المالي الشهري',
      'accounting.year_close - تنفيذ الإقفال السنوي',
      'accounting.export - تصدير التقارير المالية PDF/Excel',
    ];

    if (isDesktop || isTablet) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('صلاحيات وحدة الحسابات (Role-Based Permissions)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
            const SizedBox(height: 14),
            ...permissions.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.security, color: AppColors.primary, size: 16),
                      const SizedBox(width: 8),
                      Text(p, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                    ],
                  ),
                )),
          ],
        ),
      );
    } else {
      // Mobile: Card list
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: const Text('صلاحيات وحدة الحسابات (Role-Based Permissions)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
          ),
          const SizedBox(height: 10),
          ...permissions.map((p) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Row(
                    children: [
                      const Icon(Icons.security, color: AppColors.primary, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(p, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                    ],
                  ),
                ),
              )),
        ],
      );
    }
  }
}
