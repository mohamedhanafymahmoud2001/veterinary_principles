import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../models/lab_models.dart';
import '../../../prov/lab_provider.dart';

class LabHubScreen extends StatelessWidget {
  final ValueChanged<String>? onNavigate;

  const LabHubScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final labProv = context.watch<LabProvider>();
    final kpis = labProv.kpis;
    final devices = labProv.devices;
    final cancelled = labProv.invoices.where((i) => i.paymentStatus == 'ملغاة').map((i) => i.invoiceId).toSet();
    final pendingApproval = labProv.pendingApprovalOrders.where((o) => !cancelled.contains(o.invoiceId)).toList();
    final pendingDevice = labProv.pendingDeviceOrders.where((o) => !cancelled.contains(o.invoiceId)).toList();
    final waiting = pendingDevice.where((o) => !o.readyForAnalysis).length;
    final onlineDevices =
        devices.where((d) => d.status == DeviceStatus.connected).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderBanner(context, onlineDevices, devices.length),
            const SizedBox(height: 20),
            _buildKpiGrid(kpis, onlineDevices, devices.length, waiting),
            const SizedBox(height: 24),
            _buildSectionTitle(
              'وحدات المختبر البيطري (LIS Modules)',
              'انتقل مباشرة إلى أي قسم من أقسام المختبر وإدارة العينات والأجهزة',
            ),
            const SizedBox(height: 12),
            _buildModulesGrid(context, kpis, devices.length),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 960;
                final pendingCard = _buildPendingQueuesCard(
                  pendingApproval,
                  pendingDevice,
                );
                final devicesCard = _buildDevicesAndLogsCard(
                  devices,
                  labProv.consoleLogs,
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: pendingCard),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: devicesCard),
                    ],
                  );
                }
                return Column(
                  children: [
                    pendingCard,
                    const SizedBox(height: 16),
                    devicesCard,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(
      BuildContext context, int onlineDevices, int totalDevices) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.85),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 680;
          final titleBlock = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.biotech_rounded, color: Colors.white, size: 26),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'مركز عمليات المختبر البيطري (LIS Operations Hub)',
                      style: TextStyle(
                        fontFamily: 'TajawalB',
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'إدارة متكاملة لدورة العينة، ربط الأجهزة ($onlineDevices/$totalDevices متصل)، ضبط الجودة، والاعتماد الطبي والفوترة.',
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          );

          final actionsBlock = Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => onNavigate?.call('lab_reception'),
                icon: const Icon(Icons.add_box_outlined, size: 18),
                label: const Text('استقبال عينة جديدة',
                    style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5)),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => onNavigate?.call('lab_verification'),
                icon: const Icon(Icons.verified_user_outlined, size: 18),
                label: const Text('محطة الاعتماد',
                    style: TextStyle(fontFamily: 'TajawalB', fontSize: 12.5)),
              ),
            ],
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleBlock,
                const SizedBox(height: 14),
                actionsBlock,
              ],
            );
          }
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 16),
              actionsBlock,
            ],
          );
        },
      ),
    );
  }

  Widget _buildKpiGrid(dynamic kpis, int onlineDevices, int totalDevices, int waiting) {
    final cards = [
      _HubStatData(
        title: 'إجمالي الطلبات',
        value: '${kpis.totalOrders}',
        subtitle: '${kpis.totalTestsPerformed} مؤشر فحص',
        icon: Icons.assignment_outlined,
        color: Colors.blue.shade700,
        route: 'lab_reception',
      ),
      _HubStatData(
        title: 'بانتظار السحب',
        value: '$waiting',
        subtitle: 'طلبات لم تُستلم بعد',
        icon: Icons.science_outlined,
        color: Colors.teal.shade700,
        route: 'lab_reception',
      ),
      _HubStatData(
        title: 'بانتظار النتائج',
        value: '${kpis.pendingOrders - waiting}',
        subtitle: 'عينات قيد التشغيل',
        icon: Icons.hourglass_top_rounded,
        color: Colors.orange.shade700,
        route: 'lab_verification',
      ),
      _HubStatData(
        title: 'بانتظار الاعتماد',
        value: '${kpis.completedOrders}',
        subtitle: 'تحتاج مراجعة الطبيب',
        icon: Icons.fact_check_outlined,
        color: Colors.purple.shade700,
        route: 'lab_verification',
      ),
      _HubStatData(
        title: 'النتائج المعتمدة',
        value: '${kpis.verifiedOrders}',
        subtitle:
            'متوسط الإنجاز ${kpis.avgTurnaroundHours.toStringAsFixed(1)} س',
        icon: Icons.verified_rounded,
        color: Colors.green.shade700,
        route: 'lab_results',
      ),
      _HubStatData(
        title: 'الأجهزة المتصلة',
        value: '$onlineDevices / $totalDevices',
        subtitle: '${kpis.deviceUtilization.toStringAsFixed(0)}% جاهزية',
        icon: Icons.router_rounded,
        color: Colors.teal.shade700,
        route: 'lab_devices',
      ),
      _HubStatData(
        title: 'إيرادات المختبر',
        value: '${kpis.revenue.toStringAsFixed(0)} ر.س',
        subtitle: 'انحرافات QC: ${kpis.qcViolations}',
        icon: Icons.payments_outlined,
        color: AppColors.primary,
        route: 'lab_kpi',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossCount = constraints.maxWidth >= 1100
            ? 6
            : constraints.maxWidth >= 700
                ? 3
                : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            mainAxisExtent: 128,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final item = cards[index];
            return InkWell(
              onTap: () => onNavigate?.call(item.route),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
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
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 12,
                              color: AppColors.textGray,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(item.icon, size: 18, color: item.color),
                      ],
                    ),
                    Text(
                      item.value,
                      style: TextStyle(
                        fontFamily: 'TajawalB',
                        fontSize: 19,
                        color: item.color,
                      ),
                    ),
                    Text(
                      item.subtitle,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 10.5,
                        color: AppColors.textGray,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModulesGrid(
      BuildContext context, dynamic kpis, int totalDevices) {
    final modules = [
      _HubModuleItem(
        title: 'استقبال المختبر وتسجيل العينات',
        desc: 'تسجيل العينات، طلبات الأطباء، وطلبات المزودين الخارجيين',
        icon: Icons.qr_code_scanner_rounded,
        color: Colors.blue.shade700,
        route: 'lab_reception',
        badge: '${kpis.pendingOrders} معلقة',
      ),
      _HubModuleItem(
        title: 'محطة اعتماد الطبيب البيطري',
        desc: 'مراجعة القيم، التعديل، الرفض، والاعتماد النهائي للنتائج',
        icon: Icons.verified_user_rounded,
        color: AppColors.primary,
        route: 'lab_verification',
        badge: '${kpis.completedOrders} للمراجعة',
      ),
      _HubModuleItem(
        title: 'بوابة ربط الأجهزة (LIS Gateway)',
        desc: 'إدارة أجهزة CBC وكيمياء الدم والبول والهرمونات والمحاكاة',
        icon: Icons.router_rounded,
        color: Colors.teal.shade700,
        route: 'lab_devices',
        badge: '$totalDevices أجهزة',
      ),
      _HubModuleItem(
        title: 'عارض رسائل HL7 / ASTM',
        desc: 'مراقبة وتحليل الحزم المباشرة من أجهزة المختبر',
        icon: Icons.terminal_rounded,
        color: Colors.blueGrey.shade800,
        route: 'lab_hl7_viewer',
      ),
      _HubModuleItem(
        title: 'نتائج الفواتير وصاحب الحيوان',
        desc: 'ربط النتائج المعتمدة بالفواتير والطباعة وإصدار التقارير',
        icon: Icons.receipt_long_rounded,
        color: Colors.green.shade700,
        route: 'lab_results',
      ),
      _HubModuleItem(
        title: 'التقارير المخبرية المتقدمة',
        desc: 'قوالب التقارير البيطرية، التصدير، والتحقق عبر QR',
        icon: Icons.picture_as_pdf_rounded,
        color: Colors.deepOrange.shade700,
        route: 'lab_reports',
      ),
      _HubModuleItem(
        title: 'إدارة ضبط الجودة (QC)',
        desc: 'مواد الضبط، نتائج المعايرة، ورصد انحرافات Westgard',
        icon: Icons.fact_check_rounded,
        color: Colors.indigo.shade700,
        route: 'lab_qc',
        badge: kpis.qcViolations > 0 ? '${kpis.qcViolations} انحراف' : null,
      ),
      _HubModuleItem(
        title: 'الكواشف والمستهلكات المخبرية',
        desc: 'مراقبة أرصدة الكواشف وتواريخ الصلاحية ومستوى إعادة الطلب',
        icon: Icons.inventory_2_rounded,
        color: Colors.amber.shade800,
        route: 'lab_reagents',
      ),
      _HubModuleItem(
        title: 'تعريفات التحاليل والمدى المرجعي',
        desc: 'كتالوج الفحوصات المتقدم والمدى المرجعي حسب الفصيلة',
        icon: Icons.science_rounded,
        color: Colors.purple.shade700,
        route: 'lab_test_definitions',
      ),
      _HubModuleItem(
        title: 'دليل أسعار التحاليل البيطرية',
        desc: 'القائمة السريعة لأسعار التحاليل حسب نوع الحيوان',
        icon: Icons.price_change_outlined,
        color: Colors.brown.shade700,
        route: 'medical_tests',
      ),
      _HubModuleItem(
        title: 'لوحة مؤشرات الأداء (KPIs)',
        desc: 'تحليل زمن الإنجاز، الإيرادات، الأجهزة، وتوزيع الفصائل',
        icon: Icons.analytics_rounded,
        color: Colors.cyan.shade800,
        route: 'lab_kpi',
      ),
      _HubModuleItem(
        title: 'فروع المختبر',
        desc: 'إدارة فروع المختبر والأجهزة والفحوصات المرتبطة بكل فرع',
        icon: Icons.account_tree_rounded,
        color: Colors.pink.shade700,
        route: 'lab_branches',
      ),
      _HubModuleItem(
        title: 'سجل التدقيق والامتثال',
        desc: 'تتبع العمليات، التعديلات، والاعتمادات الطبية والمخبرية',
        icon: Icons.history_edu_rounded,
        color: Colors.deepPurple.shade700,
        route: 'lab_audit_log',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final crossCount = maxWidth >= 1150
            ? 4
            : maxWidth >= 780
                ? 3
                : maxWidth >= 500
                    ? 2
                    : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modules.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            mainAxisExtent: 134,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemBuilder: (context, index) {
            final mod = modules[index];
            return InkWell(
              onTap: () => onNavigate?.call(mod.route),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: mod.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(mod.icon, color: mod.color, size: 20),
                        ),
                        if (mod.badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: mod.color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              mod.badge!,
                              style: TextStyle(
                                fontFamily: 'TajawalB',
                                fontSize: 10.5,
                                color: mod.color,
                              ),
                            ),
                          )
                        else
                          Icon(Icons.arrow_forward_ios_rounded,
                              size: 14, color: Colors.grey.shade400),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      mod.title,
                      style: const TextStyle(
                        fontFamily: 'TajawalB',
                        fontSize: 13.5,
                        color: AppColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      mod.desc,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 11,
                        color: AppColors.textGray,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPendingQueuesCard(
    List<LabSampleOrder> pendingApproval,
    List<LabSampleOrder> pendingDevice,
  ) {
    final combined = [...pendingApproval, ...pendingDevice];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'قائمة العينات النشطة (تحتاج إجراء)',
                  style: TextStyle(
                    fontFamily: 'TajawalB',
                    fontSize: 15,
                    color: AppColors.textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => onNavigate?.call('lab_verification'),
                child: const Text('فتح محطة الاعتماد',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
              ),
            ],
          ),
          const Divider(),
          if (combined.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'لا توجد عينات معلقة حالياً - جميع التحاليل معتمدة',
                  style: TextStyle(
                      fontFamily: 'TajawalR', color: AppColors.textGray),
                ),
              ),
            )
          else
            ...combined.take(5).map((order) {
              final isWaitingApproval =
                  order.status == SampleStatus.pendingApproval;
              return InkWell(
                onTap: () => onNavigate?.call(
                  order.readyForAnalysis ? 'lab_verification' : 'lab_reception',
                ),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isWaitingApproval
                            ? Icons.fact_check_outlined
                            : Icons.memory_rounded,
                        color: isWaitingApproval
                            ? Colors.purple.shade700
                            : Colors.orange.shade700,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${order.patientName} (${order.speciesOrType}) — ${order.testCategory}',
                              style: const TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 12.5,
                                color: AppColors.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'باركود: ${order.barcode} | فاتورة: ${order.invoiceId} | ${order.deviceName}',
                              style: const TextStyle(
                                fontFamily: 'TajawalR',
                                fontSize: 11,
                                color: AppColors.textGray,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isWaitingApproval
                              ? Colors.purple.shade50
                              : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          isWaitingApproval ? 'بانتظار الاعتماد' : (order.readyForAnalysis ? 'بانتظار النتائج' : 'بانتظار السحب'),
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 11,
                            color: isWaitingApproval
                                ? Colors.purple.shade800
                                : Colors.orange.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildDevicesAndLogsCard(
      List<LabDevice> devices, List<String> consoleLogs) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'حالة أجهزة المختبر والرسائل',
                  style: TextStyle(
                    fontFamily: 'TajawalB',
                    fontSize: 15,
                    color: AppColors.textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => onNavigate?.call('lab_audit_log'),
                child: const Text('سجل التدقيق',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
              ),
            ],
          ),
          const Divider(),
          ...devices.map((dev) {
            final connected = dev.status == DeviceStatus.connected;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: connected ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dev.name,
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 12,
                        color: AppColors.textDark,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    dev.protocol.name.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 11,
                      color: AppColors.textGray,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'آخر رسائل البوابة (LIS)',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 11,
                          color: Colors.greenAccent,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onNavigate?.call('lab_hl7_viewer'),
                      child: const Text(
                        'عرض الكل ←',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 11,
                          color: Colors.cyanAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ...consoleLogs.take(3).map(
                      (log) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          log,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 10.5,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'TajawalB',
            fontSize: 16,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 12,
            color: AppColors.textGray,
          ),
        ),
      ],
    );
  }
}

class _HubStatData {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  _HubStatData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class _HubModuleItem {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final String route;
  final String? badge;

  _HubModuleItem({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.route,
    this.badge,
  });
}
