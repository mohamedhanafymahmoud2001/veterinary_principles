import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';

import '../erp_shared_widgets.dart';

class JournalEntriesScreen extends StatefulWidget {
  const JournalEntriesScreen({super.key});

  @override
  State<JournalEntriesScreen> createState() => _JournalEntriesScreenState();
}

class _JournalEntriesScreenState extends State<JournalEntriesScreen> {
  String _searchQuery = '';
  EntryStatus? _selectedStatusFilter;

  bool _runSafeEntryAction(VoidCallback action, String successMessage) {
    try {
      action();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage), backgroundColor: Colors.green),
      );
      return true;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر التنفيذ: ${e.toString().replaceAll("Exception: ", "")}'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accProv = Provider.of<AccountingProvider>(context);
    final normQ = _searchQuery.trim().toLowerCase();
    final entries = accProv.journalEntries.where((e) {
      final matchesSearch = normQ.isEmpty ||
          e.entryNumber.toLowerCase().contains(normQ) ||
          e.statement.toLowerCase().contains(normQ) ||
          e.createdBy.toLowerCase().contains(normQ);
      final matchesStatus = _selectedStatusFilter == null || e.status == _selectedStatusFilter;
      return matchesSearch && matchesStatus;
    }).toList();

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
                  // HEADER & CREATE BUTTON
                  // ─────────────────────────────────────────────────────────────────
                  _buildHeader(context, accProv, isDesktop, isTablet, isMobile, headerFontSize, cardPadding),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // SEARCH & FILTERS
                  // ─────────────────────────────────────────────────────────────────
                  _buildFiltersBar(isDesktop, isTablet, isMobile, cardPadding),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // ENTRIES TABLE - RESPONSIVE
                  // ─────────────────────────────────────────────────────────────────
                  _buildEntriesTable(context, entries, accProv, isDesktop, isTablet, isMobile, cardPadding),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double headerFontSize, double cardPadding) {
    if (isDesktop) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.menu_book_outlined, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'القيود اليومية (Journal Entries)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const Text(
                      'إدارة القيود اليدوية والآلية وتتبع توازن القيد المزدوج ودورة الاعتماد والترحيل',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                    ),
                  ],
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showCreateJournalEntryDialog(context, accProv),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('إنشاء قيد يومي جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.menu_book_outlined, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'القيود اليومية (Journal Entries)',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        const Text(
                          'إدارة القيود اليدوية والآلية وتتبع توازن القيد المزدوج',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => _showCreateJournalEntryDialog(context, accProv),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('قيد جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                  child: const Icon(Icons.menu_book_outlined, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'القيود اليومية (Journal Entries)',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const Text(
                        'إدارة القيود اليدوية والآلية وتتبع توازن القيد المزدوج',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showCreateJournalEntryDialog(context, accProv),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('إنشاء قيد يومي جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildFiltersBar(bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    if (isDesktop) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'بحث برقم القيد، البيان، أو منشئ القيد...',
                  hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                  prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                  fillColor: const Color(0xFFF8FAFC),
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 12),
            DropdownButton<EntryStatus?>(
              value: _selectedStatusFilter,
              hint: const Text('جميع الحالات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                ...EntryStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(_getStatusLabel(s), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)))),
              ],
              onChanged: (val) => setState(() => _selectedStatusFilter = val),
            ),
          ],
        ),
      );
    } else if (isTablet) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          children: [
            TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'بحث برقم القيد، البيان، أو منشئ القيد...',
                hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                fillColor: const Color(0xFFF8FAFC),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButton<EntryStatus?>(
              value: _selectedStatusFilter,
              isExpanded: true,
              hint: const Text('جميع الحالات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                ...EntryStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(_getStatusLabel(s), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)))),
              ],
              onChanged: (val) => setState(() => _selectedStatusFilter = val),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          children: [
            TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'بحث برقم القيد، البيان، أو منشئ القيد...',
                hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                fillColor: const Color(0xFFF8FAFC),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButton<EntryStatus?>(
              value: _selectedStatusFilter,
              isExpanded: true,
              hint: const Text('جميع الحالات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                ...EntryStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(_getStatusLabel(s), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)))),
              ],
              onChanged: (val) => setState(() => _selectedStatusFilter = val),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildEntriesTable(BuildContext context, List<JournalEntry> entries, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    if (entries.isEmpty) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Center(
          child: Text(
            'لا توجد قيود يومية مطابقة للبحث',
            style: TextStyle(fontFamily: 'TajawalM', fontSize: isMobile ? 13 : 14, color: AppColors.textGray),
          ),
        ),
      );
    }

    if (isDesktop) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
            columns: const [
              DataColumn(label: Text('رقم القيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('البيان والوصف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('المصدر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('المدين الإجمالي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الدائن الإجمالي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('بواسطة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            ],
            rows: entries.map((je) {
              final statusColor = _getStatusColor(je.status);

              return DataRow(
                cells: [
                  DataCell(Text(je.entryNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary))),
                  DataCell(Text('${je.date.year}-${je.date.month.toString().padLeft(2, '0')}-${je.date.day.toString().padLeft(2, '0')}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  DataCell(Text(je.statement, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                      child: Text(_getSourceLabel(je.source), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10)),
                    ),
                  ),
                  DataCell(Text('${je.totalDebit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green))),
                  DataCell(Text('${je.totalCredit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                      child: Text(_getStatusLabel(je.status), style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: statusColor)),
                    ),
                  ),
                  DataCell(Text(je.createdBy, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primary),
                          tooltip: 'عرض القيد والـ Audit Trail',
                          onPressed: () => _showEntryDialog(context, je, accProv),
                        ),
                        if (je.status == EntryStatus.pendingApproval)
                          IconButton(
                            icon: const Icon(Icons.check_circle_outline, size: 18, color: Colors.green),
                            tooltip: 'اعتماد القيد',
                            onPressed: () => _runSafeEntryAction(
                              () => accProv.approveJournalEntry(je.id, 'مدير الحسابات'),
                              'تم اعتماد القيد ${je.entryNumber}',
                            ),
                          ),
                        if (je.status == EntryStatus.approved)
                          IconButton(
                            icon: const Icon(Icons.send_outlined, size: 18, color: Colors.blue),
                            tooltip: 'ترحيل القيد للميزانية',
                            onPressed: () => _runSafeEntryAction(
                              () => accProv.postJournalEntry(je.id, 'مدير الحسابات'),
                              'تم ترحيل القيد ${je.entryNumber}',
                            ),
                          ),
                        if (je.status == EntryStatus.posted)
                          IconButton(
                            icon: const Icon(Icons.undo_outlined, size: 18, color: Colors.deepOrange),
                            tooltip: 'إنشاء قيد عكسي للتعديل',
                            onPressed: () => _showReverseDialog(context, je, accProv),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      );
    } else if (isTablet) {
      // Tablet: Horizontal scroll with fewer columns visible
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
            columnSpacing: 16,
            horizontalMargin: 12,
            columns: const [
              DataColumn(label: Text('رقم القيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('البيان', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('المصدر', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('المدين', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الدائن', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('بواسطة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
            ],
            rows: entries.map((je) {
              final statusColor = _getStatusColor(je.status);

              return DataRow(
                cells: [
                  DataCell(Text(je.entryNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary))),
                  DataCell(Text('${je.date.year}-${je.date.month.toString().padLeft(2, '0')}-${je.date.day.toString().padLeft(2, '0')}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                  DataCell(Text(je.statement, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10), overflow: TextOverflow.ellipsis)),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                      child: Text(_getSourceLabel(je.source), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 9)),
                    ),
                  ),
                  DataCell(Text('${je.totalDebit.toStringAsFixed(2)}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green))),
                  DataCell(Text('${je.totalCredit.toStringAsFixed(2)}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                      child: Text(_getStatusLabel(je.status), style: TextStyle(fontFamily: 'TajawalM', fontSize: 9, color: statusColor)),
                    ),
                  ),
                  DataCell(Text(je.createdBy, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray))),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.visibility_outlined, size: 16, color: AppColors.primary),
                          tooltip: 'عرض القيد',
                          onPressed: () => _showEntryDialog(context, je, accProv),
                        ),
                        if (je.status == EntryStatus.pendingApproval)
                          IconButton(
                            icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                            tooltip: 'اعتماد القيد',
                            onPressed: () => _runSafeEntryAction(
                              () => accProv.approveJournalEntry(je.id, 'مدير الحسابات'),
                              'تم اعتماد القيد ${je.entryNumber}',
                            ),
                          ),
                        if (je.status == EntryStatus.approved)
                          IconButton(
                            icon: const Icon(Icons.send_outlined, size: 16, color: Colors.blue),
                            tooltip: 'ترحيل القيد',
                            onPressed: () => _runSafeEntryAction(
                              () => accProv.postJournalEntry(je.id, 'مدير الحسابات'),
                              'تم ترحيل القيد ${je.entryNumber}',
                            ),
                          ),
                        if (je.status == EntryStatus.posted)
                          IconButton(
                            icon: const Icon(Icons.undo_outlined, size: 16, color: Colors.deepOrange),
                            tooltip: 'قيد عكسي',
                            onPressed: () => _showReverseDialog(context, je, accProv),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      );
    } else {
      // Mobile: Card list instead of table
      return Column(
        children: entries.map((je) => _buildEntryCard(je, accProv, cardPadding)).toList(),
      );
    }
  }

  Widget _buildEntryCard(JournalEntry je, AccountingProvider accProv, double cardPadding) {
    final statusColor = _getStatusColor(je.status);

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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                      child: Text(je.entryNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        _getStatusLabel(je.status),
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: statusColor, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${je.date.year}-${je.date.month.toString().padLeft(2, '0')}-${je.date.day.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              je.statement,
              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.source_outlined, size: 14, color: AppColors.textGray),
                      const SizedBox(width: 4),
                      Text(_getSourceLabel(je.source), style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  'بواسطة: ${je.createdBy}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إجمالي المدين', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green)),
                    Text('${je.totalDebit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('إجمالي الدائن', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.red)),
                    Text('${je.totalCredit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.visibility_outlined, size: 20, color: AppColors.primary),
                  tooltip: 'عرض القيد والـ Audit Trail',
                  onPressed: () => _showEntryDialog(context, je, accProv),
                ),
                if (je.status == EntryStatus.pendingApproval)
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline, size: 20, color: Colors.green),
                    tooltip: 'اعتماد القيد',
                    onPressed: () => _runSafeEntryAction(
                      () => accProv.approveJournalEntry(je.id, 'مدير الحسابات'),
                      'تم اعتماد القيد ${je.entryNumber}',
                    ),
                  ),
                if (je.status == EntryStatus.approved)
                  IconButton(
                    icon: const Icon(Icons.send_outlined, size: 20, color: Colors.blue),
                    tooltip: 'ترحيل القيد للميزانية',
                    onPressed: () => _runSafeEntryAction(
                      () => accProv.postJournalEntry(je.id, 'مدير الحسابات'),
                      'تم ترحيل القيد ${je.entryNumber}',
                    ),
                  ),
                if (je.status == EntryStatus.posted)
                  IconButton(
                    icon: const Icon(Icons.undo_outlined, size: 20, color: Colors.deepOrange),
                    tooltip: 'إنشاء قيد عكسي للتعديل',
                    onPressed: () => _showReverseDialog(context, je, accProv),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateJournalEntryDialog(BuildContext context, AccountingProvider accProv) {
    final leafAccounts = accProv.accounts.where((a) => !a.isGroup && a.isActive).toList();
    if (leafAccounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد حسابات فرعية نشطة لإنشاء قيد يومي'), backgroundColor: Colors.red),
      );
      return;
    }

    final statementCtrl = TextEditingController();
    final branchCtrl = TextEditingController(text: ClinicIdentity.mainBranchName);
    int lineCounter = 0;
    String nextKey() => 'row-${lineCounter++}';

    final defaultDebitAcc = leafAccounts.firstWhere((a) => a.code == '11101', orElse: () => leafAccounts.first);
    final defaultCreditAcc = leafAccounts.firstWhere((a) => a.code == '410', orElse: () => leafAccounts.last);

    List<Map<String, dynamic>> draftLines = [
      {'key': nextKey(), 'acc': defaultDebitAcc, 'debit': 1000.0, 'credit': 0.0, 'notes': ''},
      {'key': nextKey(), 'acc': defaultCreditAcc, 'debit': 0.0, 'credit': 1000.0, 'notes': ''},
    ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ErpManagedControllers(controllers: [statementCtrl, branchCtrl], child: StatefulBuilder(
        builder: (context, setDialogState) {
          double totalDebit = draftLines.fold(0.0, (s, l) => s + SafeCast.toDouble(l['debit']));
          double totalCredit = draftLines.fold(0.0, (s, l) => s + SafeCast.toDouble(l['credit']));
          bool hasNegative = draftLines.any((l) => SafeCast.toDouble(l['debit']) < 0 || SafeCast.toDouble(l['credit']) < 0);
          bool isBalanced = !hasNegative && totalDebit > 0 && (totalDebit - totalCredit).abs() < 0.01;
          final screenWidth = MediaQuery.of(context).size.width;

          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('إنشاء قيد يومي جديد (Multi-Line Journal Entry)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              content: SizedBox(
                width: screenWidth > 800 ? 750 : screenWidth * 0.92,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: statementCtrl,
                        onChanged: (_) => setDialogState(() {}),
                        decoration: const InputDecoration(labelText: 'البيان العام للقيد اليومي *', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('سطور وتفاصيل الحسابات (المدين والدائن):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
                          ElevatedButton.icon(
                            onPressed: () {
                              setDialogState(() {
                                draftLines.add({'key': nextKey(), 'acc': leafAccounts.first, 'debit': 0.0, 'credit': 0.0, 'notes': ''});
                              });
                            },
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('إضافة سطر جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(draftLines.length, (idx) {
                        final line = draftLines[idx];
                        final selectedAcc = leafAccounts.contains(line['acc']) ? line['acc'] as Account : leafAccounts.first;
                        return Padding(
                          key: ValueKey(line['key']),
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: DropdownButtonFormField<Account>(
                                  initialValue: selectedAcc,
                                  isExpanded: true,
                                  decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                                  items: leafAccounts
                                      .map((a) => DropdownMenuItem(
                                            value: a,
                                            child: Text('${a.code} - ${a.nameAr}', overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                                          ))
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) setDialogState(() => line['acc'] = val);
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  key: ValueKey('${line['key']}-debit'),
                                  initialValue: line['debit'].toString(),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: const InputDecoration(labelText: 'مدين', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                                  onChanged: (val) => setDialogState(() => line['debit'] = double.tryParse(val.trim()) ?? 0.0),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  key: ValueKey('${line['key']}-credit'),
                                  initialValue: line['credit'].toString(),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: const InputDecoration(labelText: 'دائن', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                                  onChanged: (val) => setDialogState(() => line['credit'] = double.tryParse(val.trim()) ?? 0.0),
                                ),
                              ),
                              if (draftLines.length > 2)
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                                  onPressed: () => setDialogState(() => draftLines.removeAt(idx)),
                                ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 14),
                      // Live Balance Verification Box
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isBalanced ? Colors.green.withValues(alpha: 0.08) : Colors.red.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isBalanced ? Colors.green : Colors.red),
                        ),
                        child: Column(
                          children: [
                            Wrap(
                              spacing: 12,
                              runSpacing: 6,
                              alignment: WrapAlignment.spaceBetween,
                              children: [
                                Text('إجمالي المدين: ${totalDebit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
                                Text('إجمالي الدائن: ${totalCredit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red)),
                                Text('الفرق: ${(totalDebit - totalCredit).abs().toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: isBalanced ? Colors.green : Colors.red)),
                              ],
                            ),
                            if (!isBalanced) ...[
                              const SizedBox(height: 6),
                              Text(
                                hasNegative
                                    ? '⚠️ لا يسمح بقيم سالبة في سطور القيد.'
                                    : (totalDebit <= 0
                                        ? '⚠️ يجب أن تكون قيمة القيد أكبر من صفر.'
                                        : '⚠️ لا يمكن اعتماد القيد لأن إجمالي المدين لا يساوي إجمالي الدائن.'),
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                ElevatedButton(
                  onPressed: isBalanced && statementCtrl.text.trim().isNotEmpty
                      ? () {
                          try {
                            final jeLines = draftLines.map((l) {
                              final acc = l['acc'] as Account;
                              return JournalEntryLine(
                                accountId: acc.id,
                                accountCode: acc.code,
                                accountName: acc.nameAr,
                                debit: SafeCast.roundMoney(SafeCast.toDouble(l['debit'])),
                                credit: SafeCast.roundMoney(SafeCast.toDouble(l['credit'])),
                                notes: statementCtrl.text.trim(),
                              );
                            }).toList();

                            final newJe = JournalEntry(
                              id: UniqueIdGenerator.next('JE'),
                              entryNumber: 'JE-${DateTime.now().year}-${UniqueIdGenerator.next('', pad: 4).substring(1)}',
                              date: DateTime.now(),
                              statement: statementCtrl.text.trim(),
                              source: EntrySource.manual,
                              status: EntryStatus.posted,
                              createdBy: 'المحاسب المسؤول',
                              approvedBy: 'مدير الحسابات',
                              postedBy: 'مدير الحسابات',
                              branch: branchCtrl.text.trim(),
                              lines: jeLines,
                            );

                            accProv.addJournalEntry(newJe);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم إنشاء وترحيل القيد اليومي بنجاح'), backgroundColor: Colors.green),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('خطأ: ${e.toString().replaceAll("Exception: ", "")}'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(backgroundColor: isBalanced ? AppColors.primary : Colors.grey),
                  child: const Text('حفظ وترحيل القيد'),
                ),
              ],
            ),
          );
        },
      )),
    );
  }

  void _showEntryDialog(BuildContext context, JournalEntry je, AccountingProvider accProv) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('القيد اليومي رقم: ${je.entryNumber}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('البيان: ${je.statement}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                  Text('المصدر: ${je.source.labelAr} | الفرع: ${je.branch} | الحسابات: ${je.lines.length} سطور', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                  const Divider(height: 20),
                  const Text('جدول السطور (Double Entry lines):', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...je.lines.map((l) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text('${l.accountCode} - ${l.accountName}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                            const SizedBox(width: 8),
                            Text('مدين: ${l.debit.toStringAsFixed(2)} ر.س | دائن: ${l.credit.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
          ],
        ),
      ),
    );
  }

  void _showReverseDialog(BuildContext context, JournalEntry je, AccountingProvider accProv) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [reasonCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('إجراء قيد عكسي للقيد رقم: ${je.entryNumber}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: reasonCtrl,
            decoration: const InputDecoration(labelText: 'سبب القيد العكسي بالتفصيل *', border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (reasonCtrl.text.trim().isNotEmpty) {
                  final ok = _runSafeEntryAction(
                    () => accProv.reverseJournalEntry(je.id, 'مدير الحسابات', reasonCtrl.text.trim()),
                    'تم إنشاء القيد العكسي بنجاح',
                  );
                  if (ok) Navigator.pop(ctx);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('يرجى إدخال سبب القيد العكسي'), backgroundColor: Colors.orange),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
              child: const Text('تأكيد القيد العكسي'),
            ),
          ],
        ),
      )),
    );
  }

  String _getStatusLabel(EntryStatus status) {
    switch (status) {
      case EntryStatus.draft: return 'مسودة (Draft)';
      case EntryStatus.pendingApproval: return 'بانتظار الاعتماد';
      case EntryStatus.approved: return 'معتمد (Approved)';
      case EntryStatus.posted: return 'مرحل (Posted)';
      case EntryStatus.cancelled: return 'ملغى / معكوس';
    }
  }

  String _getSourceLabel(EntrySource source) {
    switch (source) {
      case EntrySource.manual: return 'قيد يدوي';
      case EntrySource.sales: return 'مبيعات';
      case EntrySource.purchases: return 'مشتريات/مصروفات';
      case EntrySource.payroll: return 'رواتب';
      case EntrySource.depreciation: return 'إهلاك';
      case EntrySource.receipt: return 'سند قبض';
      case EntrySource.payment: return 'سند صرف';
      case EntrySource.inventory: return 'تسويات المخزون';
      case EntrySource.deferral: return 'مؤجلات';
      case EntrySource.revaluation: return 'إعادة تقييم';
      case EntrySource.intercompany: return 'بين الشركات';
      case EntrySource.bankReconciliation: return 'تسوية بنكية';
      case EntrySource.recurring: return 'قيد دوري';
      case EntrySource.yearEndClosing: return 'إقفال سنوي';
      case EntrySource.assetDisposal: return 'تخلص من أصل';
    }
  }

  Color _getStatusColor(EntryStatus status) {
    switch (status) {
      case EntryStatus.draft: return Colors.grey;
      case EntryStatus.pendingApproval: return Colors.orange;
      case EntryStatus.approved: return Colors.blue;
      case EntryStatus.posted: return Colors.green;
      case EntryStatus.cancelled: return Colors.red;
    }
  }
}