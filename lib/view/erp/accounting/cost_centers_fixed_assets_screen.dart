import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/accounting_provider.dart';

class CostCentersFixedAssetsScreen extends StatefulWidget {
  final int initialSubTab; // 0: Cost Centers, 1: Fixed Assets & Depreciation
  const CostCentersFixedAssetsScreen({super.key, this.initialSubTab = 0});

  @override
  State<CostCentersFixedAssetsScreen> createState() => _CostCentersFixedAssetsScreenState();
}

class _CostCentersFixedAssetsScreenState extends State<CostCentersFixedAssetsScreen> {
  late int _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialSubTab;
  }

  @override
  void didUpdateWidget(covariant CostCentersFixedAssetsScreen oldWidget) {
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
                  if (_activeTab == 0) _buildCostCentersView(context, accProv, isDesktop, isTablet, isMobile, cardPadding),
                  if (_activeTab == 1) _buildFixedAssetsView(context, accProv, isDesktop, isTablet, isMobile, cardPadding),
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
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.pie_chart_outline, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 14),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مراكز التكلفة والأصول الثابتة الإهلاك الدوري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, color: AppColors.textDark)),
                Text('تحليل ربحية الأقسام والأفرع، ومتابعة سجل الأصول الثابتة وقيد الإهلاك المحاسبي', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
              ],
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
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.pie_chart_outline, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مراكز التكلفة والأصول الثابتة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, color: AppColors.textDark)),
                  Text('تحليل ربحية الأقسام، وسجل الأصول الثابتة والإهلاك', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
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
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.pie_chart_outline, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مراكز التكلفة والأصول الثابتة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 15, color: AppColors.textDark)),
                      Text('تحليل ربحية الأقسام، وسجل الأصول الثابتة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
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
            _buildTabBtn(0, 'مراكز التكلفة', Icons.account_tree_outlined, isMobile),
            const SizedBox(width: 8),
            _buildTabBtn(1, 'الأصول الثابتة', Icons.precision_manufacturing_outlined, isMobile),
          ],
        ),
      );
    } else {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildTabBtn(0, 'مراكز التكلفة', Icons.account_tree_outlined, isMobile),
            const SizedBox(width: 8),
            _buildTabBtn(1, 'الأصول الثابتة', Icons.precision_manufacturing_outlined, isMobile),
          ],
        ),
      );
    }
  }

  Widget _buildTabBtn(int index, String label, IconData icon, bool isMobile) {
    final selected = _activeTab == index;
    final double fontSize = isMobile ? 10 : 12;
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
  // 1. COST CENTERS VIEW & PROFITABILITY
  // ───────────────────────────────────────────────────────────────────────────
  void _runBulkDepreciation(BuildContext context, AccountingProvider accProv) {
    try {
      final beforeCount = accProv.journalEntries.length;
      accProv.runAllDepreciation('مدير الحسابات');
      final postedCount = accProv.journalEntries.length - beforeCount;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(postedCount > 0
              ? '✓ تم احتساب وترحيل $postedCount قيد إهلاك للأصول الثابتة بنجاح!'
              : 'جميع الأصول مهلكة بالكامل أو تم احتساب إهلاكها لهذه الفترة مسبقاً.'),
          backgroundColor: postedCount > 0 ? Colors.green : Colors.orange.shade800,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
      );
    }
  }

  void _runSingleDepreciation(BuildContext context, AccountingProvider accProv, String assetId, String assetName) {
    try {
      final beforeCount = accProv.journalEntries.length;
      accProv.runDepreciationForAsset(assetId, 'مدير الحسابات');
      if (accProv.journalEntries.length > beforeCount) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✓ تم ترحيل قيد الإهلاك الشهري للأصل "$assetName"'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildCostCentersView(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    final list = accProv.costCenters;
    final dynamicRows = list.map((cc) {
      double rev = cc.totalRevenue;
      double cogs = cc.totalCogs;
      double exp = cc.totalExpenses;
      if (cc.isGroup) {
        final children = list.where((c) => c.parentId == cc.id).toList();
        if (children.isNotEmpty) {
          rev = children.fold(0.0, (s, c) => s + c.totalRevenue);
          cogs = children.fold(0.0, (s, c) => s + c.totalCogs);
          exp = children.fold(0.0, (s, c) => s + c.totalExpenses);
        }
      }
      return (cc: cc, rev: rev, cogs: cogs, exp: exp, net: rev - cogs - exp);
    }).toList();

    if (isDesktop) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ربحية الأفرع والأقسام (Profitability Breakdown)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('الكود', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('مركز التكلفة / القسم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('الإيرادات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('تكلفة المبيعات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('المصروفات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('صافي ربح المركز', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                ],
                rows: dynamicRows.map((row) {
                  final cc = row.cc;
                  final net = row.net;
                  return DataRow(
                    cells: [
                      DataCell(Text(cc.code, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                      DataCell(Text(cc.nameAr, style: TextStyle(fontFamily: 'TajawalM', fontWeight: cc.isGroup ? FontWeight.bold : FontWeight.normal, fontSize: 12))),
                      DataCell(Text('${row.rev.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.green))),
                      DataCell(Text('${row.cogs.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.orange))),
                      DataCell(Text('${row.exp.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.red))),
                      DataCell(Text('${net.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: net >= 0 ? Colors.blue : Colors.red))),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    } else if (isTablet) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF1F5F9))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ربحية الأفرع والأقسام', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columnSpacing: 16,
                horizontalMargin: 12,
                columns: const [
                  DataColumn(label: Text('الكود', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('مركز التكلفة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('الإيرادات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('التكلفة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('المصروفات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('صافي الربح', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                ],
                rows: dynamicRows.map((row) {
                  final cc = row.cc;
                  final net = row.net;
                  return DataRow(
                    cells: [
                      DataCell(Text(cc.code, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10))),
                      DataCell(Text(cc.nameAr, style: TextStyle(fontFamily: 'TajawalM', fontWeight: cc.isGroup ? FontWeight.bold : FontWeight.normal, fontSize: 10))),
                      DataCell(Text(row.rev.toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green))),
                      DataCell(Text(row.cogs.toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.orange))),
                      DataCell(Text(row.exp.toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.red))),
                      DataCell(Text(net.toStringAsFixed(2), style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: net >= 0 ? Colors.blue : Colors.red))),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    } else {
      return Column(
        children: dynamicRows.map((row) {
          final cc = row.cc;
          final net = row.net;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cc.nameAr, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: cc.isGroup ? FontWeight.bold : FontWeight.normal, color: AppColors.textDark)),
                            Text('الكود: ${cc.code}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                          ],
                        ),
                      ),
                      Text('${net.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: net >= 0 ? Colors.blue : Colors.red)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.spaceAround,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _buildMiniKPI('إيرادات', row.rev.toStringAsFixed(2), Colors.green, isMobile),
                      _buildMiniKPI('تكلفة', row.cogs.toStringAsFixed(2), Colors.orange, isMobile),
                      _buildMiniKPI('مصروفات', row.exp.toStringAsFixed(2), Colors.red, isMobile),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    }
  }

  Widget _buildMiniKPI(String label, String value, Color color, bool isMobile) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 11 : 12, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 9, color: AppColors.textGray)),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. FIXED ASSETS & DEPRECIATION VIEW
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildFixedAssetsView(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    final list = accProv.fixedAssets;

    if (isDesktop) {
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
              runSpacing: 10,
              children: [
                const Text('سجل الأصول الثابتة والإهلاك الدوري (Fixed Assets)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
                ElevatedButton.icon(
                  onPressed: () => _runBulkDepreciation(context, accProv),
                  icon: const Icon(Icons.play_arrow, size: 16),
                  label: const Text('تشغيل الإهلاك الدوري الشهري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('رقم الأصل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('اسم الأصل الثابت', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('تكلفة الشراء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('العمر الإنتاجي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('مجمع الإهلاك', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('القيمة الدفترية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('الإهلاك الشهري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataColumn(label: Text('الإجراء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                ],
                rows: list.map((fa) {
                  final canDepreciate = fa.bookValue > fa.salvageValue && fa.monthlyDepreciation > 0;
                  return DataRow(
                    cells: [
                      DataCell(Text(fa.assetNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary))),
                      DataCell(Text(fa.name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                      DataCell(Text('${fa.cost.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                      DataCell(Text('${fa.usefulLifeYears} سنوات', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                      DataCell(Text('${fa.accumulatedDepreciation.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.orange))),
                      DataCell(Text('${fa.bookValue.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.green))),
                      DataCell(Text('${fa.monthlyDepreciation.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.red))),
                      DataCell(
                        OutlinedButton(
                          onPressed: canDepreciate ? () => _runSingleDepreciation(context, accProv, fa.id, fa.name) : null,
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                          child: Text(canDepreciate ? 'قيد الإهلاك' : 'مهلك بالكامل', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    } else if (isTablet) {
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
              runSpacing: 10,
              children: [
                const Text('سجل الأصول الثابتة والإهلاك الدوري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
                ElevatedButton.icon(
                  onPressed: () => _runBulkDepreciation(context, accProv),
                  icon: const Icon(Icons.play_arrow, size: 16),
                  label: const Text('تشغيل الإهلاك الشهري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columnSpacing: 14,
                horizontalMargin: 10,
                columns: const [
                  DataColumn(label: Text('رقم الأصل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('الأصل الثابت', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('التكلفة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('العمر (سنوات)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('مجمع الإهلاك', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('قيمة دفترية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('إهلاك شهري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                  DataColumn(label: Text('إجراء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                ],
                rows: list.map((fa) {
                  final canDepreciate = fa.bookValue > fa.salvageValue && fa.monthlyDepreciation > 0;
                  return DataRow(
                    cells: [
                      DataCell(Text(fa.assetNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: AppColors.primary))),
                      DataCell(Text(fa.name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10))),
                      DataCell(Text(fa.cost.toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                      DataCell(Text('${fa.usefulLifeYears}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                      DataCell(Text(fa.accumulatedDepreciation.toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.orange))),
                      DataCell(Text(fa.bookValue.toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.green))),
                      DataCell(Text(fa.monthlyDepreciation.toStringAsFixed(2), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.red))),
                      DataCell(
                        OutlinedButton(
                          onPressed: canDepreciate ? () => _runSingleDepreciation(context, accProv, fa.id, fa.name) : null,
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4)),
                          child: Text(canDepreciate ? 'إهلاك' : 'مكتمل', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 9)),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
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
                const Text('سجل الأصول الثابتة والإهلاك الدوري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _runBulkDepreciation(context, accProv),
                    icon: const Icon(Icons.play_arrow, size: 16),
                    label: const Text('تشغيل الإهلاك الدوري الشهري', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ...list.map((fa) {
            final canDepreciate = fa.bookValue > fa.salvageValue && fa.monthlyDepreciation > 0;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(fa.name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textDark)),
                              Text('رقم الأصل: ${fa.assetNumber}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.primary)),
                            ],
                          ),
                        ),
                        Text('${fa.monthlyDepreciation.toStringAsFixed(2)} ر.س/شهر', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      alignment: WrapAlignment.spaceAround,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        _buildAssetKPI('التكلفة', fa.cost.toStringAsFixed(2), Colors.blue, isMobile),
                        _buildAssetKPI('العمر', '${fa.usefulLifeYears} سنين', Colors.indigo, isMobile),
                        _buildAssetKPI('مجمع الإهلاك', fa.accumulatedDepreciation.toStringAsFixed(2), Colors.orange, isMobile),
                        _buildAssetKPI('قيمة دفترية', fa.bookValue.toStringAsFixed(2), Colors.green, isMobile),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: canDepreciate ? () => _runSingleDepreciation(context, accProv, fa.id, fa.name) : null,
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
                        child: Text(canDepreciate ? 'إنشاء قيد الإهلاك لهذا الأصل' : 'الأصل مهلك بالكامل', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      );
    }
  }

  Widget _buildAssetKPI(String label, String value, Color color, bool isMobile) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 10 : 11, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontFamily: 'TajawalR', fontSize: 8, color: AppColors.textGray)),
      ],
    );
  }
}