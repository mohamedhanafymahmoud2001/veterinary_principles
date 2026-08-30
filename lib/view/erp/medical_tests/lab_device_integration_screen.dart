import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../models/lab_models.dart';
import '../../../prov/lab_provider.dart';
import '../erp_shared_widgets.dart';

class LabDeviceIntegrationScreen extends StatefulWidget {
  const LabDeviceIntegrationScreen({super.key});

  @override
  State<LabDeviceIntegrationScreen> createState() => _LabDeviceIntegrationScreenState();
}

class _LabDeviceIntegrationScreenState extends State<LabDeviceIntegrationScreen> {
  final TextEditingController _devNameCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  LabDeviceType _selectedType = LabDeviceType.cpc;
  ConnectionProtocol _selectedProtocol = ConnectionProtocol.hl7;

  @override
  void dispose() {
    _devNameCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _showAddDeviceDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'إضافة جهاز تحليل جديد',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.close, size: 20, color: AppColors.textGray),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ErpDialogField(controller: _devNameCtrl, hint: 'اسم الجهاز (مثل: PaioTech Chem 800)'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<LabDeviceType>(
                          value: _selectedType,
                          decoration: InputDecoration(
                            labelText: 'نوع التحليل',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          items: const [
                            DropdownMenuItem(value: LabDeviceType.cpc, child: Text('جهاز CPC (دم)')),
                            DropdownMenuItem(value: LabDeviceType.chemistry, child: Text('جهاز كيمياء PaioTech')),
                            DropdownMenuItem(value: LabDeviceType.urine, child: Text('جهاز فحص بول')),
                          ],
                          onChanged: (v) => setS(() => _selectedType = v!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<ConnectionProtocol>(
                          value: _selectedProtocol,
                          decoration: InputDecoration(
                            labelText: 'بروتوكول اللينك',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          items: const [
                            DropdownMenuItem(value: ConnectionProtocol.hl7, child: Text('HL7 v2.x')),
                            DropdownMenuItem(value: ConnectionProtocol.astm, child: Text('ASTM E1394')),
                            DropdownMenuItem(value: ConnectionProtocol.serialCom, child: Text('Serial RS232')),
                            DropdownMenuItem(value: ConnectionProtocol.tcpIp, child: Text('TCP/IP Socket')),
                          ],
                          onChanged: (v) => setS(() => _selectedProtocol = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ErpDialogField(controller: _addressCtrl, hint: 'منفذ الاتصال / العنوان (COM Port / IP Address)'),
                  const SizedBox(height: 24),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        if (_devNameCtrl.text.trim().isNotEmpty && _addressCtrl.text.trim().isNotEmpty) {
                          ctx.read<LabProvider>().addDevice(
                            LabDevice(
                              id: 'DEV-${DateTime.now().millisecondsSinceEpoch}',
                              name: _devNameCtrl.text.trim(),
                              type: _selectedType,
                              protocol: _selectedProtocol,
                              address: _addressCtrl.text.trim(),
                              supportedParameters: ['AutoMapped'],
                            ),
                          );
                          _devNameCtrl.clear();
                          _addressCtrl.clear();
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(Icons.add, color: Colors.white, size: 18),
                      label: const Text(
                        'حفظ الجهاز وتربيطه',
                        style: TextStyle(fontFamily: 'TajawalM', color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final devices = labProv.devices;
    final logs = labProv.consoleLogs;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Screen Header
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.router_rounded, color: AppColors.primary, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'بوابة ربط الأجهزة الطبية البيطرية (LIS Gateway)',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'إدارة واستقبال بيانات الأجهزة التلقائية (CBC / كيمياء الدم البيطري) عبر RS232 و HL7/ASTM',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _showAddDeviceDialog(context),
                  icon: const Icon(Icons.add_link_rounded, color: Colors.white, size: 18),
                  label: const Text(
                    'ربط جهاز جديد',
                    style: TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Devices Cards Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: devices.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 380,
                mainAxisExtent: 220,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemBuilder: (context, idx) {
                final dev = devices[idx];
                final isConnected = dev.status == DeviceStatus.connected;
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isConnected ? Colors.green.withValues(alpha: 0.5) : Colors.grey.shade300,
                      width: isConnected ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isConnected
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              dev.type == LabDeviceType.cpc
                                  ? Icons.science_rounded
                                  : Icons.biotech_rounded,
                              color: isConnected ? Colors.green.shade700 : AppColors.textGray,
                              size: 22,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isConnected ? Colors.green.shade50 : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isConnected ? Colors.green.shade300 : Colors.red.shade300,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 4,
                                  backgroundColor: isConnected ? Colors.green : Colors.red,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isConnected ? 'متصل وحي' : 'غير متصل',
                                  style: TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 11,
                                    color: isConnected ? Colors.green.shade800 : Colors.red.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        dev.name,
                        style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'منفذ الاتصال: ${dev.address} | بروتوكول: ${dev.protocol.name.toUpperCase()}',
                        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
                      ),
                      const Spacer(),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      // Action buttons inside card
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: isConnected ? Colors.red.shade300 : Colors.green.shade300,
                                ),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              onPressed: () => labProv.toggleDeviceStatus(dev.id),
                              icon: Icon(
                                isConnected ? Icons.power_off_rounded : Icons.power_rounded,
                                size: 16,
                                color: isConnected ? Colors.red.shade700 : Colors.green.shade700,
                              ),
                              label: Text(
                                isConnected ? 'فصل الاتصال' : 'بدء الاتصال',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 12,
                                  color: isConnected ? Colors.red.shade700 : Colors.green.shade700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade800,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                            onPressed: isConnected
                                ? () => labProv.simulateDeviceDataStream(dev.id)
                                : null,
                            icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                            label: const Text(
                              'إرسال عينة تجريبية',
                              style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Live Gateway Console Monitor Box
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Console Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2D2D2D),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(14),
                        topRight: Radius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.terminal_rounded, color: Colors.greenAccent, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'مراقب الاتصال والبيانات الحية (Live Console Terminal Log)',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 13,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.greenAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'LIS Server Active',
                              style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: Colors.greenAccent),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Log Lines Box
                  Container(
                    height: 220,
                    padding: const EdgeInsets.all(14),
                    child: ListView.builder(
                      itemCount: logs.length,
                      itemBuilder: (context, index) {
                        final log = logs[index];
                        Color logColor = Colors.greenAccent.shade100;
                        if (log.contains('[ERROR]')) {
                          logColor = Colors.redAccent.shade100;
                        } else if (log.contains('[APPROVAL]') || log.contains('Parsed')) {
                          logColor = Colors.cyanAccent;
                        } else if (log.contains('OBX') || log.contains('ASTM R')) {
                          logColor = Colors.amberAccent;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            log,
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 12,
                              color: logColor,
                              height: 1.4,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
