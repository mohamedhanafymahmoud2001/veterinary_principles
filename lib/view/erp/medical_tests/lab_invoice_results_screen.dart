import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../models/lab_models.dart';
import '../../../prov/lab_provider.dart';

class LabInvoiceResultsScreen extends StatefulWidget {
  const LabInvoiceResultsScreen({super.key});

  @override
  State<LabInvoiceResultsScreen> createState() => _LabInvoiceResultsScreenState();
}

class _LabInvoiceResultsScreenState extends State<LabInvoiceResultsScreen> {
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'approved', 'pending'

  void _showPrintReportModal(BuildContext context, LabInvoiceLink invoice) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 880, maxHeight: 820),
            width: MediaQuery.of(context).size.width * 0.95,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Modal Top Bar Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: const [
                          Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 24),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'معاينة التقرير الطبي والفاتورة البيطرية المعتمدة للعميل',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('جاري إرسال التقرير والفاتورة إلى الطابعة...', style: TextStyle(fontFamily: 'TajawalM')),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          icon: const Icon(Icons.print_rounded, color: Colors.white, size: 16),
                          label: const Text('طباعة التقرير (PDF)', style: TextStyle(fontFamily: 'TajawalM', color: Colors.white)),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppColors.textGray),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),

                // Printable Certificate Layout
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Official Header
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.start,
                            spacing: 16,
                            runSpacing: 12,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.pets_rounded, color: Colors.white, size: 32),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: const [
                                      Text(
                                        'مختبر المبادئ البيطري',
                                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                                      ),
                                      Text('Al-Mabadi Veterinary Laboratory & LIS Center', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                      Text('الرياض، المملكة العربية السعودية | هاتف: 920000000', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'فاتورة خدمات مخبرية رقم: ${invoice.invoiceId}',
                                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text('تاريخ الفاتورة: ${invoice.date.toString().substring(0, 10)}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                  Text('العيادة المحيلة: ${invoice.referenceVetClinic ?? "مباشر"}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),
                          Container(height: 2, color: AppColors.primary),
                          const SizedBox(height: 16),

                          // 2. Owner & Animal Patient Information Grid
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isCardNarrow = constraints.maxWidth < 600;
                              if (isCardNarrow) {
                                return Column(
                                  children: [
                                    _buildOwnerBox(invoice),
                                    const SizedBox(height: 12),
                                    _buildAnimalBox(invoice),
                                  ],
                                );
                              }
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 5, child: _buildOwnerBox(invoice)),
                                  const SizedBox(width: 12),
                                  Expanded(flex: 7, child: _buildAnimalBox(invoice)),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          // 3. Financial Breakdown of Lab Tests
                          const Text(
                            'تفاصيل الفحوصات البيطرية وأسعار الفاتورة:',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          const SizedBox(height: 8),

                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 600),
                              child: Table(
                                border: TableBorder.all(color: Colors.grey.shade300, width: 1),
                                columnWidths: const {
                                  0: FlexColumnWidth(1),
                                  1: FlexColumnWidth(4),
                                  2: FlexColumnWidth(3),
                                  3: FlexColumnWidth(3),
                                  4: FlexColumnWidth(2),
                                  5: FlexColumnWidth(2),
                                },
                                children: [
                                  TableRow(
                                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08)),
                                    children: const [
                                      Padding(padding: EdgeInsets.all(8), child: Text('#', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('الفحص / الخدمة المخبرية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('الباركود / رمز العينة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('الجهاز المستخدم', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('الحالة', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                      Padding(padding: EdgeInsets.all(8), child: Text('السعر (ر.س)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                    ],
                                  ),
                                  ...invoice.labOrders.asMap().entries.map((entry) {
                                    final idx = entry.key + 1;
                                    final order = entry.value;
                                    return TableRow(
                                      children: [
                                        Padding(padding: const EdgeInsets.all(8), child: Text('$idx', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                                        Padding(padding: const EdgeInsets.all(8), child: Text(order.testCategory, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.textDark))),
                                        Padding(padding: const EdgeInsets.all(8), child: Text(order.barcode, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                                        Padding(padding: const EdgeInsets.all(8), child: Text(order.deviceName, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5))),
                                        Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Text(
                                            order.status == SampleStatus.approved ? 'معتمد ✅' : 'معلق ⏳',
                                            style: TextStyle(
                                              fontFamily: 'TajawalM',
                                              fontSize: 10.5,
                                              color: order.status == SampleStatus.approved ? Colors.green.shade800 : Colors.amber.shade900,
                                            ),
                                          ),
                                        ),
                                        Padding(padding: const EdgeInsets.all(8), child: Text('${order.testPrice} ر.س', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.bold))),
                                      ],
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Total summary row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    const Text('إجمالي الفاتورة المطلوب: ', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark)),
                                    Text(
                                      '${invoice.totalAmount} ر.س',
                                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 12),

                          // 4. Detailed Test Results & Parameter Tables
                          const Text(
                            'نتائج التحاليل البيطرية التفصيلية (Veterinary LIS Detailed Results):',
                            style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                          const SizedBox(height: 12),

                          ...invoice.labOrders.map((order) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Section title for each test
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 12,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          '📋 فحص: ${order.testCategory} - (${order.patientName})',
                                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                                        ),
                                        Text(
                                          'الطبيب البيطري المعالج: ${order.doctorName}',
                                          style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  if (order.results.isEmpty) ...[
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(6)),
                                      child: const Row(
                                        children: [
                                          Icon(Icons.hourglass_top_rounded, color: Colors.amber, size: 16),
                                          SizedBox(width: 8),
                                          Expanded(
                                            child: Text('نتائج هذا الفحص تحت المعالجة والجهاز لم يرسل البيانات بعد.', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.brown)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ] else ...[
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(minWidth: 550),
                                        child: Table(
                                          border: TableBorder.all(color: Colors.grey.shade300, width: 1),
                                          columnWidths: const {
                                            0: FlexColumnWidth(3),
                                            1: FlexColumnWidth(2),
                                            2: FlexColumnWidth(2),
                                            3: FlexColumnWidth(3),
                                            4: FlexColumnWidth(2),
                                          },
                                          children: [
                                            TableRow(
                                              decoration: BoxDecoration(color: Colors.grey.shade100),
                                              children: const [
                                                Padding(padding: EdgeInsets.all(8), child: Text('الفحص / Parameter', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                                Padding(padding: EdgeInsets.all(8), child: Text('النتيجة Result', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                                Padding(padding: EdgeInsets.all(8), child: Text('الوحدة Unit', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                                Padding(padding: EdgeInsets.all(8), child: Text('المعدل الطبيعي (للفصيلة)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                                Padding(padding: EdgeInsets.all(8), child: Text('الحالة Status', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, fontWeight: FontWeight.bold))),
                                              ],
                                            ),
                                            ...order.results.map((param) {
                                              final isHigh = param.status == ParameterStatus.high || param.status == ParameterStatus.critical;
                                              final isLow = param.status == ParameterStatus.low;

                                              return TableRow(
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.all(8),
                                                    child: Text('${param.nameAr} (${param.code})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textDark)),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.all(8),
                                                    child: Text(
                                                      param.value.toString(),
                                                      style: TextStyle(
                                                        fontFamily: 'TajawalM',
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.bold,
                                                        color: isHigh ? Colors.red.shade900 : (isLow ? Colors.amber.shade900 : AppColors.textDark),
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(padding: const EdgeInsets.all(8), child: Text(param.unit, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11))),
                                                  Padding(padding: const EdgeInsets.all(8), child: Text('${param.minRef} - ${param.maxRef}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray))),
                                                  Padding(
                                                    padding: const EdgeInsets.all(8),
                                                    child: Text(
                                                      isHigh ? 'مرتفع High ⬆' : (isLow ? 'منخفض Low ⬇' : 'طبيعي Normal'),
                                                      style: TextStyle(
                                                        fontFamily: 'TajawalM',
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.bold,
                                                        color: isHigh ? Colors.red.shade800 : (isLow ? Colors.amber.shade800 : Colors.green.shade800),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],

                                  if (order.pathologistNotes != null && order.pathologistNotes!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.amber.shade200)),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(Icons.medical_services_outlined, color: Colors.amber, size: 16),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'التشخيص والتعليق البيطري: ${order.pathologistNotes}',
                                              style: TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: Colors.brown.shade900),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }),

                          const SizedBox(height: 24),

                          // 5. Official Stamp & Signatures
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 16,
                            runSpacing: 12,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text('الطبيب البيطري المختبري المعتمد:', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.textDark)),
                                  SizedBox(height: 4),
                                  Text('د. طارق الحكيم - استشاري التحاليل البيطرية', style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  SizedBox(height: 2),
                                  Text('تاريخ الاعتماد الرقمي: 2026-08-18 10:45 AM', style: TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: AppColors.textGray)),
                                ],
                              ),

                              // Official Stamp Simulation
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.primary, width: 2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified_rounded, color: AppColors.primary, size: 28),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text('ختم الاعتماد البيطري الرسمي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                        Text('APPROVED VET LAB REPORT', style: TextStyle(fontFamily: 'TajawalR', fontSize: 9, color: AppColors.primary)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOwnerBox(LabInvoiceLink invoice) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.person_outline, size: 16, color: AppColors.primary),
              SizedBox(width: 6),
              Text('بيانات صاحب الحيوان / العميل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 8),
          Text('الاسم: ${invoice.customerName}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark)),
          const SizedBox(height: 4),
          Text('الجوال: ${invoice.customerPhone}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
          const SizedBox(height: 4),
          Text('حالة الفاتورة: ${invoice.paymentStatus ?? "مدفوعة"}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.green)),
        ],
      ),
    );
  }

  Widget _buildAnimalBox(LabInvoiceLink invoice) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.pets, size: 16, color: AppColors.primary),
              SizedBox(width: 6),
              Text('بيانات الحيوان المريض (Veterinary Patient)', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 8),
          if (invoice.labOrders.isNotEmpty && invoice.labOrders.first.patientInfo != null) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 4,
              children: [
                Text('اسم الحيوان: ${invoice.labOrders.first.patientInfo!.animalName}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark, fontWeight: FontWeight.bold)),
                Text('الفصيلة: ${invoice.labOrders.first.patientInfo!.species}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark)),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text('السلالة: ${invoice.labOrders.first.patientInfo!.breed}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                Text('العمر / الجنس: ${invoice.labOrders.first.patientInfo!.age} (${invoice.labOrders.first.patientInfo!.gender})', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
                Text('الوزن: ${invoice.labOrders.first.patientInfo!.weight}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray)),
              ],
            ),
            if (invoice.labOrders.first.patientInfo!.chipNumber != null) ...[
              const SizedBox(height: 4),
              Text('رقم الشريحة الإلكترونية (Microchip): ${invoice.labOrders.first.patientInfo!.chipNumber}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: AppColors.primary)),
            ],
          ] else ...[
            Text('اسم الحيوان: ${invoice.labOrders.isNotEmpty ? invoice.labOrders.first.patientName : "-"}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark)),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final invoices = labProv.invoices;

    final filtered = invoices.where((inv) {
      final query = _searchQuery.toLowerCase();
      final matchesSearch = inv.invoiceId.toLowerCase().contains(query) ||
          inv.customerName.toLowerCase().contains(query) ||
          inv.customerPhone.contains(query) ||
          (inv.labOrders.isNotEmpty && inv.labOrders.first.patientName.toLowerCase().contains(query));

      if (_statusFilter == 'approved') {
        return matchesSearch && inv.allApproved;
      } else if (_statusFilter == 'pending') {
        return matchesSearch && !inv.allApproved;
      }

      return matchesSearch;
    }).toList();

    // Stats calculations
    final totalInvoicesCount = invoices.length;
    final approvedCount = invoices.where((i) => i.allApproved).length;
    final pendingCount = totalInvoicesCount - approvedCount;
    final totalRevenue = invoices.fold(0.0, (sum, i) => sum + i.totalAmount);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 1100;
          final isNarrow = constraints.maxWidth < 700;

          return Padding(
            padding: EdgeInsets.all(isNarrow ? 12 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Screen Title & Description Header
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'فواتير ونتائج التحاليل البيطرية (Vet Lab Invoices & LIS Reports)',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'ربط العمليات المخبرية بالفواتير، واستعراض نتائج الحيوانات المرضى وطباعة التقرير الطبي المعتمد للعميل',
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Statistics Cards
                if (isNarrow)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisExtent: 72,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      _buildStatCard('الفواتير', '$totalInvoicesCount فاتورة', Icons.receipt_long_rounded, AppColors.primary),
                      _buildStatCard('المعتمدة', '$approvedCount تقرير', Icons.check_circle_rounded, Colors.green.shade700),
                      _buildStatCard('المعلقة', '$pendingCount فحص', Icons.hourglass_top_rounded, Colors.amber.shade800),
                      _buildStatCard('الإيرادات', '$totalRevenue ر.س', Icons.monetization_on_rounded, Colors.teal.shade800),
                    ],
                  )
                else
                  Row(
                    children: [
                      _buildStatCard('إجمالي فواتير التحاليل', '$totalInvoicesCount فاتورة', Icons.receipt_long_rounded, AppColors.primary),
                      const SizedBox(width: 10),
                      _buildStatCard('التقارير المعتمدة والمكتملة', '$approvedCount تقرير', Icons.check_circle_rounded, Colors.green.shade700),
                      const SizedBox(width: 10),
                      _buildStatCard('الفحوصات المعلقة تحت الإجراء', '$pendingCount فحص', Icons.hourglass_top_rounded, Colors.amber.shade800),
                      const SizedBox(width: 10),
                      _buildStatCard('إجمالي إيرادات المختبر البيطري', '$totalRevenue ر.س', Icons.monetization_on_rounded, Colors.teal.shade800),
                    ],
                  ),

                const SizedBox(height: 18),

                // Search & Filter Toolbar
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Search Input
                    SizedBox(
                      width: isNarrow ? double.infinity : 340,
                      child: TextField(
                        onChanged: (v) => setState(() => _searchQuery = v.trim()),
                        decoration: InputDecoration(
                          hintText: 'بحث برقم الفاتورة، العميل، أو الحيوان...',
                          hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                          prefixIcon: const Icon(Icons.search, color: AppColors.textGray, size: 18),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),

                    // Status Filter Segmented Buttons
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _buildFilterChip('الكل ($totalInvoicesCount)', 'all'),
                        _buildFilterChip('المعتمدة ✅ ($approvedCount)', 'approved'),
                        _buildFilterChip('المعلقة ⏳ ($pendingCount)', 'pending'),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Invoices Cards List
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              const Text('لا توجد فواتير مربوطة بتحاليل بيطرية مطابقة للبحث', style: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final inv = filtered[index];
                            return _buildInvoiceCard(inv, isCompact, isNarrow);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInvoiceCard(LabInvoiceLink inv, bool isCompact, bool isNarrow) {
    final isAllApproved = inv.allApproved;
    final firstOrder = inv.labOrders.isNotEmpty ? inv.labOrders.first : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(isNarrow ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isAllApproved ? Colors.green.shade200 : Colors.amber.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: isCompact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isAllApproved ? Colors.green.shade50 : Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: isAllApproved ? Colors.green.shade700 : Colors.amber.shade900,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            'الفاتورة رقم: ${inv.invoiceId}',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                            child: Text('العيادة: ${inv.referenceVetClinic ?? "الرئيسية"}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray)),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusPill(isAllApproved),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),

                // Details Info
                Text(
                  'العميل: ${inv.customerName} | الجوال: ${inv.customerPhone}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textDark),
                ),
                if (firstOrder != null && firstOrder.patientInfo != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.pets, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'الحيوان: ${firstOrder.patientInfo!.animalName} (${firstOrder.patientInfo!.species} - ${firstOrder.patientInfo!.breed})',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'الفحوصات (${inv.labOrders.length}): ${inv.labOrders.map((o) => o.testCategory).join(" ، ")}',
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 12),

                // Bottom Actions & Price Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text('الإجمالي: ', style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray)),
                        Text(
                          '${inv.totalAmount} ر.س',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAllApproved ? AppColors.primary : Colors.grey.shade700,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _showPrintReportModal(context, inv),
                      icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 15),
                      label: const Text(
                        'معاينة وتفريغ التقرير',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Icon Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isAllApproved ? Colors.green.shade50 : Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: isAllApproved ? Colors.green.shade700 : Colors.amber.shade900,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 16),

                // Invoice & Animal Summary
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            'الفاتورة رقم: ${inv.invoiceId}',
                            style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                            child: Text('العيادة: ${inv.referenceVetClinic ?? "الرئيسية"}', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'العميل: ${inv.customerName} | الجوال: ${inv.customerPhone}',
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (firstOrder != null && firstOrder.patientInfo != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.pets, size: 14, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'الحيوان: ${firstOrder.patientInfo!.animalName} (${firstOrder.patientInfo!.species} - ${firstOrder.patientInfo!.breed})',
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: AppColors.primary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Tests operations
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'عدد الفحوصات المخبرية: ${inv.labOrders.length} فحص',
                        style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الفحوصات: ${inv.labOrders.map((o) => o.testCategory).join(" ، ")}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Financial Total
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إجمالي القيمة', style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
                    Text(
                      '${inv.totalAmount} ر.س',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Text(inv.paymentStatus ?? "مدفوعة", style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10, color: Colors.green)),
                  ],
                ),
                const SizedBox(width: 14),

                // Status Pill
                _buildStatusPill(isAllApproved),
                const SizedBox(width: 14),

                // Action Button
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isAllApproved ? AppColors.primary : Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () => _showPrintReportModal(context, inv),
                  icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 16),
                  label: const Text(
                    'معاينة وطباعة التقرير',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: Colors.white),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatusPill(bool isAllApproved) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isAllApproved ? Colors.green.shade50 : Colors.amber.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isAllApproved ? Colors.green.shade300 : Colors.amber.shade300),
      ),
      child: Text(
        isAllApproved ? 'معتمد ✅' : 'تحت الإجراء ⏳',
        style: TextStyle(
          fontFamily: 'TajawalM',
          fontSize: 11.5,
          color: isAllApproved ? Colors.green.shade800 : Colors.amber.shade900,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 10.5, color: AppColors.textGray), overflow: TextOverflow.ellipsis),
                  Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13.5, fontWeight: FontWeight.bold, color: color)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final active = _statusFilter == key;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: active ? Colors.white : AppColors.textDark)),
      selected: active,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.grey.shade100,
      onSelected: (_) => setState(() => _statusFilter = key),
    );
  }
}
