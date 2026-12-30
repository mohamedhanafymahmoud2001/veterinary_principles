import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../compnanet/app_colors.dart';
import '../../core/clinic_identity.dart';
import '../../models/accounting_models.dart';
import '../../prov/accounting_provider.dart';
import '../../prov/auth_provider.dart';
import '../../prov/financial_provider.dart';
import '../../prov/lab_provider.dart';
import '../../prov/veterinary_provider.dart';

class MainDashboardScreen extends StatefulWidget {
  final void Function(String route)? onNavigate;

  const MainDashboardScreen({
    super.key,
    this.onNavigate,
  });

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  String _selectedBranch = 'كافة الفروع';
  String _selectedTimePeriod = 'هذه السنة (2026)';

  final List<String> _branches = ['كافة الفروع', 'فرع الرياض الرئيسي', 'فرع جدة', 'فرع الدمام'];
  final List<String> _periods = ['اليوم', 'هذا الأسبوع', 'هذا الشهر', 'هذه السنة (2026)'];

  bool _matchesBranch(String? rawBranch) {
    if (_selectedBranch == 'كافة الفروع') return true;
    final b = (rawBranch ?? '').trim();
    if (b.isEmpty) return _selectedBranch.contains('الرياض');
    if (_selectedBranch.contains('الرياض')) {
      return b.contains('الرياض') || b.contains('الرئيسي') || b.contains('حفر الباطن');
    }
    if (_selectedBranch.contains('جدة')) return b.contains('جدة');
    if (_selectedBranch.contains('الدمام')) return b.contains('الدمام') || b.contains('الشرقية');
    return b == _selectedBranch;
  }

  bool _matchesPeriod(DateTime? d) {
    if (d == null) return _selectedTimePeriod == 'هذه السنة (2026)';
    final now = DateTime.now();
    switch (_selectedTimePeriod) {
      case 'اليوم':
        return d.year == now.year && d.month == now.month && d.day == now.day;
      case 'هذا الأسبوع':
        return now.difference(d).inDays.abs() <= 7;
      case 'هذا الشهر':
        return d.year == now.year && d.month == now.month;
      default:
        return true;
    }
  }

  List<Map<String, dynamic>> _buildMonthlySeries(AccountingProvider accProv) {
    const monthNames = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    final now = DateTime.now();
    final List<DateTime> slots = List.generate(
      6,
      (i) => DateTime(now.year, now.month - (5 - i), 1),
    );
    final entries = accProv.journalEntries
        .where((e) => e.status == EntryStatus.posted && _matchesBranch(e.branch))
        .toList();

    return slots.map((slot) {
      double rev = 0.0;
      double exp = 0.0;
      for (final e in entries) {
        if (e.date.year == slot.year && e.date.month == slot.month) {
          for (final l in e.lines) {
            if (l.accountCode.startsWith('4')) {
              rev += (l.credit - l.debit);
            } else if (l.accountCode.startsWith('5') || l.accountCode.startsWith('6')) {
              exp += (l.debit - l.credit);
            }
          }
        }
      }
      return {
        'month': monthNames[(slot.month - 1).clamp(0, 11)],
        'revenue': rev > 0 ? rev : 0.0,
        'expense': exp > 0 ? exp : 0.0,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _buildDeptBreakdown(
    Map<String, dynamic> pnl,
    List<Map<String, dynamic>> filteredInvoices,
  ) {
    double pharm = 0.0;
    double lab = 0.0;
    double clinic = 0.0;
    double surgery = 0.0;
    double subOrOther = 0.0;

    if (_selectedBranch == 'كافة الفروع' && _selectedTimePeriod == 'هذه السنة (2026)') {
      pharm = SafeCast.toDouble(pnl['pharmRev']);
      lab = SafeCast.toDouble(pnl['labRev']);
      clinic = SafeCast.toDouble(pnl['clinicRev']);
      surgery = SafeCast.toDouble(pnl['surgeryRev']);
      subOrOther = SafeCast.toDouble(pnl['otherRev']);
    } else {
      for (final inv in filteredInvoices) {
        final st = (inv['serviceType'] ?? '').toString();
        final amt = SafeCast.toDouble(inv['grandTotal']);
        if (st.contains('صيدلية') || st.contains('دواء')) {
          pharm += amt;
        } else if (st.contains('مختبر')) {
          lab += amt;
        } else if (st.contains('جراح') || st.contains('ولادة') || st.contains('عملي')) {
          surgery += amt;
        } else if (st.contains('اشتراك') || st.contains('باقة')) {
          subOrOther += amt;
        } else {
          clinic += amt;
        }
      }
    }

    final total = pharm + lab + clinic + surgery + subOrOther;
    double shareOf(double v) => total <= 0 ? 0.0 : (v / total).clamp(0.0, 1.0);

    return [
      {'dept': 'الصيدلية والأدوية', 'share': shareOf(pharm), 'amount': '${pharm.toStringAsFixed(0)} ر.س', 'color': const Color(0xFF1E88E5)},
      {'dept': 'المختبر البيطري LIS', 'share': shareOf(lab), 'amount': '${lab.toStringAsFixed(0)} ر.س', 'color': const Color(0xFF43A047)},
      {'dept': 'الكشوفات والزيارات', 'share': shareOf(clinic), 'amount': '${clinic.toStringAsFixed(0)} ر.س', 'color': const Color(0xFFFB8C00)},
      {'dept': 'الجراحات والعمليات', 'share': shareOf(surgery), 'amount': '${surgery.toStringAsFixed(0)} ر.س', 'color': const Color(0xFFE53935)},
      {'dept': 'اشتراكات واستشارات', 'share': shareOf(subOrOther), 'amount': '${subOrOther.toStringAsFixed(0)} ر.س', 'color': const Color(0xFF8E24AA)},
    ];
  }

  List<Map<String, dynamic>> _buildLiveVisits(VeterinaryProvider vetProv) {
    final visits = vetProv.reservationsVisitsList.where((v) {
      final d = DateTime.tryParse(v['date']?.toString() ?? '');
      return _matchesBranch(v['branch']?.toString() ?? v['region']?.toString()) &&
          (_selectedTimePeriod == 'هذه السنة (2026)' || _matchesPeriod(d));
    }).take(6);

    return visits.map((v) {
      final statusStr = (v['status'] ?? 'معلق').toString();
      Color sColor = Colors.orange;
      if (statusStr.contains('حضر') || statusStr.contains('تم') || statusStr.contains('مكتمل')) {
        sColor = Colors.green;
      } else if (statusStr.contains('مختبر')) {
        sColor = Colors.purple;
      } else if (statusStr.contains('ملغي')) {
        sColor = Colors.red;
      }
      return {
        'visitId': 'VST-${v['id'] ?? ''}',
        'clientName': (v['customerName'] ?? 'عميل').toString(),
        'animalName': '${v['animalName'] ?? v['animal'] ?? '-'} (${v['species'] ?? ''})',
        'doctor': (v['doctorName'] ?? v['doctor'] ?? 'الفريق الطبي').toString(),
        'clinic': (v['service'] ?? 'العيادة البيطرية').toString(),
        'time': (v['date'] ?? '').toString(),
        'status': statusStr,
        'statusColor': sColor,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final labProv = context.watch<LabProvider>();
    final vetProv = context.watch<VeterinaryProvider>();
    final accProv = context.watch<AccountingProvider>();
    final finProv = context.watch<FinancialProvider>();
    final labKpis = labProv.kpis;
    final pnl = accProv.dynamicIncomeStatement;

    final filteredInvoices = vetProv.invoicesList.where((inv) {
      if (inv['paymentStatus'] == 'ملغاة') return false;
      final d = DateTime.tryParse(inv['date']?.toString() ?? '');
      return _matchesBranch(inv['region']?.toString() ?? inv['branch']?.toString()) &&
          _matchesPeriod(d);
    }).toList();

    final bool fullScope =
        _selectedBranch == 'كافة الفروع' && _selectedTimePeriod == 'هذه السنة (2026)';
    double filteredGlRev = 0.0;
    double filteredGlExp = 0.0;
    if (!fullScope) {
      for (final e in accProv.journalEntries) {
        if (e.status != EntryStatus.posted) continue;
        if (!_matchesBranch(e.branch) || !_matchesPeriod(e.date)) continue;
        for (final l in e.lines) {
          if (l.accountCode.startsWith('4')) {
            filteredGlRev += (l.credit - l.debit);
          } else if (l.accountCode.startsWith('5') || l.accountCode.startsWith('6')) {
            filteredGlExp += (l.debit - l.credit);
          }
        }
      }
    }
    final double invoiceRev = filteredInvoices.fold(0.0, (s, i) => s + SafeCast.toDouble(i['grandTotal']));
    final double totalRev = fullScope
        ? SafeCast.toDouble(pnl['totalRevenues'])
        : (filteredGlRev > 0 ? SafeCast.roundMoney(filteredGlRev) : SafeCast.roundMoney(invoiceRev));
    final double totalProfit = fullScope
        ? SafeCast.toDouble(pnl['netProfit'])
        : SafeCast.roundMoney(totalRev - filteredGlExp);
    final double marginPct = totalRev <= 0 ? 0.0 : (totalProfit / totalRev) * 100.0;

    final authProv = context.watch<AuthProvider>();
    final dynamicBranches = <String>{
      'كافة الفروع',
      ...labProv.branches.where((b) => b.isActive).map((b) => b.nameAr),
      ..._branches,
    }.toList();
    if (!dynamicBranches.contains(_selectedBranch)) {
      _selectedBranch = 'كافة الفروع';
    }

    final filteredVisits = vetProv.reservationsVisitsList.where((v) {
      final d = DateTime.tryParse(v['date']?.toString() ?? '');
      return _matchesBranch(v['branch']?.toString() ?? v['region']?.toString()) &&
          _matchesPeriod(d);
    }).toList();
    final int attendedVisits =
        filteredVisits.where((v) => v['status'] == 'تم الحضور' || v['status'] == 'مكتمل').length;

    final monthlyChartData = _buildMonthlySeries(accProv);
    final double highestBar = monthlyChartData.fold(
      0.0,
      (m, e) => [m, SafeCast.toDouble(e['revenue']), SafeCast.toDouble(e['expense'])].reduce((a, b) => a > b ? a : b),
    );
    final double maxRev = highestBar <= 0 ? 10000.0 : highestBar * 1.15;
    final deptBreakdown = _buildDeptBreakdown(pnl, filteredInvoices);
    final liveVisits = _buildLiveVisits(vetProv);
    final int attendanceRate = finProv.attendanceRatePercent;
    final int onLeaveCount = finProv.onLeaveEmployeesCount;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: Column(
          children: [
            // Top Executive Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.white,
              child: LayoutBuilder(builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 700;
                final headerContent = Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.dashboard_outlined, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMobile ? 'لوحة مؤشرات الأداء' : 'لوحة مؤشرات الأداء والقيادة التنفيذية (Executive ERP Dashboard)',
                            style: TextStyle(fontFamily: 'TajawalB', fontSize: isMobile ? 13 : 15, color: AppColors.textDark),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (!isMobile)
                            Text(
                              'أهلاً بك، ${authProv.currentUserName} 👋 - ملخص وتحليلات العمليات الحية لكافة الفروع',
                              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                );

                final filtersRow = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Branch Filter
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F8),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedBranch,
                          isDense: true,
                          items: dynamicBranches
                              .map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AppColors.primary))))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedBranch = val!),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Time Filter
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F6F8),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedTimePeriod,
                          isDense: true,
                          items: _periods
                              .map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedTimePeriod = val!),
                        ),
                      ),
                    ),
                  ],
                );

                if (isMobile) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      headerContent,
                      const SizedBox(height: 10),
                      filtersRow,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: headerContent),
                    const SizedBox(width: 8),
                    filtersRow,
                  ],
                );
              }),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Executive Banner
                    LayoutBuilder(builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 600;
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7A0C0C), Color(0xFF3B0000)],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                        ),
                        child: isMobile
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'منظومة المستشفى والعيادات البيطرية المتكاملة 🏥',
                                    style: TextStyle(fontFamily: 'TajawalB', fontSize: 15, color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'متابعة حية للزيارات، التحاليل المعملية LIS، إيرادات الصيدلية، الديون، ومسير الرواتب لجميع الفروع.',
                                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.white70),
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: AppColors.primary,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      ),
                                      onPressed: () {
                                        if (widget.onNavigate != null) {
                                          widget.onNavigate!('daily_reservations');
                                        }
                                      },
                                      icon: const Icon(Icons.add_task, size: 16),
                                      label: const Text('تسجيل حجز جديد', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text(
                                          'منظومة المستشفى والعيادات البيطرية المتكاملة 🏥',
                                          style: TextStyle(fontFamily: 'TajawalB', fontSize: 18, color: Colors.white),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'متابعة حية للزيارات، التحاليل المعملية LIS، إيرادات الصيدلية، الديون، ومسير الرواتب لجميع الفروع.',
                                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: Colors.white70),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                    onPressed: () {
                                      if (widget.onNavigate != null) {
                                        widget.onNavigate!('daily_reservations');
                                      }
                                    },
                                    icon: const Icon(Icons.add_task, size: 18),
                                    label: const Text('تسجيل حجز جديد', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                                  ),
                                ],
                              ),
                      );
                    }),

                    const SizedBox(height: 20),

                    // Executive KPI Stat Cards (5 Cards Grid)
                    LayoutBuilder(builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 900;
                      final cards = [
                        _buildKpiCard(
                          'إجمالي الإيرادات',
                          '${totalRev.toStringAsFixed(0)} ر.س',
                          Icons.monetization_on_outlined,
                          const Color(0xFF0F6224),
                          '$_selectedBranch • $_selectedTimePeriod',
                        ),
                        _buildKpiCard(
                          'الزيارات البيطرية',
                          '${filteredVisits.length} زيارة',
                          Icons.calendar_month_outlined,
                          const Color(0xFF1E88E5),
                          '$attendedVisits مكتملة / تم حضورها',
                        ),
                        _buildKpiCard(
                          'تحاليل المختبر LIS',
                          '${labKpis.totalOrders} طلب (${labKpis.totalTestsPerformed} مؤشر)',
                          Icons.biotech_outlined,
                          const Color(0xFF8E24AA),
                          '${labKpis.completedOrders} بانتظار الاعتماد • ${labKpis.pendingOrders} بالأجهزة',
                        ),
                        _buildKpiCard(
                          'صافي الأرباح',
                          '${totalProfit.toStringAsFixed(0)} ر.س',
                          Icons.account_balance_outlined,
                          const Color(0xFFFB8C00),
                          'هامش ربح ${marginPct.toStringAsFixed(1)}%',
                        ),
                        _buildKpiCard(
                          'انضباط الحضور',
                          '$attendanceRate% انتظام',
                          Icons.badge_outlined,
                          Colors.teal.shade800,
                          '$onLeaveCount في إجازة معتمدة',
                        ),
                      ];
                      if (isWide) {
                        return Row(
                          children: [
                            for (int i = 0; i < cards.length; i++) ...[
                              Expanded(child: cards[i]),
                              if (i < cards.length - 1) const SizedBox(width: 10),
                            ],
                          ],
                        );
                      }
                      return Column(
                        children: [
                          for (int i = 0; i < cards.length; i++) ...[
                            cards[i],
                            if (i < cards.length - 1) const SizedBox(height: 10),
                          ],
                        ],
                      );
                    }),

                    const SizedBox(height: 24),

                    // Visual Analytical Charts Row
                    LayoutBuilder(builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 900;
                      return isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Revenue vs Expenses Chart Card
                                Expanded(flex: 3, child: _buildRevenueChartCard(monthlyChartData, maxRev)),
                                const SizedBox(width: 16),
                                // Department Breakdown Donut/Bar Card
                                Expanded(flex: 2, child: _buildDeptBreakdownCard(deptBreakdown)),
                              ],
                            )
                          : Column(
                              children: [
                                _buildRevenueChartCard(monthlyChartData, maxRev),
                                const SizedBox(height: 16),
                                _buildDeptBreakdownCard(deptBreakdown),
                              ],
                            );
                    }),

                    const SizedBox(height: 24),

                    // Live Operations Log & System Alerts Center Row
                    LayoutBuilder(builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 900;
                      return isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Live Active Visits Log
                                Expanded(flex: 3, child: _buildLiveVisitsLogCard(liveVisits)),
                                const SizedBox(width: 16),
                                // System Alerts Center
                                Expanded(flex: 2, child: _buildAlertsCenterCard(vetProv, labProv, finProv)),
                              ],
                            )
                          : Column(
                              children: [
                                _buildLiveVisitsLogCard(liveVisits),
                                const SizedBox(height: 16),
                                _buildAlertsCenterCard(vetProv, labProv, finProv),
                              ],
                            );
                    }),

                    const SizedBox(height: 24),

                    // Quick Navigation Shortcuts Grid
                    _buildQuickNavigationGrid(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(14),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              const Icon(Icons.trending_up, color: Colors.green, size: 16),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontFamily: 'TajawalB', fontSize: 16, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: color)),
        ],
      ),
    );
  }

  Widget _buildRevenueChartCard(List<Map<String, dynamic>> monthlyChartData, double maxRev) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.bar_chart, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('تحليل حركة الإيرادات والمصروفات التشغيلية (أخر 6 أشهر)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 13), overflow: TextOverflow.ellipsis, maxLines: 2),
                    const Text('مقارنة النمو المالي والإجمالي لجميع الفروع بالريال السعودي', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildChartLegendItem('الإيرادات', const Color(0xFF0F6224)),
                        const SizedBox(width: 10),
                        _buildChartLegendItem('المصروفات', Colors.red.shade700),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Custom Visual Bar Chart Rendering
          SizedBox(
            height: 200,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: monthlyChartData.map((data) {
                final double revVal = SafeCast.toDouble(data['revenue']);
                final double expVal = SafeCast.toDouble(data['expense']);
                final double revHeight = revVal <= 0 ? 4.0 : ((revVal / maxRev) * 160).clamp(4.0, 160.0);
                final double expHeight = expVal <= 0 ? 4.0 : ((expVal / maxRev) * 160).clamp(4.0, 160.0);
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Revenue Bar
                        Container(
                          width: 18,
                          height: revHeight,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F6224),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Expense Bar
                        Container(
                          width: 18,
                          height: expHeight,
                          decoration: BoxDecoration(
                            color: Colors.red.shade700,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(data['month'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: AppColors.textDark)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
      ],
    );
  }

  Widget _buildDeptBreakdownCard(List<Map<String, dynamic>> deptBreakdown) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.pie_chart_outline, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'توزيع إيرادات الأقسام والخدمات',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Column(
            children: deptBreakdown.map((dept) {
              final Color dColor = dept['color'] as Color;
              final double share = dept['share'] as double;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            dept['dept'].toString(),
                            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${dept['amount']} (${(share * 100).toStringAsFixed(0)}%)', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: dColor)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: share,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFF4F6F8),
                        valueColor: AlwaysStoppedAnimation<Color>(dColor),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveVisitsLogCard(List<Map<String, dynamic>> liveVisits) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.medical_services_outlined, color: Colors.green.shade800, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('مراقب الزيارات والعمليات الحية اليوم بالعيادات والمختبر', style: TextStyle(fontFamily: 'TajawalB', fontSize: 14)),
                    Text('عرض فوري لحالة الحجوزات والكشوفات بالوقت الفعلي', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (liveVisits.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text('لا توجد زيارات مسجلة لهذا الفرع/الفترة', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF4F6F8)),
                columns: const [
                  DataColumn(label: Text('رقم الزيارة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                  DataColumn(label: Text('العميل والحيوان', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                  DataColumn(label: Text('الطبيب والعيادة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                  DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                  DataColumn(label: Text('الحالة الحية', style: TextStyle(fontFamily: 'TajawalB', fontSize: 12))),
                ],
                rows: liveVisits.map((v) {
                  final Color sColor = v['statusColor'] as Color;
                  return DataRow(cells: [
                    DataCell(Text(v['visitId'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12, color: AppColors.primary))),
                    DataCell(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v['clientName'].toString(), style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                          Text(v['animalName'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                        ],
                      ),
                    ),
                    DataCell(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v['doctor'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5)),
                          Text(v['clinic'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                        ],
                      ),
                    ),
                    DataCell(Text(v['time'].toString(), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: sColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: sColor),
                        ),
                        child: Text(v['status'].toString(), style: TextStyle(fontFamily: 'TajawalB', fontSize: 11, color: sColor)),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAlertsCenterCard(
    VeterinaryProvider vetProv,
    LabProvider labProv,
    FinancialProvider finProv,
  ) {
    final pendingLabCount = labProv.pendingApprovalOrders.length;
    final overdueDebts = vetProv.openDebtRecords
        .where((d) => SafeCast.toInt(d['agingDays']) > 30)
        .toList();
    final double overdueTotal = overdueDebts.fold(
      0.0,
      (s, d) => s + SafeCast.toDouble(d['remainingAmount']),
    );
    final int pendingLeaves = finProv.pendingLeaveRequestsCount;
    final int pendingRequisitions = vetProv.purchaseRequisitionsList
        .where((r) => (r['status'] ?? '').toString().contains('انتظار') || r['status'] == 'معلق')
        .length;
    final int lowStockPharm = vetProv.lowStockPharmacyItems.length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.notifications_active_outlined, color: Colors.red.shade800, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'مركز التنبيهات والمهام الحرجة',
                  style: TextStyle(fontFamily: 'TajawalB', fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildAlertTile(
            title: 'عينات بانتظار اعتماد الطبيب البيطري',
            subtitle: pendingLabCount > 0
                ? '$pendingLabCount عينة جاهزة للاعتماد الطبي في محطة LIS'
                : 'لا توجد عينات معلقة للاعتماد حالياً',
            icon: Icons.biotech_outlined,
            color: AppColors.primary,
            onTap: () {
              if (widget.onNavigate != null) widget.onNavigate!('lab_verification');
            },
          ),
          _buildAlertTile(
            title: 'ديون متأخرة تستوجب التحصيل',
            subtitle: overdueDebts.isNotEmpty
                ? '${overdueTotal.toStringAsFixed(0)} ر.س على ${overdueDebts.length} فواتير تجاوزت 30 يوم'
                : 'لا توجد ديون متأخرة فوق 30 يوم حالياً',
            icon: Icons.account_balance_wallet,
            color: Colors.red.shade800,
            onTap: () {
              if (widget.onNavigate != null) widget.onNavigate!('debts');
            },
          ),
          _buildAlertTile(
            title: 'طلبات أجازة بانتظار موافقة HR',
            subtitle: pendingLeaves > 0
                ? '$pendingLeaves طلب إجازة بانتظار البت والاعتماد'
                : 'جميع طلبات الإجازات تمت معالجتها',
            icon: Icons.assignment_turned_in,
            color: Colors.orange.shade900,
            onTap: () {
              if (widget.onNavigate != null) widget.onNavigate!('leave_requests');
            },
          ),
          _buildAlertTile(
            title: 'موافقات شراء بانتظار المدير',
            subtitle: pendingRequisitions > 0
                ? '$pendingRequisitions طلبات شراء بانتظار موافقة المدير'
                : 'لا توجد طلبات شراء معلقة للموافقة',
            icon: Icons.approval,
            color: Colors.purple.shade800,
            onTap: () {
              if (widget.onNavigate != null) widget.onNavigate!('manager_purchase_approval');
            },
          ),
          _buildAlertTile(
            title: 'نواقص أدوية ومستلزمات الصيدلية',
            subtitle: lowStockPharm > 0
                ? '$lowStockPharm أصناف وصلت الحد الأدنى للمخزون'
                : 'مخزون الصيدلية ضمن الحد الآمن حالياً',
            icon: Icons.medication,
            color: Colors.blue.shade800,
            onTap: () {
              if (widget.onNavigate != null) widget.onNavigate!('pharmacy_products');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAlertTile({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
                  Text(subtitle, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.textGray),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickNavigationGrid() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('اختصارات الوصول السريع لأقسام ERP الرئيسية:', style: TextStyle(fontFamily: 'TajawalB', fontSize: 14)),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceAround,
            runSpacing: 12,
            spacing: 8,
            children: [
              _buildQuickShortcutBtn('الحجوزات', Icons.event_note, Colors.blue.shade800, () => widget.onNavigate?.call('daily_reservations')),
              _buildQuickShortcutBtn('تحصيل الفواتير', Icons.receipt_long, Colors.green.shade800, () => widget.onNavigate?.call('invoices')),
              _buildQuickShortcutBtn('العملاء', Icons.people, Colors.purple.shade800, () => widget.onNavigate?.call('clients')),
              _buildQuickShortcutBtn('باقات الإشتراكات', Icons.card_membership, const Color(0xFF7A0C0C), () => widget.onNavigate?.call('subscriptions')),
              _buildQuickShortcutBtn('الحضور والإنصراف', Icons.access_time, Colors.orange.shade900, () => widget.onNavigate?.call('attendance')),
              _buildQuickShortcutBtn('المختبر LIS', Icons.biotech, Colors.teal.shade800, () => widget.onNavigate?.call('lab_hub')),
              _buildQuickShortcutBtn('الصيدلية', Icons.medication, Colors.indigo.shade800, () => widget.onNavigate?.call('pharmacy_products')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickShortcutBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontFamily: 'TajawalB', fontSize: 12)),
        ],
      ),
    );
  }
}
