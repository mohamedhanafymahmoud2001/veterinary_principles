import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/lab_provider.dart';
import '../../../compnanet/app_colors.dart';

class LabKpiDashboardScreen extends StatefulWidget {
  const LabKpiDashboardScreen({super.key});

  @override
  State<LabKpiDashboardScreen> createState() => _LabKpiDashboardScreenState();
}

class _LabKpiDashboardScreenState extends State<LabKpiDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTimeRange? _dateRange;
  String _selectedBranch = 'الكل';
  String _selectedDevice = 'الكل';
  String _selectedCategory = 'الكل';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LabProvider>();
    final allDevices = provider.devices;
    final selectedDevObj = _selectedDevice == 'الكل'
        ? null
        : allDevices.cast<LabDevice?>().firstWhere((d) => d?.id == _selectedDevice, orElse: () => null);
    final devices = selectedDevObj != null ? [selectedDevObj] : allDevices;
    final kpis = _computeFilteredKpis(provider, devices, selectedDevObj);
    final expiredQcCount = provider.qcMaterials
        .where((m) => m.expiryDate.isBefore(DateTime.now()))
        .length;
    final categories = provider.kpis.testsByCategory.keys.toList();

    return Scaffold(
      backgroundColor: AppColors.inputBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('لوحة مؤشرات الأداء - المختبر البيطري', overflow: TextOverflow.ellipsis),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_dateRange != null)
            IconButton(
              icon: const Icon(Icons.event_busy),
              onPressed: () => setState(() => _dateRange = null),
              tooltip: 'مسح نطاق التاريخ',
            ),
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
            tooltip: 'اختيار نطاق التاريخ',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'تصفية المؤشرات',
            onSelected: (value) {
              setState(() {
                if (value == 'reset') {
                  _selectedBranch = 'الكل';
                  _selectedDevice = 'الكل';
                  _selectedCategory = 'الكل';
                  _dateRange = null;
                } else if (value.startsWith('branch:')) {
                  _selectedBranch = value.substring(7);
                } else if (value.startsWith('device:')) {
                  _selectedDevice = value.substring(7);
                } else if (value.startsWith('cat:')) {
                  _selectedCategory = value.substring(4);
                }
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'reset', child: Text('عرض الكل (إعادة تعيين)')),
              const PopupMenuDivider(),
              ...provider.branches.map((b) => PopupMenuItem(
                    value: 'branch:${b.nameAr}',
                    child: Text('فرع: ${b.nameAr}'),
                  )),
              const PopupMenuDivider(),
              ...allDevices.map((d) => PopupMenuItem(
                    value: 'device:${d.id}',
                    child: Text('جهاز: ${d.name}'),
                  )),
              const PopupMenuDivider(),
              ...categories.map((c) => PopupMenuItem(
                    value: 'cat:$c',
                    child: Text('فئة: $c'),
                  )),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'نظرة عامة', icon: Icon(Icons.dashboard, size: 18)),
            Tab(text: 'الأجهزة', icon: Icon(Icons.devices, size: 18)),
            Tab(text: 'الفئات والأنواع', icon: Icon(Icons.category, size: 18)),
            Tab(text: 'الجودة والاتجاهات', icon: Icon(Icons.trending_up, size: 18)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_selectedBranch != 'الكل' || _selectedDevice != 'الكل' || _selectedCategory != 'الكل' || _dateRange != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.white,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (_selectedBranch != 'الكل')
                    InputChip(
                      label: Text('فرع: $_selectedBranch', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                      onDeleted: () => setState(() => _selectedBranch = 'الكل'),
                    ),
                  if (_selectedDevice != 'الكل')
                    InputChip(
                      label: Text('جهاز: ${selectedDevObj?.name ?? _selectedDevice}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                      onDeleted: () => setState(() => _selectedDevice = 'الكل'),
                    ),
                  if (_selectedCategory != 'الكل')
                    InputChip(
                      label: Text('فئة: $_selectedCategory', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                      onDeleted: () => setState(() => _selectedCategory = 'الكل'),
                    ),
                  if (_dateRange != null)
                    InputChip(
                      label: Text(
                        'من ${_dateRange!.start.month}/${_dateRange!.start.day} إلى ${_dateRange!.end.month}/${_dateRange!.end.day}',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11),
                      ),
                      onDeleted: () => setState(() => _dateRange = null),
                    ),
                ],
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(kpis, devices),
                _buildDevicesTab(kpis, devices),
                _buildCategoriesTab(kpis),
                _buildQualityTrendsTab(provider, kpis, devices, expiredQcCount),
              ],
            ),
          ),
        ],
      ),
    );
  }

  LabKPIs _computeFilteredKpis(LabProvider provider, List<LabDevice> filteredDevices, LabDevice? selectedDevObj) {
    final base = provider.kpis;
    final hasFilter = _selectedBranch != 'الكل' ||
        _selectedDevice != 'الكل' ||
        _selectedCategory != 'الكل' ||
        _dateRange != null;
    if (!hasFilter) return base;

    final orders = provider.orders.where((o) {
      if (_selectedDevice != 'الكل') {
        final devNameShort = selectedDevObj?.name.split('(').first.trim().toLowerCase() ?? '';
        final devLower = o.deviceName.toLowerCase();
        if (devLower != (selectedDevObj?.name.toLowerCase() ?? '') &&
            !devLower.contains(_selectedDevice.toLowerCase()) &&
            (devNameShort.isEmpty || !devLower.contains(devNameShort))) {
          return false;
        }
      }
      if (_selectedCategory != 'الكل' && o.testCategory != _selectedCategory) {
        return false;
      }
      if (_selectedBranch != 'الكل') {
        final branchObj = provider.branches.cast<LabBranch?>().firstWhere(
              (b) => b?.nameAr == _selectedBranch,
              orElse: () => null,
            );
        final region = (o.patientInfo?.region ?? '').toLowerCase();
        final branchHint = (branchObj?.address ?? _selectedBranch).toLowerCase();
        if (region.isNotEmpty && !branchHint.contains(region) && !region.contains(_selectedBranch.toLowerCase())) {
          return false;
        }
      }
      if (_dateRange != null) {
        final startOfDay = DateTime(_dateRange!.start.year, _dateRange!.start.month, _dateRange!.start.day);
        final endOfDay = DateTime(_dateRange!.end.year, _dateRange!.end.month, _dateRange!.end.day, 23, 59, 59, 999);
        if (o.orderDate.isBefore(startOfDay) || o.orderDate.isAfter(endOfDay)) {
          return false;
        }
      }
      return true;
    }).toList();

    final pendingOrders = orders.where((o) => o.status == SampleStatus.pendingDevice).length;
    final completedOrders = orders.where((o) => o.status == SampleStatus.pendingApproval).length;
    final verifiedOrders = orders.where((o) => o.status == SampleStatus.approved).length;
    final rejectedSamples = orders.where((o) => o.status == SampleStatus.rejected).length;

    final verifiedWithTimes = orders.where((o) => o.status == SampleStatus.approved && o.approvedAt != null);
    double avgTurnaround = 0.0;
    if (verifiedWithTimes.isNotEmpty) {
      final totalH = verifiedWithTimes.fold<double>(0, (s, o) {
        final mins = o.approvedAt!.difference(o.orderDate).inMinutes;
        return s + (mins < 0 ? 0 : mins) / 60.0;
      });
      avgTurnaround = totalH / verifiedWithTimes.length;
    }

    double revenue = 0;
    int totalTests = 0;
    final testsByCategory = <String, int>{};
    final testsBySpecies = <String, int>{};
    final ordersByDevice = <String, int>{};
    for (final o in orders) {
      if (o.status != SampleStatus.rejected) {
        revenue += o.testPrice;
      }
      totalTests += o.results.length;
      testsByCategory[o.testCategory] = (testsByCategory[o.testCategory] ?? 0) + o.results.length;
      final sp = o.patientInfo?.species ?? o.speciesOrType.split(' - ').first;
      testsBySpecies[sp] = (testsBySpecies[sp] ?? 0) + 1;
      ordersByDevice[o.deviceName] = (ordersByDevice[o.deviceName] ?? 0) + 1;
    }

    final filteredDevIds = filteredDevices.map((d) => d.id).toSet();
    final qcViolations = provider.allQCResults
        .where((q) => filteredDevIds.contains(q.deviceId) && q.hasViolation)
        .length;

    final online = filteredDevices.where((d) => d.status == DeviceStatus.connected).length;
    final util = filteredDevices.isNotEmpty ? (online / filteredDevices.length) * 100.0 : 0.0;

    return LabKPIs(
      totalOrders: orders.length,
      pendingOrders: pendingOrders,
      completedOrders: completedOrders,
      verifiedOrders: verifiedOrders,
      avgTurnaroundHours: avgTurnaround,
      revenue: revenue,
      totalTestsPerformed: totalTests,
      testsByCategory: testsByCategory,
      testsBySpecies: testsBySpecies,
      ordersByDevice: ordersByDevice,
      qcViolations: qcViolations,
      rejectedSamples: rejectedSamples,
      deviceUtilization: util,
    );
  }

  Widget _buildOverviewTab(LabKPIs kpis, List<LabDevice> devices) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 900;
          final isTablet = constraints.maxWidth > 600;
          final crossAxisCount = isDesktop ? 4 : (isTablet ? 3 : 2);
          final totalOrdersSafe = kpis.totalOrders > 0 ? kpis.totalOrders : 1;
          final kpiItems = [
            _buildKpiCard(
              'إجمالي الطلبات',
              kpis.totalOrders.toString(),
              Icons.assignment,
              AppColors.primary,
              trend: '${kpis.rejectedSamples} مرفوض',
              trendUp: kpis.rejectedSamples == 0,
            ),
            _buildKpiCard(
              'قيد الانتظار',
              kpis.pendingOrders.toString(),
              Icons.hourglass_empty,
              Colors.orange,
              trend: '${(kpis.pendingOrders / totalOrdersSafe * 100).toStringAsFixed(0)}%',
              trendUp: kpis.pendingOrders <= kpis.verifiedOrders,
            ),
            _buildKpiCard(
              'بانتظار الاعتماد',
              kpis.completedOrders.toString(),
              Icons.check_circle,
              Colors.blue,
              trend: '${(kpis.completedOrders / totalOrdersSafe * 100).toStringAsFixed(0)}%',
              trendUp: true,
            ),
            _buildKpiCard(
              'معتمدة',
              kpis.verifiedOrders.toString(),
              Icons.verified,
              Colors.green,
              trend: '${(kpis.verifiedOrders / totalOrdersSafe * 100).toStringAsFixed(0)}%',
              trendUp: true,
            ),
            _buildKpiCard(
              'متوسط وقت الإنجاز',
              '${kpis.avgTurnaroundHours.toStringAsFixed(1)} س',
              Icons.timer,
              Colors.purple,
              trend: kpis.avgTurnaroundHours <= 4 ? 'سريع' : 'قياسي',
              trendUp: kpis.avgTurnaroundHours <= 4,
            ),
            _buildKpiCard(
              'الإيرادات',
              '${kpis.revenue.toStringAsFixed(0)} ر.س',
              Icons.attach_money,
              Colors.teal,
              trend: '${kpis.verifiedOrders} معتمدة',
              trendUp: true,
            ),
            _buildKpiCard(
              'إجمالي الاختبارات',
              kpis.totalTestsPerformed.toString(),
              Icons.biotech,
              Colors.indigo,
              trend: '${kpis.testsByCategory.length} فئات',
              trendUp: true,
            ),
            _buildKpiCard(
              'جاهزية الأجهزة',
              '${kpis.deviceUtilization.toStringAsFixed(1)}%',
              Icons.memory,
              kpis.deviceUtilization >= 80 ? Colors.green : (kpis.deviceUtilization >= 50 ? Colors.orange : Colors.red),
              trend: kpis.deviceUtilization >= 80 ? 'ممتاز' : 'منخفض',
              trendUp: kpis.deviceUtilization >= 80,
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with summary
              _buildHeaderCard(kpis),
              const SizedBox(height: 24),

              // KPI Grid
              Text('المؤشرات الرئيسية', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GridView.builder(
                itemCount: kpiItems.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisExtent: 146,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (_, i) => kpiItems[i],
              ),
              const SizedBox(height: 24),

              // Quality & Alerts Row
              if (constraints.maxWidth < 560) ...[
                _buildAlertCard(
                  'مخالفات ضبط الجودة',
                  kpis.qcViolations.toString(),
                  Icons.warning_amber,
                  kpis.qcViolations > 0 ? Colors.red : Colors.green,
                  kpis.qcViolations > 0 ? 'يوجد مخالفات تحتاج مراجعة' : 'لا توجد مخالفات',
                ),
                const SizedBox(height: 12),
                _buildAlertCard(
                  'العينات المرفوضة',
                  kpis.rejectedSamples.toString(),
                  Icons.block,
                  kpis.rejectedSamples > 0 ? Colors.red : Colors.green,
                  kpis.rejectedSamples > 0 ? 'عينات مرفوضة' : 'لا توجد عينات مرفوضة',
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: _buildAlertCard(
                        'مخالفات ضبط الجودة',
                        kpis.qcViolations.toString(),
                        Icons.warning_amber,
                        kpis.qcViolations > 0 ? Colors.red : Colors.green,
                        kpis.qcViolations > 0 ? 'يوجد مخالفات تحتاج مراجعة' : 'لا توجد مخالفات',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildAlertCard(
                        'العينات المرفوضة',
                        kpis.rejectedSamples.toString(),
                        Icons.block,
                        kpis.rejectedSamples > 0 ? Colors.red : Colors.green,
                        kpis.rejectedSamples > 0 ? 'عينات مرفوضة' : 'لا توجد عينات مرفوضة',
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 24),

              // Charts Row
              if (isDesktop || isTablet) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildTestsByCategoryChart(kpis)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTestsBySpeciesChart(kpis)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildOrdersByDeviceChart(kpis)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildDeviceStatusChart(devices)),
                  ],
                ),
              ] else ...[
                _buildTestsByCategoryChart(kpis),
                const SizedBox(height: 12),
                _buildTestsBySpeciesChart(kpis),
                const SizedBox(height: 12),
                _buildOrdersByDeviceChart(kpis),
                const SizedBox(height: 12),
                _buildDeviceStatusChart(devices),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(LabKPIs kpis) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ملخص أداء المختبر البيطري',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'معدل الإنجاز: ${kpis.totalOrders > 0 ? ((kpis.verifiedOrders / kpis.totalOrders) * 100).toStringAsFixed(1) : 0}% | '
                      'متوسط TAT: ${kpis.avgTurnaroundHours.toStringAsFixed(1)} ساعة | '
                      'كفاءة الأجهزة: ${kpis.deviceUtilization.toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
                if (_dateRange != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'النطاق: ${_dateRange!.start.toString().split(' ')[0]} - ${_dateRange!.end.toString().split(' ')[0]}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.science, size: 48, color: Colors.white),
                const SizedBox(height: 8),
                Text(
                  'المختبر البيطري',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color,
      {String? trend, bool trendUp = true}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              if (trend != null)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: (trendUp ? Colors.green : Colors.red).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(trendUp ? Icons.trending_up : Icons.trending_down, size: 12, color: trendUp ? Colors.green : Colors.red),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            trend,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: trendUp ? Colors.green : Colors.red),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestsByCategoryChart(LabKPIs kpis) {
    final data = kpis.testsByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (data.isEmpty) {
      return _buildChartCard(
        'الاختبارات حسب الفئة',
        const SizedBox(
          height: 200,
          child: Center(child: Text('لا توجد بيانات للفئة المحددة', style: TextStyle(fontFamily: 'TajawalR'))),
        ),
      );
    }

    return _buildChartCard(
      'الاختبارات حسب الفئة',
      SizedBox(
        height: 250,
        child: PieChart(
          PieChartData(
            sections: data.asMap().entries.map((entry) {
              final index = entry.key;
              final e = entry.value;
              final colors = [
                AppColors.primary,
                Colors.blue,
                Colors.green,
                Colors.orange,
                Colors.purple,
                Colors.teal,
                Colors.indigo,
                Colors.pink,
                Colors.amber,
                Colors.cyan,
              ];
              return PieChartSectionData(
                value: e.value.toDouble(),
                title: '${e.key}\n${e.value}',
                color: colors[index % colors.length],
                radius: 82,
                titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
              );
            }).toList(),
            sectionsSpace: 2,
            centerSpaceRadius: 38,
          ),
        ),
      ),
    );
  }

  Widget _buildTestsBySpeciesChart(LabKPIs kpis) {
    final data = kpis.testsBySpecies.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _buildChartCard(
      'الاختبارات حسب النوع',
      SizedBox(
        height: 250,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: (data.isNotEmpty ? data.first.value * 1.3 : 10).toDouble(),
            barTouchData: BarTouchData(enabled: true),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() < data.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(data[value.toInt()].key, style: const TextStyle(fontSize: 9), textAlign: TextAlign.center),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[200]!, strokeWidth: 1)),
            barGroups: data.asMap().entries.map((entry) {
              return BarChartGroupData(
                x: entry.key,
                barRods: [
                  BarChartRodData(
                    toY: entry.value.value.toDouble(),
                    color: AppColors.primary,
                    width: 16,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersByDeviceChart(LabKPIs kpis) {
    final data = kpis.ordersByDevice.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _buildChartCard(
      'الطلبات حسب الجهاز',
      SizedBox(
        height: 250,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: (data.isNotEmpty ? data.first.value * 1.3 : 10).toDouble(),
            barTouchData: BarTouchData(enabled: true),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() < data.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(data[value.toInt()].key, style: const TextStyle(fontSize: 9), textAlign: TextAlign.center),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[200]!, strokeWidth: 1)),
            barGroups: data.asMap().entries.map((entry) {
              return BarChartGroupData(
                x: entry.key,
                barRods: [
                  BarChartRodData(
                    toY: entry.value.value.toDouble(),
                    color: Colors.blue,
                    width: 16,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceStatusChart(List<LabDevice> devices) {
    final online = devices.where((d) => d.status == DeviceStatus.connected).length;
    final offline = devices.where((d) => d.status == DeviceStatus.disconnected).length;
    final syncing = devices.where((d) => d.status == DeviceStatus.syncing).length;

    return _buildChartCard(
      'حالة الأجهزة',
      SizedBox(
        height: 250,
        child: PieChart(
          PieChartData(
            sections: [
              PieChartSectionData(value: online.toDouble(), title: 'متصل\n$online', color: Colors.green, radius: 80, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
              PieChartSectionData(value: offline.toDouble(), title: 'منفصل\n$offline', color: Colors.grey, radius: 80, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
              PieChartSectionData(value: syncing.toDouble(), title: 'مزامنة\n$syncing', color: Colors.orange, radius: 80, titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
            sectionsSpace: 2,
            centerSpaceRadius: 40,
          ),
        ),
      ),
    );
  }

  Widget _buildChartCard(String title, Widget chart) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          chart,
        ],
      ),
    );
  }

  Widget _buildDevicesTab(LabKPIs kpis, List<LabDevice> devices) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 900;
          final isTablet = constraints.maxWidth > 600;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('أداء الأجهزة', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: devices.map((device) {
                  final deviceOrders = kpis.ordersByDevice[device.name] ?? 0;
                  final isOnline = device.status == DeviceStatus.connected;
                  final lastSync = device.lastSync != null
                      ? 'منذ ${DateTime.now().difference(device.lastSync!).inMinutes} دقيقة'
                      : 'لم يتم المزامنة';

                  return SizedBox(
                    width: isDesktop ? 350 : (isTablet ? 300 : double.infinity),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: _getDeviceTypeColor(device.type).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(_getDeviceTypeIcon(device.type), color: _getDeviceTypeColor(device.type), size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(device.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                                      Text(device.id, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isOnline ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.circle, size: 8, color: isOnline ? Colors.green : Colors.red),
                                      const SizedBox(width: 4),
                                      Text(isOnline ? 'متصل' : 'منفصل', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isOnline ? Colors.green : Colors.red)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Divider(color: Colors.grey[200]),
                            const SizedBox(height: 8),
                            _buildDeviceInfoRow('البروتوكول', device.protocol.name.toUpperCase()),
                            _buildDeviceInfoRow('العنوان', device.address),
                            _buildDeviceInfoRow('معدل البود', device.baudRate.toString()),
                            _buildDeviceInfoRow('الطلبات المعالجة', deviceOrders.toString()),
                            _buildDeviceInfoRow('آخر مزامنة', lastSync),
                            _buildDeviceInfoRow('المعلمات المدعومة', device.supportedParameters.length.toString()),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: device.supportedParameters.take(5).map((p) => Chip(
                                label: Text(p, style: const TextStyle(fontSize: 10)),
                                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                labelStyle: TextStyle(color: AppColors.primary),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              )).toList(),
                            ),
                            if (device.supportedParameters.length > 5)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text('+${device.supportedParameters.length - 5} معلمة أخرى', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDeviceInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getDeviceTypeColor(LabDeviceType type) {
    switch (type) {
      case LabDeviceType.cpc: return Colors.blue;
      case LabDeviceType.chemistry: return Colors.green;
      case LabDeviceType.hormone: return Colors.purple;
      case LabDeviceType.urine: return Colors.amber;
      case LabDeviceType.elisa: return Colors.teal;
      case LabDeviceType.androscope: return Colors.indigo;
      case LabDeviceType.microbiology: return Colors.deepOrange;
    }
  }

  IconData _getDeviceTypeIcon(LabDeviceType type) {
    switch (type) {
      case LabDeviceType.cpc: return Icons.bloodtype;
      case LabDeviceType.chemistry: return Icons.science;
      case LabDeviceType.hormone: return Icons.timer;
      case LabDeviceType.urine: return Icons.water_drop;
      case LabDeviceType.elisa: return Icons.grid_on_rounded;
      case LabDeviceType.androscope: return Icons.biotech_rounded;
      case LabDeviceType.microbiology: return Icons.coronavirus_outlined;
    }
  }

  Widget _buildCategoriesTab(LabKPIs kpis) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 900;
          final isTablet = constraints.maxWidth > 600;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الأداء حسب الفئة والنوع', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Category cards
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: kpis.testsByCategory.entries.map((entry) {
                  final categoryName = _getCategoryNameAr(entry.key);
                  final count = entry.value;
                  final percentage = kpis.totalTestsPerformed > 0 ? (count / kpis.totalTestsPerformed * 100).toStringAsFixed(1) : '0';

                  return SizedBox(
                    width: isDesktop ? 280 : (isTablet ? 250 : double.infinity),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(Icons.category, color: AppColors.primary, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(categoryName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                      Text('${count} اختبار', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                                    ],
                                  ),
                                ),
                                Text('$percentage%', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: kpis.totalTestsPerformed > 0 ? count / kpis.totalTestsPerformed : 0,
                              backgroundColor: Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Species breakdown
              Text('التفصيل حسب نوع الحيوان', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: kpis.testsBySpecies.entries.map((entry) {
                  return SizedBox(
                    width: isDesktop ? 200 : (isTablet ? 180 : double.infinity),
                    child: Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                              child: Text(SafeCast.prefix(entry.key, 1, '؟').toUpperCase(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            ),
                            const SizedBox(height: 8),
                            Text(entry.key, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                            const SizedBox(height: 4),
                            Text('${entry.value} اختبار', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQualityTrendsTab(LabProvider provider, LabKPIs kpis, List<LabDevice> devices, int expiredQcCount) {
    final now = DateTime.now();
    final filteredDevIds = devices.map((d) => d.id).toSet();
    final qcRuns = provider.allQCResults.where((q) => filteredDevIds.contains(q.deviceId)).toList();
    final spots = List<FlSpot>.generate(7, (idx) {
      final bucketEnd = now.subtract(Duration(days: (6 - idx) * 4));
      final bucketStart = bucketEnd.subtract(const Duration(days: 4));
      final count = qcRuns
          .where((q) => q.hasViolation && q.runDateTime.isAfter(bucketStart) && !q.runDateTime.isAfter(bucketEnd))
          .length;
      return FlSpot(idx.toDouble(), count.toDouble());
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ضبط الجودة والاتجاهات', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // QC Summary Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                _buildQCSummaryCard('مخالفات QC', kpis.qcViolations.toString(), Icons.warning, kpis.qcViolations > 0 ? Colors.red : Colors.green),
                _buildQCSummaryCard('أجهزة بحاجة معايرة', _getDevicesNeedingCalibration(devices).toString(), Icons.build, _getDevicesNeedingCalibration(devices) > 0 ? Colors.orange : Colors.green),
                _buildQCSummaryCard('مواد ضبط منتهية', expiredQcCount.toString(), Icons.inventory_2, expiredQcCount > 0 ? Colors.red : Colors.green),
              ];
              if (constraints.maxWidth < 520) {
                return Column(
                  children: [
                    for (int i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      SizedBox(width: double.infinity, child: cards[i]),
                    ],
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 12),
                  Expanded(child: cards[1]),
                  const SizedBox(width: 12),
                  Expanded(child: cards[2]),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Westgard Rules Reference
          _buildChartCard(
            'قواعد ويستغارد (Westgard Rules) - مرجع سريع',
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('القاعدة', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('الرمز', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('الوصف', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('الإجراء', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: [
                  _buildWestgardRow('1:2s', 'قاعدة 1:2s', 'قيمة واحدة خارج ±2SD', 'تحذير - مراجعة'),
                  _buildWestgardRow('1:3s', 'قاعدة 1:3s', 'قيمة واحدة خارج ±3SD', 'رفض فوري'),
                  _buildWestgardRow('2:2s', 'قاعدة 2:2s', 'قيمتان متتاليتان خارج ±2SD نفس الجانب', 'رفض - خطأ منهجي'),
                  _buildWestgardRow('R:4s', 'قاعدة R:4s', 'فرق بين قيمتين متتاليتين > 4SD', 'رفض - خطأ عشوائي'),
                  _buildWestgardRow('4:1s', 'قاعدة 4:1s', '4 قيم متتالية خارج ±1SD نفس الجانب', 'رفض - انحراف منهجي'),
                  _buildWestgardRow('10:x', 'قاعدة 10:x', '10 قيم متتالية نفس جانب المتوسط', 'رفض - انحراف قوي'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Live QC Trend Chart
          _buildChartCard(
            'اتجاه مخالفات QC الفعلية (آخر 28 يوم)',
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineTouchData: LineTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const labels = ['-24ي', '-20ي', '-16ي', '-12ي', '-8ي', '-4ي', 'الآن'];
                          if (value.toInt() >= 0 && value.toInt() < labels.length) {
                            return Text(labels[value.toInt()], style: const TextStyle(fontSize: 10));
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[200]!, strokeWidth: 1)),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: Colors.red.withValues(alpha: 0.1)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQCSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  DataRow _buildWestgardRow(String code, String name, String description, String action) {
    Color actionColor = action.contains('رفض') ? Colors.red : Colors.orange;
    return DataRow(cells: [
      DataCell(Text(name, style: const TextStyle(fontWeight: FontWeight.w500))),
      DataCell(Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
        child: Text(code, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
      )),
      DataCell(Text(description)),
      DataCell(Text(action, style: TextStyle(fontWeight: FontWeight.w500, color: actionColor))),
    ]);
  }

  int _getDevicesNeedingCalibration(List<LabDevice> devices) {
    return devices
        .where((d) => d.lastSync == null || DateTime.now().difference(d.lastSync!).inHours > 24)
        .length;
  }

  String _getCategoryNameAr(String category) {
    switch (category.toLowerCase()) {
      case 'hematology': return 'علم الدم';
      case 'biochemistry': return 'الكيمياء الحيوية';
      case 'urinalysis': return 'تحليل البول';
      case 'microbiology': return 'الميكروبيولوجيا';
      case 'immunology': return 'المناعة';
      case 'parasitology': return 'الطفيليات';
      case 'endocrinology': return 'الهرمونات';
      case 'pathology': return 'الباثولوجيا';
      case 'serology': return 'المصلية';
      case 'molecular': return 'البيولوجيا الجزيئية';
      default: return category;
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateRange = picked);
  }
}