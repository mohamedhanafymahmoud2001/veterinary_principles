import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/financial_provider.dart';

class SupplierLedgerScreen extends StatefulWidget {
  const SupplierLedgerScreen({super.key});

  @override
  State<SupplierLedgerScreen> createState() => _SupplierLedgerScreenState();
}

class _SupplierLedgerScreenState extends State<SupplierLedgerScreen> {
  int _selectedSupplierIdx = 0;

  @override
  Widget build(BuildContext context) {
    final finProv = Provider.of<FinancialProvider>(context);
    final supplierDataList = finProv.supplierTransactions;
    final selectedSupplier = supplierDataList[_selectedSupplierIdx];
    final transactions = selectedSupplier['transactions'] as List;

    final double totalBalance = transactions.isNotEmpty ? (transactions.last['balance'] as num).toDouble() : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '7. كشف حساب الموردين (Suppliers Ledger)',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'متابعة حركات فواتير الشراء، الدفعات المسددة، المرتجعات والرصيد المستحق للموردين',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('طباعة كشف حساب ${selectedSupplier['supplierName']}...')),
                    );
                  },
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: const Text('طباعة كشف الحساب', style: TextStyle(fontFamily: 'TajawalM')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Supplier Selector Card & Current Balance Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_shipping_rounded, color: AppColors.primary, size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('اختر المورد لاستعراض كشف الحساب:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                        const SizedBox(height: 4),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _selectedSupplierIdx,
                            isExpanded: true,
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textDark, fontWeight: FontWeight.bold),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedSupplierIdx = val);
                            },
                            items: supplierDataList.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final item = entry.value;
                              return DropdownMenuItem<int>(
                                value: idx,
                                child: Text('${item['supplierName']} (${item['company']})'),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 45, color: Colors.grey.shade300, margin: const EdgeInsets.symmetric(horizontal: 16)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('رصيد المستحقات الحالية:', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                      const SizedBox(height: 2),
                      Text(
                        '${totalBalance.toStringAsFixed(2)} ر.س',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: totalBalance > 0 ? Colors.red.shade700 : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Account Statement Ledger Table (فواتير الشراء، الدفعات، المرتجعات، والرصيد كما في الصفحة 7)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Row(
                      children: const [
                        Expanded(flex: 1, child: Text('التاريخ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 2, child: Text('نوع الحركة / السند', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('رقم الرقم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('فاتورة شراء (+)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('دفعة / سداد (-)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('مرتجع (-)', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                        Expanded(flex: 1, child: Text('الرصيد المتبقي', textAlign: TextAlign.end, style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),

                  // Rows
                  ...transactions.map((tx) {
                    final String date = tx['date'] ?? '';
                    final String type = tx['type'] ?? '';
                    final String id = tx['id'] ?? '';
                    final double credit = (tx['credit'] as num).toDouble();
                    final double debit = (tx['debit'] as num).toDouble();
                    final double balance = (tx['balance'] as num).toDouble();

                    final bool isInvoice = type == 'فاتورة شراء';
                    final bool isPayment = type == 'دفعة سداد';
                    final bool isReturn = type == 'مرتجع مشتريات';

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.grey.shade200))),
                      child: Row(
                        children: [
                          Expanded(flex: 1, child: Text(date, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5))),
                          Expanded(
                            flex: 2,
                            child: Row(
                              children: [
                                Icon(
                                  isInvoice ? Icons.receipt_long : (isPayment ? Icons.payments : Icons.keyboard_return),
                                  size: 16,
                                  color: isInvoice ? Colors.blue : (isPayment ? Colors.green : Colors.orange),
                                ),
                                const SizedBox(width: 6),
                                Text(type, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                              ],
                            ),
                          ),
                          Expanded(flex: 1, child: Text(id, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray))),
                          Expanded(
                            flex: 1,
                            child: Text(
                              isInvoice ? '${credit.toStringAsFixed(2)} ر.س' : '-',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.blue),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              isPayment ? '${debit.toStringAsFixed(2)} ر.س' : '-',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.green),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              isReturn ? '${debit.toStringAsFixed(2)} ر.س' : '-',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.orange),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${balance.toStringAsFixed(2)} ر.س',
                              textAlign: TextAlign.end,
                              style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
