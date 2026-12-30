import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../prov/veterinary_provider.dart';
import 'app_colors.dart';

/// شارة عرض رقم الباركود بخط واضح وتنسيق من اليسار لليمين مع إمكانية النسخ السريع
class BarcodeBadgeWidget extends StatelessWidget {
  final String barcode;
  final bool compact;

  const BarcodeBadgeWidget({
    super.key,
    required this.barcode,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final code = barcode.trim();
    if (code.isEmpty) return const SizedBox.shrink();
    return InkWell(
      onTap: () {
        Clipboard.setData(ClipboardData(text: code));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم نسخ الباركود: $code', style: const TextStyle(fontFamily: 'TajawalR')),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: compact ? 2 : 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_2_rounded, size: compact ? 13 : 15, color: const Color(0xFF334155)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                code,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: compact ? 10.5 : 11.5,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                  color: const Color(0xFF0F172A),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شريط مسح الباركود الموحد المرتبط بجهاز قارئ الباركود المتصل بالقسم (الصيدلية / المخزن)
class BarcodeScanBar extends StatefulWidget {
  final String department; // 'pharmacy' | 'warehouse' | 'lab'
  final String hintText;
  final ValueChanged<String> onScanned;
  final List<Map<String, dynamic>>? quickPickItems;
  final String? quickPickLabel;
  final bool autofocus;
  final VoidCallback? onOpenScannerSettings;
  final bool allowWhenDisconnected;

  const BarcodeScanBar({
    super.key,
    required this.department,
    required this.onScanned,
    this.hintText = 'مرّر قارئ الباركود أو أدخل رقم الباركود ثم اضغط Enter...',
    this.quickPickItems,
    this.quickPickLabel,
    this.autofocus = false,
    this.onOpenScannerSettings,
    this.allowWhenDisconnected = false,
  });

  @override
  State<BarcodeScanBar> createState() => _BarcodeScanBarState();
}

class _BarcodeScanBarState extends State<BarcodeScanBar> {
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _statusFeedback;
  bool _isErrorFeedback = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSubmit(String raw, VeterinaryProvider vetProv) {
    final activeScanner = vetProv.getActiveScannerForDepartment(widget.department);
    final isConnected = activeScanner != null && activeScanner['status'] == 'متصل وجاهز';
    if (!isConnected && !widget.allowWhenDisconnected) {
      setState(() {
        _statusFeedback = 'جهاز قارئ الباركود غير متصل! يرجى تفعيل الاتصال أولاً.';
        _isErrorFeedback = true;
      });
      return;
    }

    final clean = vetProv.cleanScannedCode(
      raw,
      scannerId: activeScanner?['id']?.toString(),
      department: widget.department,
    );
    if (clean.isEmpty) return;

    _ctrl.clear();
    setState(() {
      _statusFeedback = 'تمت القراءة: $clean (${activeScanner?['name'] ?? 'قارئ يدوي'})';
      _isErrorFeedback = false;
    });
    widget.onScanned(clean);
    if (mounted) {
      _focusNode.requestFocus();
    }
  }

  void _openQuickPickSheet(VeterinaryProvider vetProv) {
    final sourceItems = widget.quickPickItems ??
        (widget.department == 'warehouse'
            ? vetProv.mainWarehouseInventoryList
                .map((e) => {
                      'name': e['name'],
                      'barcode': e['barcode'],
                      'sku': e['sku'],
                      'qty': e['mainQty'],
                    })
                .toList()
            : vetProv.pharmacyInventoryList
                .map((e) => {
                      'name': e['name'],
                      'barcode': e['barcode'],
                      'sku': e['sku'],
                      'qty': e['availableQty'],
                    })
                .toList());

    showDialog(
      context: context,
      builder: (dlgCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: Text(
            widget.quickPickLabel ?? 'اختيار صنف لمحاكاة قراءة الباركود :',
            style: const TextStyle(fontFamily: 'TajawalB', fontSize: 14),
          ),
          content: SizedBox(
            width: 420,
            height: 300,
            child: sourceItems.isEmpty
                ? const Center(child: Text('لا توجد أصناف بالباركود متاحة', style: TextStyle(fontFamily: 'TajawalR')))
                : ListView.separated(
                    itemCount: sourceItems.length,
                    separatorBuilder: (_, __) => const Divider(height: 8),
                    itemBuilder: (_, idx) {
                      final it = sourceItems[idx];
                      final code = (it['barcode'] ?? it['sku'] ?? '').toString();
                      final name = (it['name'] ?? '-').toString();
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primary),
                        title: Text(name, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12.5)),
                        subtitle: Text(
                          'باركود: ${code.isNotEmpty ? code : "غير محدد"}',
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 11, color: AppColors.textGray),
                        ),
                        onTap: code.isEmpty
                            ? null
                            : () {
                                Navigator.pop(dlgCtx);
                                _handleSubmit(code, vetProv);
                              },
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dlgCtx),
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vetProv = context.watch<VeterinaryProvider>();
    final activeScanner = vetProv.getActiveScannerForDepartment(widget.department);
    final bool isConnected = activeScanner != null && activeScanner['status'] == 'متصل وجاهز';
    final String scannerName = (activeScanner?['name'] ?? 'لا يوجد جهاز ماسح معرف').toString();
    final String portInfo = (activeScanner?['portOrAddress'] ?? '-').toString();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isConnected ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isConnected ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isConnected ? Icons.usb_rounded : Icons.usb_off_rounded,
                    size: 16,
                    color: isConnected ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '$scannerName ($portInfo)',
                      style: TextStyle(
                        fontFamily: 'TajawalB',
                        fontSize: 11.5,
                        color: isConnected ? const Color(0xFF166534) : const Color(0xFF991B1B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isConnected ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isConnected ? 'متصل وجاهز للمسح' : 'غير متصل',
                      style: TextStyle(
                        fontFamily: 'TajawalB',
                        fontSize: 10,
                        color: isConnected ? const Color(0xFF166534) : const Color(0xFFB91C1C),
                      ),
                    ),
                  ),
                  if (activeScanner != null)
                    TextButton.icon(
                      onPressed: () => vetProv.toggleScannerConnection(activeScanner['id'].toString()),
                      icon: Icon(isConnected ? Icons.link_off : Icons.power_settings_new, size: 14),
                      label: Text(
                        isConnected ? 'فصل' : 'اتصال الآن',
                        style: const TextStyle(fontFamily: 'TajawalB', fontSize: 10.5),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  if (widget.onOpenScannerSettings != null)
                    TextButton.icon(
                      onPressed: widget.onOpenScannerSettings,
                      icon: const Icon(Icons.settings_outlined, size: 14),
                      label: const Text('إعداد الماسح', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10.5)),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 460;
              final inputField = Container(
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 12.5, fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintTextDirection: TextDirection.rtl,
                    hintStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 11.5, color: AppColors.textGray),
                    prefixIcon: const Icon(Icons.qr_code_scanner_rounded, size: 18, color: AppColors.primary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  ),
                  onSubmitted: (val) => _handleSubmit(val, vetProv),
                ),
              );

              final scanBtn = ElevatedButton.icon(
                onPressed: () => _handleSubmit(_ctrl.text, vetProv),
                icon: const Icon(Icons.check_circle_outline, size: 15),
                label: const Text('قراءة', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              );

              final pickBtn = OutlinedButton.icon(
                onPressed: () => _openQuickPickSheet(vetProv),
                icon: const Icon(Icons.playlist_add_check_rounded, size: 15),
                label: const Text('قائمة الأصناف', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textDark,
                  side: BorderSide(color: Colors.grey.shade400),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              );

              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    inputField,
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [scanBtn, pickBtn],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: inputField),
                  const SizedBox(width: 8),
                  scanBtn,
                  const SizedBox(width: 6),
                  pickBtn,
                ],
              );
            },
          ),
          if (_statusFeedback != null) ...[
            const SizedBox(height: 6),
            Text(
              _statusFeedback!,
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 11,
                color: _isErrorFeedback ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
