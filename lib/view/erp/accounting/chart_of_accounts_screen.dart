import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import 'account_details_screen.dart';

import '../erp_shared_widgets.dart';

class ChartOfAccountsScreen extends StatefulWidget {
  final void Function(Account account)? onSelectAccount;
  const ChartOfAccountsScreen({super.key, this.onSelectAccount});

  @override
  State<ChartOfAccountsScreen> createState() => _ChartOfAccountsScreenState();
}

class _ChartOfAccountsScreenState extends State<ChartOfAccountsScreen> {
  bool _isTreeView = true;
  String _searchQuery = '';
  AccountType? _selectedTypeFilter;

  @override
  Widget build(BuildContext context) {
    final accProv = Provider.of<AccountingProvider>(context);
    final allAccounts = accProv.accounts;
    final normQ = _searchQuery.trim().toLowerCase();

    final filteredAccounts = allAccounts.where((acc) {
      final matchesSearch = normQ.isEmpty ||
          acc.nameAr.toLowerCase().contains(normQ) ||
          acc.code.toLowerCase().contains(normQ) ||
          acc.nameEn.toLowerCase().contains(normQ);
      final matchesType = _selectedTypeFilter == null || acc.accountType == _selectedTypeFilter;
      return matchesSearch && matchesType;
    }).toList();

    // Include ancestor group accounts so filtered leaves still appear in Tree View
    final treeVisibleIds = <String>{};
    for (final acc in filteredAccounts) {
      treeVisibleIds.add(acc.id);
      String? pId = acc.parentId;
      int guard = 0;
      while (pId != null && guard < 10) {
        treeVisibleIds.add(pId);
        final parent = accProv.getAccountById(pId);
        pId = parent?.parentId;
        guard++;
      }
    }
    final treeAccounts = allAccounts.where((a) => treeVisibleIds.contains(a.id)).toList();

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
                  // HEADER & ACTION BUTTONS
                  // ─────────────────────────────────────────────────────────────────
                  _buildHeader(context, accProv, isDesktop, isTablet, isMobile, headerFontSize, cardPadding),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // SEARCH & TOGGLE VIEW BAR
                  // ─────────────────────────────────────────────────────────────────
                  _buildSearchAndFilterBar(isDesktop, isTablet, isMobile, cardPadding),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // TREE OR TABLE VIEW - RESPONSIVE
                  // ─────────────────────────────────────────────────────────────────
                  if (_isTreeView)
                    _buildTreeView(treeAccounts, cardPadding, isDesktop)
                  else
                    _buildTableView(filteredAccounts, accProv, cardPadding, isDesktop, isTablet, isMobile),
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
                  child: const Icon(Icons.account_tree_outlined, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'دليل الحسابات (Chart of Accounts)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      'الشجرة المحاسبية القياسية المصنفة (أصول، التزامات، حقوق ملكية، إيرادات، مصروفات)',
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                    ),
                  ],
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddAccountDialog(context, accProv),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('إضافة حساب جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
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
                    child: const Icon(Icons.account_tree_outlined, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'دليل الحسابات (Chart of Accounts)',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        const Text(
                          'الشجرة المحاسبية القياسية المصنفة',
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
              onPressed: () => _showAddAccountDialog(context, accProv),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('إضافة حساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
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
                  child: const Icon(Icons.account_tree_outlined, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'دليل الحسابات (Chart of Accounts)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      'الشجرة المحاسبية القياسية المصنفة',
                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showAddAccountDialog(context, accProv),
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('إضافة حساب جديد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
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

  Widget _buildSearchAndFilterBar(bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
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
              flex: 3,
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'بحث باسم الحساب أو الكود الرقمي...',
                  hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textGray),
                  fillColor: const Color(0xFFF8FAFC),
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Type Filter
            SizedBox(
              width: 200,
              child: DropdownButton<AccountType?>(
                isExpanded: true,
                value: _selectedTypeFilter,
                hint: const Text('جميع التصنيفات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                underline: const SizedBox.shrink(),
                items: [
                  const DropdownMenuItem(value: null, child: Text('جميع التصنيفات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                  ...AccountType.values.map((t) => DropdownMenuItem(value: t, child: Text(_getAccountTypeName(t), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)))),
                ],
                onChanged: (val) => setState(() => _selectedTypeFilter = val),
              ),
            ),
            const SizedBox(width: 12),
            // Toggle Tree / Table View
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, icon: Icon(Icons.account_tree, size: 16), label: Text('عرض شجري', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                ButtonSegment(value: false, icon: Icon(Icons.table_chart, size: 16), label: Text('عرض جدول', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
              ],
              selected: {_isTreeView},
              onSelectionChanged: (set) => setState(() => _isTreeView = set.first),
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
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'بحث باسم الحساب أو الكود...',
                      hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                      prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textGray),
                      fillColor: const Color(0xFFF8FAFC),
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 160,
                  child: DropdownButton<AccountType?>(
                    isExpanded: true,
                    value: _selectedTypeFilter,
                    hint: const Text('التصنيف', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('الكل', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5))),
                      ...AccountType.values.map((t) => DropdownMenuItem(value: t, child: Text(_getAccountTypeName(t), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)))),
                    ],
                    onChanged: (val) => setState(() => _selectedTypeFilter = val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, icon: Icon(Icons.account_tree, size: 16), label: Text('شجري', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                ButtonSegment(value: false, icon: Icon(Icons.table_chart, size: 16), label: Text('جدول', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
              ],
              selected: {_isTreeView},
              onSelectionChanged: (set) => setState(() => _isTreeView = set.first),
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
                hintText: 'بحث باسم الحساب أو الكود...',
                hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textGray),
                fillColor: const Color(0xFFF8FAFC),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButton<AccountType?>(
              isExpanded: true,
              value: _selectedTypeFilter,
              hint: const Text('جميع التصنيفات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem(value: null, child: Text('جميع التصنيفات', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12))),
                ...AccountType.values.map((t) => DropdownMenuItem(value: t, child: Text(_getAccountTypeName(t), style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)))),
              ],
              onChanged: (val) => setState(() => _selectedTypeFilter = val),
            ),
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, icon: Icon(Icons.account_tree, size: 16), label: Text('شجري', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                ButtonSegment(value: false, icon: Icon(Icons.table_chart, size: 16), label: Text('جدول', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
              ],
              selected: {_isTreeView},
              onSelectionChanged: (set) => setState(() => _isTreeView = set.first),
            ),
          ],
        ),
      );
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // TREE VIEW
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildTreeView(List<Account> accounts, double cardPadding, bool isDesktop) {
    final rootAccounts = accounts.where((a) => a.parentId == null || a.level == 1).toList();

    if (isDesktop) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rootAccounts.length,
          itemBuilder: (context, index) {
            final root = rootAccounts[index];
            final children = accounts.where((a) => a.parentId == root.id).toList();

            return Card(
              elevation: 0,
              color: const Color(0xFFF8FAFC),
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFE2E8F0))),
              child: ExpansionTile(
                initiallyExpanded: true,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: _getTypeColor(root.accountType).withValues(alpha: 0.1),
                  child: Text(root.code, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold, color: _getTypeColor(root.accountType))),
                ),
                title: Row(
                  children: [
                    Flexible(child: Text(root.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark), overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 8),
                    Text('(${root.nameEn})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                  ],
                ),
                subtitle: Text('الرصيد الإجمالي: ${root.balance.toStringAsFixed(2)} ر.س | ${root.nature == AccountNature.debit ? "طبيعة مدينة" : "طبيعة دائنة"}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                trailing: IconButton(
                  icon: const Icon(Icons.open_in_new, size: 18, color: AppColors.primary),
                  tooltip: 'فتح كشف الحساب',
                  onPressed: () => widget.onSelectAccount?.call(root),
                ),
                children: children.map((childAcc) => _buildTreeChildNode(childAcc, accounts)).toList(),
              ),
            );
          },
        ),
      );
    } else {
      return Column(
        children: rootAccounts.map((root) {
          final children = accounts.where((a) => a.parentId == root.id).toList();
          return Card(
            elevation: 0,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFE2E8F0))),
            child: ExpansionTile(
              initiallyExpanded: true,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: _getTypeColor(root.accountType).withValues(alpha: 0.1),
                child: Text(root.code, style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold, color: _getTypeColor(root.accountType))),
              ),
              title: Row(
                children: [
                  Flexible(child: Text(root.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark))),
                  const SizedBox(width: 8),
                  Text('(${root.nameEn})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                ],
              ),
              subtitle: Text('الرصيد: ${root.balance.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10)),
              trailing: IconButton(
                icon: const Icon(Icons.open_in_new, size: 18, color: AppColors.primary),
                tooltip: 'فتح كشف الحساب',
                onPressed: () => widget.onSelectAccount?.call(root),
              ),
              children: children.map((childAcc) => _buildTreeChildNode(childAcc, accounts)).toList(),
            ),
          );
        }).toList(),
      );
    }
  }

  Widget _buildTreeChildNode(Account acc, List<Account> allAccounts) {
    final subChildren = allAccounts.where((a) => a.parentId == acc.id).toList();

    if (subChildren.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(right: 24, left: 12, bottom: 4),
        child: ExpansionTile(
          title: Text('${acc.code} - ${acc.nameAr}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold)),
          subtitle: Text('الرصيد: ${acc.balance.toStringAsFixed(2)} ر.س', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
          trailing: IconButton(
            icon: const Icon(Icons.read_more, size: 18, color: AppColors.primary),
            onPressed: () => widget.onSelectAccount?.call(acc),
          ),
          children: subChildren.map((sub) => _buildTreeChildNode(sub, allAccounts)).toList(),
        ),
      );
    }
    return _buildLeafTile(acc);
  }

  Widget _buildLeafTile(Account acc) {
    return Container(
      margin: const EdgeInsets.only(right: 36, left: 16, bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                  child: Text(acc.code, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                ),
                const SizedBox(width: 10),
                Flexible(child: Text(acc.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12), overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
          Row(
            children: [
              Text('${acc.balance.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: acc.balance >= 0 ? Colors.green : Colors.red)),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.receipt_long, size: 16, color: AppColors.primary),
                tooltip: 'دفتر الأستاذ',
                onPressed: () => widget.onSelectAccount?.call(acc),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // TABLE VIEW - RESPONSIVE
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildTableView(List<Account> accounts, AccountingProvider accProv, double cardPadding, bool isDesktop, bool isTablet, bool isMobile) {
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
              DataColumn(label: Text('الكود الرقمي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('اسم الحساب العربي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الاسم الإنجليزي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('نوع الحساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الطبيعة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الرصيد الحالي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            ],
            rows: accounts.map((acc) {
              return DataRow(
                cells: [
                  DataCell(Text(acc.code, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                  DataCell(Text(acc.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataCell(Text(acc.nameEn, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: _getTypeColor(acc.accountType).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                      child: Text(_getAccountTypeName(acc.accountType), style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: _getTypeColor(acc.accountType))),
                    ),
                  ),
                  DataCell(Text(acc.nature == AccountNature.debit ? 'مدين' : 'دائن', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  DataCell(Text('${acc.balance.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: acc.balance >= 0 ? Colors.black : Colors.red))),
                  DataCell(
                    Switch(
                      value: acc.isActive,
                      activeThumbColor: AppColors.primary,
                      onChanged: (_) => accProv.toggleAccountStatus(acc.id),
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primary),
                          tooltip: 'كشف الحساب',
                          onPressed: () {
                            if (widget.onSelectAccount != null) {
                              widget.onSelectAccount!(acc);
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AccountDetailsScreen(account: acc),
                                ),
                              );
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                          tooltip: 'حذف الحساب',
                          onPressed: acc.balance == 0.0 && !acc.isGroup
                              ? () => _confirmDeleteAccount(context, accProv, acc)
                              : null,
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
      // Tablet: Horizontal scroll but with fewer columns visible, or card-based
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
              DataColumn(label: Text('الكود', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('النوع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الطبيعة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الرصيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('إجراءات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
            ],
            rows: accounts.map((acc) {
              return DataRow(
                cells: [
                  DataCell(Text(acc.code, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold))),
                  DataCell(Text('${acc.nameAr} (${acc.nameEn})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10), overflow: TextOverflow.ellipsis)),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: _getTypeColor(acc.accountType).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                      child: Text(_getAccountTypeName(acc.accountType), style: TextStyle(fontFamily: 'TajawalM', fontSize: 9, color: _getTypeColor(acc.accountType))),
                    ),
                  ),
                  DataCell(Text(acc.nature == AccountNature.debit ? 'مدين' : 'دائن', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                  DataCell(Text('${acc.balance.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold, color: acc.balance >= 0 ? Colors.black : Colors.red))),
                  DataCell(
                    Switch(
                      value: acc.isActive,
                      activeThumbColor: AppColors.primary,
                      onChanged: (_) => accProv.toggleAccountStatus(acc.id),
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.visibility_outlined, size: 16, color: AppColors.primary),
                          tooltip: 'كشف الحساب',
                          onPressed: () {
                            if (widget.onSelectAccount != null) {
                              widget.onSelectAccount!(acc);
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AccountDetailsScreen(account: acc),
                                ),
                              );
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                          tooltip: 'حذف الحساب',
                          onPressed: acc.balance == 0.0 && !acc.isGroup
                              ? () => _confirmDeleteAccount(context, accProv, acc)
                              : null,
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
      if (accounts.isEmpty) {
        return Container(
          padding: EdgeInsets.all(cardPadding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Center(
            child: Text('لا توجد حسابات تطابق البحث', style: TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textGray)),
          ),
        );
      }
      return Column(
        children: accounts.map((acc) => _buildAccountCard(acc, accProv, cardPadding)).toList(),
      );
    }
  }

  Widget _buildAccountCard(Account acc, AccountingProvider accProv, double cardPadding) {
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
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                        child: Text(acc.code, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(acc.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark), overflow: TextOverflow.ellipsis),
                            Text(acc.nameEn, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: _getTypeColor(acc.accountType).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text(_getAccountTypeName(acc.accountType), style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: _getTypeColor(acc.accountType))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                  child: Text(acc.nature == AccountNature.debit ? 'مدين' : 'دائن', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.textGray)),
                ),
                const SizedBox(width: 10),
                Text('${acc.balance.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: acc.balance >= 0 ? Colors.green : Colors.red)),
                const Spacer(),
                Switch(
                  value: acc.isActive,
                  activeThumbColor: AppColors.primary,
                  onChanged: (_) => accProv.toggleAccountStatus(acc.id),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.visibility_outlined, size: 20, color: AppColors.primary),
                  tooltip: 'كشف الحساب',
                  onPressed: () {
                    if (widget.onSelectAccount != null) {
                      widget.onSelectAccount!(acc);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AccountDetailsScreen(account: acc),
                        ),
                      );
                    }
                  },
                ),
                if (acc.balance == 0.0 && !acc.isGroup)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                    tooltip: 'حذف الحساب',
                    onPressed: () => _confirmDeleteAccount(context, accProv, acc),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context, AccountingProvider accProv, Account acc) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد حذف الحساب', style: TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
          content: Text('هل تريد حذف الحساب "${acc.code} - ${acc.nameAr}"؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                try {
                  accProv.deleteAccount(acc.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✓ تم حذف الحساب بنجاح'), backgroundColor: Colors.green),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAccountDialog(BuildContext context, AccountingProvider accProv) {
    final codeCtrl = TextEditingController();
    final nameArCtrl = TextEditingController();
    final nameEnCtrl = TextEditingController();
    AccountType selectedType = AccountType.asset;
    AccountNature selectedNature = AccountNature.debit;
    final groupAccounts = accProv.accounts.where((a) => a.isGroup).toList();
    String? parentId = groupAccounts.isNotEmpty ? groupAccounts.first.id : null;
    bool isGroup = false;

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [codeCtrl, nameArCtrl, nameEnCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setDlgState) => AlertDialog(
            title: const Text('إضافة حساب جديد للشجرة المحاسبية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'الكود الرقمي (مثال: 11104)', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: nameArCtrl, decoration: const InputDecoration(labelText: 'اسم الحساب باللغة العربية', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: nameEnCtrl, decoration: const InputDecoration(labelText: 'اسم الحساب باللغة الإنجليزية', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  if (groupAccounts.isNotEmpty) ...[
                    DropdownButtonFormField<String?>(
                      initialValue: parentId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'الحساب الأب (المجموعة)', border: OutlineInputBorder()),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('حساب رئيسي (مستوى 1)')),
                        ...groupAccounts.map((g) => DropdownMenuItem<String?>(
                              value: g.id,
                              child: Text('${g.code} - ${g.nameAr}', overflow: TextOverflow.ellipsis),
                            )),
                      ],
                      onChanged: (v) => setDlgState(() => parentId = v),
                    ),
                    const SizedBox(height: 10),
                  ],
                  DropdownButtonFormField<AccountType>(
                    initialValue: selectedType,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'تصنيف الحساب الرئيسي', border: OutlineInputBorder()),
                    items: AccountType.values.map((t) => DropdownMenuItem(value: t, child: Text(_getAccountTypeName(t)))).toList(),
                    onChanged: (v) => setDlgState(() => selectedType = v!),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<AccountNature>(
                    initialValue: selectedNature,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'طبيعة الحساب (مدين / دائن)', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: AccountNature.debit, child: Text('مدين (Debit)')),
                      DropdownMenuItem(value: AccountNature.credit, child: Text('دائن (Credit)')),
                    ],
                    onChanged: (v) => setDlgState(() => selectedNature = v!),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isGroup,
                    title: const Text('حساب مجموعة (يحتوي على حسابات فرعية)', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                    onChanged: (v) => setDlgState(() => isGroup = v ?? false),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
              ElevatedButton(
                onPressed: () {
                  final code = codeCtrl.text.trim();
                  final nameAr = nameArCtrl.text.trim();
                  final nameEn = nameEnCtrl.text.trim();
                  if (code.isEmpty || nameAr.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('يرجى إدخال الكود الرقمي واسم الحساب'), backgroundColor: Colors.red),
                    );
                    return;
                  }
                  final parent = parentId != null ? accProv.getAccountById(parentId!) : null;
                  try {
                    accProv.addAccount(
                      Account(
                        id: UniqueIdGenerator.next('ACC'),
                        code: code,
                        nameAr: nameAr,
                        nameEn: nameEn.isEmpty ? nameAr : nameEn,
                        parentId: parentId,
                        accountType: selectedType,
                        level: parent != null ? parent.level + 1 : 1,
                        nature: selectedNature,
                        isGroup: isGroup,
                      ),
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('✓ تم إضافة الحساب بنجاح'), backgroundColor: Colors.green),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
                    );
                  }
                },
                child: const Text('حفظ الحساب', style: TextStyle(fontFamily: 'TajawalM')),
              ),
            ],
          ),
        ),
      )),
    );
  }

  String _getAccountTypeName(AccountType type) {
    switch (type) {
      case AccountType.asset: return 'أصول (Assets)';
      case AccountType.liability: return 'التزامات (Liabilities)';
      case AccountType.equity: return 'حقوق ملكية (Equity)';
      case AccountType.revenue: return 'إيرادات (Revenues)';
      case AccountType.cogs: return 'تكلفة المبيعات (COGS)';
      case AccountType.expense: return 'مصروفات (Expenses)';
    }
  }

  Color _getTypeColor(AccountType type) {
    switch (type) {
      case AccountType.asset: return Colors.green;
      case AccountType.liability: return Colors.red;
      case AccountType.equity: return Colors.purple;
      case AccountType.revenue: return Colors.teal;
      case AccountType.cogs: return Colors.orange;
      case AccountType.expense: return Colors.blue;
    }
  }
}