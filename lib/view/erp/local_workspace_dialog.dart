import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_storage_service.dart';
import '../../services/erp_workspace.dart';
import '../../services/lan_workspace.dart';
import '../../services/local_socket.dart';

class LocalWorkspaceDialog extends StatefulWidget {
  const LocalWorkspaceDialog({super.key});
  @override
  State<LocalWorkspaceDialog> createState() => _LocalWorkspaceDialogState();
}

class _LocalWorkspaceDialogState extends State<LocalWorkspaceDialog> {
  final ip = TextEditingController();
  final port = TextEditingController(text: '48731');
  final token = TextEditingController();
  List<String> addresses = [];
  String? local;
  bool waiting = false;
  String? error;

  @override
  void initState() {
    super.initState();
    localAddresses()
        .then((values) {
          if (mounted)
            setState(() {
              addresses = values;
              local = values.firstOrNull;
            });
        })
        .catchError((Object _) {
          if (mounted) setState(() => error = 'تعذّر عرض عناوين الشبكة');
        });
  }

  @override
  void dispose() {
    ip.dispose();
    port.dispose();
    token.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() task, {String? confirm}) async {
    if (waiting) return;
    if (confirm != null) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('تأكيد العملية'),
          content: Text(confirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('متابعة'),
            ),
          ],
        ),
      );
      if (!mounted || accepted != true) return;
    }
    setState(() {
      waiting = true;
      error = null;
    });
    try {
      await task();
      token.clear();
    } catch (e) {
      if (mounted)
        setState(
          () => error = e is FormatException
              ? 'راجع عنوان الشبكة والمنفذ ورمز الاقتران'
              : 'تعذّر إتمام العملية. راجع الاتصال وإصدار التطبيق والرمز وصلاحية المنفذ.',
        );
    } finally {
      if (mounted) setState(() => waiting = false);
    }
  }

  int get selectedPort {
    final value = int.tryParse(port.text.trim());
    if (value == null || value < 1024 || value > 65535)
      throw const FormatException();
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<ErpWorkspace>();
    final store = AppStorageService.instance;
    final idle = sync.mode == WorkspaceMode.local;
    final hosting = sync.mode == WorkspaceMode.hosting;
    return AlertDialog(
      scrollable: true,
      title: const Text('قاعدة البيانات المحلية'),
      content: SizedBox(
        width: 470,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(switch (sync.mode) {
              WorkspaceMode.local => 'الحفظ على هذا الجهاز فقط',
              WorkspaceMode.hosting => 'الجهاز الرئيسي • المشاركة نشطة',
              WorkspaceMode.joining => 'جارٍ الاقتران',
              WorkspaceMode.linked =>
                sync.hasPending
                    ? 'تعديلات بانتظار الإرسال'
                    : 'مرتبط بالجهاز الرئيسي',
              WorkspaceMode.interrupted =>
                'الاتصال متوقف • إعادة المحاولة تلقائية',
              WorkspaceMode.conflict => 'تعارض في البيانات',
            }, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (!socketsAvailable)
              const Text(
                'مشاركة الشبكة تتطلب نسخة سطح المكتب أو الهاتف. يظل حفظ الويب محليًا.',
              ),
            if (idle && socketsAvailable) ...[
              const Text(
                'تعمل المشاركة أثناء فتح التطبيق على الجهاز الرئيسي. استخدم شبكة خاصة وأجهزة موظفين موثوقة فقط. رمز الاقتران يمنح قراءة وتعديل بيانات التشغيل المشتركة بما فيها السجلات المالية والموظفون.',
              ),
              TextField(
                controller: port,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'منفذ الاتصال',
                  border: UnderlineInputBorder(),
                ),
              ),
              if (sync.canHost && addresses.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: local,
                  decoration: const InputDecoration(
                    labelText: 'عنوان هذا الجهاز',
                  ),
                  items: [
                    for (final a in addresses)
                      DropdownMenuItem(value: a, child: Text(a)),
                  ],
                  onChanged: (value) => setState(() => local = value),
                ),
                FilledButton.icon(
                  onPressed: waiting
                      ? null
                      : () => run(() => sync.host(local!, selectedPort)),
                  icon: const Icon(Icons.dns_outlined),
                  label: const Text('تشغيل المشاركة من هذا الجهاز'),
                ),
              ],
              const Divider(height: 26),
              const Text('الانضمام إلى جهاز رئيسي'),
              TextField(
                controller: ip,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'عنوان الجهاز الرئيسي',
                  hintText: '192.168.1.20',
                  border: UnderlineInputBorder(),
                ),
              ),
              TextField(
                controller: token,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'رمز الاقتران',
                  border: UnderlineInputBorder(),
                ),
              ),
              FilledButton.tonal(
                onPressed: waiting
                    ? null
                    : () => run(
                        () =>
                            sync.join(ip.text.trim(), selectedPort, token.text),
                        confirm:
                            'ستحل بيانات الجهاز الرئيسي محل بيانات التشغيل المحلية. تُحفظ نسخة محلية قبل الانضمام بدل النسخة الاحتياطية السابقة. لا يتم دمج السجلات القديمة تلقائيًا.',
                      ),
                child: const Text('حفظ نسخة والانضمام'),
              ),
              if (store.hasBackup)
                TextButton(
                  onPressed: waiting
                      ? null
                      : () => run(
                          () async {
                            await sync.prepare();
                            await sync.apply(store.backup, true);
                          },
                          confirm:
                              'سيتم تبادل بيانات التشغيل الحالية والنسخة المحلية السابقة على هذا الجهاز.',
                        ),
                  child: const Text('استعادة النسخة المحلية السابقة'),
                ),
            ],
            if (!idle) ...[
              SelectableText(
                '${sync.address}:${sync.port}',
                textDirection: TextDirection.ltr,
              ),
              if (hosting && sync.canHost) ...[
                const Text(
                  'رمز هذه الجلسة • شاركه مباشرة مع الأجهزة الموثوقة فقط',
                ),
                SelectableText(
                  sync.pairingKey,
                  textDirection: TextDirection.ltr,
                ),
              ],
              Text('إصدار البيانات ${sync.revision}'),
              if (sync.lastExchange != null)
                Text(
                  'آخر تبادل ${sync.lastExchange!.toLocal().toString().split(".").first}',
                ),
              if (sync.problem.isNotEmpty)
                Text(sync.problem, style: const TextStyle(color: Colors.red)),
              if (sync.mode == WorkspaceMode.conflict)
                const Text(
                  'راجع التعديلات محليًا. أوقف المشاركة ثم أعد الانضمام لحفظ النسخة المتعارضة واعتماد بيانات الجهاز الرئيسي.',
                ),
              OutlinedButton(
                onPressed: waiting
                    ? null
                    : () => run(
                        sync.stop,
                        confirm: sync.hasPending
                            ? 'لم يتم إرسال كل التغييرات. ستبقى على هذا الجهاز فقط بعد قطع الاتصال.'
                            : null,
                      ),
                child: const Text('إيقاف المشاركة والاحتفاظ بالبيانات المحلية'),
              ),
            ],
            if (waiting) const LinearProgressIndicator(),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }
}
