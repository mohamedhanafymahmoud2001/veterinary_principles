import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../prov/lab_provider.dart';
import '../../../services/local_socket.dart';
import '../erp_shared_widgets.dart';

class LabDeviceIntegrationScreen extends StatefulWidget {
  final ValueChanged<String>? onNavigate;
  const LabDeviceIntegrationScreen({super.key, this.onNavigate});

  @override
  State<LabDeviceIntegrationScreen> createState() => _LabDeviceIntegrationScreenState();
}

class _LabDeviceIntegrationScreenState extends State<LabDeviceIntegrationScreen> {
  Future<void> _importMessage(LabDevice device)async{
    final text=TextEditingController();
    final lab=context.read<LabProvider>();
    String? error;
    bool saving=false;
    await showDialog<void>(context:context,builder:(dialog)=>ErpManagedControllers(controllers:[text],child:
      StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
        scrollable:true,title:Text('استيراد من ${device.name}'),
        content:SizedBox(width:500,child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Text('الصق السجلات النصية الأصلية لعينة واحدة، دون إطارات النقل. ستُحفظ للمراجعة فقط.'),
          TextField(controller:text,maxLines:7,textDirection:TextDirection.ltr,decoration:const InputDecoration(border:OutlineInputBorder())),
          if(error!=null)Text(error!,style:const TextStyle(color:Colors.red)),
        ])),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),
          FilledButton(onPressed:saving?null:()async{
            refresh(()=>saving=true);
            try{
              final added=await lab.importAnalyzerMessage(device.id,text.text);
              if(!ctx.mounted)return;
              Navigator.pop(ctx);
              if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(
                  added?'تم استلام النتائج لمراجعة الطبيب':'الرسالة مستلمة مسبقًا')));
            }catch(e){
              if(ctx.mounted)refresh((){saving=false;error=e is FormatException?e.message:'تعذر حفظ الرسالة';});
            }
          },child:const Text('مطابقة وحفظ')),
        ],
      ))));
  }

  void _showDeviceFormDialog(BuildContext context, {LabDevice? existing}) {
    final isEdit = existing != null;
    final devNameCtrl = TextEditingController(text: existing?.name ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final bindCtrl = TextEditingController(text: existing?.listenOn ?? '');
    final codesCtrl = TextEditingController(text: existing?.supportedParameters.where((e)=>e!='AutoMapped').join(', ') ?? '');
    bool listen = existing?.listenOn != null;
    List<String> codes()=>codesCtrl.text.split(RegExp('[,، ]+')).map((s)=>s.trim().toUpperCase()).where((s)=>s.isNotEmpty).toSet().toList();
    LabDeviceType selectedType = existing?.type ?? LabDeviceType.cpc;
    ConnectionProtocol selectedProtocol = existing?.protocol==ConnectionProtocol.astm ? ConnectionProtocol.astm : ConnectionProtocol.hl7;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(controllers: [devNameCtrl, addressCtrl,bindCtrl,codesCtrl], child: StatefulBuilder(
        builder: (context, setS) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 480,
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              padding: const EdgeInsets.all(22),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              isEdit ? 'تعديل إعدادات الجهاز' : 'إضافة جهاز تحليل جديد',
                              style: const TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: const Icon(Icons.close, size: 20, color: AppColors.textGray),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ErpDialogField(
                        controller: devNameCtrl,
                        hint: 'اسم الجهاز (مثل: Mindray BC-5000)',
                        validator: (v) => (v ?? '').trim().isEmpty ? 'الرجاء إدخال اسم الجهاز' : null,
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final typeDrop = DropdownButtonFormField<LabDeviceType>(
                            initialValue: selectedType,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'نوع التحليل',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                            items: const [
                              DropdownMenuItem(value: LabDeviceType.cpc, child: Text('جهاز CBC (صورة الدم)')),
                              DropdownMenuItem(value: LabDeviceType.chemistry, child: Text('جهاز كيمياء الدم')),
                              DropdownMenuItem(value: LabDeviceType.urine, child: Text('جهاز تحليل البول')),
                              DropdownMenuItem(value: LabDeviceType.hormone, child: Text('جهاز الهرمونات')),
                              DropdownMenuItem(value: LabDeviceType.elisa, child: Text('قارئ ELISA (HumaReader)')),
                              DropdownMenuItem(value: LabDeviceType.androscope, child: Text('جهاز السائل المنوي AndroScope')),
                              DropdownMenuItem(value: LabDeviceType.microbiology, child: Text('محطة التزريع البكتيري')),
                            ],
                            onChanged: (v) => setS(() => selectedType = v!),
                          );
                          final protocolDrop = DropdownButtonFormField<ConnectionProtocol>(
                            initialValue: selectedProtocol,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'بروتوكول اللينك',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                            items: const [
                              DropdownMenuItem(value: ConnectionProtocol.hl7, child: Text('HL7 v2.x')),
                              DropdownMenuItem(value: ConnectionProtocol.astm, child: Text('ASTM E1394')),

                            ],
                            onChanged: (v) => setS(() => selectedProtocol = v!),
                          );
                          if (constraints.maxWidth < 360) {
                            return Column(
                              children: [
                                typeDrop,
                                const SizedBox(height: 12),
                                protocolDrop,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: typeDrop),
                              const SizedBox(width: 12),
                              Expanded(child: protocolDrop),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding:EdgeInsets.zero,
                        value:listen,onChanged:(v)=>setS(()=>listen=v),
                        title:Text(listen?'الجهاز يرسل للتطبيق':'التطبيق يتصل بالجهاز'),
                      ),
                      Text(listen?'أدخل عنوان الجهاز المسموح له بالإرسال ومنفذ الاستقبال المحلي':'أدخل عنوان الجهاز ومنفذ الخدمة عليه'),
                      ErpDialogField(
                        controller: addressCtrl,
                        hint: '192.168.1.40:5010',
                        validator:(v){
                          final parts=(v??'').trim().split(':');
                          final port=int.tryParse(parts.last);
                          if(parts.length!=2 || port==null || port<1 || port>65535 ||
                              (socketsAvailable && !LocalSocket.validAddress(parts.first)))return 'أدخل عنوانًا محليًا ومنفذًا صالحًا';
                          return null;
                        },
                      ),
                      if(listen) ErpDialogField(controller:bindCtrl,hint:'عنوان هذا الحاسوب مثل 192.168.1.20',
                          validator:(s)=>!LocalSocket.validAddress((s??'').trim())?'راجع عنوان الحاسوب':null),
                      const SizedBox(height:12),
                      const Text('رموز المؤشرات المسموحة كما يرسلها الجهاز، مفصولة بفاصلة. اتركها فارغة لقبول جميع الرموز للمراجعة.'),
                      ErpDialogField(controller:codesCtrl,hint:'WBC, RBC, HGB, PLT'),
                      const Text('للأجهزة التسلسلية يلزم محول إلى TCP. استخدم شبكة أجهزة معزولة.'),
                      const SizedBox(height: 24),
                      Center(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            if (!(formKey.currentState?.validate() ?? false)) return;
                            final labProv = ctx.read<LabProvider>();
                            if (isEdit) {
                              labProv.updateDevice(
                                LabDevice(
                                  id: existing.id,
                                  name: devNameCtrl.text.trim(),
                                  type: selectedType,
                                  protocol: selectedProtocol,
                                  address: addressCtrl.text.trim(),
                                  listenOn:listen?bindCtrl.text.trim():null,
                                  lastSync:existing.lastSync,
                                  supportedParameters: codes(),
                                ),
                              );
                            } else {
                              labProv.addDevice(
                                LabDevice(
                                  id: UniqueIdGenerator.next('DEV'),
                                  name: devNameCtrl.text.trim(),
                                  type: selectedType,
                                  protocol: selectedProtocol,
                                  address: addressCtrl.text.trim(),
                                  listenOn:listen?bindCtrl.text.trim():null,
                                  supportedParameters:codes(),
                                ),
                              );
                            }
                            Navigator.of(context).pop();
                          },
                          icon: Icon(isEdit ? Icons.save : Icons.add, color: Colors.white, size: 18),
                          label: Text(
                            isEdit ? 'حفظ التعديلات' : 'حفظ الجهاز وتربيطه',
                            style: const TextStyle(fontFamily: 'TajawalM', color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      )),
    );
  }

  void _confirmDeleteDevice(BuildContext context, LabProvider labProv, LabDevice dev) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: ErpDeleteDialog(
          itemName: dev.name,
          onDelete: () {
            labProv.deleteDevice(dev.id);
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('تم حذف الجهاز "${dev.name}" من بوابة LIS')),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labProv = Provider.of<LabProvider>(context);
    final devices = labProv.devices;
    final logs = labProv.consoleLogs;
    final connectedCount = devices.where((d) => d.status == DeviceStatus.connected).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Screen Header
            LayoutBuilder(
              builder: (context, constraints) {
                final titleCol = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.router_rounded, color: AppColors.primary, size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'بوابة ربط الأجهزة الطبية البيطرية (LIS Gateway)',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      'ربط أجهزة التحاليل عبر TCP واستقبال رسائل HL7 وASTM للمراجعة بالباركود',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                    ),
                  ],
                );
                final actions = Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (widget.onNavigate != null)
                      OutlinedButton.icon(
                        onPressed: () => widget.onNavigate!('lab_hl7_viewer'),
                        icon: const Icon(Icons.terminal_rounded, size: 17),
                        label: const Text('عارض HL7/ASTM', style: TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                      ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => _showDeviceFormDialog(context),
                      icon: const Icon(Icons.add_link_rounded, color: Colors.white, size: 18),
                      label: const Text(
                        'ربط جهاز جديد',
                        style: TextStyle(fontFamily: 'TajawalM', color: Colors.white, fontSize: 13),
                      ),
                    ),
                  ],
                );

                if (constraints.maxWidth < 760) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleCol,
                      const SizedBox(height: 12),
                      actions,
                    ],
                  );
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: titleCol),
                    const SizedBox(width: 16),
                    actions,
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            // Devices Cards Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: devices.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 400,
                mainAxisExtent: kDebugMode?312:270,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemBuilder: (context, idx) {
                final dev = devices[idx];
                final isConnected = dev.status == DeviceStatus.connected;
                final active = labProv.analyzerActive(dev.id);
                final opening = labProv.analyzerOpening(dev.id);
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
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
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
                                      isConnected ? 'متصل' : (active ? 'استماع' : 'غير متصل'),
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
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: 'تعديل الجهاز',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(Icons.edit_outlined, size: 18, color: Colors.blue.shade600),
                                onPressed: () => _showDeviceFormDialog(context, existing: dev),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: 'حذف الجهاز',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(Icons.delete_outline, size: 18, color: Colors.red.shade400),
                                onPressed: () => _confirmDeleteDevice(context, labProv, dev),
                              ),
                            ],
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              ),
                              onPressed: opening?null:() async {
                                try {
                                  if(active){await labProv.disconnectAnalyzer(dev.id);}
                                  else{await labProv.connectAnalyzer(dev.id);}
                                }catch(error){
                                  if(!context.mounted)return;
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(
                                      error.toString().startsWith('Exception:')?error.toString().substring(11):
                                      'تعذر الاتصال بالجهاز. راجع العنوان والمنفذ وطريقة الاتصال.')));
                                }
                              },
                              icon: Icon(
                                isConnected ? Icons.power_off_rounded : Icons.power_rounded,
                                size: 15,
                                color: isConnected ? Colors.red.shade700 : Colors.green.shade700,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  active ? 'إيقاف الاتصال' : (opening?'جارٍ الاتصال':'بدء الاتصال'),
                                  style: TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 11.5,
                                    color: isConnected ? Colors.red.shade700 : Colors.green.shade700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade800,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              ),
                              onPressed: !active && !opening ? ()=>_importMessage(dev) : null,
                              icon:const Icon(Icons.input_rounded,color:Colors.white,size:15),
                              label:const FittedBox(child:Text('استيراد رسالة',style:TextStyle(color:Colors.white))),
                            ),
                          ),
                        ],
                      ),
                      if(kDebugMode && !active)
                        TextButton(
                              onPressed: () {                                      final sent = labProv.simulateDeviceDataStream(dev.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            sent
                                                ? 'تم إرسال قراءات محاكاة من ${dev.name} للمراجعة'
                                                : 'لا توجد عينات منتظرة متاحة لاستقبال قراءة ${dev.name}',
                                            style: const TextStyle(fontFamily: 'TajawalM'),
                                          ),
                                          backgroundColor: sent ? Colors.green.shade700 : Colors.orange.shade800,
                                          action: sent && widget.onNavigate != null
                                              ? SnackBarAction(
                                                  label: 'محطة الاعتماد',
                                                  textColor: Colors.white,
                                                  onPressed: () => widget.onNavigate!('lab_verification'),
                                                )
                                              : null,
                                        ),
                                      );
                                    },
                              child:const Text('محاكاة تدريبية',style:TextStyle(fontSize:11)),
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
                        const Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.terminal_rounded, color: Colors.greenAccent, size: 18),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'مراقب الاتصال والبيانات الحية (Live Console)',
                                  style: TextStyle(
                                    fontFamily: 'TajawalM',
                                    fontSize: 12.5,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: connectedCount > 0 ? Colors.greenAccent : Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              connectedCount > 0 ? 'LIS Active ($connectedCount)' : 'LIS Offline',
                              style: TextStyle(
                                fontFamily: 'TajawalR',
                                fontSize: 10.5,
                                color: connectedCount > 0 ? Colors.greenAccent : Colors.redAccent,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'مسح السجل',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.white70, size: 18),
                              onPressed: () => labProv.clearLogs(),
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
