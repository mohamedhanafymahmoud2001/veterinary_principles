import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/accounting_models.dart';
import '../../../prov/accounting_provider.dart';
import '../../../prov/financial_provider.dart';

import '../erp_shared_widgets.dart';

class VouchersScreen extends StatefulWidget {
  final VoucherType initialType;
  const VouchersScreen({super.key, this.initialType = VoucherType.receipt});

  @override
  State<VouchersScreen> createState() => _VouchersScreenState();
}

class _VouchersScreenState extends State<VouchersScreen> {
  late VoucherType _activeType;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _activeType = widget.initialType;
  }

  @override
  void didUpdateWidget(covariant VouchersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialType != widget.initialType) {
      setState(() => _activeType = widget.initialType);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accProv = Provider.of<AccountingProvider>(context);
    final q = _searchQuery.trim().toLowerCase();
    final vouchers = accProv.vouchers.where((v) {
      final matchesType = v.type == _activeType;
      final matchesSearch = q.isEmpty ||
          v.partyName.toLowerCase().contains(q) ||
          v.voucherNumber.toLowerCase().contains(q) ||
          v.statement.toLowerCase().contains(q);
      return matchesType && matchesSearch;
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
                  // TOGGLE RECEIPT VS PAYMENT
                  // ─────────────────────────────────────────────────────────────────
                  _buildToggleAndSearchBar(isDesktop, isTablet, isMobile, cardPadding),
                  const SizedBox(height: 16),

                  // ─────────────────────────────────────────────────────────────────
                  // VOUCHERS TABLE - RESPONSIVE
                  // ─────────────────────────────────────────────────────────────────
                  _buildVouchersTable(context, vouchers, accProv, isDesktop, isTablet, isMobile, cardPadding),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double headerFontSize, double cardPadding) {
    final icon = _activeType == VoucherType.receipt ? Icons.file_download_outlined : Icons.file_upload_outlined;
    final headerColor = _activeType == VoucherType.receipt ? Colors.green : Colors.redAccent;
    final buttonText = _activeType == VoucherType.receipt ? 'إصدار سند قبض جديد' : 'إصدار سند صرف جديد';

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
                    color: headerColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: headerColor, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _activeType == VoucherType.receipt ? 'سندات القبض (Receipt Vouchers)' : 'سندات الصرف (Payment Vouchers)',
                      style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const Text(
                      'تسجيل القبض والصرف وتحديث أرصدة العملاء والموردين والخزينة تلقائياً بالقيود المزدوجة',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                    ),
                  ],
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddVoucherDialog(context, accProv),
              icon: const Icon(Icons.add, size: 18),
              label: Text(buttonText, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
              style: ElevatedButton.styleFrom(
                backgroundColor: headerColor,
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
                      color: headerColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: headerColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _activeType == VoucherType.receipt ? 'سندات القبض (Receipt Vouchers)' : 'سندات الصرف (Payment Vouchers)',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        const Text(
                          'تسجيل القبض والصرف وتحديث الأرصدة تلقائياً',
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
              onPressed: () => _showAddVoucherDialog(context, accProv),
              icon: const Icon(Icons.add, size: 18),
              label: Text(buttonText, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: headerColor,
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
                    color: headerColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: headerColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _activeType == VoucherType.receipt ? 'سندات القبض (Receipt Vouchers)' : 'سندات الصرف (Payment Vouchers)',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: headerFontSize, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      const Text(
                        'تسجيل القبض والصرف وتحديث الأرصدة تلقائياً',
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
                onPressed: () => _showAddVoucherDialog(context, accProv),
                icon: const Icon(Icons.add, size: 18),
                label: Text(buttonText, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: headerColor,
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

  Widget _buildToggleAndSearchBar(bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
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
            SegmentedButton<VoucherType>(
              segments: const [
                ButtonSegment(value: VoucherType.receipt, icon: Icon(Icons.download, size: 16), label: Text('سندات القبض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                ButtonSegment(value: VoucherType.payment, icon: Icon(Icons.upload, size: 16), label: Text('سندات الصرف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
              ],
              selected: {_activeType},
              onSelectionChanged: (set) => setState(() => _activeType = set.first),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: 'بحث باسم الطرف، رقم السند، أو البيان...',
                  hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                  prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                  fillColor: const Color(0xFFF8FAFC),
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                ),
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          children: [
            SegmentedButton<VoucherType>(
              segments: const [
                ButtonSegment(value: VoucherType.receipt, icon: Icon(Icons.download, size: 16), label: Text('قبض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
                ButtonSegment(value: VoucherType.payment, icon: Icon(Icons.upload, size: 16), label: Text('صرف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11))),
              ],
              selected: {_activeType},
              onSelectionChanged: (set) => setState(() => _activeType = set.first),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'بحث باسم الطرف، رقم السند، أو البيان...',
                hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                fillColor: const Color(0xFFF8FAFC),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          children: [
            SegmentedButton<VoucherType>(
              segments: const [
                ButtonSegment(value: VoucherType.receipt, icon: Icon(Icons.download, size: 16), label: Text('قبض', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                ButtonSegment(value: VoucherType.payment, icon: Icon(Icons.upload, size: 16), label: Text('صرف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
              ],
              selected: {_activeType},
              onSelectionChanged: (set) => setState(() => _activeType = set.first),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'بحث باسم الطرف، رقم السند، أو البيان...',
                hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textGray),
                fillColor: const Color(0xFFF8FAFC),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildVouchersTable(BuildContext context, List<FinancialVoucher> vouchers, AccountingProvider accProv, bool isDesktop, bool isTablet, bool isMobile, double cardPadding) {
    if (vouchers.isEmpty) {
      return Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Center(
          child: Text(
            'لا توجد سندات مسجلة في هذا القسم حالياً',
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
              DataColumn(label: Text('رقم السند', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('اسم الطرف (العميل/المورد)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('المبلغ الإجمالي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('طريقة الدفع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحساب المستخدم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('البيان والوصف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحالة والقيد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
            ],
            rows: vouchers.map((v) {
              return DataRow(
                cells: [
                  DataCell(Text(v.voucherNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary))),
                  DataCell(Text('${v.date.year}-${v.date.month.toString().padLeft(2, '0')}-${v.date.day.toString().padLeft(2, '0')}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  DataCell(Text(v.partyName, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12))),
                  DataCell(Text('${v.amount.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: v.type == VoucherType.receipt ? Colors.green : Colors.red))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                      child: Text(v.paymentMethod, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10)),
                    ),
                  ),
                  DataCell(Text(v.accountUsed, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  DataCell(Text(v.statement, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                      child: const Text('معتمد ومرحل تلقائياً', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.green)),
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
              DataColumn(label: Text('رقم السند', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الطرف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('المبلغ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الدفع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحساب', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
            ],
            rows: vouchers.map((v) {
              return DataRow(
                cells: [
                  DataCell(Text(v.voucherNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary))),
                  DataCell(Text('${v.date.year}-${v.date.month.toString().padLeft(2, '0')}-${v.date.day.toString().padLeft(2, '0')}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10))),
                  DataCell(Text(v.partyName, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 10), overflow: TextOverflow.ellipsis)),
                  DataCell(Text('${v.amount.toStringAsFixed(2)} ر.س', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, fontWeight: FontWeight.bold, color: v.type == VoucherType.receipt ? Colors.green : Colors.red))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
                      child: Text(v.paymentMethod, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 9)),
                    ),
                  ),
                  DataCell(Text(v.accountUsed, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10), overflow: TextOverflow.ellipsis)),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                      child: const Text('مرحل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 9, color: Colors.green)),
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
        children: vouchers.map((v) => _buildVoucherCard(v, accProv, cardPadding)).toList(),
      );
    }
  }

  Widget _buildVoucherCard(FinancialVoucher v, AccountingProvider accProv, double cardPadding) {
    final isReceipt = v.type == VoucherType.receipt;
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
                      child: Text(v.voucherNumber, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isReceipt ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isReceipt ? 'سند قبض' : 'سند صرف',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: isReceipt ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${v.date.year}-${v.date.month.toString().padLeft(2, '0')}-${v.date.day.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: AppColors.textGray),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    v.partyName,
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined, size: 14, color: AppColors.textGray),
                      const SizedBox(width: 4),
                      Text(v.paymentMethod, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.account_balance_outlined, size: 14, color: AppColors.textGray),
                      const SizedBox(width: 4),
                      Flexible(child: Text(v.accountUsed, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${v.amount.toStringAsFixed(2)} ر.س',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isReceipt ? Colors.green : Colors.red,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: const Text('معتمد', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.green)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              v.statement,
              style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddVoucherDialog(BuildContext context, AccountingProvider accProv) {
    final partyCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final statementCtrl = TextEditingController();

    final cashBankAccounts = accProv.accounts
        .where((a) => !a.isGroup && a.isActive && (a.code.startsWith('111') || a.code.startsWith('112')))
        .toList();
    if (cashBankAccounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد حسابات خزائن أو بنوك نشطة متاحة'), backgroundColor: Colors.red),
      );
      partyCtrl.dispose();
      amountCtrl.dispose();
      statementCtrl.dispose();
      return;
    }

    Account selectedAccount = cashBankAccounts.firstWhere(
      (a) => a.code == '11101',
      orElse: () => cashBankAccounts.first,
    );
    String partyType = _activeType == VoucherType.receipt ? 'عميل' : 'مورد';
    final partyTypes = _activeType == VoucherType.receipt
        ? const ['عميل', 'عميل VIP', 'إيراد نقدي']
        : const ['مورد', 'موظف', 'مصروف'];

    showDialog(
      context: context,
      builder: (ctx) => ErpManagedControllers(controllers: [partyCtrl, amountCtrl, statementCtrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: Text(_activeType == VoucherType.receipt ? 'إصدار سند قبض جديد' : 'إصدار سند صرف جديد', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: partyType,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'تصنيف الطرف', border: OutlineInputBorder()),
                    items: partyTypes.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                    onChanged: (v) => setDialogState(() => partyType = v ?? partyType),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: partyCtrl, decoration: InputDecoration(labelText: _activeType == VoucherType.receipt ? 'اسم العميل / المقبوض منه' : 'اسم المورد / المدفوع له', border: const OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ الإجمالي (ر.س)', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<Account>(
                    initialValue: selectedAccount,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'الخزينة أو البنك المستخدم', border: OutlineInputBorder()),
                    items: cashBankAccounts
                        .map((a) => DropdownMenuItem(value: a, child: Text('${a.code} - ${a.nameAr}', overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (v) => setDialogState(() => selectedAccount = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: statementCtrl, decoration: const InputDecoration(labelText: 'البيان والوصف المحاسبي', border: OutlineInputBorder())),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  final amt = SafeCast.roundMoney(SafeCast.toDouble(amountCtrl.text));
                  final partyName = partyCtrl.text.trim();
                  if (partyName.isEmpty || amt <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('يرجى إدخال اسم الطرف ومبلغ أكبر من الصفر'), backgroundColor: Colors.red),
                    );
                    return;
                  }
                  try {
                    if (accProv.isPeriodClosed(DateTime.now())) {
                      throw Exception('الفترة المحاسبية الحالية مغلقة — لا يمكن إنشاء سند جديد');
                    }
                    final isBank = selectedAccount.nameAr.contains('بنك') || selectedAccount.nameAr.contains('مصرف');
                    final stmt = statementCtrl.text.trim().isNotEmpty
                        ? statementCtrl.text.trim()
                        : (_activeType == VoucherType.receipt ? 'مقبوضات من $partyName' : 'مدفوعات إلى $partyName');
                    final finProv = Provider.of<FinancialProvider>(context, listen: false);
                    final voucherNo = UniqueIdGenerator.next(_activeType == VoucherType.receipt ? 'REC' : 'PAY');
                    // Execute FinancialProvider FIRST so insufficient balance aborts cleanly
                    if (_activeType == VoucherType.receipt) {
                      finProv.addReceiptVoucher(
                        account: selectedAccount.nameAr,
                        amount: amt,
                        party: partyName,
                        notes: stmt,
                      );
                    } else if (partyType == 'مورد' &&
                        finProv.supplierTransactions.any((s) => s['supplierName']?.toString().trim() == partyName)) {
                      finProv.recordSupplierPayment(
                        billId: voucherNo,
                        supplierName: partyName,
                        amount: amt,
                        accountUsed: selectedAccount.nameAr,
                      );
                    } else {
                      finProv.addPaymentVoucher(
                        account: selectedAccount.nameAr,
                        amount: amt,
                        party: partyName,
                        notes: stmt,
                      );
                    }
                    accProv.addVoucher(
                      FinancialVoucher(
                        id: UniqueIdGenerator.next('VOU'),
                        voucherNumber: voucherNo,
                        type: _activeType,
                        partyName: partyName,
                        partyType: partyType,
                        amount: amt,
                        paymentMethod: isBank ? 'تحويل بنكي' : 'خزينة',
                        accountUsed: selectedAccount.nameAr,
                        accountId: selectedAccount.id,
                        date: DateTime.now(),
                        statement: stmt,
                        createdBy: 'المحاسب المسؤول',
                      ),
                    );
                    Navigator.pop(ctx);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('خطأ: ${e.toString().replaceAll("Exception: ", "")}'), backgroundColor: Colors.red),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: _activeType == VoucherType.receipt ? Colors.green : Colors.redAccent),
                child: const Text('اعتماد وترحيل السند'),
              ),
            ],
          ),
        ),
      )),
    );
  }
}